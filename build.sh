#!/usr/bin/env bash
set -euo pipefail
fail() { printf '%s\n' "$*" >&2; exit 1; }
(( EUID == 0 )) || fail "Run as root inside the Debian VM."
source /etc/os-release
[[ ${ID:-} == debian && ${VERSION_ID:-} == 13 ]] || fail "Debian 13 required."
[[ -d /run/systemd/system ]] || fail "Boot the VM with systemd first."
[[ $# == 0 || ( $# == 1 && $1 == --enable-ssh ) ]] || fail "Usage: bash build.sh [--enable-ssh]"
base=$(cd -- "$(dirname -- "$0")" && pwd -P)
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
user=rasberrypi
home=/home/rasberrypi
[[ $(getent passwd "$user" | cut -d: -f6) == "$home" && -d $home && ! -L $home ]] || fail "Expected lowprivuser with home $home."
uid=$(id -u "$user")
gid=$(id -g "$user")
[[ $uid != 0 && $gid != 0 && $(stat -c %u "$home") == "$uid" ]] || fail "Check lab account ownership."
for flag in "$base/local.txt" "$base/proof.txt"; do
    [[ -f $flag && ! -L $flag && $(wc -c < "$flag") == 33 ]] && grep -Eq '^[0-9a-f]{32}$' "$flag" || fail "Invalid flag file $flag"
done
cmp -s "$base/local.txt" "$base/proof.txt" && fail "Flags must differ."
runuser -u "$user" -- test -r "$base/proof.txt" && fail "Keep the build directory under /root."
packages=(open-vm-tools nftables)
packages=(open-vm-tools nftables sudo)
if (( $# )); then
    packages+=(openssh-server)
fi
export DEBIAN_FRONTEND=noninteractive
apt-get -o APT::Update::Error-Mode=any update
apt-get install --no-remove -y "${packages[@]}"
dpkg-query -W -f='sudo package ${Version} ${Status}\n' sudo
/usr/bin/sudo -V
/usr/sbin/visudo -c
/usr/bin/sudo -n -u "$user" -- /usr/bin/id -u | grep -Fxq "$uid" || fail "sudo identity test failed."

place_flag() {
    local src=$1 dest=$2 owner=$3 group=$4 mode=$5
    if [[ -e $dest || -L $dest ]]; then
        [[ -f $dest && ! -L $dest ]] && cmp -s "$src" "$dest" || fail "Unexpected existing file at $dest"
    fi
    local stage
    stage=$(mktemp -d /root/rasberrypi.XXXXXXXX)
    install -o "$owner" -g "$group" -m "$mode" "$src" "$stage/flag"
    mv -fT "$stage/flag" "$dest"
    rmdir "$stage"
    [[ ! -L $dest && $(stat -c '%u:%g:%a' "$dest") == "$owner:$group:$mode" ]] || fail "Wrong permissions on $dest"
    cmp "$src" "$dest"
    stat -c '%n %U %G %a' "$dest"
}
place_flag "$base/proof.txt" /root/proof.txt 0 0 700
place_flag "$base/local.txt" "$home/local.txt" "$uid" "$gid" 644
/usr/bin/sudo -n -u "$user" -- test -r "$home/local.txt" \
    || fail "Local flag inaccessible."

/usr/bin/sudo -n -u "$user" -- test ! -r /root/proof.txt \
    || fail "Root flag exposed or verification failed."

echo "Flag permissions verified successfully."
hostnamectl set-hostname rasberrypi
if (( $# )); then
    ssh-keygen -A
    systemctl enable --now ssh
    /usr/sbin/sshd -t
    systemctl is-active --quiet ssh
fi
dpkg-query -W -f='${Package} ${Version} ${Status}\n' "${packages[@]}"
printf 'Baseline complete. Check hostname resolution, network isolation and firewall rules.\n'
