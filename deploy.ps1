# =========================================================
# DEPLOY SUPERSUB WORKSPACE KE GITHUB PAGES
# Jalankan file ini setelah selesai mengedit index.html
# =========================================================

$folder = 'D:\1. MUAMALAH\1. SUPERSUB Indonesia\MarComm SS\[S]\CONTENT\2026 WITH BONS'
$file = 'index.html'

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DEPLOY SUPERSUB WORKSPACE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Masuk ke folder
Set-Location $folder

# Cek apakah file ada
if (-Not (Test-Path $file)) {
    Write-Host "File $file tidak ditemukan!" -ForegroundColor Red
    Read-Host "Tekan Enter untuk keluar"
    exit
}

# Cek apakah git repo sudah diinisialisasi
if (-Not (Test-Path '.git')) {
    Write-Host "Inisialisasi git repo..." -ForegroundColor Yellow
    git init
    git branch -M main
}

# Cek perubahan
git add $file
$status = git status --porcelain

if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "Tidak ada perubahan baru." -ForegroundColor Gray
} else {
    Write-Host "Memcommit perubahan..." -ForegroundColor Yellow
    git commit -m "Update workspace $(Get-Date -Format 'yyyy-MM-dd HH:mm')"

    Write-Host "Mengpush ke GitHub..." -ForegroundColor Yellow
    git push origin main

    if ($LASTEXITCODE -eq 0) {
        Write-Host "SUKSES! File sudah diupload ke GitHub." -ForegroundColor Green
        Write-Host "Akses website melalui GitHub Pages (custom domain)." -ForegroundColor Green
    } else {
        Write-Host "Gagal push. Cek koneksi internet atau kredensial GitHub." -ForegroundColor Red
    }
}

Write-Host "========================================" -ForegroundColor Cyan
Read-Host "Tekan Enter untuk keluar"
