#!/bin/bash
set -e

# 1. 必要なパッケージのインストール
sudo apt-get update
sudo apt-get install -y live-build debootstrap squashfs-tools xorriso isolinux syslinux-efi

# 2. 仮想化グループの事前作成（エラー回避用）
groupadd -f kvm || true
groupadd -f qemu || true

# 3. ライブビルドの設定
lb config \
  --distribution noble \
  --archive-areas "main restricted universe multiverse" \
  --architectures amd64 \
  --linux-flavours "generic-hwe-24.04" \
  --bootappend-live "boot=casper quiet splash" \
  --binary-images iso-hybrid \
  --uefi-secure-boot enable

# 4. パッケージリストの作成
mkdir -p config/package-lists
cat << 'EOF' > config/package-lists/dev-tools.list.chroot
xfce4
xfce4-terminal
lightdm
network-manager-gnome
intel-microcode
linux-firmware
mesa-utils
build-essential
clang
cmake
gdb
git
curl
wget
python3
python3-pip
python3-venv
nodejs
npm
golang-go
rustc
cargo
neovim
tmux
zsh
ripgrep
fd-find
fzf
htop
jq
docker.io
EOF

# 5. フック設定
mkdir -p config/hooks/live
cat << 'EOF' > config/hooks/live/01-setup-dev.hook.chroot
#!/bin/sh
groupadd -f docker
EOF
chmod +x config/hooks/live/01-setup-dev.hook.chroot

# 6. ビルド実行
sudo lb build
