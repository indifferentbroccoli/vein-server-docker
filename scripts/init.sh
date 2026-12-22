#!/bin/bash
source /home/steam/server/functions.sh

check_server_folder_permissions

cat /branding

backup_saves

install_or_update_server

build_settings

term_handler() {
    LogAction "Stopping Vein..."

    kill -INT "$(pidof VeinServer-Linux-Test)" 2>/dev/null \
        || kill -TERM "$SERVER_PID" 2>/dev/null
    tail --pid="$SERVER_PID" -f /dev/null
}

trap 'term_handler' TERM INT

/home/steam/server/start.sh &
SERVER_PID=$!

wait "$SERVER_PID"