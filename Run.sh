#!/bin/sh

ROOTFS_DIR=$(pwd)
export PATH=$PATH:$HOME/.local/usr/bin

max_retries=50
timeout=1

ARCH=$(uname -m)
OS=$(uname -s)

# Detect architecture
case "$ARCH" in
  x86_64) ARCH_ALT=amd64 ;;
  aarch64) ARCH_ALT=arm64 ;;
  i686) ARCH_ALT=i386 ;;   # iSH support
  *)
    echo "Unsupported CPU architecture: $ARCH"
    exit 1
    ;;
esac

# Detect iOS shell
if echo "$OS" | grep -qi "Darwin"; then
  echo "Detected iOS environment (a-Shell / iSH)"
  IOS_ENV=true
else
  IOS_ENV=false
fi

if [ ! -e "$ROOTFS_DIR/.installed" ]; then
  echo "############################################"
  echo "#        Foxytoux Ubuntu Installer         #"
  echo "#        RecodeStudios.Cloud (2024)        #"
  echo "############################################"
  echo ""

  printf "Do you want to install Ubuntu? (YES/no): "
  read install_ubuntu
fi

case $install_ubuntu in
  [yY][eE][sS])
    echo "Downloading Ubuntu rootfs..."

    if command -v wget >/dev/null 2>&1; then
      wget -O /tmp/rootfs.tar.gz \
      "https://cdimage.ubuntu.com/ubuntu-base/releases/20.04/release/ubuntu-base-20.04.4-base-${ARCH_ALT}.tar.gz"
    else
      curl -L \
      "https://cdimage.ubuntu.com/ubuntu-base/releases/20.04/release/ubuntu-base-20.04.4-base-${ARCH_ALT}.tar.gz" \
      -o /tmp/rootfs.tar.gz
    fi

    tar -xpf /tmp/rootfs.tar.gz -C "$ROOTFS_DIR"
    ;;
  *)
    echo "Skipping Ubuntu installation."
    ;;
esac


# Skip proot for iOS shells
if [ "$IOS_ENV" = false ] && [ ! -e "$ROOTFS_DIR/.installed" ]; then

  mkdir -p "$ROOTFS_DIR/usr/local/bin"

  echo "Downloading proot..."

  wget -O "$ROOTFS_DIR/usr/local/bin/proot" \
  "https://raw.githubusercontent.com/foxytouxxx/freeroot/main/proot-${ARCH}"

  chmod 755 "$ROOTFS_DIR/usr/local/bin/proot"
fi


if [ ! -e "$ROOTFS_DIR/.installed" ]; then

  mkdir -p "$ROOTFS_DIR/etc"

  echo "nameserver 1.1.1.1" > "$ROOTFS_DIR/etc/resolv.conf"
  echo "nameserver 1.0.0.1" >> "$ROOTFS_DIR/etc/resolv.conf"

  rm -f /tmp/rootfs.tar.gz

  touch "$ROOTFS_DIR/.installed"
fi


CYAN='\033[0;36m'
WHITE='\033[0;37m'
RESET='\033[0m'

clear

echo "${WHITE}____________________________________________${RESET}"
echo ""
echo "${CYAN}        -----> Mission Completed! <-----${RESET}"
echo ""


# Start container only if proot exists
if [ -f "$ROOTFS_DIR/usr/local/bin/proot" ]; then

  "$ROOTFS_DIR/usr/local/bin/proot" \
    --rootfs="$ROOTFS_DIR" \
    -0 -w "/root" \
    -b /dev -b /sys -b /proc -b /etc/resolv.conf \
    --kill-on-exit

else
  echo "proot not available on this environment."
fi
