#!/bin/bash

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

check_server_folder_permissions() {
    if [ -n "$(find $BASE_DIR ! -type l ! -writable -print -quit 2>/dev/null)" ]; then
        LogError "Folder vein is not writable by user $(id -u):$(id -g)"
        LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./vein"
        exit 1
    fi
}

is_server_installed() {
    [ -f "$SERVER_DIR/Vein/Binaries/Linux/VeinServer-Linux-Test" ]
}

do_install_server() {
    LogAction "Installing server"

    local app_id=2131400

    local args=(
        -os linux
        -osarch 64
        -dir "${SERVER_DIR}"
        -app "${app_id}"
        -validate
    )

    LogInfo "Depot Downloader Args: ${args[*]}"

    if ! /depotdownloader/DepotDownloader "${args[@]}"; then
        LogError "Server install failed"
        return 1
    fi

    chmod +x "$SERVER_DIR/VeinServer.sh" \
        "$SERVER_DIR/Vein/Plugins/Sentry/Binaries/Linux/crashpad_handler"

    update_steamclient

    ln -sf /home/steam/steamcmd/linux64/steamclient.so $SERVER_DIR/Vein/Binaries/Linux/steamclient.so

    LogSuccess "Server installed"
}

install_or_update_server() {
    if [ "${UPDATE_ON_START:-false}" = "true" ] || ! is_server_installed; then
        if ! do_install_server; then
            is_server_installed || exit 1
            LogWarn "Update failed, starting the installed version"
        fi
    else
        LogWarn "UPDATE_ON_START is false, skipping server update"
    fi
}

update_steamclient() {
    $HOME/steamcmd/steamcmd.sh +quit
}

generate_settings_file() {
    LogAction "Generating config file"
    mkdir -p "$SERVER_DIR/Vein/Saved/Config/LinuxServer"
    touch "$SERVER_DIR/Vein/Saved/Config/LinuxServer/Game.ini"
}

crud_wrapper() {
    local file=$1 section=$2 key=$3 value=$4
    local config_dir="$SERVER_DIR/Vein/Saved/Config/LinuxServer"

    [[ -f "$config_dir/$file" ]] || { LogError "Unable to find config $file"; return 0; }

    crudini --set --ini-options=nospace "$config_dir/$file" "$section" "$key" "$value"
}

build_settings() {
    LogAction "Applying Applicable Server Settings"

    generate_settings_file

    [[ -n "${MAX_PLAYERS:-}" ]] && crud_wrapper Game.ini "/Script/Engine.GameSession" MaxPlayers "$MAX_PLAYERS"
    [[ -n "${SERVER_NAME:-}" ]] && crud_wrapper Game.ini "/Script/Vein.VeinGameSession" ServerName "$SERVER_NAME"
    [[ -n "${SERVER_DESC:-}" ]] && crud_wrapper Game.ini "/Script/Vein.VeinGameSession" ServerDescription "$SERVER_DESC"
    [[ -v SERVER_PASSWORD ]] && crud_wrapper Game.ini "/Script/Vein.VeinGameSession" Password "$SERVER_PASSWORD"
    [[ -n "${SERVER_PUBLIC:-}" ]] && crud_wrapper Game.ini "/Script/Vein.VeinGameSession" bPublic "$SERVER_PUBLIC"
    [[ -n "${HTTP_PORT:-}" ]] && crud_wrapper Game.ini "/Script/Vein.VeinGameSession" HTTPPort "$HTTP_PORT"
    [[ -n "${DISCORD_WEBHOOK:-}" ]] && crud_wrapper Game.ini "/Script/Vein.ServerSettings" DiscordChatWebhookURL "\"$DISCORD_WEBHOOK\""
}

backup_saves() {
    LogAction "Starting backup"
    local saves_dir=$SERVER_DIR/Vein/Saved/SaveGames
    local num_backups=${BACKUPS_TO_KEEP:-5}

    mkdir -p "$BACKUP_DIR"

    if [ ! -d "$saves_dir" ]; then
        LogWarn "Save does not exist yet, skipping backup"
        return
    fi

    local name="backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    LogInfo "Backing up all saves in $saves_dir"
    tar -czf "$BACKUP_DIR/$name" -C "$saves_dir" .

    ls -1t "$BACKUP_DIR"/backup-*.tar.gz 2>/dev/null \
        | tail -n +$((num_backups + 1)) | xargs -r rm -f
}
