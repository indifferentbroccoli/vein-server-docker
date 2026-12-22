#!/bin/bash
source /home/steam/server/functions.sh

args=(
    -Port="${GAME_PORT:-7777}"
    -QueryPort="${QUERY_PORT:-27015}"
)

[[ -n "${SERVER_IP:-}" ]] && args+=(-multihome="${SERVER_IP}")
[[ "${ONE_THREAD:-false}" == "true" ]] && args+=(-onethread)

args+=(-log)

LogAction "Starting server with args ${args[*]}"
exec "$SERVER_DIR/VeinServer.sh" "${args[@]}"