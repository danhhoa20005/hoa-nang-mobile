"""Gemini Image (Nano Banana) raster provider adapter.

Strictly enforces:
- Capability check (raster only; NEVER outputs fake .svg directly).
- Dry-run default (zero network requests).
- Explicit --allow-paid + USD budget guard before network calls.
- Real Pillow MIME/dimension check on downloaded/decoded bytes.
"""

from __future__ import annotations

import base64
import os
import time
from datetime import datetime, timezone
from pathlib import Path

from preprocess import inspect_raster
from providers.base import (
    ImageProvider,
    ProviderBlockedError,
    ProviderBudgetError,
    ProviderCapabilities,
    ProviderRequest,
    ProviderResult,
)

DEFAULT_GEMINI_MODEL = "gemini-3.1-flash-image"
ESTIMATED_IMAGE_COST_USD = 0.04


class GeminiImageProvider(ImageProvider):
    name = "gemini-image"

    def capabilities(self) -> ProviderCapabilities:
        return ProviderCapabilities(
            raster=True,
            native_svg=False,
            reference_edit=True,
            estimated_cost_usd=ESTIMATED_IMAGE_COST_USD,
        )

    def generate(self, request: ProviderRequest, output_dir: Path) -> ProviderResult:
        if request.requested_format == "svg":
            raise ValueError(
                "GeminiImageProvider only generates raster concepts; request PNG then run VTracer vectorization."
            )

        model = request.model or os.getenv("ASSET_GEMINI_MODEL", DEFAULT_GEMINI_MODEL)
        caps = self.capabilities()

        if request.dry_run:
            return ProviderResult(
                local_path=None,
                actual_mime="image/png",
                provider=self.name,
                model=model,
                request_id="dry-run",
                cost_usd=caps.estimated_cost_usd,
                dry_run=True,
                provenance={"mode": "dry-run", "wouldUseEnv": "GEMINI_API_KEY"},
            )

        if not request.allow_paid:
            raise ProviderBlockedError("BLOCKED_PROVIDER: paid Gemini image generation requires --allow-paid")
        if caps.estimated_cost_usd > request.budget_remaining_usd:
            raise ProviderBudgetError(
                f"Estimated cost ${caps.estimated_cost_usd:.2f} exceeds remaining budget ${request.budget_remaining_usd:.2f}"
            )

        api_key = os.getenv("GEMINI_API_KEY", "").strip()
        if not api_key:
            raise ProviderBlockedError("BLOCKED_PROVIDER: GEMINI_API_KEY environment variable is not configured")

        try:
            from google import genai  # type: ignore[import-not-found]
        except ImportError as exc:
            raise ProviderBlockedError(
                "BLOCKED_PROVIDER: google-genai SDK not installed in asset_pipeline venv"
            ) from exc

        client = genai.Client(api_key=api_key)
        last_err: Exception | None = None
        for attempt in range(2):
            try:
                result = client.interactions.create(model=model, input=request.prompt)
                image = getattr(result, "output_image", None)
                if image is None or not getattr(image, "data", None):
                    raise RuntimeError("Gemini provider returned empty output_image")
                raw = base64.b64decode(image.data, validate=True)
                output_dir.mkdir(parents=True, exist_ok=True)
                out_file = output_dir / f"{request.asset_id}_c{request.candidate_index}.png"
                out_file.write_bytes(raw)
                info = inspect_raster(out_file)
                return ProviderResult(
                    local_path=out_file,
                    actual_mime=f"image/{info.format.lower()}",
                    provider=self.name,
                    model=model,
                    request_id=str(getattr(result, "id", "unknown"))[:16],
                    cost_usd=caps.estimated_cost_usd,
                    provenance={
                        "generatedAt": datetime.now(timezone.utc).isoformat(),
                        "dimensions": [info.width, info.height],
                        "actualFormat": info.format,
                    },
                )
            except Exception as exc:  # noqa: BLE001
                last_err = exc
                msg = str(exc).lower()
                if any(code in msg for code in ("400", "401", "403", "timeout")):
                    break
                if attempt == 0:
                    time.sleep(1.5)
        raise RuntimeError(f"GeminiImageProvider failed safely without blind retry: {last_err}") from last_err
