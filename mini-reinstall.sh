#!/usr/bin/env bash
# mini-reinstall.sh — menu rút gọn cho reinstall.sh (bin456789/reinstall)
# Repo: Xuanntx90/Xp__reinstall | Dùng: sudo bash mini-reinstall.sh
#
# CẢNH BÁO: mọi lựa chọn đều XOÁ TOÀN BỘ Ổ ĐĨA. Snapshot trước khi chạy.

set -u

WORKDIR=/tmp/mini-reinstall
REPO_RAW=https://raw.githubusercontent.com/Xuanntx90/Xp__reinstall/main

c_red=$'\033[31m'; c_grn=$'\033[32m'; c_yel=$'\033[33m'; c_bld=$'\033[1m'; c_rst=$'\033[0m'

die() { echo "${c_red}Lỗi: $*${c_rst}" >&2; exit 1; }
info() { echo "${c_grn}$*${c_rst}"; }
warn() { echo "${c_yel}$*${c_rst}"; }

[ "$(id -u)" = 0 ] || die "Cần chạy bằng root: sudo bash $0"

mkdir -p "$WORKDIR" || die "Không tạo được $WORKDIR"
cd "$WORKDIR" || die "Không vào được $WORKDIR"

if [ ! -s reinstall.sh ]; then
    info "Đang tải reinstall.sh ..."
    curl -fsSL -o reinstall.sh "$REPO_RAW/reinstall.sh" \
        || wget -qO reinstall.sh "$REPO_RAW/reinstall.sh" \
        || die "Không tải được reinstall.sh (kiểm tra mạng)"
fi
chmod +x reinstall.sh
bash -n reinstall.sh || die "reinstall.sh tải về bị lỗi cú pháp"

run() { exec bash ./reinstall.sh "$@"; }

confirm() {
    local what="$1"
    echo
    warn "SẮP XOÁ TOÀN BỘ Ổ ĐĨA để cài: $what"
    printf "Gõ 'yes' để tiếp tục: "
    read -r a
    [ "$a" = yes ] || { echo "Đã huỷ."; exit 0; }
}

# auto-detect firmware: "uefi" hoặc "bios"
detect_boot() { [ -d /sys/firmware/efi ] && echo uefi || echo bios; }

# menu in ra stderr để không bị command substitution bắt
ask_boot() {
    local det def label
    det=$(detect_boot)
    if [ "$det" = uefi ]; then def=1; label="UEFI"; else def=2; label="Legacy BIOS"; fi
    {
        echo "  Phát hiện firmware hiện tại: ${c_bld}$label${c_rst} (kiểm tra /sys/firmware/efi)"
        echo "  1) UEFI"
        echo "  2) Legacy BIOS"
        printf "  Chọn [1-2, Enter=$def = giữ nguyên]: "
    } >&2
    read -r b
    b=${b:-$def}
    if [ "$b" = 1 ]; then echo "_uefi"; else echo ""; fi
}

echo "=============================================="
echo "   ${c_bld}Mini Reinstall${c_rst}  (Ubuntu/Debian/Windows/DD image)"
echo "=============================================="
echo "1) Linux  — Ubuntu / Debian"
echo "2) Windows — ISO chính hãng (2012 R2 → 2025, EN)"
echo "3) Windows — DD/ghost image (VHD có sẵn, nhanh)"
echo "4) Rebuild sạch chính OS đang chạy"
echo "5) Custom ISO URL"
echo "6) Custom DD image URL (.gz/.xz/.zst/raw)"
echo "q) Thoát"
echo "----------------------------------------------"
printf "Chọn [1-6]: "
read -r choice

case "$choice" in
1)
    echo "Ubuntu / Debian:"
    echo "  1) Ubuntu 24.04 LTS      4) Debian 12 Bookworm"
    echo "  2) Ubuntu 22.04 LTS      5) Debian 11 Bullseye"
    echo "  3) Ubuntu 20.04 LTS      6) Ubuntu 26.04 LTS"
    printf "Chọn [1-6]: "
    read -r l
    case "$l" in
        1) os="Ubuntu 24.04"; args=(ubuntu 24.04) ;;
        2) os="Ubuntu 22.04"; args=(ubuntu 22.04) ;;
        3) os="Ubuntu 20.04"; args=(ubuntu 20.04) ;;
        4) os="Debian 12";    args=(debian 12) ;;
        5) os="Debian 11";    args=(debian 11) ;;
        6) os="Ubuntu 26.04"; args=(ubuntu 26.04) ;;
        *) die "Lựa chọn không hợp lệ" ;;
    esac
    confirm "$os"
    run "${args[@]}"
    ;;
