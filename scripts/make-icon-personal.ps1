# Renders images/icon-personal.png: the Claude logo with the trash badge.
# For local builds only. The logo is (c) Anthropic PBC, all rights reserved,
# so it is read from the installed Claude Code extension at build time and
# the output is gitignored. Never commit or publish it.
# Requires Windows (Edge headless + GDI+).
Add-Type -AssemblyName System.Drawing

$ext = Get-ChildItem "$env:USERPROFILE\.vscode\extensions" -Directory -Filter 'anthropic.claude-code-*' |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $ext) { throw 'Claude Code extension not found under ~/.vscode/extensions.' }
$logo = Get-Content (Join-Path $ext.FullName 'resources\claude-logo.svg') -Raw
$logoPath = [regex]::Match($logo, '<path[^>]*/?>(</path>)?').Value
if (-not $logoPath) { throw 'Could not read the logo path from claude-logo.svg.' }

$edge = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge not found.' }

# Same trash glyph and colours as scripts/make-icon.ps1, drawn on a badge in
# the lower right so the logo stays recognisable.
$html = @"
<!doctype html><html><head><style>html,body{margin:0;background:transparent}</style></head><body>
<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512">
  <svg x="12" y="12" width="400" height="400" viewBox="0 0 24 24">$logoPath</svg>
  <circle cx="362" cy="362" r="126" fill="#262335"/>
  <circle cx="362" cy="362" r="104" fill="#F2EFE9"/>
  <g transform="translate(362 366) scale(0.66) translate(-256 -225)">
    <rect x="222" y="122" width="68" height="44" rx="12" fill="none" stroke="#E0564F" stroke-width="16"/>
    <rect x="170" y="150" width="172" height="30" rx="15" fill="#E0564F"/>
    <polygon points="186,194 326,194 310,336 202,336" fill="#E0564F"/>
    <g stroke="#F2EFE9" stroke-width="13" stroke-linecap="round">
      <line x1="224" y1="220" x2="224" y2="310"/><line x1="256" y1="220" x2="256" y2="310"/><line x1="288" y1="220" x2="288" y2="310"/>
    </g>
  </g>
</svg></body></html>
"@

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("csd-icon-" + [guid]::NewGuid())
New-Item -ItemType Directory $tmp | Out-Null
try {
    $htmlFile = Join-Path $tmp 'icon.html'
    $shot = Join-Path $tmp 'shot.png'
    Set-Content -Path $htmlFile -Value $html -Encoding utf8
    $edgeArgs = @('--headless', '--disable-gpu', '--hide-scrollbars', '--default-background-color=00000000', '--force-device-scale-factor=1',
        "--user-data-dir=$tmp\profile", '--window-size=512,712', "--screenshot=$shot", ([Uri]$htmlFile).AbsoluteUri)
    Start-Process -FilePath $edge -ArgumentList $edgeArgs -Wait -WindowStyle Hidden
    if (-not (Test-Path $shot)) { throw 'Edge did not produce a screenshot.' }

    $src = [System.Drawing.Image]::FromFile($shot)
    $small = New-Object System.Drawing.Bitmap 128, 128
    $g = [System.Drawing.Graphics]::FromImage($small)
    $g.InterpolationMode = 'HighQualityBicubic'
    $g.PixelOffsetMode = 'HighQuality'
    # Headless Edge on Windows loses part of the window height to absent
    # browser chrome, so render taller and crop the top 512x512.
    $g.DrawImage($src, (New-Object System.Drawing.Rectangle 0, 0, 128, 128), (New-Object System.Drawing.Rectangle 0, 0, 512, 512), [System.Drawing.GraphicsUnit]::Pixel)
    $g.Dispose()
    $src.Dispose()
    $outDir = Join-Path $PSScriptRoot '..\images'
    $out = Join-Path (Resolve-Path $outDir).Path 'icon-personal.png'
    $small.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
    $small.Dispose()
    Write-Output "wrote $out"
} finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
