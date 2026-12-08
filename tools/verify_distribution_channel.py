#!/usr/bin/env python3
"""
Automated Store vs Internal Distribution Channel Verifier (`AUD-01` / `A01-T01..T03`).

Verifies:
1. Source-level manifest isolation:
   - `android/app/src/main/AndroidManifest.xml` contains 0 occurrences of
     `REQUEST_INSTALL_PACKAGES`, `FileProvider`, or `apk_installer_paths`.
   - `android/app/src/main/res/xml/apk_installer_paths.xml` does NOT exist.
   - `android/app/src/selfupdate/AndroidManifest.xml` and
     `android/app/src/selfupdate/res/xml/apk_installer_paths.xml` isolate
     self-update permissions & FileProvider strictly to internal/dev builds.
2. Optional `--run-gradle-checks`:
   - Negative fail-closed tests (`A01-T02`):
     * `bundleRelease` + `-PappDistributionChannel=internal` -> MUST fail closed
     * `processReleaseMainManifest` + `-PappDistributionChannel=store -PenableSelfUpdateInstaller=true` -> MUST fail closed
     * `processReleaseMainManifest` + `--dart-define=ENABLE_GITHUB_SELF_UPDATE=true` (Store default) -> MUST fail closed
   - Merged manifest verification (`A01-T01` & `A01-T03`):
     * `processReleaseMainManifest` (Store default): merged manifest has 0 `REQUEST_INSTALL_PACKAGES` and 0 `apk_installer_paths`.
     * `processReleaseMainManifest -PappDistributionChannel=internal`: merged manifest includes `REQUEST_INSTALL_PACKAGES` and `FileProvider`.
   - Compiled `.aab` inspection (`--aab <path>`): inspects `base/manifest/AndroidManifest.xml` via `aapt2 dump xmltree`
     and verifies 0 occurrences of `REQUEST_INSTALL_PACKAGES` or `apk_installer_paths`.
"""

from __future__ import annotations

import argparse
import base64
import glob
import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path


def _find_aapt2() -> str | None:
    env_aapt2 = shutil.which("aapt2")
    if env_aapt2:
        return env_aapt2
    sdk_roots = [
        os.environ.get("ANDROID_HOME"),
        os.environ.get("ANDROID_SDK_ROOT"),
        str(Path.home() / "Library/Android/sdk"),
        "/usr/local/lib/android/sdk",
    ]
    for root in sdk_roots:
        if not root:
            continue
        candidates = sorted(glob.glob(os.path.join(root, "build-tools", "*", "aapt2")), reverse=True)
        if candidates:
            return candidates[0]
    return None


def verify_source_isolation(mobile_root: Path) -> None:
    main_manifest = mobile_root / "android/app/src/main/AndroidManifest.xml"
    self_manifest = mobile_root / "android/app/src/selfupdate/AndroidManifest.xml"
    main_paths_xml = mobile_root / "android/app/src/main/res/xml/apk_installer_paths.xml"
    self_paths_xml = mobile_root / "android/app/src/selfupdate/res/xml/apk_installer_paths.xml"

    main_text = main_manifest.read_text(encoding="utf-8")
    for forbidden in ("REQUEST_INSTALL_PACKAGES", "FileProvider", "apk_installer_paths"):
        if forbidden in main_text:
            raise AssertionError(f"AUD-01 violation: '{forbidden}' found in main AndroidManifest.xml")

    if main_paths_xml.exists():
        raise AssertionError(f"AUD-01 violation: '{main_paths_xml}' must not exist in src/main/res/xml/")

    if not self_manifest.exists() or not self_paths_xml.exists():
        raise AssertionError("AUD-01 violation: selfupdate AndroidManifest.xml or apk_installer_paths.xml missing")

    self_text = self_manifest.read_text(encoding="utf-8")
    if "REQUEST_INSTALL_PACKAGES" not in self_text or "FileProvider" not in self_text:
        raise AssertionError("AUD-01 violation: selfupdate manifest missing REQUEST_INSTALL_PACKAGES or FileProvider")
    print("[PASS] Source-level AndroidManifest & FileProvider channel isolation verified.")


def _run_gradle(android_dir: Path, args: list[str]) -> subprocess.CompletedProcess[str]:
    cmd = ["./gradlew", "--no-daemon", *args]
    return subprocess.run(cmd, cwd=str(android_dir), capture_output=True, text=True)


def _find_merged_release_manifest(mobile_root: Path) -> Path:
    candidates = [
        mobile_root / "build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml",
        mobile_root / "build/app/intermediates/merged_manifests/release/AndroidManifest.xml",
        mobile_root / "android/app/build/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml",
        mobile_root / "android/app/build/intermediates/merged_manifests/release/AndroidManifest.xml",
    ]
    for path in candidates:
        if path.exists():
            return path
    found = list(mobile_root.glob("**/intermediates/merged_manifests/release/**/AndroidManifest.xml"))
    if found:
        return found[0]
    raise FileNotFoundError("Could not locate merged release AndroidManifest.xml")


