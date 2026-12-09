#!/usr/bin/env python3
"""Record exact reproducibility inputs; never infer PASS from artifact existence."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import subprocess


def capture(command):
    try:
        result = subprocess.run(command, capture_output=True, text=True, check=False, timeout=60,
                                env={**os.environ, 'CI': 'true', 'BOT': 'true'})
        return {'command': command, 'exit_code': result.returncode, 'stdout': result.stdout.strip()}
    except (OSError, subprocess.TimeoutExpired) as error:
        return {'command': command, 'exit_code': None, 'stdout': '', 'error': type(error).__name__}


def main():
    target = Path('coverage')
    target.mkdir(exist_ok=True)
    lcov = target / 'lcov.info'
    status = capture(['git', 'status', '--porcelain'])
    diff = subprocess.run(['git', 'diff', '--binary', 'HEAD'], capture_output=True, check=False)
    untracked = subprocess.run(['git', 'ls-files', '--others', '--exclude-standard', '-z'],
                               capture_output=True, check=False)
    untracked_files = []
    for raw in untracked.stdout.split(b'\0'):
        if not raw:
            continue
        path = Path(os.fsdecode(raw))
        if path.is_file():
            untracked_files.append({'path': path.as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
    report = {
        'schema_version': 1,
        'captured_at_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(),
        'git': capture(['git', 'rev-parse', 'HEAD']),
        'working_tree_dirty': bool(status['stdout']) if status['exit_code'] == 0 else None,
        'working_tree_status': status,
        'tracked_diff_sha256': hashlib.sha256(diff.stdout).hexdigest() if diff.returncode == 0 else None,
        'untracked_files': untracked_files,
        'flutter': capture(['flutter', '--suppress-analytics', '--version', '--machine']),
        'timezone': 'UTC',
        'test_randomize_ordering_seed': 0,
        'concurrency': 2,
        'prepare': ['flutter pub get --enforce-lockfile', 'dart run tools/merge_arb.dart', 'flutter gen-l10n'],
        'command': 'TZ=UTC flutter test --exclude-tags=golden --coverage --concurrency=2 --test-randomize-ordering-seed=0 -r compact',
        'lcov_present': lcov.is_file(),
        'lcov_sha256': hashlib.sha256(lcov.read_bytes()).hexdigest() if lcov.is_file() else None,
        'interpretation': 'Provenance only. Read the test and coverage gate exits; artifact presence is not PASS.',
    }
    (target / 'provenance.json').write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n')


if __name__ == '__main__':
    main()
