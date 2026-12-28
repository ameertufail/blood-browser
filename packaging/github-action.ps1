# The Windows part of ../action.yml. The Linux and macOS part is github-action.sh.
# Environment: INPUT_VERSION, INPUT_SERVE, and RUNNER_TEMP, GITHUB_PATH and GITHUB_OUTPUT from the runner.
$ErrorActionPreference = 'Stop'
try {
    $serve = if ($env:INPUT_SERVE) { $env:INPUT_SERVE } else { 'none' }
    if ($serve -cnotin 'none', 'cdp') { throw 'serve must be none or cdp.' }
    if ($serve -ceq 'cdp') { throw 'serve: cdp needs a Linux or macOS runner. The Windows program has no DevTools server.' }
    $options = @{ InstallDir = Join-Path $env:RUNNER_TEMP 'blood-browser' }
    if ($env:INPUT_VERSION -and $env:INPUT_VERSION -cne 'latest') {
        if ($env:INPUT_VERSION -cnotmatch '\Av[0-9]+\.[0-9]+\.[0-9]+\z') { throw 'version must be latest or a release tag such as v0.1.12.' }
        $options.Version = $env:INPUT_VERSION
    }
    if ($env:PROCESSOR_ARCHITECTURE -eq 'AMD64' -and -not [Runtime.Intrinsics.X86.Avx2]::IsSupported) {
        throw 'There is no finished program for this machine: the processor has no AVX2.'
    }
    # The installer that came with this action. It checks the system and the SHA-256.
    & (Join-Path $PSScriptRoot '../install.ps1') @options
    $options.InstallDir >> $env:GITHUB_PATH
    "path=$(Join-Path $options.InstallDir 'blood-browser.exe')" >> $env:GITHUB_OUTPUT
} catch {
    $message = "$_" -replace '%', '%25' -replace "`r", '%0D' -replace "`n", '%0A'
    Write-Output "::error title=Blood Browser::$message"
    exit 1
}
