#!/bin/bash
set -euo pipefail
trap 'echo -e "\n❌ Update failed at line $LINENO. See the messages above."' ERR

# Ensure the script is run with sudo privileges
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run this script with sudo: sudo $0"
    exit 1
fi

echo "=========================================="
echo "🚀 Starting Ubuntu System Update Routine"
echo "=========================================="

echo -e "\n🔄 1/6: Fetching latest package lists..."
apt-get update

# Includes everything 'upgrade' does, plus dependency and kernel changes
echo -e "\n📦 2/6: Upgrading installed packages..."
apt-get dist-upgrade -y

if ! command -v snap &> /dev/null; then
    echo -e "\n⏭️ 3/6: Snap not installed, skipping..."
else
    echo -e "\n⚡ 3/6: Updating Snap packages..."
    snap refresh
fi

echo -e "\n🧹 4/6: Removing obsolete packages (autoremove)..."
apt-get autoremove -y

echo -e "\n🧽 5/6: Cleaning up package download cache..."
apt-get clean

# Tells the virtual disk which blocks are free
echo -e "\n💾 6/6: Trimming filesystems..."
fstrim -av || echo "⚠️  Trim failed or is unsupported, continuing."

echo -e "\n=========================================="
echo "✅ Ubuntu update routine complete!"
echo "=========================================="

if [ -f /var/run/reboot-required ]; then
    echo "⚠️  A reboot is required to finish applying some updates."
    choice=""
    read -r -p "Would you like to reboot now? (y/N): " choice || true
    if [[ "$choice" =~ ^[Yy]$ ]]; then
        echo "🔄 Rebooting system..."
        reboot
    fi
fi
