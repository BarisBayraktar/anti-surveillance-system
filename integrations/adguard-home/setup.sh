#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Add this project's lists and encrypted upstream DNS to a running AdGuard Home.
#   AGH_URL=http://localhost:3000 AGH_USER=admin AGH_PASS=... ./setup.sh
#   LISTS=bundle-default,smart-tv ./setup.sh      # choose lists (default below)
set -euo pipefail
: "${AGH_URL:=http://localhost:3000}" "${AGH_USER:?set AGH_USER}" "${AGH_PASS:?set AGH_PASS}"
: "${LISTS:=bundle-default}"
: "${LISTS_BASE:=https://codefloe.com/BarisBayraktar/anti-surveillance-system/raw/branch/main/dist/lists}"

case "$AGH_URL" in
  https://*|http://localhost|http://localhost[:/]*|http://127.*|http://\[::1\]*) ;;
  *) echo "warning: $AGH_URL is plain http, so the password crosses the network unencrypted" >&2 ;;
esac

# The credentials go to curl on stdin (-K -), not on its command line, where
# any local user could read them in the process list.
q() { local s=${1//\\/\\\\}; s=${s//\"/\\\"}; printf '%s' "${s//$'\n'/\\n}"; }
api() {
  printf 'user = "%s:%s"\n' "$(q "$AGH_USER")" "$(q "$AGH_PASS")" |
    curl -K - -fsS -H 'Content-Type: application/json' "$AGH_URL/control/$1" "${@:2}"
}

IFS=, read -ra names <<< "$LISTS"
for n in "${names[@]}"; do
  url="$LISTS_BASE/$n.adblock.txt"
  if api filtering/add_url -d "{\"name\":\"Anti-Surveillance: $n\",\"url\":\"$url\",\"whitelist\":false}" >/dev/null 2>&1; then
    echo "added list  $n"
  else
    echo "skipped     $n (already added, or URL unreachable: $url)"
  fi
done

# Encrypted upstreams (Quad9, non-profit, no logs). AGH queries them over DoH/DoT.
api dns_config -d '{
  "upstream_dns": ["https://dns.quad9.net/dns-query", "tls://dns.quad9.net"],
  "bootstrap_dns": ["9.9.9.9", "149.112.112.112"],
  "upstream_mode": "parallel"
}' >/dev/null && echo "upstreams   Quad9 DoH + DoT"
api filtering/refresh -d '{"whitelist":false}' >/dev/null && echo "refreshed   filters"
echo "Done. Point your router's or devices' DNS at this machine."
