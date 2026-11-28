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

> **Important:** Run this installer only on a VPS you administer. It installs system packages and configures LXD/LXC and a systemd service.

## Installation from GitHub

Run these commands on your VPS:

```bash
apt update
apt install -y git
git clone https://github.com/blackgod109111-ship-it/vps-deploy-bot.git
cd vps-deploy-bot
chmod +x install.sh
sudo ./install.sh
```

If you are already logged in as `root`, run `./install.sh` without `sudo`.

## Installer prompts

The installer asks you to:

1. Select your operating system (Ubuntu or Debian).
2. Enter your Discord bot token.
3. Enter your Discord administrator user ID.
4. Enter the Discord role ID for VPS users.
5. Enter the command prefix (for example, `!`).

Keep your bot token private. Never post it in Discord, GitHub, screenshots, or support chats.

## Installation directory

The installer is intended to place the deployed bot files in:

```text
/root/vps-bot-by-blackgod/
├── bot.py
├── README.md
├── install.sh
└── .env
```

The `.env` file contains private configuration. Do not share it or commit it to GitHub.

## Service management

After installation, manage the bot with:

```bash
# Check service status
systemctl status bot

# View live logs
journalctl -u bot -f

# Restart the bot
systemctl restart bot

# Stop the bot
systemctl stop bot

# Start the bot
systemctl start bot
```

## Updating

Back up your configuration before updating. Do not overwrite your private `.env` file.

```bash
cd /root/vps-deploy-bot
git pull
```

Follow the update instructions supplied with the current release. If the installer copied files into `/root/vps-bot-by-blackgod/`, make sure the deployed `bot.py` is updated there before restarting:

```bash
systemctl restart bot
systemctl status bot
```

## Troubleshooting

View recent service logs:

```bash
journalctl -u bot -n 100 --no-pager
```

Check that the configuration file exists:

```bash
ls -l /root/vps-bot-by-blackgod/.env
```

If the service is not active, inspect the logs before rerunning the installer.

## Security

- Never share your Discord bot token or `.env` file.
- Do not give untrusted users root access to your VPS.
- Only run scripts from a repository and maintainer you trust.
- Keep Ubuntu/Debian and installed packages updated.

---

**TurtleNodes 9.0 — Made by blackgod**
