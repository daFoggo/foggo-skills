# Hub = ~/.agents/skills (Codex reads it natively). Claude + Antigravity get per-skill junctions.
# Real skill dirs that an installer dropped into a target are moved into the hub, then linked back.
# Dry-run by default; pass -Apply to change anything. Never deletes: conflicts are only reported.
param([switch]$Apply)
$h    = $env:USERPROFILE
$hub  = "$h\.agents\skills"
$targets = @("$h\.claude\skills", "$h\.gemini\antigravity\skills", "$h\.codex\skills")
$skip = @('synced', '.system')  # plugin-managed / agent built-ins
function Act($msg, [scriptblock]$do) { if ($Apply) { & $do; "DONE  $msg" } else { "PLAN  $msg" } }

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
  # 2) hub skills missing in target -> junction
  Get-ChildItem $hub -Force -Directory | Where-Object { $_.Name -notin $skip -and $_.Name -notlike '.*' } | ForEach-Object {
    $n = $_.Name
    if (-not (Test-Path "$t\$n") -and -not ((Get-Item "$t\$n" -Force -ErrorAction SilentlyContinue))) {
      Act "link $t\$n -> hub" { New-Item -ItemType Junction -Path "$t\$n" -Target "$hub\$n" | Out-Null }
    }
  }
  # 3) report dangling links
  if (Test-Path $t) { Get-ChildItem $t -Force -Directory | Where-Object { $_.LinkType -and -not (Test-Path $_.FullName) } | ForEach-Object { "WARN  dangling link: $($_.FullName)" } }
}

