# Hub = ~/.agents/skills (core global; Codex reads it natively). Claude + Antigravity get per-skill junctions.
# Library = ~/.agents/skills-library (on-demand archive + INDEX.md).
# Real skill dirs that an installer dropped into a target are moved into the hub, then linked back.
# Library skills that `npx skills update` reinstalled into the hub go back to the library (newer copy wins).
# Dry-run by default; pass -Apply to change anything.
param(
  [switch]$Apply,
  [switch]$Update,  # run `npx skills update -g -y` first, then sync with -Apply

  [string]$Project,
  [string]$Pack
)

$h       = $env:USERPROFILE
$hub     = "$h\.agents\skills"
$lib     = "$h\.agents\skills-library"
$targets = @("$h\.claude\skills", "$h\.gemini\antigravity\skills", "$h\.codex\skills")
$skip    = @('synced', '.system')  # plugin-managed / agent built-ins

function Act($msg, [scriptblock]$do) {
  if ($Apply) { & $do; "DONE  $msg" } else { "PLAN  $msg" }
}

function Get-SkillMeta($skillDir) {
  $file = Join-Path $skillDir.FullName 'SKILL.md'
  $name = $skillDir.Name
  $desc = ''
  if (Test-Path $file) {
    $lines = Get-Content -Path $file -Encoding UTF8 -TotalCount 40 -ErrorAction SilentlyContinue
    $inFm = $false
    $captureDesc = $false
    $descParts = @()
    foreach ($line in $lines) {
      if ($line -match '^---\s*$') {
        if (-not $inFm) { $inFm = $true; continue } else { break }
      }
      if (-not $inFm) { continue }
      if ($line -match '^name:\s*(.+)$') {
        $name = $Matches[1].Trim().Trim('"').Trim("'")
        $captureDesc = $false
      } elseif ($line -match '^description:\s*(.*)$') {
        $val = $Matches[1].Trim()
        if ($val -in @('>', '|', '>-', '|-')) {
          $captureDesc = $true
        } else {
          $descParts += $val.Trim('"').Trim("'")
          $captureDesc = $true
        }
      } elseif ($captureDesc -and $line -match '^\s+(.+)$') {
        $descParts += $Matches[1].Trim()
      } elseif ($line -match '^[a-zA-Z0-9_-]+:') {
        $captureDesc = $false
      }
    }
    $desc = ($descParts -join ' ') -replace '\s+', ' '
    $desc = $desc.Trim()
    if ($desc.Length -gt 320) { $desc = $desc.Substring(0, 317) + '...' }  # keep `Use when` triggers
  }
  [PSCustomObject]@{ Name = $name; Dir = $skillDir.Name; Desc = $desc }
}

# A broken file stops the script, so the old index stays (5.1 carries on past a parse error without try).
function Read-Taxonomy {
  try { $r = @(Get-Content "$h\.agents\skills-taxonomy.json" -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json | ForEach-Object { $_ }) }
  catch { Write-Error "skills-taxonomy.json: $_"; exit 1 }
  if (-not $r.Count) { Write-Error 'skills-taxonomy.json is empty'; exit 1 }
  $r
}

# The index comes from ~/.agents/skills-taxonomy.json: category, tier, one "when" line; file order is the lead order.
function Build-LibraryIndex {
  if (-not (Test-Path $lib)) { return }
  $dirs = @(Get-ChildItem $lib -Directory | Sort-Object Name)
  $rows = @(Read-Taxonomy)
  $onDisk = @($dirs.Name)
  $known = @($rows.name)
  foreach ($d in $dirs | Where-Object { $_.Name -notin $known }) {
    "WARN  $($d.Name) is not in skills-taxonomy.json: listed as uncategorized"
    $rows += [PSCustomObject]@{ name = $d.Name; category = 'uncategorized'; tier = 'P2'; when = (Get-SkillMeta $d).Desc }
  }
  $out = @(
    '# Skills Library Index'
    ''
    "On-demand skills ($($dirs.Count) top-level). Pick the category, read its [P1] first; a [P2] only when the task names its topic. Read ``~/.agents/skills-library/<name>/SKILL.md``."
    ''
  )
  foreach ($c in @($rows.category | Select-Object -Unique)) {
    $in = @($rows | Where-Object { $_.category -eq $c })
    $items = @($in | Where-Object { $_.name -in $onDisk })
    $core = @($in | Where-Object { $_.name -notin $onDisk -and (Test-Path "$hub\$($_.name)") } | ForEach-Object { $_.name })
    if (-not $items.Count -and -not $core.Count) { continue }
    $out += "## $c ($($items.Count))"
    if ($core.Count) { $out += "Already loaded by the host: $($core -join ', ')" }
    foreach ($item in @($items | Where-Object { $_.tier -eq 'P1' }) + @($items | Where-Object { $_.tier -ne 'P1' })) {
      $out += "- **$($item.name)** [$($item.tier)]: $($item.when)"
      $root = Join-Path $lib $item.name
      $subs = @(Get-ChildItem $root -Recurse -Filter SKILL.md -ErrorAction SilentlyContinue | Where-Object { $_.Directory.FullName -ne $root } | Sort-Object FullName | ForEach-Object { $_.FullName.Substring($lib.Length + 1) -replace '\\', '/' })
      if ($subs.Count) { $out += "  - sub-skills (read the file): $($subs -join ', ')" }
    }
    $out += ''
  }
  $indexPath = Join-Path $lib 'INDEX.md'
  Set-Content -Path $indexPath -Value $out -Encoding UTF8
  "DONE  built $indexPath ($($dirs.Count) skills)"
}