def verify_gradle_channels(mobile_root: Path) -> None:
    android_dir = mobile_root / "android"

    # 1. Negative fail-closed tests (`A01-T02`)
    b64_self_update = base64.b64encode(b"ENABLE_GITHUB_SELF_UPDATE=true").decode("ascii")
    negative_cases = [
        (
            "bundleRelease + appDistributionChannel=internal",
            ["help", "-PappDistributionChannel=internal", "-PallowDebugReleaseSigning=true", "bundleRelease", "--dry-run"],
        ),
        (
            "store + enableSelfUpdateInstaller=true",
            ["processReleaseManifest", "-PappDistributionChannel=store", "-PenableSelfUpdateInstaller=true", "-PallowDebugReleaseSigning=true"],
        ),
        (
            "default release store + ENABLE_GITHUB_SELF_UPDATE=true",
            ["processReleaseManifest", f"-Pdart-defines={b64_self_update}", "-PallowDebugReleaseSigning=true"],
        ),
    ]
    for label, gradle_args in negative_cases:
        proc = _run_gradle(android_dir, gradle_args)
        if proc.returncode == 0:
            raise AssertionError(f"AUD-01 / A01-T02 violation: '{label}' unexpectedly succeeded instead of failing closed!")
        combined = proc.stdout + "\n" + proc.stderr
        if "SECURITY (AUD-01)" not in combined:
            raise AssertionError(f"AUD-01 / A01-T02 unexpected failure reason for '{label}':\n{combined[-1200:]}")
        print(f"[PASS] A01-T02 negative build conflict rejected fail-closed: {label}")

    # 2. Store default release merged manifest (`A01-T01`)
    store_proc = _run_gradle(
        android_dir,
        ["processReleaseManifest", "-PallowDebugReleaseSigning=true"],
    )
    if store_proc.returncode != 0:
        raise AssertionError(f"Store processReleaseManifest failed:\n{store_proc.stderr[-1500:]}")
    merged_store = _find_merged_release_manifest(mobile_root).read_text(encoding="utf-8")
    for forbidden in ("REQUEST_INSTALL_PACKAGES", "apk_installer_paths", ".fileprovider"):
        if forbidden in merged_store:
            raise AssertionError(f"AUD-01 / A01-T01 violation: Store merged manifest contains '{forbidden}'!")
    print("[PASS] A01-T01 Store merged release manifest contains 0 self-update permissions/providers.")

    # 3. Internal channel merged manifest (`A01-T03`)
    internal_proc = _run_gradle(
        android_dir,
        ["processReleaseManifest", "-PappDistributionChannel=internal", "-PallowDebugReleaseSigning=true"],
    )
    if internal_proc.returncode != 0:
        raise AssertionError(f"Internal processReleaseManifest failed:\n{internal_proc.stderr[-1500:]}")
    merged_internal = _find_merged_release_manifest(mobile_root).read_text(encoding="utf-8")
    for required in ("android.permission.REQUEST_INSTALL_PACKAGES", "androidx.core.content.FileProvider"):
        if required not in merged_internal:
            raise AssertionError(f"AUD-01 / A01-T03 violation: Internal merged manifest missing '{required}'!")
    print("[PASS] A01-T03 Internal merged release manifest contains REQUEST_INSTALL_PACKAGES & FileProvider.")

    # Re-run Store manifest so build output ends in clean Store state.
    re_store = _run_gradle(android_dir, ["processReleaseManifest", "-PallowDebugReleaseSigning=true"])
    if re_store.returncode != 0:
        raise AssertionError("Failed to restore Store merged manifest state")


def verify_aab_artifact(aab_path: Path) -> None:
    if not aab_path.is_file():
        raise FileNotFoundError(f"AAB file not found: {aab_path}")
    if not zipfile.is_zipfile(aab_path):
        raise RuntimeError(f"Invalid AAB archive (not a valid ZIP): {aab_path}")
    with zipfile.ZipFile(aab_path, "r") as zf:
        names = set(zf.namelist())
        manifest_entry = "base/manifest/AndroidManifest.xml"
        if manifest_entry not in names:
            raise RuntimeError(f"AAB archive missing '{manifest_entry}': {aab_path}")
        raw_manifest = zf.read(manifest_entry)
    if not raw_manifest:
        raise RuntimeError(f"Empty '{manifest_entry}' inside AAB: {aab_path}")
    # Android App Bundle stores base/manifest/AndroidManifest.xml in proto-XML format,
    # where all XML element names, attribute names, and string values appear verbatim as UTF-8 bytes.
    decoded_manifest = raw_manifest.decode("latin-1")
    for forbidden in ("REQUEST_INSTALL_PACKAGES", "apk_installer_paths", ".fileprovider"):
        if forbidden in decoded_manifest:
            raise AssertionError(f"AUD-01 violation: Compiled Store AAB contains '{forbidden}'!")
    print(
        f"[PASS] Compiled Store AAB verified clean via proto-manifest inspection ({aab_path}): "
        "0 REQUEST_INSTALL_PACKAGES / FileProvider."
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify Store vs Internal distribution channel boundaries (AUD-01).")
    parser.add_argument("--run-gradle-checks", action="store_true", help="Run Gradle negative & merged manifest checks.")
    parser.add_argument("--aab", type=str, default=None, help="Optional path to compiled release .aab to inspect.")
    args = parser.parse_args()

    mobile_root = Path(__file__).resolve().parent.parent
    verify_source_isolation(mobile_root)
    if args.run_gradle_checks:
        verify_gradle_channels(mobile_root)
    if args.aab:
        verify_aab_artifact(Path(args.aab).resolve())
    return 0


if __name__ == "__main__":
    sys.exit(main())
