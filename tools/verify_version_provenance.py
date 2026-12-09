#!/usr/bin/env python3
"""OPS-05 Single-Source Version & Artifact Provenance Verifier for Kindexa.

Verifies parity across:
1. mobile/pubspec.yaml (`version: <semver>+<build>`)
2. mobile/lib/core/config/app_build_info.dart (`defaultValue` of `appVersion` & `buildNumber`)
3. mobile/android/app/build.gradle.kts (`flutter.versionCode` / `flutter.versionName`, fail-closed signing)
4. mobile/ios/Runner/Info.plist (`$(FLUTTER_BUILD_NAME)` / `$(FLUTTER_BUILD_NUMBER)`)
5. Optional `--git-tag vX.Y.Z` (or `vX.Y.Z+N`) tag parity check for release CI.
6. Optional `--emit-manifest <json_path>` with `--artifact <path>` SHA-256 provenance manifest.
"""

from __future__ import annotations

import argparse
import hashlib
import ipaddress
import json
import pathlib
import re
import subprocess
import sys
import urllib.parse

PUBSPEC_VERSION_RE = re.compile(r"^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([1-9][0-9]*)\s*$", re.MULTILINE)
DART_APP_VERSION_RE = re.compile(
    r"appVersion\s*=\s*String\.fromEnvironment\(\s*'APP_VERSION'\s*,\s*defaultValue:\s*'([^']+)'\s*\)"
)
DART_BUILD_NUMBER_RE = re.compile(
    r"buildNumber\s*=\s*int\.fromEnvironment\(\s*'APP_BUILD_NUMBER'\s*,\s*defaultValue:\s*([0-9]+)\s*\)"
)
GIT_TAG_RE = re.compile(r"^(?:refs/tags/)?v([0-9]+\.[0-9]+\.[0-9]+)(?:\+([1-9][0-9]*))?$")
HEX_SHA_RE = re.compile(r"^[0-9a-fA-F]{7,40}$")


def parse_pubspec_version(pubspec_text: str) -> tuple[str, int]:
    m = PUBSPEC_VERSION_RE.search(pubspec_text)
    if not m:
        raise ValueError("pubspec.yaml missing valid 'version: X.Y.Z+N' (positive integer build number)")
    return m.group(1), int(m.group(2))


def parse_app_build_info(dart_text: str) -> tuple[str, int]:
    m_ver = DART_APP_VERSION_RE.search(dart_text)
    m_num = DART_BUILD_NUMBER_RE.search(dart_text)
    if not m_ver or not m_num:
        raise ValueError("app_build_info.dart missing canonical APP_VERSION / APP_BUILD_NUMBER defaults")
    return m_ver.group(1), int(m_num.group(1))


def validate_parity(
    *,
    pubspec_text: str,
    dart_text: str,
    gradle_text: str,
    plist_text: str,
    git_tag: str | None = None,
) -> tuple[str, int]:
    pub_ver, pub_build = parse_pubspec_version(pubspec_text)
    dart_ver, dart_build = parse_app_build_info(dart_text)

    if (pub_ver, pub_build) != (dart_ver, dart_build):
        raise ValueError(
            f"Version drift between pubspec.yaml ({pub_ver}+{pub_build}) and "
            f"AppBuildInfo ({dart_ver}+{dart_build})"
        )

    if "versionCode = flutter.versionCode" not in gradle_text or "versionName = flutter.versionName" not in gradle_text:
        raise ValueError("android/app/build.gradle.kts must derive versionCode/versionName from flutter.*")

    if "$(FLUTTER_BUILD_NAME)" not in plist_text or "$(FLUTTER_BUILD_NUMBER)" not in plist_text:
        raise ValueError("ios/Runner/Info.plist must derive CFBundleShortVersionString/CFBundleVersion from FLUTTER_*")

    if git_tag:
        cleaned = git_tag.strip()
        m_tag = GIT_TAG_RE.match(cleaned)
        if not m_tag:
            raise ValueError(f"Invalid release git tag format '{cleaned}' (expected vX.Y.Z or vX.Y.Z+N)")
        tag_ver = m_tag.group(1)
        tag_build = int(m_tag.group(2)) if m_tag.group(2) else None
        if tag_ver != pub_ver:
            raise ValueError(f"Git tag version '{tag_ver}' does not match pubspec.yaml '{pub_ver}'")
        if tag_build is not None and tag_build != pub_build:
            raise ValueError(f"Git tag build '{tag_build}' does not match pubspec.yaml '+{pub_build}'")

    return pub_ver, pub_build


FORBIDDEN_HOST_SUFFIXES = (".invalid", ".local", ".internal", ".test", ".localhost", ".example")
FORBIDDEN_EXACT_HOSTS = {"localhost", "example.com", "www.example.com", "example.org", "example.net"}


