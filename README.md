# TurtleNodes 9.0 — LXC Edition

**Made by blackgod**  
**Repository:** https://github.com/blackgod109111-ship-it/vps-deploy-bot

TurtleNodes is a Discord bot for managing LXC/LXD VPS containers from Discord.

## Requirements

- A supported Ubuntu or Debian VPS
- Root access (or a user with `sudo`)
- A Discord application and bot token
- Your Discord user ID (main administrator)
- The Discord role ID for VPS users
- Internet access from the VPS

> Run this installer only on a VPS you administer. It installs system packages, configures LXD/LXC, creates a Python virtual environment, and installs a systemd service.

## Install — one bot folder only

Run these commands on a fresh VPS. The repository is cloned directly into the final installation directory, so the installer does not create a second bot folder:

```bash
apt update
apt install -y git
git clone https://github.com/blackgod109111-ship-it/vps-deploy-bot.git /root/vps-bot-by-blackgod
cd /root/vps-bot-by-blackgod
chmod +x install.sh
./install.sh
```

If you are not logged in as `root`, use `sudo` for the privileged commands and run `sudo ./install.sh`.

The installer asks you to:

1. Select Ubuntu or Debian.
2. Enter your Discord bot token.
3. Enter your Discord administrator user ID.
4. Enter the Discord role ID for VPS users.
5. Enter a command prefix (default: `1`).

Keep your bot token private. Never post it in Discord, GitHub, screenshots, or support chats.

## Single installation directory

All bot project files, private configuration, and the Python virtual environment are kept under one directory:

```text
/root/vps-bot-by-blackgod/
├── bot.py
├── install.sh
├── README.md
├── .env          # private credentials; mode 600
└── .venv/        # Python virtual environment
```

The installer expects to be run from `/root/vps-bot-by-blackgod`. It will stop with a clear message if it is launched from a differently named clone directory, rather than creating a second bot folder.

The `.env` file stores `DISCORD_TOKEN`, `MAIN_ADMIN_ID`, `VPS_USER_ROLE_ID`, and `BOT_PREFIX`. Existing optional `.env` entries are preserved when the installer updates those prompted values. The `.env` file is not meant to be committed to GitHub.

## Service management

```bash
systemctl status bot
journalctl -u bot -f
systemctl restart bot
systemctl stop bot
systemctl start bot
```

The systemd service runs `/root/vps-bot-by-blackgod/bot.py`, uses `/root/vps-bot-by-blackgod` as its working directory, and reads its environment from `/root/vps-bot-by-blackgod/.env`.

## Updating

Update the source in the same project directory:

```bash
cd /root/vps-bot-by-blackgod
git pull
chmod +x install.sh
./install.sh
```

The installer preserves the existing `.env` file and its optional settings, then restarts the bot service. Back up `.env` before making changes. Do not overwrite it with a public copy.

## Troubleshooting

```bash
journalctl -u bot -n 100 --no-pager
systemctl status bot
ls -la /root/vps-bot-by-blackgod
```

If the bot fails to start, inspect the service logs before reinstalling.

## TurtleNodes 9.0 branding

- Bot name: `turtlenodes`
- Developer / owner credit: `blackgod`
- Version: `9.0`
- Discord presence: Do Not Disturb, watching `turtlenodes`

**TurtleNodes 9.0 — Made by blackgod**
