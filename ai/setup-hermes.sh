#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HERMES_DIR="$HOME/.hermes"

echo "========================================================"
echo "    Hermes Agent (Nous Research) Setup & Installer     "
echo "========================================================"

# 1. Periksa dependensi sistem
echo "==> Memeriksa dependensi sistem..."

missing_deps=()
for cmd in curl git; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    missing_deps+=("$cmd")
  fi
done

if [ ${#missing_deps[@]} -gt 0 ]; then
  echo "❌ Error: Dependensi berikut belum terinstal: ${missing_deps[*]}" >&2
  echo "   Silakan instal melalui package manager (misal: zypper/apt/dnf/pacman)." >&2
  exit 1
fi

echo "  ✅ curl dan git terdeteksi."

# Periksa Python3
if command -v python3 >/dev/null 2>&1; then
  python_ver="$(python3 --version 2>&1)"
  echo "  ✅ $python_ver terdeteksi."
else
  echo "  ⚠️  Peringatan: python3 belum terdeteksi. Script installer resmi akan mencoba menginstal python/uv."
fi

# 2. Instalasi Hermes Agent via Skrip Resmi Nous Research
echo ""
echo "==> Menjalankan installer resmi Hermes Agent..."
OFFICIAL_INSTALLER_URL="https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh"

if curl -fsSL "$OFFICIAL_INSTALLER_URL" | bash; then
  echo "  ✅ Instalasi Hermes Agent CLI berhasil."
else
  echo "  ❌ Gagal menjalankan installer resmi. Periksa koneksi internet Anda." >&2
  exit 1
fi

# 3. Konfigurasi Awal (~/.hermes)
echo ""
echo "==> Menyiapkan direktori konfigurasi di $HERMES_DIR..."
mkdir -p "$HERMES_DIR"

# Buat config.yaml dari template jika belum ada
CONFIG_FILE="$HERMES_DIR/config.yaml"
if [ ! -f "$CONFIG_FILE" ]; then
  echo "  -> Membuat konfigurasi awal: $CONFIG_FILE"
  cp "$SCRIPT_DIR/config.yaml.example" "$CONFIG_FILE"
else
  echo "  -> File $CONFIG_FILE sudah ada. Melewati pembuatan template config."
fi

# Buat .env dari template jika belum ada
ENV_FILE="$HERMES_DIR/.env"
if [ ! -f "$ENV_FILE" ]; then
  echo "  -> Membuat template kredensial: $ENV_FILE"
  cp "$SCRIPT_DIR/.env.example" "$ENV_FILE"
  chmod 600 "$ENV_FILE"
else
  echo "  -> File $ENV_FILE sudah ada. Melewati pembuatan template .env."
fi

# 4. Ringkasan & Langkah Selanjutnya
echo ""
echo "========================================================"
echo "    Inisialisasi Hermes Agent Selesai!                  "
echo "========================================================"
echo "Langkah selanjutnya:"
echo "1. Reload environment shell Anda:"
echo "     source ~/.bashrc   # (atau source ~/.zshrc)"
echo ""
echo "2. Masukkan API Key Anda ke dalam file kredensial:"
echo "     nano $HERMES_DIR/.env"
echo "   (Atau gunakan perintah: hermes config set OPENROUTER_API_KEY <your-key>)"
echo ""
echo "3. Jalankan wizard konfigurasi interaktif:"
echo "     hermes setup"
echo ""
echo "4. Mulai sesi obrolan Hermes Agent:"
echo "     hermes"
echo "========================================================"
