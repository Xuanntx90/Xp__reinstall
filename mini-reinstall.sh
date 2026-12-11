#!/usr/bin/env sh
# Minimalist Reinstall Wrapper for Xuan Nguyen
# Supports: 1. Linux (Ubuntu/Debian), 2. Windows, 3. Clean Rebuild current OS, 4. Custom Image URL

# Always work from a fixed directory so reinstall.sh is found regardless of cwd/sudo
WORKDIR=/tmp/mini-reinstall
mkdir -p "$WORKDIR"
cd "$WORKDIR" || exit 1

if [ ! -s reinstall.sh ]; then
    echo "Downloading reinstall.sh core script..."
    curl -fsSL -o reinstall.sh https://raw.githubusercontent.com/Xuanntx90/Xp__reinstall/main/reinstall.sh \
        || wget -qO reinstall.sh https://raw.githubusercontent.com/Xuanntx90/Xp__reinstall/main/reinstall.sh
fi
chmod +x reinstall.sh

echo "=========================================="
echo "   Mini VPS Reinstall Tool (Xuan Edition)"
echo "=========================================="
echo "1) Install Linux (Ubuntu / Debian)"
echo "2) Install Windows"
echo "3) Clean Rebuild (Reinstall current OS clean)"
echo "4) Custom Image URL (DD image)"
echo "------------------------------------------"
printf "Select option [1-4]: "
read -r choice

case "$choice" in
    1)
        echo "Select Linux distribution:"
        echo "1) Ubuntu 24.04 LTS"
        echo "2) Ubuntu 22.04 LTS"
        echo "3) Ubuntu 20.04 LTS"
        echo "4) Debian 12 (Bookworm)"
        echo "5) Debian 11 (Bullseye)"
        printf "Choice [1-5]: "
        read -r lchoice
        case "$lchoice" in
            1) exec bash reinstall.sh ubuntu 24.04 ;;
            2) exec bash reinstall.sh ubuntu 22.04 ;;
            3) exec bash reinstall.sh ubuntu 20.04 ;;
            4) exec bash reinstall.sh debian 12 ;;
            5) exec bash reinstall.sh debian 11 ;;
            *) echo "Invalid option!"; exit 1 ;;
        esac
        ;;
    2)
        echo "Select Windows version (English):"
        echo "1) Windows 11 Pro (Latest)"
        echo "2) Windows 10 Enterprise LTSC 2021"
        echo "3) Windows Server 2022 Datacenter"
        echo "4) Windows Server 2019 Datacenter"
        printf "Choice [1-4]: "
        read -r wchoice
        case "$wchoice" in
            1) exec bash reinstall.sh windows --windows-ver 11 ;;
            2) exec bash reinstall.sh windows --windows-ver 10ltsc ;;
            3) exec bash reinstall.sh windows --windows-ver 2022 ;;
            4) exec bash reinstall.sh windows --windows-ver 2019 ;;
            *) echo "Invalid option!"; exit 1 ;;
        esac
        ;;
    3)
        echo "Clean rebuilding current OS..."
        exec bash reinstall.sh
        ;;
    4)
        printf "Enter custom image/URL: "
        read -r imgurl
        if [ -n "$imgurl" ]; then
            exec bash reinstall.sh --image "$imgurl"
        else
            echo "Invalid URL!"
            exit 1
        fi
        ;;
    *)
        echo "Invalid option!"
        exit 1
        ;;
esac