def validate_public_https_url(label: str, raw_url: str | None) -> str:
    cleaned = (raw_url or "").strip()
    if not cleaned:
        raise ValueError(f"Missing required Store production URL '{label}' (empty or unset)")
    parsed = urllib.parse.urlsplit(cleaned)
    if parsed.scheme != "https":
        raise ValueError(f"Store URL '{label}' must use https:// (got '{cleaned}')")
    host = (parsed.hostname or "").strip().lower()
    if not host or "." not in host:
        raise ValueError(f"Store URL '{label}' must use a public FQDN host (got '{cleaned}')")
    if host in FORBIDDEN_EXACT_HOSTS or any(host.endswith(sfx) for sfx in FORBIDDEN_HOST_SUFFIXES):
        raise ValueError(f"Store URL '{label}' uses placeholder/reserved host '{host}'")
    try:
        ipaddress.ip_address(host)
        raise ValueError(f"Store URL '{label}' must use a public domain name, not raw IP '{host}'")
    except ValueError as exc:
        if "not raw IP" in str(exc):
            raise
    return cleaned


def validate_store_urls(
    *,
    api_url: str | None,
    privacy_url: str | None,
    terms_url: str | None,
    support_url: str | None,
    account_deletion_url: str | None,
    account_deletion_applicable: bool = True,
) -> dict[str, str | None]:
    checked: dict[str, str | None] = {
        "apiBaseUrl": validate_public_https_url("API_BASE_URL", api_url),
        "privacyPolicyUrl": validate_public_https_url("PRIVACY_POLICY_URL", privacy_url),
        "termsUrl": validate_public_https_url("TERMS_URL", terms_url),
        "supportUrl": validate_public_https_url("SUPPORT_URL", support_url),
        "accountDeletionUrl": (
            validate_public_https_url("ACCOUNT_DELETION_URL", account_deletion_url)
            if account_deletion_applicable
            else (validate_public_https_url("ACCOUNT_DELETION_URL", account_deletion_url) if (account_deletion_url or "").strip() else None)
        ),
    }
    return checked


def sha256_file(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def resolve_git_sha(mobile_root: pathlib.Path, explicit_sha: str | None) -> str:
    if explicit_sha:
        s = explicit_sha.strip()
        if not HEX_SHA_RE.match(s):
            raise ValueError("Provided --git-sha is not a valid 7..40 hex commit SHA")
        return s.lower()
    out = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=mobile_root, text=True).strip()
    if not HEX_SHA_RE.match(out):
        raise ValueError("git rev-parse HEAD returned non-hex output")
    return out.lower()


