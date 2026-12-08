# Quickstart & Verification Commands (`005-production-reliability-ops-hardening`)

Run from `/Users/MAC/Developer/school-management-mobile/mobile`:

```bash
# 1. OPS-01 Secret Scanner (self-test + full repository scan)
python3 tools/scan_secrets.py --self-test
python3 tools/scan_secrets.py

# 2. OPS-05 Version & Artifact Provenance Gate
python3 tools/verify_version_provenance.py --self-test
python3 tools/verify_version_provenance.py

# 3. OPS-08 Supply Chain & CI Workflow Governance Gate
python3 tools/verify_supply_chain.py --self-test
python3 tools/verify_supply_chain.py

# 4. Distribution Channel & Native Gradle Checks (clean build/ right after on low-disk hosts)
python3 tools/verify_distribution_channel.py --run-gradle-checks
rm -rf build android/.gradle android/build

# 5. Targeted Operational Hardening Suites (Waves 2–5)
TZ=UTC flutter test -r compact \
  test/qa/ops_wave2_core_reliability_test.dart \
  test/qa/ops_wave3_multitenant_compatibility_test.dart \
  test/qa/ops_wave4_performance_soak_test.dart \
  test/qa/ops_wave5_diagnostics_support_test.dart

# 6. Full 5-Gate + Secret/Provenance/Supply-Chain + Canonical Golden Suite
TZ=UTC bash tools/run_quality_gates.sh --full
```
