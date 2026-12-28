#!/usr/bin/env bash
set -euo pipefail
if [[ "${ST_FILTER:-}" != BATCH ]]; then
  exec bash frontend/scripts/run-st-ci.sh
fi
root="$(git rev-parse --show-toplevel)"
cd "$root/frontend"
e="$root/evidence"
mkdir -p "$e"
: "${ST_PASSWORD_A:?Missing fixture password}"
adb wait-for-device
adb shell getprop ro.build.version.sdk >> "$e/metadata.txt"
adb shell getprop ro.product.model >> "$e/metadata.txt"
adb shell setprop persist.sys.timezone Asia/Ho_Chi_Minh || true
printf 'cases=005,009,012,016,017,023\nstart=%s\n' "$(date -Iseconds)" >> "$e/metadata.txt"
set +e
timeout 55m flutter test integration_test/system/sav_system_test.dart -d emulator-5554 --machine --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1 "--dart-define=ST_PASSWORD_A=$ST_PASSWORD_A" --dart-define=ST_SAV_BATCH=true --dart-define=ST_DEMO=false --dart-define=ENABLE_PASSWORD_CHANGE=true --name 'TC-ST-SAV-(005|009|012|016|017|023)' 2>"$e/flutter-stderr.log" | tee "$e/results.jsonl"
status=${PIPESTATUS[0]}
convert=2
if [[ -s "$e/results.jsonl" ]]; then
  dart pub global run junitreport:tojunit --output "$e/results.xml" < "$e/results.jsonl"
  convert=$?
fi
adb logcat -d -t 2000 > "$e/logcat.txt" 2>&1
printf 'end=%s\ntest_exit=%s\nconverter_exit=%s\n' "$(date -Iseconds)" "$status" "$convert" >> "$e/metadata.txt"
if [[ "$status" != 0 ]]; then exit "$status"; fi
if [[ "$convert" != 0 ]]; then exit 2; fi
python3 - "$e/results.xml" <<'PY'
import sys, xml.etree.ElementTree as E
cases = list(E.parse(sys.argv[1]).iter("testcase"))
expected = {"005","009","012","016","017","023"}
assert len(cases) == 6 and all(any("TC-ST-SAV-"+i in c.get("name","") for c in cases) for i in expected)
assert all(c.find("error") is None and c.find("failure") is None and c.find("skipped") is None for c in cases)
PY
