#!/bin/bash
# ============================================================
#  TurtleNodes 9.0 — Installer
#  Sets up LXD/LXC, Python deps, systemd service for bot.py
# ============================================================

set -e

# ---------- Colors ----------
RED='\033[0;31m'; GRN='\033[0;32m'; YEL='\033[1;33m'; BLU='\033[0;34m'
MAG='\033[0;35m'; CYN='\033[0;36m'; WHT='\033[1;37m'; NC='\033[0m'

rainbow_line() {
    local text="$1"
    local colors=("$RED" "$YEL" "$GRN" "$CYN" "$BLU" "$MAG")
    local i=0
    for (( j=0; j<${#text}; j++ )); do
        c=${colors[$((i % 6))]}
        printf '%b%s%b' "$c" "${text:$j:1}" "$NC"
        i=$((i+1))
    done
    echo ""
}

ascii_banner() {
    echo -e "${MAG}"
    cat <<'ART'

#!/bin/bash
# ============================================================
#  TurtleNodes 9.0 — Installer
#  Sets up LXD/LXC, Python deps, systemd service for bot.py
# ============================================================

set -e

# ---------- Colors ----------
RED='\033[0;31m'; GRN='\033[0;32m'; YEL='\033[1;33m'; BLU='\033[0;34m'
MAG='\033[0;35m'; CYN='\033[0;36m'; WHT='\033[1;37m'; NC='\033[0m'

rainbow_line() {
    local text="$1"
    local colors=("$RED" "$YEL" "$GRN" "$CYN" "$BLU" "$MAG")
    local i=0
    for (( j=0; j<${#text}; j++ )); do
        c=${colors[$((i % 6))]}
        printf '%b%s%b' "$c" "${text:$j:1}" "$NC"
        i=$((i+1))
    done
    echo ""
}

ascii_banner() {
    echo -e "${MAG}"
    cat <<'ART'

cat <<'ART'

██████╗ ██╗      █████╗  ██████╗██╗  ██╗ ██████╗  ██████╗ ██████╗ 
██╔══██╗██║     ██╔══██╗██╔════╝██║ ██╔╝██╔════╝ ██╔═══██╗██╔══██╗
██████╔╝██║     ███████║██║     █████╔╝ ██║  ███╗██║   ██║██║  ██║
██╔══██╗██║     ██╔══██║██║     ██╔═██╗ ██║   ██║██║   ██║██║  ██║
██████╔╝███████╗██║  ██║╚██████╗██║  ██╗╚██████╔╝╚██████╔╝██████╔╝
╚═════╝ ╚══════╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝ ╚═════╝  ╚═════╝ ╚═════╝ 

                 ██╗   ██╗██████╗ ███████╗
                 ██║   ██║██╔══██╗██╔════╝
                 ██║   ██║██████╔╝███████╗
                 ╚██╗ ██╔╝██╔═══╝ ╚════██║
                  ╚████╔╝ ██║     ███████║
                   ╚═══╝  ╚═╝     ╚══════╝
ART
 
ART
    echo -e "${CYN}                 >>> VPS DISCORD BOT INSTALLER <<<${NC}"
    echo -e "${YEL}                         MADE BY BLACKGOD${NC}\n"
}

banner() {
    clear
    ascii_banner
    echo -e "${WHT}  ─────────────────────────────────────────────────────────────${NC}"
    echo -e "  ${CYN}Fully Automated LXC/LXD VPS Discord Bot Installer${NC}"
    echo -e "  ${CYN}Ubuntu & Debian supported | Fast setup${NC}"
    echo -e "  ${MAG}Made by blackgod${NC}  |  ${BLU}Project owner: blackgod${NC}"
    echo -e "${WHT}  ─────────────────────────────────────────────────────────────${NC}\n"
}

step()  { echo -e "${GRN}[+]${NC} $1"; }
warn()  { echo -e "${YEL}[!]${NC} $1"; }
err()   { echo -e "${RED}[x]${NC} $1"; }

need_root() {
    if [ "$EUID" -ne 0 ]; then
        err "Please run this script as root (sudo ./install.sh)"
        exit 1
    fi
}

# ---------- Project installation directory ----------
INSTALL_DIR="/root/vps-bot-by-blackgod"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

prepare_install_dir() {
    step "Creating project directory: ${INSTALL_DIR}"
    install -d -m 750 "$INSTALL_DIR"

    if [ -f "$SCRIPT_DIR/bot.py" ]; then
        install -m 600 "$SCRIPT_DIR/bot.py" "$INSTALL_DIR/bot.py"
    elif [ -f "$SCRIPT_DIR/pinggy-ip.py" ]; then
        install -m 600 "$SCRIPT_DIR/pinggy-ip.py" "$INSTALL_DIR/bot.py"
        warn "bot.py not found; copied pinggy-ip.py as bot.py."
    else
        err "Neither bot.py nor pinggy-ip.py was found next to install.sh."
        err "Place the bot source file in the same directory and run again."
        exit 1
    fi

    if [ -f "$SCRIPT_DIR/README.md" ] && [ "$SCRIPT_DIR/README.md" != "$INSTALL_DIR/README.md" ]; then
        install -m 644 "$SCRIPT_DIR/README.md" "$INSTALL_DIR/README.md"
    fi
    if [ "$SCRIPT_DIR/install.sh" != "$INSTALL_DIR/install.sh" ]; then
        install -m 750 "$SCRIPT_DIR/install.sh" "$INSTALL_DIR/install.sh"
    fi

    if [ -f "$SCRIPT_DIR/.env" ] && [ ! -f "$INSTALL_DIR/.env" ]; then
        install -m 600 "$SCRIPT_DIR/.env" "$INSTALL_DIR/.env"
    fi

    step "Project files are staged in ${INSTALL_DIR}."
}

# ---------- OS selection ----------
choose_os() {
    echo -e "${WHT}Select your OS:${NC}"
    echo -e "  ${YEL}1)${NC} Ubuntu"
    echo -e "  ${YEL}2)${NC} Debian"
    read -rp "$(echo -e "${CYN}Enter choice [1-2]: ${NC}")" OS_CHOICE
}

install_lxd_ubuntu() {
    step "Updating system (Ubuntu)..."
    apt update && apt upgrade -y

    step "Installing LXC utilities..."
    apt install lxc lxc-utils -y

    step "Installing snapd..."
    apt install snapd -y
    systemctl enable --now snapd.socket

    step "Installing LXD via snap..."
    if ! snap list lxd >/dev/null 2>&1; then
        snap install lxd
    else
        step "LXD snap is already installed."
    fi
    snap wait system seed.loaded || true

    step "Adding $SUDO_USER to lxd group..."
    usermod -aG lxd "${SUDO_USER:-$USER}" || true

    step "Initializing LXD (auto/minimal config)..."
    lxd init --auto

    step "Installing bridge/uidmap utilities..."
    apt update
    apt install lxc lxc-utils bridge-utils uidmap -y
}

install_lxd_debian() {
    step "Updating system (Debian)..."
    apt update && apt upgrade -y

    step "Installing snapd..."
    apt install snapd -y
    systemctl enable --now snapd.socket

    step "Linking snap directory..."
    ln -sf /var/lib/snapd/snap /snap

    step "Installing LXD via snap..."
    if ! snap list lxd >/dev/null 2>&1; then
        snap install lxd
    else
        step "LXD snap is already installed."
    fi
    snap wait system seed.loaded || true

    step "Adding $SUDO_USER to lxd group..."
    usermod -aG lxd "${SUDO_USER:-$USER}" || true

    step "Initializing LXD (auto/minimal config)..."
    lxd init --auto
}

install_python_stack() {
    step "Updating package lists..."
    export DEBIAN_FRONTEND=noninteractive
    apt update

    step "Installing Python pip and virtual-environment packages..."
    apt install -y python3-pip python3-venv

    step "Installing host utilities, LXD prerequisites, and Python tooling..."
    apt-get update
    apt-get install -y --no-install-recommends \
        ca-certificates curl wget git \
        python3 python3-pip python3-venv python3-dev build-essential \
        lxc lxc-utils bridge-utils uidmap \
        openssh-client openssh-server \
        iproute2 iputils-ping procps net-tools dnsutils netcat-openbsd \
        jq rsync tar gzip unzip socat tmux \
        libjpeg-dev zlib1g-dev
    systemctl enable --now ssh 2>/dev/null || true

    step "Creating isolated Python virtual environment..."
    mkdir -p /root
    python3 -m venv /root/venv

    step "Activating virtual environment and installing bot dependencies..."
    # Use the virtual environment instead of installing into system Python;
    # this avoids externally-managed-environment errors on Debian/Ubuntu.
    source /root/venv/bin/activate
    python3 -m pip install --upgrade pip
    python3 -m pip install -U discord.py python-dotenv requests
    deactivate

    step "Python dependency check..."
    /root/venv/bin/python -c \
        "import discord, dotenv, requests; print('All required Python modules imported successfully.')"
}

deploy_bot() {
    step "Checking bot source in ${INSTALL_DIR}..."
    if [ ! -f "$INSTALL_DIR/bot.py" ]; then
        err "Bot source was not copied into ${INSTALL_DIR}."
        exit 1
    fi

    /root/venv/bin/python -m py_compile "$INSTALL_DIR/bot.py"
    chmod 600 "$INSTALL_DIR/bot.py"
    step "Bot source is installed in ${INSTALL_DIR}/bot.py and syntax check passed."
}

configure_env() {
    ENV_FILE="${INSTALL_DIR}/.env"

    step "Configuring Discord bot credentials..."
    touch "$ENV_FILE"
    chmod 600 "$ENV_FILE"

    read -rsp "$(echo -e "${CYN}Enter Discord bot token: ${NC}")" DISCORD_TOKEN_INPUT
    echo
    if [ -z "$DISCORD_TOKEN_INPUT" ] || [[ "$DISCORD_TOKEN_INPUT" == *$'\\n'* ]]; then
        err "Discord bot token cannot be empty."
        exit 1
    fi

    while true; do
        read -rp "$(echo -e "${CYN}Enter Discord Admin User ID: ${NC}")" ADMIN_ID_INPUT
        if [[ "$ADMIN_ID_INPUT" =~ ^[0-9]{15,22}$ ]]; then
            break
        fi
        warn "Please enter a valid numeric Discord user ID."
    done

    while true; do
        read -rp "$(echo -e "${CYN}Enter VPS User Role ID: ${NC}")" VPS_ROLE_ID_INPUT
        if [[ "$VPS_ROLE_ID_INPUT" =~ ^[0-9]{15,22}$ ]]; then
            break
        fi
        warn "Please enter a valid numeric Discord role ID."
    done

    read -rp "$(echo -e "${CYN}Command prefix [1]: ${NC}")" PREFIX_INPUT
    PREFIX_INPUT="${PREFIX_INPUT:-1}"
    if [[ "$PREFIX_INPUT" =~ [[:space:]] ]] || [ "${#PREFIX_INPUT}" -gt 5 ] || [[ "$PREFIX_INPUT" == /* ]]; then
        err "Prefix must be 1-5 characters, without spaces, and cannot start with /."
        exit 1
    fi

    # Preserve optional settings while replacing all prompted values.
    TMP_ENV="$(mktemp)"
    grep -vE '^(DISCORD_TOKEN|MAIN_ADMIN_ID|VPS_USER_ROLE_ID|BOT_PREFIX)=' "$ENV_FILE" > "$TMP_ENV" || true
    printf 'DISCORD_TOKEN=%s\nMAIN_ADMIN_ID=%s\nVPS_USER_ROLE_ID=%s\nBOT_PREFIX=%s\n' \
        "$DISCORD_TOKEN_INPUT" "$ADMIN_ID_INPUT" "$VPS_ROLE_ID_INPUT" "$PREFIX_INPUT" >> "$TMP_ENV"
    install -m 600 "$TMP_ENV" "$ENV_FILE"
    rm -f "$TMP_ENV"
    unset DISCORD_TOKEN_INPUT

    step "Discord token, Admin ID, VPS User Role ID, and command prefix saved securely in ${ENV_FILE}."
}

create_service() {
    step "Creating systemd service..."
    cat > /etc/systemd/system/bot.service <<EOF
[Unit]
Description=TurtleNodes VPS Discord Bot
Wants=network-online.target
After=network-online.target snap.lxd.daemon.service

[Service]
User=root
WorkingDirectory=${INSTALL_DIR}
ExecStart=/root/venv/bin/python ${INSTALL_DIR}/bot.py
Restart=always
RestartSec=5
TimeoutStartSec=180
Environment=PYTHONUNBUFFERED=1
EnvironmentFile=-${INSTALL_DIR}/.env
Environment=BOT_NAME=turtlenodes
Environment=BOT_VERSION=9.0
Environment=BOT_DEVELOPER=blackgod
Environment=BOT_THUMBNAIL_URL=https://cdn.discordapp.com/attachments/1576223450769522818/1576275929376882908/image_f9582e43.png?ex=6b0c54db&is=6b0b035b&hm=d27ebe6c850bdbc00f8a210b9a1e28c414da043f889062ed4e674ff29fa1ce6b
Environment=BOT_ICON_URL=https://cdn.discordapp.com/attachments/1576223450769522818/1576275929376882908/image_f9582e43.png?ex=6b0c54db&is=6b0b035b&hm=d27ebe6c850bdbc00f8a210b9a1e28c414da043f889062ed4e674ff29fa1ce6b
Environment=BOT_BANNER_URL=https://cdn.discordapp.com/attachments/1498305316436181082/1576306442359541900/image_e173f8b9.jpg?ex=6b0c7146&is=6b0b1fc6&hm=11e480a8b1506a59238bdc2a6a0eb5fb3505896381d32c9458225a7c1d6d9235

[Install]
WantedBy=multi-user.target
EOF

    step "Reloading systemd daemon..."
    systemctl daemon-reload

    step "Enabling bot service and starting the Discord bot automatically..."
    systemctl enable bot
    systemctl restart bot

    # Confirm the service actually started; show useful logs if startup failed.
    if systemctl is-active --quiet bot; then
        step "Discord bot is running successfully!"
    else
        err "Bot service did not start. Recent logs:"
        journalctl -u bot -n 40 --no-pager || true
        exit 1
    fi
}

final_message() {
    echo -e "\n${WHT}────────────────────────────────────────${NC}"
    echo -e "${GRN}  Installation complete!${NC}"
    echo -e "${WHT}────────────────────────────────────────${NC}"
    echo -e "  ${CYN}Service name:${NC} bot.service"
    echo -e "  ${CYN}Status:${NC}       systemctl status bot"
    echo -e "  ${CYN}Logs:${NC}         journalctl -u bot -f"
    echo -e "  ${CYN}Restart:${NC}      systemctl restart bot"
    echo -e "  ${CYN}Python env:${NC}   /root/venv"
    echo -e "  ${CYN}Install dir:${NC}  ${INSTALL_DIR}"
    echo -e "  ${CYN}Bot source:${NC}   ${INSTALL_DIR}/bot.py"
    echo -e "  ${CYN}README:${NC}       ${INSTALL_DIR}/README.md"
    echo -e "${WHT}────────────────────────────────────────${NC}\n"
}

main() {
    banner
    need_root
    prepare_install_dir
    choose_os

    case "$OS_CHOICE" in
        1) install_lxd_ubuntu ;;
        2) install_lxd_debian ;;
        *) err "Invalid choice. Exiting."; exit 1 ;;
    esac

    install_python_stack
    deploy_bot
    configure_env
    create_service
    final_message
}

main "$@"
   
ART
    echo -e "${CYN}                 >>> VPS DISCORD BOT INSTALLER <<<${NC}"
    echo -e "${YEL}                         MADE BY BLACKGOD${NC}\n"
}

banner() {
    clear
    ascii_banner
    echo -e "${WHT}  ─────────────────────────────────────────────────────────────${NC}"
    echo -e "  ${CYN}Fully Automated LXC/LXD VPS Discord Bot Installer${NC}"
    echo -e "  ${CYN}Ubuntu & Debian supported | Fast setup${NC}"
    echo -e "  ${MAG}Made by blackgod${NC}  |  ${BLU}Project owner: blackgod${NC}"
    echo -e "${WHT}  ─────────────────────────────────────────────────────────────${NC}\n"
}

step()  { echo -e "${GRN}[+]${NC} $1"; }
warn()  { echo -e "${YEL}[!]${NC} $1"; }
err()   { echo -e "${RED}[x]${NC} $1"; }

need_root() {
    if [ "$EUID" -ne 0 ]; then
        err "Please run this script as root (sudo ./install.sh)"
        exit 1
    fi
}

# ---------- Project installation directory ----------
INSTALL_DIR="/root/vps-bot-by-blackgod"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

prepare_install_dir() {
    step "Creating project directory: ${INSTALL_DIR}"
    install -d -m 750 "$INSTALL_DIR"

    if [ -f "$SCRIPT_DIR/bot.py" ]; then
        install -m 600 "$SCRIPT_DIR/bot.py" "$INSTALL_DIR/bot.py"
    elif [ -f "$SCRIPT_DIR/pinggy-ip.py" ]; then
        install -m 600 "$SCRIPT_DIR/pinggy-ip.py" "$INSTALL_DIR/bot.py"
        warn "bot.py not found; copied pinggy-ip.py as bot.py."
    else
        err "Neither bot.py nor pinggy-ip.py was found next to install.sh."
        err "Place the bot source file in the same directory and run again."
        exit 1
    fi

    if [ -f "$SCRIPT_DIR/README.md" ] && [ "$SCRIPT_DIR/README.md" != "$INSTALL_DIR/README.md" ]; then
        install -m 644 "$SCRIPT_DIR/README.md" "$INSTALL_DIR/README.md"
    fi
    if [ "$SCRIPT_DIR/install.sh" != "$INSTALL_DIR/install.sh" ]; then
        install -m 750 "$SCRIPT_DIR/install.sh" "$INSTALL_DIR/install.sh"
    fi

    if [ -f "$SCRIPT_DIR/.env" ] && [ ! -f "$INSTALL_DIR/.env" ]; then
        install -m 600 "$SCRIPT_DIR/.env" "$INSTALL_DIR/.env"
    fi

    step "Project files are staged in ${INSTALL_DIR}."
}

# ---------- OS selection ----------
choose_os() {
    echo -e "${WHT}Select your OS:${NC}"
    echo -e "  ${YEL}1)${NC} Ubuntu"
    echo -e "  ${YEL}2)${NC} Debian"
    read -rp "$(echo -e "${CYN}Enter choice [1-2]: ${NC}")" OS_CHOICE
}

install_lxd_ubuntu() {
    step "Updating system (Ubuntu)..."
    apt update && apt upgrade -y

    step "Installing LXC utilities..."
    apt install lxc lxc-utils -y

    step "Installing snapd..."
    apt install snapd -y
    systemctl enable --now snapd.socket

    step "Installing LXD via snap..."
    if ! snap list lxd >/dev/null 2>&1; then
        snap install lxd
    else
        step "LXD snap is already installed."
    fi
    snap wait system seed.loaded || true

    step "Adding $SUDO_USER to lxd group..."
    usermod -aG lxd "${SUDO_USER:-$USER}" || true

    step "Initializing LXD (auto/minimal config)..."
    lxd init --auto

    step "Installing bridge/uidmap utilities..."
    apt update
    apt install lxc lxc-utils bridge-utils uidmap -y
}

install_lxd_debian() {
    step "Updating system (Debian)..."
    apt update && apt upgrade -y

    step "Installing snapd..."
    apt install snapd -y
    systemctl enable --now snapd.socket

    step "Linking snap directory..."
    ln -sf /var/lib/snapd/snap /snap

    step "Installing LXD via snap..."
    if ! snap list lxd >/dev/null 2>&1; then
        snap install lxd
    else
        step "LXD snap is already installed."
    fi
    snap wait system seed.loaded || true

    step "Adding $SUDO_USER to lxd group..."
    usermod -aG lxd "${SUDO_USER:-$USER}" || true

    step "Initializing LXD (auto/minimal config)..."
    lxd init --auto
}

install_python_stack() {
    step "Updating package lists..."
    export DEBIAN_FRONTEND=noninteractive
    apt update

    step "Installing Python pip and virtual-environment packages..."
    apt install -y python3-pip python3-venv

    step "Installing host utilities, LXD prerequisites, and Python tooling..."
    apt-get update
    apt-get install -y --no-install-recommends \
        ca-certificates curl wget git \
        python3 python3-pip python3-venv python3-dev build-essential \
        lxc lxc-utils bridge-utils uidmap \
        openssh-client openssh-server \
        iproute2 iputils-ping procps net-tools dnsutils netcat-openbsd \
        jq rsync tar gzip unzip socat tmux \
        libjpeg-dev zlib1g-dev
    systemctl enable --now ssh 2>/dev/null || true

    step "Creating isolated Python virtual environment..."
    mkdir -p /root
    python3 -m venv /root/venv

    step "Activating virtual environment and installing bot dependencies..."
    # Use the virtual environment instead of installing into system Python;
    # this avoids externally-managed-environment errors on Debian/Ubuntu.
    source /root/venv/bin/activate
    python3 -m pip install --upgrade pip
    python3 -m pip install -U discord.py python-dotenv requests
    deactivate

    step "Python dependency check..."
    /root/venv/bin/python -c \
        "import discord, dotenv, requests; print('All required Python modules imported successfully.')"
}

deploy_bot() {
    step "Checking bot source in ${INSTALL_DIR}..."
    if [ ! -f "$INSTALL_DIR/bot.py" ]; then
        err "Bot source was not copied into ${INSTALL_DIR}."
        exit 1
    fi

    /root/venv/bin/python -m py_compile "$INSTALL_DIR/bot.py"
    chmod 600 "$INSTALL_DIR/bot.py"
    step "Bot source is installed in ${INSTALL_DIR}/bot.py and syntax check passed."
}

configure_env() {
    ENV_FILE="${INSTALL_DIR}/.env"

    step "Configuring Discord bot credentials..."
    touch "$ENV_FILE"
    chmod 600 "$ENV_FILE"

    read -rsp "$(echo -e "${CYN}Enter Discord bot token: ${NC}")" DISCORD_TOKEN_INPUT
    echo
    if [ -z "$DISCORD_TOKEN_INPUT" ] || [[ "$DISCORD_TOKEN_INPUT" == *$'\\n'* ]]; then
        err "Discord bot token cannot be empty."
        exit 1
    fi

    while true; do
        read -rp "$(echo -e "${CYN}Enter Discord Admin User ID: ${NC}")" ADMIN_ID_INPUT
        if [[ "$ADMIN_ID_INPUT" =~ ^[0-9]{15,22}$ ]]; then
            break
        fi
        warn "Please enter a valid numeric Discord user ID."
    done

    while true; do
        read -rp "$(echo -e "${CYN}Enter VPS User Role ID: ${NC}")" VPS_ROLE_ID_INPUT
        if [[ "$VPS_ROLE_ID_INPUT" =~ ^[0-9]{15,22}$ ]]; then
            break
        fi
        warn "Please enter a valid numeric Discord role ID."
    done

    read -rp "$(echo -e "${CYN}Command prefix [1]: ${NC}")" PREFIX_INPUT
    PREFIX_INPUT="${PREFIX_INPUT:-1}"
    if [[ "$PREFIX_INPUT" =~ [[:space:]] ]] || [ "${#PREFIX_INPUT}" -gt 5 ] || [[ "$PREFIX_INPUT" == /* ]]; then
        err "Prefix must be 1-5 characters, without spaces, and cannot start with /."
        exit 1
    fi

    # Preserve optional settings while replacing all prompted values.
    TMP_ENV="$(mktemp)"
    grep -vE '^(DISCORD_TOKEN|MAIN_ADMIN_ID|VPS_USER_ROLE_ID|BOT_PREFIX)=' "$ENV_FILE" > "$TMP_ENV" || true
    printf 'DISCORD_TOKEN=%s\nMAIN_ADMIN_ID=%s\nVPS_USER_ROLE_ID=%s\nBOT_PREFIX=%s\n' \
        "$DISCORD_TOKEN_INPUT" "$ADMIN_ID_INPUT" "$VPS_ROLE_ID_INPUT" "$PREFIX_INPUT" >> "$TMP_ENV"
    install -m 600 "$TMP_ENV" "$ENV_FILE"
    rm -f "$TMP_ENV"
    unset DISCORD_TOKEN_INPUT

    step "Discord token, Admin ID, VPS User Role ID, and command prefix saved securely in ${ENV_FILE}."
}

create_service() {
    step "Creating systemd service..."
    cat > /etc/systemd/system/bot.service <<EOF
[Unit]
Description=TurtleNodes VPS Discord Bot
Wants=network-online.target
After=network-online.target snap.lxd.daemon.service

[Service]
User=root
WorkingDirectory=${INSTALL_DIR}
ExecStart=/root/venv/bin/python ${INSTALL_DIR}/bot.py
Restart=always
RestartSec=5
TimeoutStartSec=180
Environment=PYTHONUNBUFFERED=1
EnvironmentFile=-${INSTALL_DIR}/.env
Environment=BOT_NAME=turtlenodes
Environment=BOT_VERSION=9.0
Environment=BOT_DEVELOPER=blackgod
Environment=BOT_THUMBNAIL_URL=https://cdn.discordapp.com/attachments/1576223450769522818/1576275929376882908/image_f9582e43.png?ex=6b0c54db&is=6b0b035b&hm=d27ebe6c850bdbc00f8a210b9a1e28c414da043f889062ed4e674ff29fa1ce6b
Environment=BOT_ICON_URL=https://cdn.discordapp.com/attachments/1576223450769522818/1576275929376882908/image_f9582e43.png?ex=6b0c54db&is=6b0b035b&hm=d27ebe6c850bdbc00f8a210b9a1e28c414da043f889062ed4e674ff29fa1ce6b
Environment=BOT_BANNER_URL=https://cdn.discordapp.com/attachments/1498305316436181082/1576306442359541900/image_e173f8b9.jpg?ex=6b0c7146&is=6b0b1fc6&hm=11e480a8b1506a59238bdc2a6a0eb5fb3505896381d32c9458225a7c1d6d9235

[Install]
WantedBy=multi-user.target
EOF

    step "Reloading systemd daemon..."
    systemctl daemon-reload

    step "Enabling bot service and starting the Discord bot automatically..."
    systemctl enable bot
    systemctl restart bot

    # Confirm the service actually started; show useful logs if startup failed.
    if systemctl is-active --quiet bot; then
        step "Discord bot is running successfully!"
    else
        err "Bot service did not start. Recent logs:"
        journalctl -u bot -n 40 --no-pager || true
        exit 1
    fi
}

final_message() {
    echo -e "\n${WHT}────────────────────────────────────────${NC}"
    echo -e "${GRN}  Installation complete!${NC}"
    echo -e "${WHT}────────────────────────────────────────${NC}"
    echo -e "  ${CYN}Service name:${NC} bot.service"
    echo -e "  ${CYN}Status:${NC}       systemctl status bot"
    echo -e "  ${CYN}Logs:${NC}         journalctl -u bot -f"
    echo -e "  ${CYN}Restart:${NC}      systemctl restart bot"
    echo -e "  ${CYN}Python env:${NC}   /root/venv"
    echo -e "  ${CYN}Install dir:${NC}  ${INSTALL_DIR}"
    echo -e "  ${CYN}Bot source:${NC}   ${INSTALL_DIR}/bot.py"
    echo -e "  ${CYN}README:${NC}       ${INSTALL_DIR}/README.md"
    echo -e "${WHT}────────────────────────────────────────${NC}\n"
}

main() {
    banner
    need_root
    prepare_install_dir
    choose_os

    case "$OS_CHOICE" in
        1) install_lxd_ubuntu ;;
        2) install_lxd_debian ;;
        *) err "Invalid choice. Exiting."; exit 1 ;;
    esac

    install_python_stack
    deploy_bot
    configure_env
    create_service
    final_message
}

main "$@"
