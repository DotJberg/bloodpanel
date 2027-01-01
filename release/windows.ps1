# Makes BloodPanel-windows-x64-setup.exe in release\out. Run it on Windows, from anywhere:
#
#     powershell -ExecutionPolicy Bypass -File release\windows.ps1
#
# It needs Blood, LLVM's clang and lld, Visual Studio's C++ tools, and Inno Setup 6.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$out = Join-Path $root 'release\out'

# A tool that's on the PATH, or in one of the usual places.
function Find-Tool($name, $places) {
    $found = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.Source }
    foreach ($place in $places) { if (Test-Path "$place\$name") { return "$place\$name" } }
    throw "$name isn't installed"
}

$blood = Find-Tool 'blood.exe' @("$env:LOCALAPPDATA\Programs\Blood\bin")
$clang = Find-Tool 'clang.exe' @("$env:LOCALAPPDATA\Programs\LLVM\bin", "$env:ProgramFiles\LLVM\bin")
$iscc = Find-Tool 'ISCC.exe' @("$env:LOCALAPPDATA\Programs\Inno Setup 6", "${env:ProgramFiles(x86)}\Inno Setup 6", "$env:ProgramFiles\Inno Setup 6")

$version = [regex]::Match((Get-Content "$root\package.blood" -Raw), '(?m)^\s*version: "([0-9.]+)"').Groups[1].Value
if (!$version) { throw 'package.blood has no version' }

New-Item -ItemType Directory -Force $out | Out-Null
Remove-Item "$out\bloodpanel.exe", "$out\bp.exe", "$out\BloodPanel-windows-x64-setup.exe" -ErrorAction SilentlyContinue
$before = $env:Path, $env:BLOOD_CPU
Push-Location $root
try {
    $env:Path = "$(Split-Path $clang);$env:Path"
    # Blood's default needs AVX2, which many cheaper computers don't have.
    $env:BLOOD_CPU = 'generic'
    & $blood build -o "$out\bloodpanel.exe"
    if ($LASTEXITCODE) { throw 'the build failed' }
    # Shells don't wait for a window program, and PowerShell then loses what it prints. So the command is the
    # same program with one number in its header changed: 3 is a console program, and 2 one with windows.
    $bytes = [IO.File]::ReadAllBytes("$out\bloodpanel.exe")
    $at = [BitConverter]::ToInt32($bytes, 60) + 92
    if ($bytes[$at] -ne 2) { throw 'bloodpanel.exe is not a window program' }
    $bytes[$at] = 3
    [IO.File]::WriteAllBytes("$out\bp.exe", $bytes)
    if (!(& "$out\bp.exe" --help)) { throw 'bp.exe prints nothing' }
    # The licences of everything in the program, which have to come with it.
    $toolchain = [regex]::Match((Get-Content package.blood -Raw), '(?m)^\s*toolchain: "([0-9.]+)"').Groups[1].Value
    if ((& $blood --version) -notmatch "^blood $([regex]::Escape($toolchain)) ") { throw "package.blood asks for Blood $toolchain, and $blood is another one" }
    $texts = @('LICENSE') + @('LICENSE', 'THIRD-PARTY-NOTICES.md', 'UNICODE-LICENSE.txt' | ForEach-Object { "$(Split-Path (Split-Path $blood))\$_" })
    $texts | ForEach-Object { Get-Content $_ -Raw -Encoding UTF8; "`n========`n" } | Set-Content "$out\LICENSES.txt" -Encoding UTF8
    & $iscc /Q "/DVersion=$version" "/DOut=$out" "$PSScriptRoot\windows.iss"
    if ($LASTEXITCODE) { throw 'the installer failed' }
} finally {
    Pop-Location
    $env:Path, $env:BLOOD_CPU = $before
}
$setup = Get-Item "$out\BloodPanel-windows-x64-setup.exe"
"$($setup.FullName)  $version  $([math]::Round($setup.Length / 1MB, 1)) MB  SHA-256 $((Get-FileHash $setup).Hash)"
