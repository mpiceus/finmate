#!/usr/bin/env bash
set -euo pipefail
root="$(git rev-parse --show-toplevel)"
cd "$root/frontend"
e="$root/evidence"
mkdir -p "$e"
[[ "$ST_MODULE" =~ ^(AUT|ACC|CAT|TXN|REC|BUD|SAV|RPT)$ ]]
[[ -z "${ST_FILTER:-}" || "$ST_FILTER" =~ ^TC-ST-${ST_MODULE}-[0-9]{3}$ ]]
: "${ST_PASSWORD_A:?Missing isolated fixture password}"
: "${ST_PASSWORD_B:?Missing second isolated fixture password}"
if [[ -n "${ST_FILTER:-}" ]] && ! rg -q -F "$ST_FILTER" "integration_test/system/${ST_MODULE,,}_system_test.dart"; then echo "Blocked: $ST_FILTER has no testcase in selected $ST_MODULE module." >&2; exit 2; fi
adb wait-for-device
adb shell getprop ro.build.version.sdk >> "$e/metadata.txt"
adb shell getprop ro.product.model >> "$e/metadata.txt"
adb shell wm size >> "$e/metadata.txt"
adb shell wm density >> "$e/metadata.txt"
adb shell setprop persist.sys.timezone Asia/Ho_Chi_Minh || true
printf 'start=%s\napi=http://10.0.2.2:8000/api/v1\ndemo=false\n' "$(date -Iseconds)" >> "$e/metadata.txt"
args=(test "integration_test/system/${ST_MODULE,,}_system_test.dart" -d emulator-5554 --machine --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1 "--dart-define=ST_PASSWORD_A=$ST_PASSWORD_A" "--dart-define=ST_PASSWORD_B=${ST_PASSWORD_B:-$ST_PASSWORD_A}" --dart-define=ST_DEMO=false --dart-define=ENABLE_PASSWORD_CHANGE=true)
if [[ -n "${ST_FILTER:-}" ]]; then args+=(--name "$ST_FILTER"); fi
set +e
timeout 55m flutter "${args[@]}" 2>"$e/flutter-stderr.log" | tee "$e/results.jsonl"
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
import sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
cases = list(root.iter("testcase"))
if not cases or any(c.find("failure") is not None or c.find("error") is not None for c in cases):
    sys.exit(2)
import os
tc=os.environ.get('ST_FILTER','')
if tc and not any(tc in c.get('name','') for c in cases):
    print('Requested TC produced no testcase:', tc, file=sys.stderr)
    sys.exit(2)
PY