# Optional project-level pack wiring: -Project <path> -Pack <name>
if ($Project -or $Pack) {
  if (-not $Project -or -not $Pack) {
    Write-Error "Both -Project and -Pack are required together."
    exit 1
  }
  # A pack is a category of skills-taxonomy.json.
  $rows = @(Read-Taxonomy)
  $names = @($rows | Where-Object { $_.category -eq $Pack } | ForEach-Object { $_.name })
  if (-not $names.Count) {
    Write-Error "Unknown pack '$Pack'. Valid packs: $(@($rows.category | Select-Object -Unique) -join ', ')"
    exit 1
  }
  $projSkills = Join-Path $Project '.agents\skills'
  if (-not (Test-Path $projSkills)) {
    Act "create $projSkills" { New-Item -ItemType Directory -Force $projSkills | Out-Null }
  }
  $matched = Get-ChildItem $lib -Directory | Where-Object { $_.Name -in $names }
  if (-not $matched) { "Nothing to link: pack '$Pack' has no library skill." }
  foreach ($m in $matched) {
    $dest = Join-Path $projSkills $m.Name
    if (-not (Test-Path $dest)) {
      Act "link $dest -> $($m.FullName)" { New-Item -ItemType Junction -Path $dest -Target $m.FullName | Out-Null }
    }
  }
  exit 0
}

if ($Update) {
  Push-Location $h  # global update; outside any project so the CLI does not pick project scope
  try { npx -y skills update -g -y } finally { Pop-Location }
  if ($LASTEXITCODE) { Write-Error "npx skills update failed ($LASTEXITCODE); hub left as is"; exit $LASTEXITCODE }
  $Apply = $true
}

New-Item -ItemType Directory -Force $hub | Out-Null
foreach ($t in $targets) {
  if (-not (Test-Path $t)) { Act "create $t" { New-Item -ItemType Directory -Force $t | Out-Null } }
  if (Test-Path $t) {
    # 1) real skill dirs in target -> hub
    Get-ChildItem $t -Force -Directory | Where-Object { -not $_.LinkType -and $_.Name -notin $skip -and $_.Name -notlike '.*' -and (Test-Path "$($_.FullName)\SKILL.md") } | ForEach-Object {
      $n = $_.Name; $src = $_.FullName
      if (Test-Path "$hub\$n") { "WARN  conflict, left alone: $src (hub already has $n)" }
      else { Act "move $src -> $hub\$n" { Move-Item $src "$hub\$n" } ; Act "link $t\$n -> hub" { New-Item -ItemType Junction -Path "$t\$n" -Target "$hub\$n" | Out-Null } }
    }
  }
}

# 1b) `npx skills update` reinstalls library skills into the hub: the hub copy is the newer one, so it replaces
#     the library copy and leaves the hub (its target junctions then dangle and step 3 prunes them).
$libNames = @(if (Test-Path $lib) { (Get-ChildItem $lib -Directory).Name })
Get-ChildItem $hub -Force -Directory | Where-Object { -not $_.LinkType -and $_.Name -in $libNames } | ForEach-Object {
  $n = $_.Name; $src = $_.FullName
  Act "return updated library skill $n -> $lib\$n" {
    # Move first, delete the old copy last, so a failed move never loses the skill.
    Move-Item $src "$lib\$n.updating"
    Remove-Item "$lib\$n" -Recurse -Force
    Rename-Item "$lib\$n.updating" $n
  }
}

foreach ($t in $targets) {
  # 2) hub skills missing in target -> junction (library names are skipped: 1b moves them out of the hub)
  Get-ChildItem $hub -Force -Directory | Where-Object { $_.Name -notin $skip -and $_.Name -notlike '.*' -and $_.Name -notin $libNames } | ForEach-Object {
    $n = $_.Name
    if (-not (Test-Path "$t\$n") -and -not ((Get-Item "$t\$n" -Force -ErrorAction SilentlyContinue))) {
      Act "link $t\$n -> hub" { New-Item -ItemType Junction -Path "$t\$n" -Target "$hub\$n" | Out-Null }
    }
  }
  # 3) prune dangling junctions (safe reparse-point delete only)
  if (Test-Path $t) {
    Get-ChildItem $t -Force -Directory | Where-Object {
      $_.LinkType -and $_.Target -and -not (Test-Path ($_.Target | Select-Object -First 1))
    } | ForEach-Object {
      $dead = $_.FullName
      Act "prune dangling junction $dead" { [System.IO.Directory]::Delete($dead, $false) }
    }
  }
}

if ($Apply) {
  Build-LibraryIndex
} else {
  "PLAN  rebuild $lib\INDEX.md"
}
