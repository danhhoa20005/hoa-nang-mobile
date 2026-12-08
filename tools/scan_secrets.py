#!/usr/bin/env python3
"""OPS-01 Redacted Secret & Credential Scanner for Hoa Nang Mobile.

Scans git-tracked (and non-ignored working-tree) files across mobile/, .github/,
.githooks/, .agents/, and root governance files, or staged changes (--staged).

SECURITY INVARIANT:
- NEVER prints raw matched secret values or raw source lines.
- Emits only: [RULE_ID] <path>:<line> | <rule_name> | len=<n> | sha256=<8hex>
"""

from __future__ import annotations

import argparse
import hashlib
import pathlib
import re
import subprocess
import sys
from dataclasses import dataclass

FORBIDDEN_PATH_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("SEC-006", re.compile(r"(^|/)\.env(\..+)?$", re.IGNORECASE)),
    ("SEC-006", re.compile(r"\.(jks|keystore|p12|pfx|p8|mobileprovision|pem|key)$", re.IGNORECASE)),
    ("SEC-006", re.compile(r"(^|/)(key|keystore)\.properties$", re.IGNORECASE)),
    ("SEC-006", re.compile(r"(^|/)(google-services\.json|GoogleService-Info\.plist)$")),
    ("SEC-006", re.compile(r"firebase-adminsdk.*\.json$|service-account.*\.json$", re.IGNORECASE)),
    ("SEC-006", re.compile(r"(^|/)\.local/|.*\.local\.md$", re.IGNORECASE)),
)

ALLOWED_ENV_EXAMPLES = {".env.example", ".env.sample", ".env.template"}

TEXT_EXTENSIONS = {
    ".md",
    ".dart",
    ".py",
    ".sh",
    ".yml",
    ".yaml",
    ".json",
    ".arb",
    ".xml",
    ".plist",
    ".kts",
    ".gradle",
    ".properties",
    ".kt",
    ".swift",
    ".txt",
    ".env",
    "",
}

CONFIG_ASSIGN_EXTENSIONS = {".env", ".properties", ".yml", ".yaml", ".sh", ".conf", ".ini", ""}

