#!/usr/bin/env bash
# Pirtch endpoint configurator (see docs/ENDPOINTS.md in mickpister/pirtch-signal-server).
#
# Usage: configure-endpoints.sh <endpoints-file> [KEY=VALUE ...]
#   - KEY=VALUE arguments, or environment variables named like a key in the file, replace that key's value.
#   - INTERACTIVE=1 prompts for every key (Enter keeps the current value).
#   - Afterwards every key is checked (name resolution, TCP connect, HTTP status). The check only warns:
#     this script never fails because a host is offline.
# Values pointing at localhost/127.0.0.1 mean "not configured": the matching feature is skipped by the app.
set -u

file="${1:?usage: configure-endpoints.sh <endpoints-file> [KEY=VALUE ...]}"
shift
[ -f "$file" ] || { echo "configure-endpoints: $file not found" >&2; exit 1; }

keys() { sed -nE 's/^[[:space:]]*(export[[:space:]]+)?([A-Z][A-Z0-9_]*)=.*/\2/p' "$file"; }
# Xcode .xcconfig files treat "//" as a comment, so URLs are stored there as "https:/$()/host".
is_xcconfig() { case "$file" in *.xcconfig) return 0;; esac; return 1; }
current() { sed -nE "s/^[[:space:]]*(export[[:space:]]+)?$1=(.*)$/\2/p" "$file" | tail -n1 | sed -E 's/^"(.*)"$/\1/; s/^'"'"'(.*)'"'"'$/\1/; s#/\$\(\)/#//#g'; }
setval() {
  local k="$1" v="$2" tmp
  case "$v" in *$'\n'*) echo "configure-endpoints: refusing multi-line value for $k" >&2; return 1;; esac
  if is_xcconfig; then v="${v//\/\//\/\$()\/}"; fi
  tmp="$(mktemp)"
  if grep -qE "^[[:space:]]*(export[[:space:]]+)?$k=" "$file"; then
    K="$k" V="$v" awk 'BEGIN{k=ENVIRON["K"]; v=ENVIRON["V"]} { if ($0 ~ "^[[:space:]]*(export[[:space:]]+)?" k "=") print k "=" v; else print }' "$file" > "$tmp"
  else
    cat "$file" > "$tmp"; printf '%s=%s\n' "$k" "$v" >> "$tmp"
  fi
  cat "$tmp" > "$file"; rm -f "$tmp"
  echo "set $k=$v"
}

for arg in "$@"; do
  case "$arg" in
    [A-Z]*=*) setval "${arg%%=*}" "${arg#*=}" ;;
    *) echo "configure-endpoints: ignoring argument '$arg' (expected KEY=VALUE)" >&2 ;;
  esac
done

for k in $(keys); do
  v="${!k-}"
  if [ -n "$v" ] && [ "$v" != "$(current "$k")" ]; then setval "$k" "$v"; fi
done

if [ "${INTERACTIVE:-0}" = 1 ] && [ -t 0 ]; then
  for k in $(keys); do
    read -r -p "$k [$(current "$k")]: " v
    [ -n "$v" ] && setval "$k" "$v"
  done
fi

is_local() {
  case "$1" in localhost|*.localhost|127.*|0.0.0.0|::1|"") return 0;; esac
  return 1
}

check() {
  local k="$1" v="$2" scheme host port rest
  if [ -z "$v" ]; then printf '  %-34s SKIP  (empty: the code uses its built-in default)\n' "$k"; return; fi
  if [[ "$v" =~ ^([a-zA-Z][a-zA-Z0-9+.-]*)://(\[[^]]+\]|[^/:?#]+)(:([0-9]+))?(.*)$ ]]; then
    scheme="${BASH_REMATCH[1],,}"; host="${BASH_REMATCH[2]}"; port="${BASH_REMATCH[4]}"
  elif [[ "$v" =~ ^(\[[^]]+\]|[^/:?#]+)(:([0-9]+))?$ ]]; then
    scheme=""; host="${BASH_REMATCH[1]}"; port="${BASH_REMATCH[3]}"
  else
    printf '  %-34s WARN  not a URL/host: %s\n' "$k" "$v"; return
  fi
  host="${host#[}"; host="${host%]}"
  if is_local "$host"; then printf '  %-34s SKIP  %s (localhost placeholder: feature disabled until set)\n' "$k" "$v"; return; fi
  case "$scheme" in https|wss) port="${port:-443}";; http|ws) port="${port:-80}";; redis) port="${port:-6379}";; "") port="${port:-443}";; *) port="${port:-443}";; esac
  local addr=""
  if command -v getent >/dev/null 2>&1; then addr="$(getent ahosts "$host" 2>/dev/null | awk 'NR==1{print $1}')"
  elif command -v dscacheutil >/dev/null 2>&1; then addr="$(dscacheutil -q host -a name "$host" 2>/dev/null | awk '/ip_address/{print $2; exit}')"
  elif command -v host >/dev/null 2>&1; then addr="$(host "$host" 2>/dev/null | awk '/has (IPv6 )?address/{print $NF; exit}')"
  fi
  if [ -z "$addr" ] && ! [[ "$host" =~ ^[0-9.]+$|: ]]; then printf '  %-34s WARN  %s does not resolve (NXDOMAIN?)\n' "$k" "$host"; return; fi
  local tcp="ok"
  if command -v timeout >/dev/null 2>&1; then
    timeout 5 bash -c "exec 3<>/dev/tcp/$host/$port" 2>/dev/null || tcp="refused/timeout"
  elif command -v nc >/dev/null 2>&1; then
    nc -z -w 5 "$host" "$port" 2>/dev/null || tcp="refused/timeout"
  else tcp="not checked"
  fi
  if [ "$tcp" = "refused/timeout" ]; then printf '  %-34s WARN  %s:%s resolves (%s) but TCP %s\n' "$k" "$host" "$port" "${addr:-ip}" "$tcp"; return; fi
  local code="-"
  case "$scheme" in
    http|https) code="$(curl -sS -o /dev/null -m 10 -w '%{http_code}' -I "$v" 2>/dev/null)"; [ "$code" = 000 ] || [ "$code" = 405 ] && code="$(curl -sS -o /dev/null -m 10 -w '%{http_code}' "$v" 2>/dev/null)";;
    ws|wss) code="$(curl -sS -o /dev/null -m 10 -w '%{http_code}' "${v/#ws/http}" 2>/dev/null)";;
  esac
  if [ "$code" = 000 ]; then printf '  %-34s WARN  %s:%s tcp=%s but no HTTP response\n' "$k" "$host" "$port" "$tcp"; return; fi
  printf '  %-34s OK    %s:%s tcp=%s http=%s\n' "$k" "$host" "$port" "$tcp" "$code"
}

echo "Checking endpoints in $file (warn-only):"
for k in $(keys); do check "$k" "$(current "$k")"; done
exit 0
