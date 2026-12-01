#!/usr/bin/env bash
set -euo pipefail

project=demin-print-studio
server=192.168.1.11
source_dir=$(cd -- "$(dirname -- "$0")" && pwd -P)
target="$HOME/projects/$project"

command -v newproject >/dev/null
docker compose version
newproject "$project"
[[ -d "$target" && ! -L "$target" && -f "$target/.env" && ! -L "$target/.env" ]]
cd "$target"
[[ "$(pwd -P)" == "$target" ]]

port_from_env() {
    local value
    value=$(tr -d '\r' < .env | sed -n "s/^$1=\([0-9][0-9]*\)$/\1/p")
    [[ "$value" =~ ^[0-9]{1,5}$ ]] || return 1
    (( 10#$value >= 1024 && 10#$value <= 65535 && 10#$value != 20470 )) || return 1
    printf '%d' "$((10#$value))"
}

port1=$(port_from_env PORT1) || { echo "Invalid PORT1 in .env" >&2; exit 1; }
port2=$(port_from_env PORT2) || { echo "Invalid PORT2 in .env" >&2; exit 1; }
[[ "$port1" != "$port2" ]]
if [[ "$source_dir" != "$target" ]]; then
    cp -R -- "$source_dir/vitrina" "$source_dir/kalkulyator" \
        "$source_dir/compose.yaml" "$source_dir/.dockerignore" \
        "$source_dir/.gitignore" "$source_dir/README.md" "$0" .
fi
umask 077
set_env() {
    local key=$1 value=$2 temp
    temp=$(mktemp .env.XXXXXX)
    awk -v key="$key" 'index($0, key "=") != 1' .env > "$temp"
    printf '%s=%s\n' "$key" "$value" >> "$temp"
    mv -f -- "$temp" .env
}

set_env BIND_IP 0.0.0.0
export BIND_IP=0.0.0.0 PORT1="$port1" PORT2="$port2"

compose=(docker compose --env-file .env -f compose.yaml -p "$project")
"${compose[@]}" config --quiet
"${compose[@]}" up -d --build --wait
"${compose[@]}" ps
printf 'http://%s:%s/\n' "$server" "$port1"
printf 'http://%s:%s/\nhttp://%s:%s/docs\n' "$server" "$port2" "$server" "$port2"
