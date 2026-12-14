#!/usr/bin/env bash

set -euo pipefail

export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
export DEBIAN_FRONTEND=noninteractive

fail() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}

trap 'printf "[ERROR] Build failed at line %s\n" "$LINENO" >&2' ERR

# ============================================================
# 1. Environment validation
# ============================================================

(( EUID == 0 )) || fail "Run as root inside the Debian VM."

source /etc/os-release

[[ ${ID:-} == debian && ${VERSION_ID:-} == 13 ]] ||
    fail "Debian 13 required."

[[ -d /run/systemd/system ]] ||
    fail "Boot the VM with systemd first."

[[ $# == 0 || ( $# == 1 && $1 == --enable-ssh ) ]] ||
    fail "Usage: bash build.sh [--enable-ssh]"

base=$(cd -- "$(dirname -- "$0")" && pwd -P)

echo "[+] Environment validated."

# ============================================================
# 2. User configuration
# ============================================================

user="rasberrypi"
home="/home/$user"

[[ $(getent passwd "$user" | cut -d: -f6) == "$home" &&
   -d "$home" && ! -L "$home" ]] ||
    fail "Expected $user with home $home."

uid=$(id -u "$user")
gid=$(id -g "$user")

[[ $uid != 0 && $gid != 0 &&
   $(stat -c %u "$home") == "$uid" ]] ||
    fail "Check lab account ownership."

command -v runuser >/dev/null ||
    fail "runuser is unavailable."

echo "[+] User validated: $user"
echo "[+] Home directory: $home"
echo "[+] Hostname: $(hostname)"

# ============================================================
# 3. Validate source flag files
# ============================================================

for flag in "$base/local.txt" "$base/proof.txt"; do

    [[ -f "$flag" && ! -L "$flag" ]] ||
        fail "Missing or invalid flag file: $flag"

    # Use tr to strip newlines for 32-char MD5 validation
    LC_ALL=C grep -Exq '[0-9a-f]{32}' <(tr -d '\n' < "$flag") ||
        fail "Invalid MD5 format: $flag"

done

[[ "$(<"$base/local.txt")" != "$(<"$base/proof.txt")" ]] ||
    fail "Flags must differ."

runuser -u "$user" -- test ! -r "$base/proof.txt" ||
    fail "Source proof.txt must be inaccessible to $user."

echo "[+] Source flags validated."

# ============================================================
# 4. Update package indexes
# ============================================================

echo "[+] Updating package indexes..."

apt-get -o APT::Update::Error-Mode=any update

# ============================================================
# 5. Dependency and Vulnerable Sudo Installation
# ============================================================

echo "[+] Installing libldap dependency for Debian compatibility..."
wget -N http://ftp.debian.org/debian/pool/main/o/openldap/libldap-2.4-2_2.4.57+dfsg-3+deb11u1_amd64.deb
apt-get install -y ./libldap-2.4-2_2.4.57+dfsg-3+deb11u1_amd64.deb

echo "[+] Installing libldap dependency for Debian compatibility..."
wget -N http://ftp.us.debian.org/debian/pool/main/o/openldap/libldap-2.5-0_2.5.13+dfsg-5_amd64.deb
dpkg -i libldap-2.5-0_2.5.13+dfsg-5_amd64.deb


echo "[+] Removing standard sudo package..."
apt-get remove -y --allow-change-held-packages sudo

echo "[+] Installing vulnerable sudo-ldap 1.9.17..."
DEB_FILE="sudo-ldap_1.9.17-1_deb12_amd64.deb"
wget -N "https://github.com/sudo-project/sudo/releases/download/v1.9.17/$DEB_FILE"
# Fixed: Added --allow-change-held-packages to resolve the E: Held packages error
apt-get install -y --allow-change-held-packages "./$DEB_FILE"

echo "[+] Pinning sudo-ldap version..."
apt-mark hold sudo-ldap

# ============================================================
# 6. Install required system packages
# ============================================================

echo "[+] Installing required packages..."

packages=(
    open-vm-tools
    nftables
)

if (( $# )); then
    packages+=(openssh-server)
fi

apt-get install --no-remove -y "${packages[@]}"

echo "[+] Required packages installed."

# ============================================================
# 7. Flag installation function
# ============================================================

place_flag() {

    local src=$1
    local dest=$2
    local owner=$3
    local group=$4
    local mode=$5
    local stage

    if [[ -e "$dest" || -L "$dest" ]]; then

        [[ -f "$dest" && ! -L "$dest" ]] &&
            cmp -s "$src" "$dest" ||
            fail "Unexpected existing file at $dest"

    fi

    stage=$(mktemp -d /root/rasberrypi.XXXXXXXX)

    install -o "$owner" \
            -g "$group" \
            -m "$mode" \
            "$src" "$stage/flag"

    mv -fT "$stage/flag" "$dest"

    rmdir "$stage"

    [[ ! -L "$dest" &&
       $(stat -c '%u:%g:%a' "$dest") == "$owner:$group:$mode" ]] ||
        fail "Incorrect ownership or permissions on $dest"

    cmp -s "$src" "$dest" ||
        fail "Flag contents do not match: $dest"

    stat -c '%n %U %G %a' "$dest"
}

# ============================================================
# 8. Install flags
# ============================================================

echo "[+] Installing flags..."

place_flag "$base/proof.txt" \
    /root/proof.txt 0 0 700

place_flag "$base/local.txt" \
    "$home/local.txt" "$uid" "$gid" 644

echo "[+] Flags installed."

# ============================================================
# 9. Verify flag accessibility
# ============================================================

echo "[+] Verifying flag accessibility..."

# Corrected logic: Verify local accessibility and root inaccessibility
runuser -u "$user" -- test -r "$home/local.txt" ||
    fail "Local flag inaccessible."

runuser -u "$user" -- test ! -r /root/proof.txt ||
    fail "Root flag exposed or verification failed."

echo "[+] Flag permissions verified successfully."

# ============================================================
# 10. Optional SSH configuration
# ============================================================

if (( $# )); then

    echo "[+] Configuring SSH..."

    /usr/sbin/sshd -t ||
        fail "Invalid SSH configuration."

    systemctl enable --now ssh

    systemctl is-active --quiet ssh ||
        fail "SSH service failed."

    echo "[+] SSH enabled and running."

fi

# ============================================================
# 11. Final system verification
# ============================================================

echo
echo "============================================"
echo "          CNIT471 BUILD SUMMARY"
echo "============================================"

echo "Hostname: $(hostname)"
echo "Username: $user"
echo "Operating system: $PRETTY_NAME"
echo "Architecture: $(dpkg --print-architecture)"
echo "IP addresses: $(hostname -I)"

echo
echo "Installed packages:"

dpkg-query -W \
    -f='${Package} ${Version} ${Status}\n' \
    open-vm-tools nftables sudo-ldap

echo
echo "Flag ownership and permissions:"

stat -c '%n %U %G %a' \
    "/root/proof.txt" \
    "$home/local.txt"

echo
echo "Checking package dependencies..."

apt-get check

echo
echo "============================================"
echo "    BASELINE PROVISIONING SUCCESSFUL"
echo "============================================"
echo "Verify network isolation and firewall rules."
