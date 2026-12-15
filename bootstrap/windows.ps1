# bootstrap/windows.ps1
$ErrorActionPreference = "Stop"

# 1. Execution policy: only relax it if it would actually block scoop
$effective = Get-ExecutionPolicy
if ($effective -in @("Restricted", "AllSigned")) {
    Write-Host "Execution policy is $effective; setting RemoteSigned for current user."
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
}

# 2. Scoop: detect an existing install, honoring a custom $env:SCOOP
$scoopRoot = if ($env:SCOOP) { $env:SCOOP } else { Join-Path $env:USERPROFILE "scoop" }
$shims = Join-Path $scoopRoot "shims"

if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    if (Test-Path (Join-Path $shims "scoop.ps1")) {
        Write-Host "Scoop found at $scoopRoot but not on PATH; adding for this session."
        $env:PATH = "$shims;$env:PATH"
    } else {
        Write-Host "Installing scoop to $scoopRoot"
        Invoke-RestMethod https://get.scoop.sh | Invoke-Expression
        $env:PATH = "$shims;$env:PATH"
    }
} else {
    Write-Host "Scoop already installed."
}

# 3. Git: only install if no git is available at all
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    scoop install git
} else {
    Write-Host "Git already installed: $((Get-Command git).Source)"
}

# 4. Find bash from whichever git is installed (scoop or not).
#    Don't use plain `bash`: on Windows that may be the WSL launcher.
$execPath = (git --exec-path)                       # <root>/mingw64/libexec/git-core
$gitRoot  = Split-Path (Split-Path (Split-Path $execPath))
$bash     = Join-Path $gitRoot "bin\bash.exe"

if (-not (Test-Path $bash)) { throw "Could not locate Git Bash at $bash" }

& $bash "$PSScriptRoot\windows.sh" @args
exit $LASTEXITCODE