# my-tools

Kumpulan utilitas CLI dan helper tools sehari-hari untuk Linux/Unix.

## Daftar Tools

| Nama Tool | Skrip Sumber | Deskripsi |
|-----------|--------------|-----------|
| `sync-git` | `git/sync.sh` | Memindai sub-direktori direktori aktif, memeriksa branch & uncommitted changes, lalu menjalankan `git pull --ff-only` dan `git push`. |
| `run-sync` | `git/run-sync.sh` | Menjalankan `sync-git` dengan memeriksa keberadaan `ssh-agent` aktif atau memuat ssh-agent sementara secara otomatis. |
| `github-sync` | `git/github-sync.sh` | Melakukan sinkronisasi otomatis ke seluruh repositori Git di dalam direktori GitHub (`$HOME/Github` atau nilai `$GITHUB_DIR`). |
| `setup-hermes` | `ai/setup-hermes.sh` | Skrip instalasi otomatis dan inisialisasi konfigurasi awal Hermes Agent (Nous Research). |
| `setup-antigravity` | `ai/setup-antigravity.sh` | Skrip instalasi otomatis, pembaruan, dan inisialisasi konfigurasi awal Google Antigravity CLI (`agy`). |
| `setup-codex` | `ai/setup-codex.sh` | Skrip instalasi otomatis dari awal dan inisialisasi konfigurasi awal OpenAI Codex CLI (`codex`). |
| `composer` | `php/composer.phar` | PHP Dependency Manager. |
| `phpbrew` | `php/phpbrew.phar` | Utilitas untuk membangun dan mengelola instalasi multi-versi PHP. |

---

## Prasyarat

- **Bash** (v4.0+)
- **Git**
- **PHP CLI** (diperlukan untuk menjalankan `composer` dan `phpbrew`)
- **SSH Agent / SSH Key** (disarankan untuk sinkronisasi Git otomatis tanpa interupsi password)

---

## Instalasi

Secara default, tool akan di-symlink ke direktori `$HOME/.local/bin`:

```bash
./install.sh
# atau menggunakan make (jika make terinstal):
make install
```

### Kustomisasi Lokasi Instalasi
Anda dapat menentukan direktori target instalasi menggunakan variabel `INSDIR`:
```bash
INSDIR="$HOME/bin" ./install.sh
```

### Konfigurasi `$PATH`
Pastikan direktori instalasi (`~/.local/bin`) sudah terdaftar di `$PATH` Anda:
```bash
# Tambahkan ke ~/.bashrc atau ~/.zshrc jika belum ada:
export PATH="$HOME/.local/bin:$PATH"
```

---

## Penggunaan

### 1. `sync-git`
Pindah ke direktori yang berisi banyak folder repositori git, lalu jalankan:
```bash
cd ~/Projects
sync-git
```
Skrip akan memeriksa setiap subfolder. Jika ada perubahan yang belum di-commit, skrip akan memberikan peringatan dan melewati folder tersebut demi keamanan.

### 2. `run-sync`
Sama seperti `sync-git`, namun memastikan ssh-agent siap sebelum proses sinkronisasi dimulai:
```bash
cd ~/Projects
run-sync
```

### 3. `github-sync`
Melakukan sinkronisasi pada semua repositori di dalam `$HOME/Github`:
```bash
github-sync

# Atau arahkan ke direktori custom:
GITHUB_DIR="/path/to/my-repos" github-sync
```

### 4. `setup-hermes` (Hermes Agent)
Menginstal dan menyiapkan konfigurasi awal untuk **Hermes Agent** dari Nous Research:
```bash
setup-hermes
# atau langsung dari folder repo:
./ai/setup-hermes.sh
```
Skrip ini akan:
1. Memeriksa dependensi (`curl`, `git`, `python3`).
2. Menjalankan installer resmi Hermes Agent CLI.
3. Menyiapkan folder `~/.hermes/` dengan konfigurasi awal `config.yaml` dan template kredensial `.env`.
4. Memberikan panduan pengisian API key dan peluncuran perintah `hermes setup` / `hermes`.

### 5. `setup-antigravity` (Google Antigravity CLI)
Menginstal, memperbarui, dan menyiapkan konfigurasi awal untuk **Google Antigravity CLI (`agy`)**:
```bash
setup-antigravity
# atau langsung dari folder repo:
./ai/setup-antigravity.sh
```
Skrip ini akan:
1. Memeriksa dependensi (`curl`).
2. Mengunduh dan menginstal dari installer resmi (`https://antigravity.google/cli/install.sh`).
3. Mengonfigurasi integrasi shell dan path (`agy install`).
4. Menyiapkan folder `~/.gemini/antigravity-cli/` dan template `settings.json`.

### 6. `setup-codex` (OpenAI Codex CLI)
Menginstal dan menyiapkan konfigurasi awal untuk **OpenAI Codex CLI (`codex`)**:
```bash
setup-codex
# atau langsung dari folder repo:
./ai/setup-codex.sh
```
Skrip ini akan:
1. Memeriksa dependensi (`curl`, `bash`).
2. Menginstal Codex CLI dari awal melalui standalone installer resmi (`https://chatgpt.com/codex/install.sh`) dengan fallback npm (`@openai/codex`).
3. Menyiapkan direktori `~/.codex/` dan file template konfigurasi awal `config.toml`.
4. Memberikan panduan autentikasi (`codex login` atau `OPENAI_API_KEY`) dan eksekusi sesi interaktif (`codex`) maupun one-shot (`codex exec`).

---

## Uninstalasi

Untuk menghapus symlink tools yang terpasang secara aman tanpa menghapus file lain di direktori target:

```bash
./remove.sh
# atau
make uninstall
```

---

## Pengujian / Syntax Check

Untuk memvalidasi sintaks seluruh skrip Bash:

```bash
bash -n install.sh remove.sh git/*.sh
# atau jika make terpasang:
make test
```
