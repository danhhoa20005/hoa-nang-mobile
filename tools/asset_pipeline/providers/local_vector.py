"""Local pure geometric SVG generator for Hoa Nắng School icon family & neutral vector placeholders.

Produces true, lightweight, flat 2D rounded-geometric SVGs (viewBox 0 0 48 48 for feature icons,
0 0 24 24 for compact care badges, 0 0 64 64 for avatar_placeholder) with unified visual weight,
10-12% optical padding, 2-4 flat Hoa Nắng colors, zero <text>, zero <image>, zero <script>.
"""

from __future__ import annotations

from datetime import datetime, timezone
from pathlib import Path

from providers.base import (
    ImageProvider,
    ProviderCapabilities,
    ProviderRequest,
    ProviderResult,
)

# Unified Hoa Nắng Flat Icon Family (48x48 rounded geometric, 2-4 flat colors, crisp silhouette at 24-48dp).
LOCAL_VECTOR_SPECS: dict[str, str] = {
    "feature_attendance": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <rect x="7" y="10" width="34" height="31" rx="8" fill="#22BE77"/>
  <path d="M7 18C7 13.58 10.58 10 15 10H33C37.42 10 41 13.58 41 18V20H7V18Z" fill="#0F8F56"/>
  <rect x="14" y="6" width="4" height="8" rx="2" fill="#085948"/>
  <rect x="30" y="6" width="4" height="8" rx="2" fill="#085948"/>
  <circle cx="24" cy="30" r="8" fill="#FFFFFF"/>
  <path d="M20.2 30.2L22.8 32.8L28.2 27.2" stroke="#0F8F56" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/>
</svg>""",
    "feature_daily_care": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <rect x="8" y="8" width="32" height="33" rx="8" fill="#F69A3D"/>
  <rect x="12" y="12" width="24" height="25" rx="5" fill="#FFF7EB"/>
  <rect x="17" y="6" width="14" height="6" rx="3" fill="#D9741A"/>
  <path d="M24 31.8C24 31.8 16.8 27.4 16.8 22.3C16.8 19.7 18.8 17.8 21.2 17.8C22.6 17.8 23.6 18.5 24 19.5C24.4 18.5 25.4 17.8 26.8 17.8C29.2 17.8 31.2 19.7 31.2 22.3C31.2 27.4 24 31.8 24 31.8Z" fill="#F2638B"/>
</svg>""",
    "feature_pickup": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M12 22L15.2 13.8C16 11.8 17.9 10.5 20.1 10.5H27.9C30.1 10.5 32 11.8 32.8 13.8L36 22H12Z" fill="#B392FA"/>
  <rect x="7" y="20" width="34" height="14" rx="6" fill="#8B5CF6"/>
  <rect x="15" y="14" width="18" height="6" rx="3" fill="#F3EEFF"/>
  <circle cx="15" cy="27" r="2.6" fill="#FFC857"/>
  <circle cx="33" cy="27" r="2.6" fill="#FFC857"/>
  <rect x="11" y="33" width="6" height="5" rx="2.5" fill="#4C2BA8"/>
  <rect x="31" y="33" width="6" height="5" rx="2.5" fill="#4C2BA8"/>
  <path d="M35 8L41 10.5V15.5C41 19 38.6 21.6 35 23C31.4 21.6 29 19 29 15.5V10.5L35 8Z" fill="#22BE77"/>
  <path d="M32.6 15.5L34.3 17.2L37.6 13.8" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>""",
    "feature_nutrition": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M9 24H39C39 32.8 32.3 39 24 39C15.7 39 9 32.8 9 24Z" fill="#F2638B"/>
  <rect x="17" y="37" width="14" height="4" rx="2" fill="#C43B64"/>
  <path d="M12 24C12 18.8 17.4 15 24 15C30.6 15 36 18.8 36 24H12Z" fill="#FFD6E2"/>
  <circle cx="24" cy="12" r="3" fill="#FFC857"/>
  <path d="M32 9L38 15" stroke="#0E9476" stroke-width="3" stroke-linecap="round"/>
  <circle cx="38.5" cy="15.5" r="2.5" fill="#0E9476"/>
</svg>""",
    "feature_tuition": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M10 11C10 8.8 11.8 7 14 7H30C32.2 7 34 8.8 34 11V40L29.5 37L25 40L20.5 37L16 40L10 37V11Z" fill="#3C8EF7"/>
  <rect x="15" y="13" width="14" height="3" rx="1.5" fill="#FFFFFF"/>
  <rect x="15" y="19" width="10" height="3" rx="1.5" fill="#D4E8FF"/>
  <rect x="15" y="25" width="8" height="3" rx="1.5" fill="#D4E8FF"/>
  <circle cx="33" cy="30" r="8.5" fill="#FFC857"/>
  <circle cx="33" cy="30" r="5.5" fill="#F5A623"/>
  <path d="M33 27V33M30.5 30H35.5" stroke="#FFFFFF" stroke-width="2.2" stroke-linecap="round"/>
</svg>""",
    "feature_health": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M24 40C24 40 8 30.8 8 18.8C8 13 12.4 8.8 17.8 8.8C20.9 8.8 23.1 10.3 24 12.3C24.9 10.3 27.1 8.8 30.2 8.8C35.6 8.8 40 13 40 18.8C40 30.8 24 40 24 40Z" fill="#19AD92"/>
  <rect x="21.5" y="16" width="5" height="14" rx="2.5" fill="#FFFFFF"/>
  <rect x="17" y="20.5" width="14" height="5" rx="2.5" fill="#FFFFFF"/>
</svg>""",
    "feature_leave": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <rect x="9" y="8" width="26" height="33" rx="7" fill="#E656A6"/>
  <rect x="14" y="15" width="16" height="3" rx="1.5" fill="#FFFFFF"/>
  <rect x="14" y="21" width="12" height="3" rx="1.5" fill="#FCD6EC"/>
  <rect x="14" y="27" width="9" height="3" rx="1.5" fill="#FCD6EC"/>
  <circle cx="33" cy="31" r="8" fill="#FFC857"/>
  <path d="M30 33.8L35.8 28M33.2 27.6L36.2 30.6" stroke="#8C4A00" stroke-width="2.2" stroke-linecap="round"/>
</svg>""",
    "feature_feedback": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M8 15C8 11.1 11.1 8 15 8H33C36.9 8 40 11.1 40 15V27C40 30.9 36.9 34 33 34H22L13 40V34H15C11.1 34 8 30.9 8 27V15Z" fill="#5378F4"/>
  <circle cx="18" cy="21" r="2.6" fill="#FFFFFF"/>
  <circle cx="24" cy="21" r="2.6" fill="#FFFFFF"/>
  <circle cx="30" cy="21" r="2.6" fill="#FFFFFF"/>
</svg>""",
    "feature_announcements": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M12 20L34 11V33L12 26V20Z" fill="#3C8EF7"/>
  <rect x="8" y="19" width="7" height="9" rx="3.5" fill="#214094"/>
  <path d="M15 27L18 37H13.5L11 28" fill="#214094"/>
  <path d="M36 16C39 18 39 26 36 28" stroke="#FFC857" stroke-width="3" stroke-linecap="round"/>
  <circle cx="38.5" cy="22" r="2" fill="#F69A3D"/>
</svg>""",
    "feature_staff_timekeeping": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <circle cx="24" cy="24" r="16" fill="#5378F4"/>
  <circle cx="24" cy="24" r="11.5" fill="#EEF3FF"/>
  <path d="M24 16.5V24.5L29.5 27.5" stroke="#214094" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="36" cy="35" r="6" fill="#22BE77"/>
  <path d="M33.5 35L35.3 36.8L38.8 33.2" stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>""",
    "avatar_placeholder": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none">
  <rect x="2" y="2" width="60" height="60" rx="20" fill="#DEF6EC"/>
  <circle cx="32" cy="25" r="10.5" fill="#0E9476"/>
  <path d="M14 51C14 42.2 22.1 37 32 37C41.9 37 50 42.2 50 51V54H14V51Z" fill="#0E9476"/>
</svg>""",
    "care_meal": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M9 23H39C39 31.8 32.3 38 24 38C15.7 38 9 31.8 9 23Z" fill="#F69A3D"/>
  <rect x="16" y="36" width="16" height="4" rx="2" fill="#C96F12"/>
  <path d="M13 23C13 18.6 17.9 15.5 24 15.5C30.1 15.5 35 18.6 35 23H13Z" fill="#FFF3E0"/>
  <path d="M32 10L38 16" stroke="#0E9476" stroke-width="3.2" stroke-linecap="round"/>
  <circle cx="24" cy="12" r="2.6" fill="#FFC857"/>
</svg>""",
    "care_sleep": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M31.5 36.2C23.5 36.2 17 29.7 17 21.7C17 16.5 19.8 11.9 24 9.3C15.8 9.8 9.5 16.6 9.5 24.9C9.5 33.5 16.5 40.5 25.1 40.5C30.8 40.5 35.8 37.4 38.5 32.8C36.4 34.9 34.1 36.2 31.5 36.2Z" fill="#8B5CF6"/>
  <circle cx="33" cy="14" r="3" fill="#FFC857"/>
  <circle cx="38.5" cy="21.5" r="2" fill="#FFC857"/>
  <circle cx="28" cy="22" r="1.8" fill="#C9B3FF"/>
</svg>""",
    "care_activity": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <circle cx="24" cy="24" r="15" fill="#F2638B"/>
  <path d="M24 14L26.9 20.1L33.5 21L28.7 25.6L29.9 32.2L24 29L18.1 32.2L19.3 25.6L14.5 21L21.1 20.1L24 14Z" fill="#FFF7EB"/>
  <circle cx="37" cy="11" r="3" fill="#FFC857"/>
</svg>""",
    "care_health": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none">
  <path d="M24 39.5C24 39.5 9 30.8 9 19.3C9 13.8 13.2 9.8 18.2 9.8C21.1 9.8 23.2 11.2 24 13.1C24.8 11.2 26.9 9.8 29.8 9.8C34.8 9.8 39 13.8 39 19.3C39 30.8 24 39.5 24 39.5Z" fill="#19AD92"/>
  <rect x="21.6" y="16.5" width="4.8" height="13" rx="2.4" fill="#FFFFFF"/>
  <rect x="17.5" y="20.6" width="13" height="4.8" rx="2.4" fill="#FFFFFF"/>
  <circle cx="37.5" cy="10.5" r="2.8" fill="#FFC857"/>
</svg>""",
}


class LocalVectorProvider(ImageProvider):
    name = "local-vector"

    def capabilities(self) -> ProviderCapabilities:
        return ProviderCapabilities(
            raster=False,
            native_svg=True,
            reference_edit=False,
            estimated_cost_usd=0.0,
        )

    def generate(self, request: ProviderRequest, output_dir: Path) -> ProviderResult:
        if request.requested_format != "svg":
            raise ValueError("LocalVectorProvider only emits pure SVG")
        if request.asset_id not in LOCAL_VECTOR_SPECS:
            raise KeyError(f"No local geometric SVG spec registered for {request.asset_id}")

        if request.dry_run:
            return ProviderResult(
                local_path=None,
                actual_mime="image/svg+xml",
                provider=self.name,
                model="hoa-nang-geometric-v1",
                request_id="dry-run",
                cost_usd=0.0,
                dry_run=True,
                provenance={"mode": "dry-run"},
            )

        output_dir.mkdir(parents=True, exist_ok=True)
        out_path = output_dir / f"{request.asset_id}_c{request.candidate_index}.svg"
        out_path.write_text(LOCAL_VECTOR_SPECS[request.asset_id].strip() + "\n", encoding="utf-8")
        return ProviderResult(
            local_path=out_path,
            actual_mime="image/svg+xml",
            provider=self.name,
            model="hoa-nang-geometric-v1",
            request_id=f"local-{request.asset_id}",
            cost_usd=0.0,
            provenance={
                "generatedAt": datetime.now(timezone.utc).isoformat(),
                "generator": "tools/asset_pipeline/providers/local_vector.py",
            },
        )
