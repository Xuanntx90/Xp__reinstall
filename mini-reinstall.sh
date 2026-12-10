#!/usr/bin/env sh
# Minimalist Reinstall Wrapper for Xuan Nguyen
# Supports: 1. Linux (Ubuntu/Debian), 2. Windows, 3. Clean Rebuild current OS, 4. Custom Image URL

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
        echo "1) Ubuntu 22.04"
        echo "2) Debian 12"
        printf "Choice [1-2]: "
        read -r lchoice
        if [ "$lchoice" = "2" ]; then
            exec bash reinstall.sh debian 12
        else
            exec bash reinstall.sh ubuntu 22.04
        fi
        ;;
    2)
        echo "Installing Windows..."
        exec bash reinstall.sh windows
        ;;
    3)
        echo "Clean rebuilding current OS..."
        # Reinstall current distro using auto detection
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
es.