JWT_RE = re.compile(r"\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b")
PEM_KEY_RE = re.compile(r"-----BEGIN (?:RSA |EC |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY-----")
FIREBASE_SA_TYPE_RE = re.compile(r'"type"\s*:\s*"service_account"')
FIREBASE_SA_KEY_RE = re.compile(r'"private_key"\s*:\s*"-----BEGIN ')
CLOUD_TOKEN_RES: tuple[tuple[str, str, re.Pattern[str]], ...] = (
    ("SEC-003", "google_api_key", re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b")),
    ("SEC-003", "github_token", re.compile(r"\b(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{40,})\b")),
    ("SEC-003", "aws_access_key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("SEC-003", "slack_token", re.compile(r"\bxox[baprs]-[0-9A-Za-z-]{24,}\b")),
)
ENV_SECRET_ASSIGN_RE = re.compile(
    r"""(?ix)
    ^\s*(?:export\s+)?
    (?:[A-Z0-9_]*(?:PASSWORD|PASSWD|JWT_SECRET|PRIVATE_KEY|CLIENT_SECRET|API_SECRET|STORE_PASSWORD|KEY_PASSWORD))\s*
    [:=]\s*
    ['"]?([^\s'"#]{6,})['"]?\s*$
    """
)
MD_SEP_ROW_RE = re.compile(r"^\|(?:\s*:?-{2,}:?\s*\|)+$")

PASSWORD_HEADER_TOKENS = ("mật khẩu", "mat khau", "password", "passcode", "secret")
PLACEHOLDER_RE = re.compile(
    r"^(?:<[^>]+>|\[[A-Z0-9_ -]+\]|\$\{\{?[^}]+\}?\}|\$[A-Z_][A-Z0-9_]*|\*{3,}|REDACTED|PLACEHOLDER|CHANGEME|YOUR_[A-Z0-9_]+|none|null|n/a|-|—)$",
    re.IGNORECASE,
)


@dataclass(frozen=True)
class Finding:
    rule_id: str
    rule_name: str
    path: str
    line: int
    secret_len: int
    sha256_prefix: str

    def format_redacted(self) -> str:
        return (
            f"[{self.rule_id}] {self.path}:{self.line} | "
            f"rule={self.rule_name} | len={self.secret_len} | sha256={self.sha256_prefix}"
        )


def _digest_prefix(raw: str) -> str:
    return hashlib.sha256(raw.encode("utf-8", errors="ignore")).hexdigest()[:8]


def _is_placeholder(val: str) -> bool:
    cleaned = val.strip().strip("`").strip("\"'").strip()
    if not cleaned:
        return True
    if PLACEHOLDER_RE.match(cleaned):
        return True
    lower = cleaned.lower()
    if (lower.startswith("<") and lower.endswith(">")) or (lower.startswith("[") and lower.endswith("]")):
        return True
    if any(tok in lower for tok in ("example", "placeholder", "redacted", "local_only", "in_vault", "secret_in_vault")):
        return True
    return False


def _is_test_path(rel_path: str) -> bool:
    norm = rel_path.replace("\\", "/")
    return (
        norm.startswith("test/")
        or "/test/" in norm
        or norm.startswith("integration_test/")
        or "/integration_test/" in norm
    )


def scan_path_name(rel_path: str) -> list[Finding]:
    norm = rel_path.replace("\\", "/")
    base = pathlib.PurePosixPath(norm).name
    if base in ALLOWED_ENV_EXAMPLES or norm.endswith(".example.md"):
        return []
    for rule_id, pattern in FORBIDDEN_PATH_PATTERNS:
        if pattern.search(norm):
            return [
                Finding(
                    rule_id=rule_id,
                    rule_name="forbidden_secret_file",
                    path=norm,
                    line=1,
                    secret_len=len(base),
                    sha256_prefix=_digest_prefix(norm),
                )
            ]
    return []


def scan_text_content(rel_path: str, content: str) -> list[Finding]:
    findings: list[Finding] = []
    norm = rel_path.replace("\\", "/")
    ext = pathlib.PurePosixPath(norm).suffix.lower()
    is_test = _is_test_path(norm)
    lines = content.splitlines()

    if not is_test and ext != ".py" and FIREBASE_SA_TYPE_RE.search(content) and FIREBASE_SA_KEY_RE.search(content):
        findings.append(
            Finding(
                rule_id="SEC-004",
                rule_name="firebase_service_account_json",
                path=norm,
                line=1,
                secret_len=len(content),
                sha256_prefix=_digest_prefix(content[:128]),
            )
        )

    active_pwd_col: int | None = None

    for idx, line in enumerate(lines, 1):
        if not is_test:
            m_pem = PEM_KEY_RE.search(line)
            if m_pem:
                val = m_pem.group(0)
                findings.append(Finding("SEC-002", "pem_private_key", norm, idx, len(val), _digest_prefix(val)))

            for m_jwt in JWT_RE.finditer(line):
                val = m_jwt.group(0)
                findings.append(Finding("SEC-001", "jwt_literal", norm, idx, len(val), _digest_prefix(val)))

            for rule_id, rule_name, token_re in CLOUD_TOKEN_RES:
                for m_tok in token_re.finditer(line):
                    val = m_tok.group(0)
                    findings.append(Finding(rule_id, rule_name, norm, idx, len(val), _digest_prefix(val)))

            if ext in CONFIG_ASSIGN_EXTENSIONS:
                m_env = ENV_SECRET_ASSIGN_RE.match(line)
                if m_env:
                    secret_val = m_env.group(1)
                    if not _is_placeholder(secret_val):
                        findings.append(
                            Finding(
                                "SEC-005",
                                "plaintext_secret_assignment",
                                norm,
                                idx,
                                len(secret_val),
                                _digest_prefix(secret_val),
                            )
                        )

        stripped = line.strip()
        if stripped.startswith("|") and stripped.endswith("|") and stripped.count("|") >= 3:
            if MD_SEP_ROW_RE.match(stripped):
                continue
            cells = [c.strip() for c in stripped.strip("|").split("|")]
            next_line = lines[idx].strip() if idx < len(lines) else ""
            if MD_SEP_ROW_RE.match(next_line):
                lower_cells = [c.lower().strip("*_` ") for c in cells]
                matched_hdr_cols = [
                    i
                    for i, c in enumerate(lower_cells)
                    if any(tok == c or (tok in c and len(c) <= 28) for tok in PASSWORD_HEADER_TOKENS)
                ]
                active_pwd_col = matched_hdr_cols[0] if matched_hdr_cols else None
                continue
            if active_pwd_col is not None and active_pwd_col < len(cells):
                pwd_cell = cells[active_pwd_col]
                if not _is_placeholder(pwd_cell):
                    raw_val = pwd_cell.strip("`").strip()
                    findings.append(
                        Finding(
                            "SEC-005",
                            "markdown_credential_table_row",
                            norm,
                            idx,
                            len(raw_val),
                            _digest_prefix(raw_val),
                        )
                    )
        elif stripped and not stripped.startswith("|"):
            active_pwd_col = None

    return findings


def _repo_root() -> pathlib.Path:
    out = subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip()
    return pathlib.Path(out)


def _in_mobile_governance_scope(rel_to_repo: str) -> bool:
    norm = rel_to_repo.replace("\\", "/")
    if norm in {"AGENTS.md", ".gitignore"}:
        return True
    return norm.startswith(("mobile/", ".github/", ".githooks/", ".agents/", "tools/"))


def collect_target_files(repo_root: pathlib.Path, staged_only: bool) -> list[pathlib.Path]:
    if staged_only:
        out = subprocess.check_output(
            ["git", "diff", "--cached", "--name-only", "--diff-filter=ACMR"],
            cwd=repo_root,
            text=True,
        )
    else:
        out = subprocess.check_output(
            ["git", "ls-files", "--cached", "--others", "--exclude-standard"],
            cwd=repo_root,
            text=True,
        )
    rels = [line.strip() for line in out.splitlines() if line.strip()]

    is_monorepo = (repo_root / "mobile" / "pubspec.yaml").is_file()
    selected: list[pathlib.Path] = []
    for rel in rels:
        if is_monorepo and not _in_mobile_governance_scope(rel):
            continue
        p = repo_root / rel
        if p.is_file():
            selected.append(p)
    return sorted(selected)


def run_self_test() -> int:
    fake_jwt = "eyJhbGciOiJIUzI1NiJ9." + "eyJzdWIiOiJzeW50aGV0aWMifQ." + "SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c"
    fake_pem = "-----BEGIN " + "PRIVATE KEY-----\nMIIBVgIBADANBgkqhkiG9w0BAQEFAASCAUA=\n-----END PRIVATE KEY-----"
    fake_ghp = "ghp_" + ("A1b2C3d4E5" * 4)
    fake_sa = '{"type": "service_account", "private_key": "-----BEGIN ' + 'PRIVATE KEY-----\\nabc"}'
    fake_md_table = "\n".join(
        [
            "| Vai trò | Tài khoản | Mật khẩu | Ghi chú |",
            "|---|---|---|---|",
            "| Parent | synthetic.parent | `" + "SynthPass#99" + "` | QA |",
        ]
    )

    pos_cases = [
        ("docs/leak_jwt.md", f"Token: {fake_jwt}\n", "SEC-001"),
        ("docs/leak_pem.txt", fake_pem, "SEC-002"),
        ("tools/leak_gh.yaml", f"token: {fake_ghp}\n", "SEC-003"),
        ("config/sa.json", fake_sa, "SEC-004"),
        ("docs/leak_table.md", fake_md_table, "SEC-005"),
        ("config/prod.properties", "STORE_PASSWORD=" + "RealSecret987!" + "\n", "SEC-005"),
    ]
    for path, body, expected_rule in pos_cases:
        res = scan_text_content(path, body)
        if not any(f.rule_id == expected_rule for f in res):
            print(f"SELF-TEST FAIL: expected {expected_rule} on {path}, got {res}", file=sys.stderr)
            return 1
        formatted = "\n".join(f.format_redacted() for f in res)
        for forbidden_raw in ("SynthPass#99", "RealSecret987!", fake_jwt, fake_ghp):
            if forbidden_raw in formatted:
                print("SELF-TEST FAIL: redacted output leaked raw synthetic secret!", file=sys.stderr)
                return 1

    if not scan_path_name("mobile/android/key.properties"):
        print("SELF-TEST FAIL: expected SEC-006 on key.properties", file=sys.stderr)
        return 1

    neg_cases = [
        (
            "docs/handoff/TEST_ACCOUNTS_TEMPLATE.example.md",
            "| Vai trò | Tài khoản | Mật khẩu |\n|---|---|---|\n| Parent | `<USERNAME>` | `<PASSWORD_FROM_VAULT>` |\n",
        ),
        (
            "docs/release_readiness/09_STORE_SUBMISSION_PACK.md",
            "| Vai trò | Demo Username | Demo Password |\n|---|---|---|\n| Parent | `[SECRET_IN_VAULT]` | `[SECRET_IN_VAULT]` |\n",
        ),
        (
            "docs/02_API_CONTRACT.md",
            "| Method | Path | Body |\n|---|---|---|\n| POST | `/auth/login` | `{username, password}` |\n| GET | `/auth/me` | — |\n",
        ),
        (
            "docs/RELEASE_GUIDE.md",
            "- [ ] Backend đã đổi mật khẩu mặc định (`admin/123456`) và thiết lập `JWT_SECRET` đủ mạnh.\n",
        ),
        (
            "test/core/auth_jwt_fixture_test.dart",
            f"const syntheticJwt = '{fake_jwt}';\n",
        ),
    ]
    for path, body in neg_cases:
        res = scan_path_name(path) + scan_text_content(path, body)
        if res:
            print(f"SELF-TEST FAIL: false positive on {path}: {[f.format_redacted() for f in res]}", file=sys.stderr)
            return 1

    print("PASS [scan_secrets --self-test]: 7/7 positive synthetic fixtures caught (redacted), 5/5 benign fixtures clean.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Redacted secret scanner for Hoa Nang Mobile.")
    parser.add_argument("--staged", action="store_true", help="Scan only git staged files.")
    parser.add_argument("--self-test", action="store_true", help="Run synthetic positive/negative self-tests.")
    args = parser.parse_args()

    if args.self_test:
        return run_self_test()

    repo_root = _repo_root()
    files = collect_target_files(repo_root, staged_only=args.staged)
    all_findings: list[Finding] = []

    for fpath in files:
        rel = fpath.relative_to(repo_root).as_posix()
        all_findings.extend(scan_path_name(rel))
        if fpath.suffix.lower() not in TEXT_EXTENSIONS:
            continue
        try:
            text = fpath.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        all_findings.extend(scan_text_content(rel, text))

    if all_findings:
        print(
            f"FAIL [scan_secrets]: Detected {len(all_findings)} potential secret/credential exposure(s) "
            "(values redacted):",
            file=sys.stderr,
        )
        for item in all_findings:
            print(f"  {item.format_redacted()}", file=sys.stderr)
        return 1

    scope_label = "staged" if args.staged else f"{len(files)} tracked/working-tree"
    print(f"PASS [scan_secrets]: Scanned {scope_label} files — 0 credential exposures found.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
