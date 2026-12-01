"""Internal provider contract (independent from vendor SDKs)."""

from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any


class ProviderBlockedError(RuntimeError):
    """Raised when credentials, consent, or paid budget are not authorized (BLOCKED_PROVIDER)."""


class ProviderBudgetError(RuntimeError):
    """Raised when an operation would exceed the approved USD budget."""


@dataclass(frozen=True)
class ProviderCapabilities:
    raster: bool
    native_svg: bool
    reference_edit: bool
    estimated_cost_usd: float


@dataclass(frozen=True)
class ProviderRequest:
    asset_id: str
    prompt: str
    requested_format: str  # "svg" | "png" | "webp"
    aspect_ratio: str
    model: str
    reference_paths: tuple[Path, ...] = ()
    candidate_index: int = 0
    dry_run: bool = True
    allow_paid: bool = False
    budget_remaining_usd: float = 0.0


@dataclass(frozen=True)
class ProviderResult:
    local_path: Path | None
    actual_mime: str
    provider: str
    model: str
    request_id: str
    provenance: dict[str, Any] = field(default_factory=dict)
    cost_usd: float | None = None
    dry_run: bool = False


class ImageProvider(ABC):
    name: str

    @abstractmethod
    def capabilities(self) -> ProviderCapabilities:
        """Return what output modalities this provider legitimately produces."""

    @abstractmethod
    def generate(self, request: ProviderRequest, output_dir: Path) -> ProviderResult:
        """Execute or dry-run asset generation into staging output_dir only."""


def redact_secret(value: str | None) -> str:
    """Never leak API keys or tokens into logs/provenance."""
    if not value:
        return "<unset>"
    if len(value) <= 6:
        return "***"
    return f"{value[:2]}***{value[-2:]}"
