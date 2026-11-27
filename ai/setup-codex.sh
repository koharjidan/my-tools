#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_DIR="$HOME/.codex"
BIN_DIR="$HOME/.local/bin"

echo "========================================================"
echo "    OpenAI Codex CLI (codex) Fresh Installation        "
echo "========================================================"

# 1. Periksa dependensi dasar sistem
echo "==> [1/6] Memeriksa dependensi sistem..."
for cmd in curl bash; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "❌ Error: Dependensi '$cmd' belum terpasang. Harap instal '$cmd' terlebih dahulu." >&2
    exit 1
  fi
done
echo "  ✅ Dependensi dasar (curl, bash) siap."

# 2. Siapkan direktori eksekusi lokal (user-space, tanpa butuh root/sudo)
echo ""
echo "==> [2/6] Menyiapkan direktori bin lokal di $BIN_DIR..."
mkdir -p "$BIN_DIR"
export PATH="$BIN_DIR:$PATH"

# 3. Instalasi bersih dari awal
echo ""
echo "==> [3/6] Mengunduh dan menginstal OpenAI Codex CLI dari awal..."
installed=false

# Metode 1: Menggunakan NPM prefix user-space jika npm tersedia (tidak butuh sudo)
if command -v npm >/dev/null 2>&1; then
  echo "  -> Menjalankan instalasi paket resmi @openai/codex via npm ke $BIN_DIR..."
  if npm install -g --prefix "$HOME/.local" @openai/codex; then
    echo "  ✅ Instalasi @openai/codex via npm user-space berhasil."
    installed=true
  else
    echo "  ⚠️  Instalasi via npm gagal. Mencoba installer standalone..."
  fi
fi

# Metode 2: Standalone installer resmi OpenAI (curl | sh) jika npm tidak ada atau gagal
if [ "$installed" = false ]; then
  STANDALONE_INSTALLER_URL="https://chatgpt.com/codex/install.sh"
  echo "  -> Menjalankan standalone script installer resmi dari OpenAI..."
  if curl -fsSL "$STANDALONE_INSTALLER_URL" | sh; then
    echo "  ✅ Standalone installer berhasil dieksekusi."
    installed=true
  fi
fi

if [ "$installed" = false ]; then
  echo "❌ Error: Gagal menginstal Codex CLI." >&2
  echo "   Pastikan koneksi internet aktif atau pasang Node.js & npm (v18+) terlebih dahulu." >&2
  exit 1
fi

# 4. Konfigurasi integrasi PATH shell permanen
echo ""
echo "==> [4/6] Memeriksa konfigurasi PATH di profile shell..."
SHELL_RC=""
if [ -n "${ZSH_VERSION:-}" ] || [ -f "$HOME/.zshrc" ]; then
  SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
  SHELL_RC="$HOME/.bashrc"
fi

if [ -n "$SHELL_RC" ]; then
  if ! grep -q '\.local/bin' "$SHELL_RC" 2>/dev/null; then
    echo "  -> Menambahkan $BIN_DIR ke $SHELL_RC..."
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
    echo "  ✅ PATH berhasil ditambahkan ke $SHELL_RC."
  else
    echo "  ℹ️  $BIN_DIR sudah terdaftar di $SHELL_RC."
  fi
fi

# 5. Inisialisasi Direktori dan Konfigurasi Awal (~/.codex/config.toml)
echo ""
echo "==> [5/6] Menyiapkan konfigurasi awal di $CODEX_DIR..."
mkdir -p "$CODEX_DIR"

CONFIG_FILE="$CODEX_DIR/config.toml"
if [ -f "$CONFIG_FILE" ]; then
  echo "  -> File konfigurasi lama terdeteksi, membuat cadangan: ${CONFIG_FILE}.bak"
  cp "$CONFIG_FILE" "${CONFIG_FILE}.bak"
fi

if [ -f "$SCRIPT_DIR/codex-config.toml.example" ]; then
  echo "  -> Menulis template konfigurasi baseline ke $CONFIG_FILE..."
  cp "$SCRIPT_DIR/codex-config.toml.example" "$CONFIG_FILE"
fi

# Template file kredensial/API key jika diperlukan
ENV_FILE="$CODEX_DIR/.env"
if [ ! -f "$ENV_FILE" ]; then
  echo "  -> Membuat template kredensial: $ENV_FILE"
  cat <<'EOF' > "$ENV_FILE"
# OpenAI Codex CLI Credentials (~/.codex/.env)
OPENAI_API_KEY=""
EOF
  chmod 600 "$ENV_FILE"
fi

# 6. Verifikasi Binary & Status Eksekusi
echo ""
echo "==> [6/6] Memverifikasi eksekusi binary Codex CLI..."
CODEX_BIN=""
if [ -x "$BIN_DIR/codex" ]; then
  CODEX_BIN="$BIN_DIR/codex"
elif command -v codex >/dev/null 2>&1; then
  CODEX_BIN="$(command -v codex)"
fi

if [ -n "$CODEX_BIN" ]; then
  echo "  ✅ Binary codex ditemukan di: $CODEX_BIN"
  CODEX_VER="$("$CODEX_BIN" --version 2>/dev/null || echo "terinstal")"
  echo "  ✅ Versi: $CODEX_VER"
else
  echo "  ⚠️  Peringatan: Binary codex belum terdeteksi langsung di PATH saat ini."
  echo "     Silakan muat ulang shell dengan: source ~/.bashrc"
fi

# 7. Panduan Penggunaan
echo ""
echo "========================================================"
echo "    Instalasi & Konfigurasi Codex CLI Selesai!          "
echo "========================================================"
echo "Langkah selanjutnya:"
echo "1. Muat ulang konfigurasi shell:"
echo "     source ~/.bashrc   # (atau source ~/.zshrc)"
echo ""
echo "2. Autentikasi akun OpenAI:"
echo "     codex login"
echo "   (Atau jika menggunakan API Key, isi di $ENV_FILE atau export OPENAI_API_KEY=\"...\")"
echo ""
echo "3. Jalankan Codex CLI interaktif:"
echo "     cd /path/ke/proyek"
echo "     codex"
echo ""
echo "4. Menjalankan perintah one-shot non-interaktif:"
echo "     codex exec \"jelaskan arsitektur codebase ini\""
echo "========================================================"
