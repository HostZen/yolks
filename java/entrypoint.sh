#!/bin/bash
cd /home/container || exit 1

INTERNAL_IP=$(ip route get 1 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit }}')
export INTERNAL_IP

# Left by Java before it was given a home: only JNA's cache, so it's safe to remove.
if [ -d '?/.cache/JNA' ]; then
  rm -rf '?/.cache/JNA'
  rmdir '?/.cache' '?' 2>/dev/null
fi

if [ -z "${NO_COLOR:-}" ]; then
  B=$'\e[1m' D=$'\e[2m' A=$'\e[38;2;59;130;246m' G=$'\e[38;2;34;197;94m' Y=$'\e[38;2;234;179;8m' X=$'\e[38;2;239;68;68m' R=$'\e[0m'
else
  B='' D='' A='' G='' Y='' X='' R=''
fi
rule() { printf '  %s%s%s\n' "$D" '────────────────────────────────────────────────' "$R"; }
row() { printf '  %s%-10s%s %s\n' "$D" "$1" "$R" "$2"; }

# Written by the egg's install script: what's installed and the Java it wants.
build_field() { sed -nE "s/.*\"$1\": *\"?([^\",}]*)\"?.*/\1/p" .hostzen/build.json 2>/dev/null | head -n1; }
software=$(build_field label)
wants=$(build_field java)
running=$(java -version 2>&1 | sed -nE '1s/.*version "(1\.)?([0-9]+).*/\2/p')

printf '\n  %s%sHOSTZEN%s  Minecraft: Java Edition\n' "$B" "$A" "$R"
rule
row "Software" "${software:-${Y}not installed${R}}"
row "Java" "${running:-?}"
row "Address" "${SERVER_IP:-0.0.0.0}:${SERVER_PORT:-25565}"
[ -n "${SERVER_MEMORY:-}" ] && [ "${SERVER_MEMORY}" != "0" ] && row "Memory" "${SERVER_MEMORY} MB"
rule

if [[ "$wants" =~ ^[0-9]+$ ]] && [[ "$running" =~ ^[0-9]+$ ]] && [ "$running" -lt "$wants" ]; then
  # Worded so the panel's Java version popup (egg feature java_version) recognises it.
  printf '\n  %s✖ %s requires running the server with Java %s or above, but this server runs Java %s.%s\n' "$X$B" "${software:-This version}" "$wants" "$running" "$R"
  printf '    Pick Java %s (or newer) as the server'\''s Docker image, then start it again.\n\n' "$wants"
  exit 1
fi
if [ "$wants" = "8" ] && [[ "$running" =~ ^[0-9]+$ ]] && [ "$running" -gt 11 ]; then
  printf '  %s!%s %s was made for Java 8. If it doesn'\''t start, pick Java 8 as the server'\''s Docker image.\n' "$Y" "$R" "$software"
fi

if [ "${HZ_MALWARE_SCAN:-1}" != "0" ]; then
  malware-scan || exit 1
fi

printf '  %s✔%s Starting...\n\n' "$G" "$R"

# {{VAR}} -> ${VAR} like Pterodactyl's yolks; exec so signals reach Java.
startup=$(printf '%s' "${STARTUP:-minecraft}" | sed -e 's/{{/${/g' -e 's/}}/}/g')
eval "exec ${startup}"
