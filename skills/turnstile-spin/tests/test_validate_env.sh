#!/usr/bin/env bash
# Exercise the validator with real jq and Python and a local curl stand-in.
set -euo pipefail
script_dir=$(cd "$(dirname "$0")/../scripts" && pwd)
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT

# Guard every external helper, including those run before stdin is read.
cat > "$bin/guard" <<'SH'
#!/usr/bin/env bash
set -eu
for name in CLOUDFLARE_API_TOKEN API_TOKEN WIDGET_SECRET WIDGET_API_SECRET WIDGET_RESPONSE SITEVERIFY_RESPONSE; do
  if [[ -v $name ]]; then
    printf 'unexpected exported variable: %s\n' "$name" >&2
    exit 1
  fi
done
case ${0##*/} in
  jq) exec "$REAL_JQ" "$@" ;;
  python3) exec "$REAL_PYTHON" "$@" ;;
esac
case " $* " in
  *'/challenges/widgets/test-sitekey '*)
    [[ $(cat) == 'header = "Authorization: Bearer dummy-token"' ]]
    printf '%s\n' '{"success":true,"result":{"sitekey":"test-sitekey","secret":"dummy-widget","clearance_level":"managed","domains":["example.test"]}}'
    ;;
  *'/turnstile/v0/siteverify '*)
    [[ $(cat) == 'secret=dummy-widget&response=XXXX.DUMMY.TOKEN.XXXX' ]]
    printf '%s\n' '{"success":false,"error-codes":["invalid-input-response"]}'
    ;;
  *) exit 1 ;;
esac
SH
chmod +x "$bin/guard"
for helper in jq python3 curl; do ln -s guard "$bin/$helper"; done
result=$(printf '%s' dummy-widget | env -i PATH="$bin:$PATH" \
  REAL_JQ="$(command -v jq)" REAL_PYTHON="$(command -v python3)" \
  CLOUDFLARE_API_TOKEN=dummy-token API_TOKEN=old WIDGET_SECRET=old \
  WIDGET_API_SECRET=old WIDGET_RESPONSE=old SITEVERIFY_RESPONSE=old \
  bash -a "$script_dir/validate.sh" --account-id test-account --sitekey test-sitekey \
    --expected-domains '["example.test"]')
jq -e '.status == "ok" and .metadata_check == "ran" and .dummy_siteverify == "ran"' <<<"$result" >/dev/null
