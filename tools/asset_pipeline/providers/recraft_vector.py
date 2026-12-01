"""Recraft Vector API adapter (native SVG generation).

Enforces:
- Strict --dry-run / --allow-paid / USD budget guard.
- HTTPS endpoint with allowlisted download hosts and no Bearer token forwarding.
- Real XML <svg> root verification (rejects raster disguised as SVG).
"""

from __future__ import annotations

import base64
import json
import os
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

from providers.base import (
    ImageProvider,
    ProviderBlockedError,
    ProviderBudgetError,
    ProviderCapabilities,
    ProviderRequest,
    ProviderResult,
)
from validate_svg import validate_svg_bytes

RECRAFT_VECTOR_ENDPOINT = "https://external.api.recraft.ai/v1/images/generations/vector"
DEFAULT_RECRAFT_MODEL = "recraftv4_1_vector"
ALLOWED_DOWNLOAD_HOSTS = {"img.recraft.ai", "external.api.recraft.ai"}
ESTIMATED_VECTOR_COST_USD = 0.08
MAX_RESPONSE_BYTES = 2 * 1024 * 1024


class _NoRedirectHandler(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):  # type: ignore[override]
        raise RuntimeError(f"Blocked unexpected HTTP redirect ({code}) from Recraft API")


class RecraftVectorProvider(ImageProvider):
    name = "recraft-vector"

    def capabilities(self) -> ProviderCapabilities:
        return ProviderCapabilities(
            raster=False,
            native_svg=True,
            reference_edit=False,
            estimated_cost_usd=ESTIMATED_VECTOR_COST_USD,
        )

    def generate(self, request: ProviderRequest, output_dir: Path) -> ProviderResult:
        if request.requested_format != "svg":
            raise ValueError("RecraftVectorProvider only produces native SVG assets")

        model = request.model or DEFAULT_RECRAFT_MODEL
        caps = self.capabilities()

        if request.dry_run:
            return ProviderResult(
                local_path=None,
                actual_mime="image/svg+xml",
                provider=self.name,
                model=model,
                request_id="dry-run",
                cost_usd=caps.estimated_cost_usd,
                dry_run=True,
                provenance={"mode": "dry-run", "endpoint": RECRAFT_VECTOR_ENDPOINT},
            )

        if not request.allow_paid:
            raise ProviderBlockedError("BLOCKED_PROVIDER: paid Recraft vector generation requires --allow-paid")
        if caps.estimated_cost_usd > request.budget_remaining_usd:
            raise ProviderBudgetError(
                f"Estimated cost ${caps.estimated_cost_usd:.2f} exceeds remaining budget ${request.budget_remaining_usd:.2f}"
            )

        token = os.getenv("RECRAFT_API_TOKEN", "").strip()
        if not token:
            raise ProviderBlockedError("BLOCKED_PROVIDER: RECRAFT_API_TOKEN environment variable is not configured")

        payload = json.dumps(
            {
                "model": model,
                "prompt": request.prompt,
                "n": 1,
                "response_format": "b64_json",
            }
        ).encode("utf-8")

        opener = urllib.request.build_opener(_NoRedirectHandler)
        req = urllib.request.Request(
            RECRAFT_VECTOR_ENDPOINT,
            data=payload,
            headers={
                "Authorization": f"Bearer {token}",
                "Content-Type": "application/json",
                "Accept": "application/json",
            },
            method="POST",
        )
        with opener.open(req, timeout=30) as resp:
            body = resp.read(MAX_RESPONSE_BYTES + 1)
            if len(body) > MAX_RESPONSE_BYTES:
                raise RuntimeError("Recraft response exceeded max allowed bytes")
            parsed = json.loads(body.decode("utf-8"))

        items = parsed.get("data") or []
        if not items:
            raise RuntimeError("Recraft returned empty data array")
        first = items[0]
        if first.get("b64_json"):
            svg_bytes = base64.b64decode(first["b64_json"], validate=True)
        elif first.get("url"):
            url = str(first["url"])
            parsed_url = urllib.parse.urlparse(url)
            if parsed_url.scheme != "https" or parsed_url.hostname not in ALLOWED_DOWNLOAD_HOSTS:
                raise RuntimeError(f"Blocked untrusted download host: {parsed_url.hostname}")
            # Never send API Authorization header to download URL.
            with opener.open(urllib.request.Request(url, method="GET"), timeout=30) as dl:
                svg_bytes = dl.read(MAX_RESPONSE_BYTES + 1)
        else:
            raise RuntimeError("Recraft response missing both b64_json and url")

        check = validate_svg_bytes(svg_bytes)
        if not check.ok:
            raise RuntimeError(f"Recraft SVG failed security/XML gate: {'; '.join(check.errors)}")

        output_dir.mkdir(parents=True, exist_ok=True)
        out_file = output_dir / f"{request.asset_id}_c{request.candidate_index}.svg"
        out_file.write_bytes(svg_bytes)
        return ProviderResult(
            local_path=out_file,
            actual_mime="image/svg+xml",
            provider=self.name,
            model=model,
            request_id=str(parsed.get("id", "recraft"))[:16],
            cost_usd=caps.estimated_cost_usd,
            provenance={"generatedAt": datetime.now(timezone.utc).isoformat(), "endpoint": RECRAFT_VECTOR_ENDPOINT},
        )
