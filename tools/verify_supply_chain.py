#!/usr/bin/env python3
"""OPS-08 Supply Chain Security & CI/CD Governance Verifier for Hoa Nang Mobile.

Enforces:
- SC-001: Every `uses:` action in `.github/workflows/mobile-*.yml` is pinned to a 40-hex commit SHA.
- SC-002: Workflows declare explicit least-privilege `permissions:` (`contents: read`, no `write-all` or `pull_request_target`).
- SC-003: Release workflow (`mobile-release.yml`) uses a protected `environment:` and never triggers on `pull_request`.
- SC-004: `android/gradle/wrapper/gradle-wrapper.properties` uses HTTPS `services.gradle.org` + 64-hex `distributionSha256Sum`.
- SC-005: Required lockfiles (`pubspec.lock`, `ios/Podfile.lock`, asset pipeline lockfiles) and `assets/fonts/OFL.txt` exist,
  and `pubspec.lock` contains zero unapproved git/path overrides.
"""

from __future__ import annotations

import argparse
import pathlib
import re
import subprocess
import sys

USES_LINE_RE = re.compile(r"^\s*-?\s*uses:\s*([^\s#]+)", re.MULTILINE)
PINNED_ACTION_RE = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+@[0-9a-f]{40}$")
GRADLE_URL_RE = re.compile(r"^distributionUrl=https\\?://services\.gradle\.org/distributions/gradle-[0-9.]+-(?:all|bin)\.zip\s*$", re.M)
GRADLE_SHA_RE = re.compile(r"^distributionSha256Sum=[0-9a-f]{64}\s*$", re.M)


def verify_workflow_content(name: str, text: str, *, is_release: bool = False) -> list[str]:
    errors: list[str] = []
    if "permissions:" not in text or "contents: read" not in text:
        errors.append(f"[SC-002] {name}: missing explicit least-privilege 'permissions: contents: read'")
    if "write-all" in text or "pull_request_target" in text:
        errors.append(f"[SC-002] {name}: forbidden 'write-all' or 'pull_request_target' present")

    matches = USES_LINE_RE.findall(text)
    if not matches:
        errors.append(f"[SC-001] {name}: no 'uses:' steps detected")
    for target in matches:
        cleaned = target.strip().strip("\"'")
        if cleaned.startswith("./"):
            continue
        if not PINNED_ACTION_RE.match(cleaned):
            errors.append(f"[SC-001] {name}: unpinned GitHub Action '{cleaned}' (must use 40-hex commit SHA)")

    if is_release:
        if re.search(r"^\s*pull_request\s*:", text, re.M):
            errors.append(f"[SC-003] {name}: release workflow MUST NOT trigger on pull_request")
        if not re.search(r"^\s*environment:\s*\S+", text, re.M):
            errors.append(f"[SC-003] {name}: release workflow MUST require a protected GitHub environment")

    return errors


def verify_gradle_wrapper(text: str) -> list[str]:
    errors: list[str] = []
    if not GRADLE_URL_RE.search(text):
        errors.append("[SC-004] gradle-wrapper.properties: distributionUrl must use HTTPS services.gradle.org")
    if not GRADLE_SHA_RE.search(text):
        errors.append("[SC-004] gradle-wrapper.properties: missing 64-hex distributionSha256Sum")
    return errors


def verify_pubspec_lock(text: str) -> list[str]:
    errors: list[str] = []
    if "source: git" in text:
        errors.append("[SC-005] pubspec.lock: unexpected 'source: git' dependency found")
    if "source: path" in text:
        errors.append("[SC-005] pubspec.lock: unexpected 'source: path' dependency override found")
    return errors


