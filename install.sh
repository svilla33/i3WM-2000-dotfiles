#!/bin/bash

# ============================================
# Dotfiles Installer - Windows 2000 Theme
# For Arch Linux
# ============================================

set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

backup_file() {
    local file="$1"
    if [ -f "$file" ] || [ -d "$file" ]; then
        mkdir -p "$BACKUP_DIR"
        local backup_name="$BACKUP_DIR/$(basename "$file")"
        warn "Backing up existing $file -> $backup_name"
        mv "$file" "$backup_name"
    fi
}

# ============================================
# 1. Install packages
# ============================================
install_packages() {
    info "Installing required packages..."

    # Core packages
    CORE_PACKAGES=(
        "i3-wm"
        "i3blocks"
        "i3lock"
        "dunst"
        "alacritty"
        "micro"
        "feh"
        "maim"
        "xclip"
        "brightnessctl"
        "network-manager-applet"
        "blueman"
        "pcmanfm"
        "dex"
        "fastfetch"
        "ttf-font"
    )

    # AUR packages
    AUR_PACKAGES=()

    # Check for AUR helper
    AUR_HELPER=""
    if command -v yay &>/dev/null; then
        AUR_HELPER="yay"
    elif command -v paru &>/dev/null; then
        AUR_HELPER="paru"
    fi

    # Install core packages with pacman
    sudo pacman -S --needed --noconfirm "${CORE_PACKAGES[@]}" || {
        warn "Some packages may have failed. Continuing..."
    }

    # Install AUR packages if helper available
    if [ -n "$AUR_HELPER" ] && [ ${#AUR_PACKAGES[@]} -gt 0 ]; then
        info "Installing AUR packages with $AUR_HELPER..."
        $AUR_HELPER -S --needed --noconfirm "${AUR_PACKAGES[@]}" || {
            warn "Some AUR packages may have failed. Continuing..."
        }
    fi

    info "Package installation complete."
}

# ============================================
# 2. Install fonts
# ============================================
install_fonts() {
    info "Installing fonts..."

    FONT_DIR="$HOME/.local/share/fonts"
    mkdir -p "$FONT_DIR"

    # Copy BigBlueTermPlus Nerd Font Mono
    if [ -f "$DOTFILES_DIR/fonts/BigBlueTermPlusNerdFontMono-Regular.ttf" ]; then
        cp "$DOTFILES_DIR/fonts/BigBlueTermPlusNerdFontMono-Regular.ttf" "$FONT_DIR/"
        info "Installed BigBlueTermPlus Nerd Font Mono"
    else
        warn "BigBlueTermPlusNerdFontMono-Regular.ttf not found in fonts/"
    fi

    # Refresh font cache
    info "Refreshing font cache..."
    fc-cache -fv "$FONT_DIR"

    info "Font installation complete."
}

# ============================================
# 3. Copy dotfiles
# ============================================
copy_dotfiles() {
    info "Copying dotfiles to ~/.config/..."

    # Create config directories
    CONFIGS=(
        "i3"
        "i3blocks"
        "alacritty"
        "micro"
        "dunst"
        "fastfetch"
    )

    for config in "${CONFIGS[@]}"; do
        mkdir -p "$HOME/.config/$config"
    done

    # i3
    backup_file "$HOME/.config/i3/config"
    cp "$DOTFILES_DIR/i3/config" "$HOME/.config/i3/config"
    cp "$DOTFILES_DIR/i3/screenshot.sh" "$HOME/.config/i3/screenshot.sh"
    cp "$DOTFILES_DIR/i3/win20.png" "$HOME/.config/i3/win20.png"
    chmod +x "$HOME/.config/i3/screenshot.sh"

    # i3blocks
    backup_file "$HOME/.config/i3blocks/config"
    cp "$DOTFILES_DIR/i3blocks/config" "$HOME/.config/i3blocks/config"
    cp -r "$DOTFILES_DIR/i3blocks/scripts" "$HOME/.config/i3blocks/"
    chmod +x "$HOME/.config/i3blocks/scripts/"*

    # Alacritty
    backup_file "$HOME/.config/alacritty/alacritty.toml"
    cp "$DOTFILES_DIR/alacritty/alacritty.toml" "$HOME/.config/alacritty/alacritty.toml"

    # Micro
    backup_file "$HOME/.config/micro/settings.json"
    cp "$DOTFILES_DIR/micro/settings.json" "$HOME/.config/micro/settings.json"
    cp "$DOTFILES_DIR/micro/bindings.json" "$HOME/.config/micro/bindings.json"

    # Dunst
    backup_file "$HOME/.config/dunst/dunstrc"
    cp "$DOTFILES_DIR/dunst/dunstrc" "$HOME/.config/dunst/dunstrc"

    # Fastfetch
    backup_file "$HOME/.config/fastfetch/config.jsonc"
    cp "$DOTFILES_DIR/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"

    info "Dotfiles copied successfully."
}

# ============================================
# 4. Setup wallpaper
# ============================================
setup_wallpaper() {
    info "Setting up wallpaper..."

    WALLPAPER="$HOME/.config/i3/win20.png"
    if [ -f "$WALLPAPER" ]; then
        # Kill existing feh processes
        pkill feh 2>/dev/null || true

        # Set wallpaper
        feh --bg-fill "$WALLPAPER"
        info "Wallpaper set to $WALLPAPER"

        # Add feh to i3 autostart if not present
        if ! grep -q "feh" "$HOME/.config/i3/config"; then
            info "Adding feh wallpaper to i3 config..."
            echo "exec --no-startup-id feh --bg-fill ~/.config/i3/win20.png" >> "$HOME/.config/i3/config"
        fi
    else
        warn "Wallpaper not found at $WALLPAPER"
    fi
}

# ============================================
# 5. Setup dunst autostart
# ============================================
setup_dunst_autostart() {
    info "Adding dunst to i3 autostart..."

    if ! grep -q "dunst" "$HOME/.config/i3/config"; then
        sed -i '/# AUTOSTART/a exec --no-startup-id dunst' "$HOME/.config/i3/config"
        info "dunst added to autostart"
    else
        info "dunst already in i3 config"
    fi
}

# ============================================
# Main
# ============================================
main() {
    echo "============================================"
    echo "  Dotfiles Installer - Windows 2000 Theme"
    echo "============================================"
    echo ""

    # Check if running on Arch Linux
    if [ ! -f /etc/arch-release ]; then
        error "This script is designed for Arch Linux only."
    fi

    # Check if not root
    if [ "$EUID" -eq 0 ]; then
        error "Do not run this script as root."
    fi

    install_packages
    install_fonts
    copy_dotfiles
    setup_wallpaper
    setup_dunst_autostart

    echo ""
    info "============================================"
    info "Installation complete!"
    info "============================================"
    info ""
    info "Please restart i3 (Mod+Shift+r) or logout/login."
    info "Dunst will start automatically with i3."
    info ""
    info "If fonts don't appear, run: fc-cache -fv"
    info ""
}

main "$@"
