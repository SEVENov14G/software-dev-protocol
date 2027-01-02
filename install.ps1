# software-dev-protocol installer (Windows PowerShell 5.1+)
# Usage:
#   irm https://raw.githubusercontent.com/SEVENov14G/software-dev-protocol/main/install.ps1 | iex
#   .\install.ps1 -Tool workbuddy|claude|project|auto
#   .\install.ps1 -Dir "D:\path\to\skills\software-dev-protocol"

param(
  [ValidateSet('auto', 'workbuddy', 'claude', 'project')]
  [string]$Tool = 'auto',
  [string]$Dir = ''
)

$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
try { [Net.ServicePointManager]::CheckCertificateRevocationList = $false } catch {}

$Repo = 'SEVENov14G/software-dev-protocol'
$Name = 'software-dev-protocol'
$BaseUrl = $env:SDP_BASE_URL
if (-not $BaseUrl) { $BaseUrl = "https://github.com/$Repo/releases/latest/download" }
$FallbackUrl = $env:SDP_FALLBACK_URL
if (-not $FallbackUrl) { $FallbackUrl = "https://raw.githubusercontent.com/$Repo/main/dist" }
# 附加时间戳查询参数，避免中间代理/缓存返回过期的 404
$ts = (Get-Date).Ticks
$ZipUrl = "$BaseUrl/$Name.zip?ts=$ts"
$SumsUrl = "$BaseUrl/SHA256SUMS.txt?ts=$ts"

function Resolve-Target {
  if ($Dir) { return $Dir }
  $homeDir = $env:USERPROFILE
  if (-not $homeDir) { $homeDir = $HOME }
  $wb = Join-Path $homeDir '.workbuddy'
  $cl = Join-Path $homeDir '.claude'
  switch ($Tool) {
    'workbuddy' { return (Join-Path $wb "skills\$Name") }
    'claude'    { return (Join-Path $cl "skills\$Name") }
    'project'   { return (Join-Path (Get-Location).Path ".skills\$Name") }
    default {
      if (Test-Path $wb) { return (Join-Path $wb "skills\$Name") }
      if (Test-Path $cl) { return (Join-Path $cl "skills\$Name") }
      return (Join-Path (Get-Location).Path ".skills\$Name")
    }
  }
}

$target = Resolve-Target
if (-not $target -or $target -eq '\' -or $target -eq '/') { throw '目标目录不合法' }

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("sdp-install-" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
try {
  $zipPath = Join-Path $tmp "$Name.zip"
  Write-Host "下载 $ZipUrl"
  try {
    Invoke-WebRequest -UseBasicParsing -Uri $ZipUrl -OutFile $zipPath
  } catch {
    if ($FallbackUrl -and $FallbackUrl -ne $BaseUrl) {
      $ZipUrl = "$FallbackUrl/$Name.zip?ts=$ts"
      $SumsUrl = "$FallbackUrl/SHA256SUMS.txt?ts=$ts"
      Write-Host "Release 下载不可用，改用仓库内离线包：$ZipUrl"
      Invoke-WebRequest -UseBasicParsing -Uri $ZipUrl -OutFile $zipPath
    } else { throw }
  }

  $sumsPath = Join-Path $tmp 'SHA256SUMS.txt'
  $gotSums = $false
  try {
    Invoke-WebRequest -UseBasicParsing -Uri $SumsUrl -OutFile $sumsPath
    $gotSums = $true
  } catch {
    Write-Warning '未取到 SHA256SUMS.txt，跳过校验'
  }
  if ($gotSums) {
    $line = Get-Content -Path $sumsPath | Where-Object { $_ -match [regex]::Escape("$Name.zip") } | Select-Object -First 1
    if ($line) {
      $expected = (($line -split '\s+')[0]).ToLower()
      $actual = (Get-FileHash -Algorithm SHA256 -Path $zipPath).Hash.ToLower()
      if ($expected -ne $actual) { throw "SHA-256 校验失败：期望 $expected，实际 $actual" }
      Write-Host 'SHA-256 校验通过'
    }
  }

  $extract = Join-Path $tmp 'extract'
  Expand-Archive -Path $zipPath -DestinationPath $extract -Force
  $src = Join-Path $extract $Name
  if (-not (Test-Path (Join-Path $src 'SKILL.md'))) { $src = $extract }
  if (-not (Test-Path (Join-Path $src 'SKILL.md'))) { throw '压缩包内容不符合预期（缺少 SKILL.md）' }

  $parent = Split-Path -Parent $target
  if ($parent -and -not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
  if (Test-Path $target) {
    Write-Host "检测到已安装，覆盖更新：$target"
    Remove-Item -Recurse -Force -Path $target
  }
  Copy-Item -Recurse -Force -Path $src -Destination $target

  $need = @(
    'SKILL.md',
    'VERSION',
    'references\plan-template.md',
    'references\release-checklist.md',
    'references\bugfix-and-postmortem.md',
    'references\liquid-glass.md',
    'assets\project-profile-template.md'
  )
  foreach ($f in $need) {
    if (-not (Test-Path (Join-Path $target $f))) { throw "安装不完整：缺少 $f" }
  }

  $ver = (Get-Content -Path (Join-Path $target 'VERSION') -ErrorAction SilentlyContinue | Select-Object -First 1)
  Write-Host ''
  Write-Host "已安装 $Name v$ver"
  Write-Host "位置：$target"
  Write-Host "下一步：新开会话（或重启当前工具）后，让智能体按「软件交付协作规范 / $Name」工作，或直接提开发任务即可。"
} finally {
  if (Test-Path $tmp) { Remove-Item -Recurse -Force -Path $tmp -ErrorAction SilentlyContinue }
}
