<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/vein-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/vein-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/vein-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/vein-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/vein-server-docker?style=for-the-badge&color=6aa84f)](https://github.com/indifferentbroccoli/vein-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/vein-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/vein-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Vein server hosting free for 2 days!](https://indifferentbroccoli.com/vein-server-hosting)

## Vein Dedicated Server Docker

A Docker container for running a Vein dedicated server. Server files are downloaded with [DepotDownloader](https://github.com/SteamRE/DepotDownloader). 

## Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU      | 2cores  | 6+cores     |
| RAM      | 10GB    | 16+GB        |
| Storage  | 5GB     | 10+GB       |

## How to use

Copy the .env.example file to a new file called .env. Then use either `docker compose` or `docker run`

> [!IMPORTANT]
> The server runs as user and group 1000, not root. The folder you mount must be owned by that user, for example `sudo chown -R 1000:1000 ./vein`.
> To use a different id, set `user: "1001:1001"` in docker compose or `--user 1001:1001` with docker run, and give your folder to that id instead.

### Docker compose

```yaml
services:
  vein:
    platform: linux/amd64
    image: indifferentbroccoli/vein-server-docker
    restart: unless-stopped
    container_name: vein
    stop_grace_period: 30s
    ports:
      - 7777:7777/udp
      - 27015:27015/udp
    env_file:
      - .env
    volumes:
      - ./vein:/home/steam/vein
```

Then run:

```bash
docker compose up -d
```

### Docker Run

```bash
docker run -d \
    --restart unless-stopped \
    --platform linux/amd64 \
    --name vein \
    --stop-timeout 30 \
    -p 7777:7777/udp \
    -p 27015:27015/udp \
    --env-file .env \
    -v ./vein:/home/steam/vein \
    indifferentbroccoli/vein-server-docker
```

## Environment Variables

| Variable                | Default                                    | Info                                                                                                     |
|-------------------------|--------------------------------------------|----------------------------------------------------------------------------------------------------------|
| SERVER_NAME             | Indifferent Broccoli Vein Server           | Name of the server.                                                                                      |
| SERVER_PASSWORD         | ChangeMe                                   | Password required to join when connecting by ip.                                                         |
| MAX_PLAYERS             | 4                                          | Maximum number of players.                                                                               |
| SERVER_DESC             |                                            | Description of the server shown in the server browser.                                                   |
| SERVER_PUBLIC           |                                            | Sets the server to public or private.                                                                    |
| HTTP_PORT               |                                            | HTTP Port of the web admin server.                                                                       |
| DISCORD_WEBHOOK         |                                            | Sends in-game global chat to a Discord channel                                                           |
| GAME_PORT               | 7777                                       | Port the game connects on.                                                                               |
| QUERY_PORT              | 27015                                      | Steam Query Port.                                                                                        |
| ONE_THREAD              |                                            | Sets the server to only use 1 thread                         .                                           |
| UPDATE_ON_START         | false                                      | Downloads/Updates the server on every startup.                                                           |
| BACKUPS_TO_KEEP         | 5                                          | Maximum number of backups that are kept on the server.                                                   |

## Server Settings

Settings can be edited in the config files located in `./vein/server-files/Vein/Saved/Config/LinuxServer/`. If a setting has a variable in .env it will overwrite the config file.

> [!WARNING]
> The server _must_ be stopped to edit any config files as they'll be overwritten on server shutdown. 

## Backups

Automated backups are created on start using tar and saved to ./vein/backups.

## Status API

If you want to set the `HTTP_PORT` and use the built in status API, you will need to use docker exec or expose the port you set in `HTTP_PORT` via run/compose. There are only a handful of commands available via the api.

## Port Forwarding

Forward the following ports to your server:

* `7777/udp` - Game port
* `27015/udp` - Query port

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/vein-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
