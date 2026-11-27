#!/bin/bash
cd /home/container || exit 1

INTERNAL_IP=$(ip route get 1 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "src") { print $(i + 1); exit }}')
export INTERNAL_IP

if [ -z "${NO_COLOR:-}" ]; then
  B=$'\e[1m' D=$'\e[2m' A=$'\e[38;2;59;130;246m' G=$'\e[38;2;34;197;94m' Y=$'\e[38;2;234;179;8m' R=$'\e[0m'
else
  B='' D='' A='' G='' Y='' R=''
fi
rule() { printf '  %s%s%s\n' "$D" '────────────────────────────────────────────────' "$R"; }
row() { printf '  %s%-10s%s %s\n' "$D" "$1" "$R" "$2"; }

game="FiveM"
[ "${CFX_GAME:-fivem}" = "redm" ] && game="RedM"

build=$(cat alpine/.hostzen/build 2>/dev/null || true)
build=${build:-${FIVEM_VERSION:-}}
if [ ! -x alpine/opt/cfx-server/FXServer ]; then
  version="${Y}not installed${R}"
elif [[ "$build" =~ ^[0-9]+$ ]]; then
  version="FXServer ${B}${build}${R}"
else
  version="FXServer"
fi

address="${SERVER_IP:-0.0.0.0}:${SERVER_PORT:-30120}"
if [ "${TXADMIN_ENABLE:-1}" = "1" ]; then
  panel="txAdmin ${A}${TXHOST_TXA_URL:-port ${TXHOST_TXA_PORT:-40120}}${R}"
else
  panel="${D}txAdmin off, using server.cfg${R}"
fi

printf '\n  %s%sHOSTZEN%s  %s server\n' "$B" "$A" "$R" "$game"
rule
row "Version" "$version"
if [ "${TXADMIN_ENABLE:-1}" != "1" ]; then
  slots=$(sed -nE 's/^[[:space:]]*(set[sr]?[[:space:]]+)?sv_maxclients[[:space:]]+"?([0-9]+).*/\2/p' server.cfg 2>/dev/null | tail -1)
  [ -n "$slots" ] && row "Players" "up to $slots"
fi
row "Address" "$address"
row "Manage" "$panel"
[ -n "${SERVER_MEMORY:-}" ] && [ "${SERVER_MEMORY}" != "0" ] && row "Memory" "${SERVER_MEMORY} MB"
rule
printf '  %s✔%s Starting...\n\n' "$G" "$R"

# {{VAR}} -> ${VAR} like Pterodactyl's yolks; exec so signals reach FXServer.
startup=$(printf '%s' "${STARTUP:-fxserver}" | sed -e 's/{{/${/g' -e 's/}}/}/g')
eval "exec ${startup}"
