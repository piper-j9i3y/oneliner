# Windows PowerShell version of the Linux build script
param([string]$Compiler)

$ErrorActionPreference = "Stop"   # like "set -e" for PowerShell commands

$CFlags = "-v", "-mtune=generic", "-mno-avx", "-mno-avx2", "-mno-fma", "-O2"

if (-not $Compiler) {
    $Compiler = "cc"
    # Many Windows GCC installs have no "cc", so fall back to gcc
    if (-not (Get-Command cc -ErrorAction SilentlyContinue)) { $Compiler = "gcc" }
}

# Split on spaces like Bash does, so "zig cc" or "ccache gcc" work
$Words = @(-split $Compiler)
$Exe = $Words[0]
$ExeArgs = @($Words | Select-Object -Skip 1)

function Invoke-Compiler {
    # gcc -v prints to stderr, which must not count as a failure
    $ErrorActionPreference = "Continue"

    if (-not (Get-Command $Exe -ErrorAction SilentlyContinue)) {
        [Console]::Error.WriteLine("${Exe}: command not found")
        exit 127
    }

    & $Exe @ExeArgs @args

    # Like "set -e": stop with the compiler's exit code
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

# Push/Pop so your terminal ends up back where it started
Push-Location ..
try {
    Write-Output "Utilizing compiler: $Compiler"
    Write-Output "Compiler command: $Compiler <C File> $CFlags -o <Binary>"

    # Same as: rm -rf -v build  (deepest items first)
    if (Test-Path build) {
        $Items = @(Get-ChildItem build -Recurse -Force |
            Sort-Object { $_.FullName.Length } -Descending)
        $Items += Get-Item build -Force
        foreach ($Item in $Items) {
            Remove-Item -LiteralPath $Item.FullName -Force
            Write-Output "removed '$($Item.FullName)'"
        }
    }

    # Same as: mkdir -p build
    New-Item -ItemType Directory -Force build | Out-Null

    Invoke-Compiler -c main.c @CFlags -o build/main.o
    Invoke-Compiler -c src/tokenizer.c @CFlags -o build/tokenizer.o

    Set-Location build
    Invoke-Compiler main.o tokenizer.o @CFlags -o oneliner.exe

    Write-Output "Compilation complete"
}
finally {
    Pop-Location
}
