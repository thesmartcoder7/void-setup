
#!/usr/bin/env bash
#
# Void Linux - Unicode Fonts & Emoji Setup
#
# Installs Noto fonts, CJK fonts, emoji fonts and
# configures language-aware font fallback through Fontconfig.
#
# Supported scripts include:
# Latin, Chinese, Japanese, Korean, Arabic, Hebrew,
# Devanagari, Bengali, Thai, Greek and Cyrillic.
#
# Usage:
#   chmod +x setup-void-fonts.sh
#   ./setup-void-fonts.sh
#

set -Eeuo pipefail

# --------------------------------------------------
# Configuration
# --------------------------------------------------

CONFIG_DIR="${HOME}/.config/fontconfig"
CONFIG_FILE="${CONFIG_DIR}/fonts.conf"

PACKAGES=(
    fontconfig
    noto-fonts-ttf
    noto-fonts-ttf-extra
    noto-fonts-ttf-variable
    noto-fonts-cjk
    noto-fonts-emoji
    dejavu-fonts-ttf
)

# --------------------------------------------------
# Helpers
# --------------------------------------------------

info() {
    printf '\033[1;34m[INFO]\033[0m %s\n' "$1"
}

success() {
    printf '\033[1;32m[OK]\033[0m %s\n' "$1"
}

warning() {
    printf '\033[1;33m[WARN]\033[0m %s\n' "$1"
}

error() {
    printf '\033[1;31m[ERROR]\033[0m %s\n' "$1"
}

# --------------------------------------------------
# Preflight checks
# --------------------------------------------------

if [[ "${EUID}" -eq 0 ]]; then
    error "Do not run this script as root."
    error "Run it as your normal user. It uses sudo when necessary."
    exit 1
fi

if [[ ! -f /etc/os-release ]] ||
   ! grep -qi 'void' /etc/os-release; then
    error "This script is intended for Void Linux."
    exit 1
fi

if ! command -v xbps-install >/dev/null 2>&1; then
    error "xbps-install was not found."
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    error "sudo is required to install system packages."
    exit 1
fi

# --------------------------------------------------
# Install fonts
# --------------------------------------------------

info "Installing Unicode fonts and emoji packages..."

sudo xbps-install -S -y "${PACKAGES[@]}"

success "Font packages installed."

# --------------------------------------------------
# Prepare Fontconfig configuration
# --------------------------------------------------

info "Preparing Fontconfig configuration..."

mkdir -p "$CONFIG_DIR"

# Preserve an existing configuration.
if [[ -f "$CONFIG_FILE" ]]; then
    BACKUP="${CONFIG_FILE}.backup.$(date +%Y%m%d-%H%M%S)"

    cp -a "$CONFIG_FILE" "$BACKUP"

    success "Previous configuration backed up:"
    printf '       %s\n' "$BACKUP"
fi

TEMP_FILE="$(mktemp "${CONFIG_DIR}/fonts.conf.XXXXXX")"

trap 'rm -f "${TEMP_FILE:-}"' EXIT

# --------------------------------------------------
# Generate Fontconfig configuration
# --------------------------------------------------

cat > "$TEMP_FILE" <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">

<fontconfig>

    <!-- ========================================= -->
    <!-- Chinese: Simplified                       -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-cn</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK SC</string>
        </edit>
    </match>

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-sg</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK SC</string>
        </edit>
    </match>

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-hans</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK SC</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Chinese: Traditional                      -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-tw</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK TC</string>
        </edit>
    </match>

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-hk</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK TC</string>
        </edit>
    </match>

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-mo</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK TC</string>
        </edit>
    </match>

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>zh-hant</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK TC</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Japanese                                  -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>ja</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK JP</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Korean                                    -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>ko</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans CJK KR</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Arabic                                    -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>ar</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans Arabic</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Hebrew                                    -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>he</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans Hebrew</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Hindi / Devanagari                        -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>hi</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans Devanagari</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Bengali                                   -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>bn</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans Bengali</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Thai                                      -->
    <!-- ========================================= -->

    <match target="pattern">
        <test name="lang" compare="contains">
            <string>th</string>
        </test>
        <edit name="family" mode="prepend" binding="strong">
            <string>Noto Sans Thai</string>
        </edit>
    </match>

    <!-- ========================================= -->
    <!-- Emoji                                     -->
    <!-- ========================================= -->

    <alias>
        <family>emoji</family>
        <prefer>
            <family>Noto Color Emoji</family>
        </prefer>
    </alias>

</fontconfig>
EOF

# Install configuration atomically.
mv "$TEMP_FILE" "$CONFIG_FILE"
TEMP_FILE=""

success "Fontconfig configuration installed."

# --------------------------------------------------
# Rebuild font cache
# --------------------------------------------------

info "Rebuilding font caches..."

fc-cache -f

success "Font cache rebuilt."

# --------------------------------------------------
# Verify configuration
# --------------------------------------------------

info "Checking Fontconfig configuration..."

if ! fc-conflist >/dev/null 2>&1; then
    error "Fontconfig reported a configuration error."
    exit 1
fi

success "Fontconfig configuration is valid."

# --------------------------------------------------
# Verify language fallback
# --------------------------------------------------

info "Checking font fallback..."

check_font() {
    local language="$1"
    local expected="$2"
    local result

    result="$(fc-match -f '%{family}' "sans-serif:lang=${language}")"

    if [[ "$result" == *"$expected"* ]]; then
        success "${language}: ${result}"
    else
        warning "${language}: Expected ${expected}, got ${result}"
    fi
}

check_font "zh-cn" "Noto Sans CJK SC"
check_font "zh-tw" "Noto Sans CJK TC"
check_font "ja"    "Noto Sans CJK JP"
check_font "ko"    "Noto Sans CJK KR"
check_font "ar"    "Noto Sans Arabic"
check_font "he"    "Noto Sans Hebrew"
check_font "hi"    "Noto Sans Devanagari"
check_font "bn"    "Noto Sans Bengali"
check_font "th"    "Noto Sans Thai"

EMOJI="$(fc-match -f '%{family}' emoji)"

if [[ "$EMOJI" == *"Noto Color Emoji"* ]]; then
    success "Emoji: ${EMOJI}"
else
    warning "Emoji font selection: ${EMOJI}"
fi

# --------------------------------------------------
# Finished
# --------------------------------------------------

echo
echo "=============================================="
echo " Void Linux Unicode Font Setup Complete"
echo "=============================================="
echo
echo "Installed:"
echo "  - Noto Sans / Serif"
echo "  - Noto CJK"
echo "  - Noto Color Emoji"
echo "  - DejaVu fallback"
echo
echo "Configured:"
echo "  - Chinese (Simplified / Traditional)"
echo "  - Japanese"
echo "  - Korean"
echo "  - Arabic"
echo "  - Hebrew"
echo "  - Hindi"
echo "  - Bengali"
echo "  - Thai"
echo
echo "Configuration:"
echo "  ${CONFIG_FILE}"
echo
echo "Next steps:"
echo "  1. Completely restart your browser."
echo "  2. Restart applications using the old font cache."
echo "  3. Test multilingual text and emoji rendering."
echo
echo "Your terminal font configuration has not been changed."
echo