def run_self_test() -> int:
    good_wf = (
        "name: CI\non:\n  push:\npermissions:\n  contents: read\njobs:\n  build:\n"
        "    environment: production-mobile-release\n    steps:\n"
        "      - uses: actions/checkout@d23441a48e516b6c34aea4fa41551a30e30af803\n"
    )
    good_gradle = (
        "distributionUrl=https\\://services.gradle.org/distributions/gradle-9.1.0-all.zip\n"
        "distributionSha256Sum=" + ("a" * 64) + "\n"
    )
    good_lock = 'packages:\n  equatable:\n    source: hosted\n    version: "2.0.7"\n'

    assert not verify_workflow_content("mobile-release.yml", good_wf, is_release=True)
    assert not verify_gradle_wrapper(good_gradle)
    assert not verify_pubspec_lock(good_lock)

    neg_checks = [
        ("unpinned_tag", verify_workflow_content("ci.yml", good_wf.replace("d23441a48e516b6c34aea4fa41551a30e30af803", "v6"))),
        ("write_all", verify_workflow_content("ci.yml", good_wf.replace("contents: read", "write-all"))),
        ("pr_release", verify_workflow_content("rel.yml", good_wf.replace("push:", "pull_request:"), is_release=True)),
        ("http_gradle", verify_gradle_wrapper(good_gradle.replace("https", "http"))),
        ("no_gradle_sha", verify_gradle_wrapper(good_gradle.splitlines()[0] + "\n")),
        ("git_dep", verify_pubspec_lock(good_lock.replace("source: hosted", "source: git"))),
    ]
    for label, errs in neg_checks:
        if not errs:
            print(f"SELF-TEST FAIL: expected error for {label}", file=sys.stderr)
            return 1

    print("PASS [verify_supply_chain --self-test]: 3/3 valid & 6/6 tampered supply-chain fixtures verified.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify supply chain, lockfiles, Gradle SHA-256 & CI governance.")
    parser.add_argument("--self-test", action="store_true", help="Run built-in positive/negative self-tests.")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    mobile_root = pathlib.Path(__file__).resolve().parent.parent
    repo_root = pathlib.Path(
        subprocess.check_output(["git", "rev-parse", "--show-toplevel"], cwd=mobile_root, text=True).strip()
    )

    errors: list[str] = []

    workflows_dir = repo_root / ".github/workflows"
    wf_files = sorted(workflows_dir.glob("mobile-*.yml")) if workflows_dir.is_dir() else []
    if not wf_files:
        errors.append("[SC-001] Missing .github/workflows/mobile-*.yml files")
    for wf in wf_files:
        errors.extend(
            verify_workflow_content(
                wf.name,
                wf.read_text(encoding="utf-8"),
                is_release=(wf.name == "mobile-release.yml"),
            )
        )

    dependabot = repo_root / ".github/dependabot.yml"
    if not dependabot.is_file():
        errors.append("[SC-005] Missing .github/dependabot.yml")

    gradle_props = mobile_root / "android/gradle/wrapper/gradle-wrapper.properties"
    if not gradle_props.is_file():
        errors.append("[SC-004] Missing android/gradle/wrapper/gradle-wrapper.properties")
    else:
        errors.extend(verify_gradle_wrapper(gradle_props.read_text(encoding="utf-8")))

    required_files = [
        mobile_root / "pubspec.lock",
        mobile_root / "ios/Podfile.lock",
        mobile_root / "tools/asset_pipeline/requirements.lock",
        mobile_root / "tools/asset_pipeline/package-lock.json",
        mobile_root / "assets/fonts/OFL.txt",
    ]
    for req in required_files:
        if not req.is_file():
            errors.append(f"[SC-005] Missing required supply-chain/license artifact: {req.relative_to(mobile_root)}")

    pub_lock = mobile_root / "pubspec.lock"
    if pub_lock.is_file():
        errors.extend(verify_pubspec_lock(pub_lock.read_text(encoding="utf-8")))

    if errors:
        print(f"FAIL [verify_supply_chain]: {len(errors)} supply-chain issue(s) found:", file=sys.stderr)
        for e in errors:
            print(f"  {e}", file=sys.stderr)
        return 1

    print(
        f"PASS [verify_supply_chain]: {len(wf_files)} workflows SHA-pinned & least-privilege, "
        "Gradle SHA-256 pinned, lockfiles & font license verified."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