2)
    echo "Windows Server / LTSC (English):"
    echo "  1) Server 2012 R2 Standard    5) Server 2025 Standard"
    echo "  2) Server 2016 Standard       6) Windows 10 Enterprise LTSC 2021"
    echo "  3) Server 2019 Standard       7) Windows 11 Enterprise LTSC 2024"
    echo "  4) Server 2022 Standard       8) Nhập tên bản khác (vd Datacenter)"
    printf "Chọn [1-8]: "
    read -r w
    case "$w" in
        1) name="Windows Server 2012 R2 ServerStandard" ;;
        2) name="Windows Server 2016 ServerStandard" ;;
        3) name="Windows Server 2019 ServerStandard" ;;
        4) name="Windows Server 2022 ServerStandard" ;;
        5) name="Windows Server 2025 ServerStandard" ;;
        6) name="Windows 10 Enterprise LTSC 2021" ;;
        7) name="Windows 11 Enterprise LTSC 2024" ;;
        8) printf "Nhập image name: "; read -r name ;;
        *) die "Lựa chọn không hợp lệ" ;;
    esac
    [ -n "$name" ] || die "Thiếu image name"
    printf "Username [Administrator]: "; read -r wu; wu=${wu:-Administrator}
    printf "Password (Enter = ngẫu nhiên): "; read -rs wp; echo
    confirm "$name"
    pargs=(--image-name "$name" --lang en-us)
    [ -n "$wu" ] && pargs+=(--username "$wu")
    [ -n "${wp:-}" ] && pargs+=(--password "$wp")
    run windows "${pargs[@]}"
    ;;
3)
    echo "DD/ghost image Windows (nguồn: dl.lamp.sh — tác giả teddysun)"
    echo "  1) Server 2012 R2    5) Server 2025"
    echo "  2) Server 2016       6) Windows 10 LTSC"
    echo "  3) Server 2019       7) Windows 11 LTSC"
    echo "  4) Server 2022"
    printf "Chọn [1-7]: "
    read -r d
    case "$d" in
        1) leg=en_win2012r2;            uef=en_win2012r2_uefi ;;
        2) leg=en_win2016;              uef=en_win2016_uefi ;;
        3) leg=en_win2019;              uef=en_win2019_uefi ;;
        4) leg=en-us_win2022;           uef=en-us_win2022_uefi ;;
        5) leg=en-us_win2025;           uef=en-us_win2025_uefi ;;
        6) leg=en-us_windows10_ltsc;    uef=en-us_win10_ltsc_uefi ;;
        7) leg=en-us_win11_ltsc;        uef=en-us_win11_ltsc_uefi ;;
        *) die "Lựa chọn không hợp lệ" ;;
    esac
    if [ "$(ask_boot)" = "_uefi" ]; then
        url="https://dl.lamp.sh/vhd/${uef}.xz"
    else
        url="https://dl.lamp.sh/vhd/${leg}.xz"
    fi
    echo
    warn "Mật khẩu mặc định của image: Administrator / Teddysun.com — đổi ngay sau khi vào RDP."
    confirm "$(basename "$url")"
    run dd --img "$url"
    ;;
4)
    [ -r /etc/os-release ] || die "Không đọc được /etc/os-release"
    . /etc/os-release
    distro=${ID:-}; ver=${VERSION_ID:-}
    case "$distro" in
        ubuntu) [ -n "$ver" ] || die "Không xác định được version Ubuntu" ;;
        debian) ver=${ver%%.*}; [ -n "$ver" ] || die "Không xác định được version Debian" ;;
        *) die "Chỉ hỗ trợ rebuild Ubuntu/Debian (đang là: ${distro:-unknown})" ;;
    esac
    info "Phát hiện: $distro $ver — sẽ cài lại sạch đúng bản này."
    warn "Cấu hình cũ KHÔNG được giữ; sẽ hỏi username/password mới."
    confirm "$distro $ver"
    run "$distro" "$ver"
    ;;
5)
    printf "Nhập link ISO (.iso): "
    read -r isourl
    [[ "$isourl" =~ ^https?:// ]] || die "Link không hợp lệ"
    echo "Image name (vd: Windows Server 2016 ServerStandard)"
    printf "Image name: "
    read -r iname
    [ -n "$iname" ] || die "Thiếu image name"
    printf "Ngôn ngữ [en-us]: "; read -r ilang; ilang=${ilang:-en-us}
    confirm "ISO $isourl"
    run windows --image-name "$iname" --lang "$ilang" --iso "$isourl"
    ;;
6)
    printf "Nhập link DD image (.gz/.xz/.zst/raw): "
    read -r ddurl
    [[ "$ddurl" =~ ^https?:// ]] || die "Link không hợp lệ"
    confirm "DD $ddurl"
    run dd --img "$ddurl"
    ;;
q|Q) exit 0 ;;
*) die "Lựa chọn không hợp lệ" ;;
esac
