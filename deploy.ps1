# =========================================================
# DEPLOY SUPERSUB WORKSPACE KE GITHUB
# - Pakai Git bawaan GitHub Desktop (tidak perlu install Git terpisah)
# - Login memakai akun GitHub Desktop yang sudah tersimpan
# Jalankan: klik kanan > Run with PowerShell, atau double-click
# =========================================================
$ErrorActionPreference = 'Stop'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $dir

$repoUrl = 'https://github.com/bonohafidh/Sosial-Media-Work-Space.git'
$branch  = 'main'

# --- Cari git (bawaan GitHub Desktop, lalu PATH) ---
$git = $null
$candidates = @()
Get-ChildItem "$env:LOCALAPPDATA\GitHubDesktop" -Directory -ErrorAction SilentlyContinue |
  Sort-Object Name -Descending |
  ForEach-Object { $candidates += (Join-Path $_.FullName 'resources\app\git\cmd\git.exe') }
$candidates += "$env:ProgramFiles\Git\cmd\git.exe"
foreach($c in $candidates){ if($c -and (Test-Path -LiteralPath $c)){ $git = $c; break } }
if(-not $git){ $git = 'git' }

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DEPLOY SUPERSUB WORKSPACE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Git: $git" -ForegroundColor DarkGray

# --- Init repo kalau belum ---
if(-not (Test-Path -LiteralPath (Join-Path $dir '.git'))){
  & $git init | Out-Null
  & $git branch -M $branch | Out-Null
  & $git remote add origin $repoUrl | Out-Null
}

# --- Commit perubahan index.html ---
& $git add index.html
$status = & $git status --porcelain
if([string]::IsNullOrWhiteSpace($status)){
  Write-Host "Tidak ada perubahan pada index.html." -ForegroundColor Yellow
  Read-Host "Tekan Enter untuk keluar"
  exit
}
& $git commit -m "Update workspace $(Get-Date -Format 'yyyy-MM-dd HH:mm')"

# --- Ambil token login GitHub Desktop dari Windows Credential Manager ---
$token = $null
try {
  $sig = @"
using System;
using System.Runtime.InteropServices;
public static class CredNative {
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
  public struct CREDENTIAL {
    public uint Flags; public uint Type; public IntPtr TargetName; public IntPtr Comment;
    public System.Runtime.InteropServices.ComTypes.FILETIME LastWritten;
    public uint CredentialBlobSize; public IntPtr CredentialBlob; public uint Persist;
    public uint AttributeCount; public IntPtr Attributes; public IntPtr TargetAlias; public IntPtr UserName;
  }
  [DllImport("advapi32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
  public static extern bool CredRead(string target, uint type, uint flags, out IntPtr credential);
  [DllImport("advapi32.dll")] public static extern void CredFree(IntPtr cred);
}
"@
  if(-not ('CredNative' -as [type])){ Add-Type -TypeDefinition $sig }
  foreach($t in @('GitHub - https://api.github.com/bonohafidh')){
    $ptr = [IntPtr]::Zero
    if([CredNative]::CredRead($t,1,0,[ref]$ptr)){
      $cred = [System.Runtime.InteropServices.Marshal]::PtrToStructure($ptr,[type][CredNative+CREDENTIAL])
      $raw = New-Object byte[] $cred.CredentialBlobSize
      [System.Runtime.InteropServices.Marshal]::Copy($cred.CredentialBlob,$raw,0,[int]$cred.CredentialBlobSize)
      $token = [System.Text.Encoding]::UTF8.GetString($raw)
      [CredNative]::CredFree($ptr)
      if($token){ break }
    }
  }
} catch { $token = $null }

# --- Push ---
if($token){
  $pushUrl = "https://bonohafidh:$token@github.com/bonohafidh/Sosial-Media-Work-Space.git"
} else {
  Write-Host "Token login tidak ditemukan; akan minta login GitHub." -ForegroundColor Yellow
  $pushUrl = $repoUrl
}

Write-Host "Mengupload ke GitHub..." -ForegroundColor Yellow
& $git push $pushUrl $branch

if($LASTEXITCODE -eq 0){
  Write-Host "SUKSES! index.html sudah terupload ke GitHub." -ForegroundColor Green
  Write-Host "Website: https://stroomersbons.web.id" -ForegroundColor Green
} else {
  Write-Host "GAGAL push. Cek koneksi internet / login GitHub Desktop." -ForegroundColor Red
}
Read-Host "Tekan Enter untuk keluar"
