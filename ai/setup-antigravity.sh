#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AGY_CONFIG_DIR="$HOME/.gemini/antigravity-cli"
BIN_DIR="$HOME/.local/bin"

echo "========================================================"
echo "    Google Antigravity CLI (agy) Fresh Installation    "
echo "========================================================"

# 1. Periksa dependensi sistem
echo "==> Memeriksa dependensi sistem..."
for cmd in curl bash; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "❌ Error: Dependensi '$cmd' belum terinstal. Silakan instal terlebih dahulu." >&2
    exit 1
  fi
done
echo "  ✅ Dependensi dasar (curl, bash) terpenuhi."

# 2. Pastikan direktori target bin ada
mkdir -p "$BIN_DIR"

# 3. Instalasi bersih dari awal melalui skrip resmi Antigravity
echo ""
echo "==> Mengunduh dan menginstal Antigravity CLI dari awal..."
OFFICIAL_INSTALLER_URL="https://antigravity.google/cli/install.sh"

if curl -fsSL "$OFFICIAL_INSTALLER_URL" | bash; then
  echo "  ✅ Installer resmi Antigravity CLI berhasil dieksekusi."
else
  echo "  ❌ Gagal mengunduh atau menjalankan installer Antigravity CLI." >&2
  exit 1
fi

# 4. Pastikan path bin tersedia dalam sesi ini
export PATH="$BIN_DIR:$PATH"

# 5. Konfigurasi integrasi shell dan environment
echo ""
echo "==> Mengonfigurasi environment dan shell..."
if command -v agy >/dev/null 2>&1; then
  agy install --dir "$BIN_DIR" || agy install || true
elif [ -x "$BIN_DIR/agy" ]; then
  "$BIN_DIR/agy" install --dir "$BIN_DIR" || "$BIN_DIR/agy" install || true
fi

# 6. Inisialisasi Direktori dan Konfigurasi Awal (~/.gemini/antigravity-cli/settings.json)
echo ""
echo "==> Menyiapkan konfigurasi awal di $AGY_CONFIG_DIR..."
mkdir -p "$AGY_CONFIG_DIR"

SETTINGS_FILE="$AGY_CONFIG_DIR/settings.json"
if [ ! -f "$SETTINGS_FILE" ]; then
  if [ -f "$SCRIPT_DIR/antigravity-settings.json.example" ]; then
    echo "  -> Membuat konfigurasi awal: $SETTINGS_FILE"
    cp "$SCRIPT_DIR/antigravity-settings.json.example" "$SETTINGS_FILE"
  fi
else
  echo "  -> File konfigurasi $SETTINGS_FILE sudah ada."
fi

# 7. Verifikasi Instalasi
echo ""
echo "==> Memverifikasi hasil instalasi..."
if [ -x "$BIN_DIR/agy" ] || command -v agy >/dev/null 2>&1; then
  INSTALLED_VERSION="$("$BIN_DIR/agy" --version 2>/dev/null || agy --version 2>/dev/null || echo "terpasang")"
  echo "  ✅ Antigravity CLI berhasil terinstal (versi: $INSTALLED_VERSION) di $BIN_DIR/agy"
else
  echo "  ⚠️  Binary agy belum terdeteksi di $BIN_DIR. Silakan periksa log instalasi di atas."
fi

# 8. Ringkasan & Instruksi Penggunaan
echo ""
echo "========================================================"
echo "    Instalasi Antigravity CLI Selesai!                 "
echo "========================================================"
echo "Langkah selanjutnya:"
echo "1. Muat ulang konfigurasi shell Anda:"
echo "     source ~/.bashrc   # (atau source ~/.zshrc)"
echo ""
echo "2. Jalankan Antigravity CLI untuk memulai sesi interaktif:"
echo "     agy"
echo ""
echo "3. Informasi & Bantuan:"
echo "     - File konfigurasi : $SETTINGS_FILE"
echo "     - CLI Help         : agy --help"
echo "     - Dalam sesi CLI   : ketik /help"
echo "========================================================"