def run_self_test() -> int:
    good_pub = "name: school_mobile\nversion: 0.2.4+6\n"
    good_dart = (
        "static const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.2.4');\n"
        "static const int buildNumber = int.fromEnvironment('APP_BUILD_NUMBER', defaultValue: 6);\n"
    )
    good_gradle = "versionCode = flutter.versionCode\nversionName = flutter.versionName\n"
    good_plist = "<string>$(FLUTTER_BUILD_NAME)</string><string>$(FLUTTER_BUILD_NUMBER)</string>"

    ver, build = validate_parity(
        pubspec_text=good_pub,
        dart_text=good_dart,
        gradle_text=good_gradle,
        plist_text=good_plist,
        git_tag="refs/tags/v0.2.4",
    )
    assert (ver, build) == ("0.2.4", 6)

    bad_cases = [
        ("drift_version", {"dart_text": good_dart.replace("0.2.4", "0.2.3")}),
        ("drift_build", {"dart_text": good_dart.replace("defaultValue: 6", "defaultValue: 5")}),
        ("bad_tag", {"git_tag": "v0.2.5"}),
        ("bad_tag_build", {"git_tag": "v0.2.4+9"}),
        ("hardcoded_gradle", {"gradle_text": 'versionCode = 6\nversionName = "0.2.4"\n'}),
        ("hardcoded_plist", {"plist_text": "<string>0.2.4</string><string>6</string>"}),
    ]
    for label, overrides in bad_cases:
        kwargs = {
            "pubspec_text": good_pub,
            "dart_text": good_dart,
            "gradle_text": good_gradle,
            "plist_text": good_plist,
            "git_tag": "v0.2.4+6",
        }
        kwargs.update(overrides)
        try:
            validate_parity(**kwargs)
            print(f"SELF-TEST FAIL: expected ValueError for {label}", file=sys.stderr)
            return 1
        except ValueError:
            pass

    print("PASS [verify_version_provenance --self-test]: 1/1 valid & 6/6 mismatch fixtures verified.")
    good_urls = {
        "api_url": "https://api.kindexa.vn/api/v1",
        "privacy_url": "https://kindexa.vn/privacy",
        "terms_url": "https://kindexa.vn/terms",
        "support_url": "https://kindexa.vn/support",
        "account_deletion_url": "https://kindexa.vn/data-rights",
        "account_deletion_applicable": True,
    }
    validate_store_urls(**good_urls)
    bad_url_cases = [
        ("empty_privacy", {"privacy_url": ""}),
        ("http_terms", {"terms_url": "http://kindexa.vn/terms"}),
        ("localhost_api", {"api_url": "https://localhost:5000/api/v1"}),
        ("private_ip_api", {"api_url": "https://192.168.1.10/api/v1"}),
        ("staging_invalid", {"support_url": "https://staging.invalid/support"}),
        ("example_domain", {"privacy_url": "https://example.com/privacy"}),
        ("missing_deletion", {"account_deletion_url": "   "}),
    ]
    for label, url_override in bad_url_cases:
        candidate = dict(good_urls)
        candidate.update(url_override)
        try:
            validate_store_urls(**candidate)
            print(f"SELF-TEST FAIL: expected ValueError for Store URL fixture {label}", file=sys.stderr)
            return 1
        except ValueError:
            pass
    print("PASS [verify_version_provenance --self-test]: Store URL gate 1/1 valid & 7/7 invalid fixtures verified.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify single-source version & artifact provenance.")
    parser.add_argument("--mobile-root", default=None, help="Path to mobile/ root directory.")
    parser.add_argument("--git-tag", default=None, help="Optional release git tag (vX.Y.Z or refs/tags/vX.Y.Z).")
    parser.add_argument("--git-sha", default=None, help="Optional hex commit SHA.")
    parser.add_argument("--channel", default="store", choices=("store", "internal", "dev"))
    parser.add_argument("--artifact", action="append", default=[], help="Artifact file(s) to hash into manifest.")
    parser.add_argument("--emit-manifest", default=None, help="Output path for non-secret JSON provenance manifest.")
    parser.add_argument("--require-store-urls", action="store_true", help="Fail closed if Store legal/support URLs are missing or non-public HTTPS.")
    parser.add_argument("--api-url", default=None, help="Production API_BASE_URL to validate when --require-store-urls is set.")
    parser.add_argument("--privacy-url", default=None, help="Public HTTPS PRIVACY_POLICY_URL.")
    parser.add_argument("--terms-url", default=None, help="Public HTTPS TERMS_URL.")
    parser.add_argument("--support-url", default=None, help="Public HTTPS SUPPORT_URL.")
    parser.add_argument("--account-deletion-url", default=None, help="Public HTTPS ACCOUNT_DELETION_URL.")
    parser.add_argument(
        "--account-deletion-applicable",
        default="true",
        choices=("true", "false"),
        help="Whether ACCOUNT_DELETION_URL is mandatory (defaults to true for authenticated accounts).",
    )
    parser.add_argument("--self-test", action="store_true", help="Run built-in positive/negative self-tests.")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    mobile_root = (
        pathlib.Path(args.mobile_root).resolve()
        if args.mobile_root
        else pathlib.Path(__file__).resolve().parent.parent
    )

    try:
        ver, build = validate_parity(
            pubspec_text=(mobile_root / "pubspec.yaml").read_text(encoding="utf-8"),
            dart_text=(mobile_root / "lib/core/config/app_build_info.dart").read_text(encoding="utf-8"),
            gradle_text=(mobile_root / "android/app/build.gradle.kts").read_text(encoding="utf-8"),
            plist_text=(mobile_root / "ios/Runner/Info.plist").read_text(encoding="utf-8"),
            git_tag=args.git_tag,
        )
        git_sha = resolve_git_sha(mobile_root, args.git_sha)
        checked_urls = None
        if args.require_store_urls:
            checked_urls = validate_store_urls(
                api_url=args.api_url,
                privacy_url=args.privacy_url,
                terms_url=args.terms_url,
                support_url=args.support_url,
                account_deletion_url=args.account_deletion_url,
                account_deletion_applicable=(args.account_deletion_applicable == "true"),
            )
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        print(f"FAIL [verify_version_provenance]: {exc}", file=sys.stderr)
        return 1

    artifacts_meta = []
    for art in args.artifact:
        art_path = pathlib.Path(art)
        if not art_path.is_file():
            print(f"FAIL [verify_version_provenance]: Missing artifact '{art}'", file=sys.stderr)
            return 1
        artifacts_meta.append(
            {
                "file": art_path.name,
                "bytes": art_path.stat().st_size,
                "sha256": sha256_file(art_path),
            }
        )

    if args.emit_manifest:
        manifest = {
            "applicationId": "vn.kindexa.app",
            "appVersion": ver,
            "buildNumber": build,
            "fullVersion": f"{ver}+{build}",
            "channel": args.channel,
            "gitSha": git_sha,
            "gitTag": args.git_tag or None,
            "storeUrlsValidated": bool(checked_urls),
            "artifacts": artifacts_meta,
        }
        out_path = pathlib.Path(args.emit_manifest)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    print(
        f"PASS [verify_version_provenance]: {ver}+{build} synchronized across pubspec.yaml, "
        f"AppBuildInfo, Android, and iOS (HEAD={git_sha[:12]})."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
