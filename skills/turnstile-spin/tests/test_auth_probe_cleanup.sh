#!/usr/bin/env bash
# Exercise the auth probe with an explicit dummy account and a local curl stub.
set -euo pipefail
script_dir=$(cd "$(dirname "$0")/../scripts" && pwd)
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT
cat > "$bin/curl" <<'SH'
#!/usr/bin/env bash
set -eu
[[ $(cat) == 'header = "Authorization: Bearer dummy-token"' ]]
base=https://api.cloudflare.com/client/v4/accounts/test-account/challenges/widgets
case " $* " in
  *" -X POST $base "*)
    printf 'POST\n' >> "$CALLS"
    if [[ $CASE == validation ]]; then
      printf '{"success":false}\n400'
    else
      printf '{"success":true,"result":{"sitekey":"test-sitekey"}}\n200'
    fi ;;
  *" -X DELETE $base/test-sitekey "*)
    printf 'DELETE\n' >> "$CALLS"
    case $CASE in
      deleted) printf '{"success":true}\n200' ;;
      empty) printf '\n204' ;;
      denied) printf '{"success":false}\n403' ;;
      rejected) printf '{"success":false}\n200' ;;
      malformed) printf 'invalid json\n200' ;;
      interrupted) printf '{"success":true}\n200'; exit 18 ;;
      *) exit 1 ;;
    esac ;;
  *) exit 1 ;;
esac
SH
chmod +x "$bin/curl"
for scenario in validation deleted empty denied rejected malformed interrupted; do
  calls="$bin/calls"
  : > "$calls"
  result=$(env -i PATH="$bin:$PATH" CASE="$scenario" CALLS="$calls" \
    CLOUDFLARE_API_TOKEN=dummy-token CLOUDFLARE_ACCOUNT_ID=test-account \
    bash "$script_dir/auth-probe.sh")
  if [[ $scenario == validation ]]; then
    [[ $(<"$calls") == POST ]]
  else
    [[ $(<"$calls") == $'POST\nDELETE' ]]
  fi
  python3 -I -c '
import json, sys
result = json.load(sys.stdin)
assert result["account_id"] == "test-account", result
if sys.argv[1] in ("validation", "deleted", "empty"):
    assert result["status"] == "ok", result
else:
    assert result == {"status": "cleanup_failed", "account_id": "test-account", "sitekey": "test-sitekey"}, result
' "$scenario" <<<"$result"
done
