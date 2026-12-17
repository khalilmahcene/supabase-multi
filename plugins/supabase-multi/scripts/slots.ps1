# supabase-multi slot helper. Nothing here opens a terminal window.
#   connect    -Server <slot> [-Client claude|codex] [-WaitSeconds 240]  browser sign-in, then refuses duplicates
#   disconnect -Server <slot> [-Client ...]                               sign the slot out, forget its label
#   orgs       -Server <slot>                                             (Claude Code) the slot's organizations, as JSON
#   label      -Server <slot> -Email <e>                                  optional: remember which email a slot uses
#   labels                                                                saved labels, as JSON
# Slot names: Claude Code "plugin:supabase-multi:supabase-N", Codex "supabase-N".
# Results go to stdout and, after a browser sign-in, to a result page opened in a new browser tab.
param(
  [Parameter(Mandatory = $true)][ValidateSet('connect', 'disconnect', 'orgs', 'label', 'labels', 'worker')][string]$Action,
  [string]$Server,
  [ValidateSet('claude', 'codex')][string]$Client = 'claude',
  [string]$Email,
  [int]$WaitSeconds = 240
)

$dir = Join-Path $env:USERPROFILE '.supabase-multi'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$labelsFile = Join-Path $dir 'labels.json'
$slot = if ($Server) { ($Server -split ':')[-1] } else { '' }
$log = Join-Path $dir "$Client-$slot.log"
if ($Action -ne 'labels' -and -not $Server) { Write-Output 'ERROR: -Server is required'; exit 1 }
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Get-Cli {
  if ($Client -eq 'claude') { return 'claude' }
  @($env:CODEX_CLI_PATH, (Get-Command codex -ErrorAction SilentlyContinue).Source,
    (Get-ChildItem "$env:LOCALAPPDATA\OpenAI\Codex\bin\*\codex.exe" -ErrorAction SilentlyContinue |
      Sort-Object LastWriteTime | Select-Object -Last 1).FullName) | Where-Object { $_ } | Select-Object -First 1
}
function Read-Labels { if (Test-Path $labelsFile) { Get-Content $labelsFile -Raw | ConvertFrom-Json } else { New-Object psobject } }
function Save-Labels($l) { [IO.File]::WriteAllText($labelsFile, ($l | ConvertTo-Json -Depth 4), $Utf8NoBom) }
function Set-Label($k, $org, $orgId, $mail) {
  $l = Read-Labels
  $l | Add-Member -NotePropertyName $k -NotePropertyValue ([pscustomobject]@{ organization = $org; orgId = $orgId; email = $mail }) -Force
  Save-Labels $l
}
function Remove-Label($k) { $l = Read-Labels; if ($l.PSObject.Properties[$k]) { $l.PSObject.Properties.Remove($k); Save-Labels $l } }

# ~2 s per slot; `claude mcp list` would check every server and take ~30 s.
function Test-Connected($s) { (claude mcp get "plugin:supabase-multi:$s" 2>&1 | Out-String) -match 'Status:.*Connected' }

# A separate headless run (~15 s) sees a fresh sign-in without the open session having to reconnect.
function Get-Orgs($s) {
  $tool = "mcp__plugin_supabase-multi_${s}__list_organizations"
  $out = '' | claude -p "Call the $tool tool once and print only its raw result." --allowedTools $tool --max-turns 3 2>$null | Out-String
  if ($out -match '(?s)\{.*"organizations".*\}') { return , @(($Matches[0] | ConvertFrom-Json).organizations) } # comma keeps a one-item list a list
  return $null
}

# Each page is a new file opened in a new tab: browsers don't reliably auto-refresh local files.
function Show-Page($name, $state, $title, $body) {
  $color = @{ checking = '#9a9a9a'; ok = '#2dd4bf'; refused = '#e5484d'; failed = '#f5a623' }[$state]
  $html = '<!doctype html><html><head><meta charset="utf-8"><title>supabase-multi</title><style>' +
    'body{margin:0;min-height:100vh;display:grid;place-items:center;background:#0b0b0b;color:#eee;font:16px system-ui,sans-serif}' +
    "main{max-width:540px;padding:32px;text-align:center}h1{margin:0 0 14px;font-size:28px;color:$color}p{margin:8px 0;color:#bbb;line-height:1.55}" +
    "</style></head><body><main><h1>$title</h1>$body</main></body></html>"
  $file = Join-Path $dir "$name.html"
  [IO.File]::WriteAllText($file, $html, $Utf8NoBom)
  Start-Process $file
}

switch ($Action) {
  'worker' {
    # Runs in a hidden console: `mcp login` needs a console, and the CLIs don't always open the browser themselves.
    $opened = $false
    & (Get-Cli) mcp login $Server 2>&1 | ForEach-Object {
      $line = "$_"
      Add-Content -Path $log -Value $line
      if (-not $opened -and $line -match 'https://\S+/oauth/authorize\S*') { Start-Process $Matches[0]; $opened = $true }
    }
    Add-Content -Path $log -Value "EXIT:$LASTEXITCODE"
  }
  'connect' {
    Remove-Item $log -ErrorAction SilentlyContinue
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", '-Action', 'worker', '-Server', "`"$Server`"", '-Client', $Client)
    $p = Start-Process powershell -ArgumentList $argList -WindowStyle Hidden -PassThru
    Write-Output "Browser opening for $slot. Waiting up to $WaitSeconds s for the user to approve..."
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    # `codex mcp login` can keep running after it has signed in, so watch the log as well as the process.
    $okPattern = 'EXIT:0|Authenticated with|Successfully logged in'
    $signedIn = $false
    while (-not $p.HasExited -and (Get-Date) -lt $deadline) {
      if ((Test-Path $log) -and ((Get-Content $log -Raw) -match $okPattern)) { $signedIn = $true; break }
      Start-Sleep -Seconds 1
    }
    if (-not $p.HasExited) {
      taskkill /PID $p.Id /T /F | Out-Null # also stops the waiting CLI and frees its callback port
      if (-not $signedIn) {
        Write-Output "TIMEOUT: sign-in for $slot was not approved within $WaitSeconds s. Nothing changed."
        exit 2
      }
    }
    $text = if (Test-Path $log) { Get-Content $log -Raw } else { '' }
    if ($text -notmatch $okPattern) {
      Show-Page "result-$slot" 'failed' 'Not connected' "<p>The Supabase sign-in did not finish. Go back to $Client and try again.</p>"
      Write-Output "FAILED: $slot`n$text"
      exit 1
    }
    if ($Client -ne 'claude') {
      Show-Page "result-$slot" 'ok' "Signed in &mdash; $slot" '<p>Go back to Codex and start a new thread; it checks this account for duplicates there.</p>'
      Write-Output "CONNECTED-UNVERIFIED: $slot"
      exit 0
    }

    Show-Page 'checking' 'checking' 'Checking this account&hellip;' '<p>Making sure it is not already connected in another slot.</p><p>The result opens in a new tab in about 20 seconds.</p>'
    $new = Get-Orgs $slot
    if (-not $new) {
      Show-Page "result-$slot" 'failed' "Connected &mdash; $slot" '<p>The account could not be checked for duplicates. Go back to Claude Code and ask it to show the connected accounts.</p>'
      Write-Output "CONNECTED-UNVERIFIED: $slot"
      exit 0
    }
    $newIds = @($new | ForEach-Object { $_.id })
    $owner = $null
    foreach ($n in 1..3) {
      $other = "supabase-$n"
      if ($other -eq $slot) { continue }
      $known = (Read-Labels)."claude/$other"
      if ($known -and $known.orgId) {
        if ($newIds -notcontains $known.orgId) { continue }
        if (Test-Connected $other) { $owner = $other; break }
        Remove-Label "claude/$other" # stale: that slot was signed out outside the plugin
        continue
      }
      if (-not (Test-Connected $other)) { continue }
      $o = Get-Orgs $other # connected before the plugin saved its organization
      if (-not $o) { continue }
      Set-Label "claude/$other" $o[0].name $o[0].id $null
      if (@($o | Where-Object { $newIds -contains $_.id }).Count) { $owner = $other; break }
    }
    $names = ($new | ForEach-Object { [System.Net.WebUtility]::HtmlEncode($_.name) }) -join ', '

    if ($owner) {
      & (Get-Cli) mcp logout $Server 2>&1 | Out-Null
      $hint = if ($new.Count -gt 1) {
        "<p>This account has other organizations ($names). Ask Claude Code to add an account again and choose an organization that is not connected yet on the approval page.</p>"
      } else {
        '<p>This account has no other organization to add. Sign out of supabase.com in this browser, then add an account again with a different email.</p>'
      }
      Show-Page "result-$slot" 'refused' 'Not connected' "<p><b>$names</b> is already connected in <b>$owner</b>, so it was not added again.</p>$hint"
      Write-Output "DUPLICATE: $slot refused, organization $names is already in $owner. Slot signed out. Organizations of this account: $($new.Count)"
      exit 3
    }

    Set-Label "claude/$slot" $new[0].name $new[0].id $null
    Show-Page "result-$slot" 'ok' 'Connected' "<p><b>$names</b> is now connected in <b>$slot</b>.</p><p>You can close this tab and go back to Claude Code.</p>"
    Write-Output "CONNECTED: $slot = $names"
  }
  'disconnect' {
    & (Get-Cli) mcp logout $Server 2>&1 | Write-Output
    Remove-Label "$Client/$slot"
    Write-Output "DISCONNECTED: $slot"
  }
  'orgs' { $o = Get-Orgs $slot; if ($o) { ConvertTo-Json @{ organizations = $o } -Compress -Depth 4 } else { Write-Output 'ERROR: could not read organizations' } }
  'label' {
    $k = "$Client/$slot"; $cur = (Read-Labels).$k
    Set-Label $k $(if ($cur) { $cur.organization }) $(if ($cur) { $cur.orgId }) $Email
    Write-Output "LABELED: $slot = $Email"
  }
  'labels' {
    # Each program keeps its own sign-ins, so show only this program's slots.
    $own = New-Object psobject
    foreach ($pr in (Read-Labels).PSObject.Properties) {
      if ($pr.Name -like "$Client/*") { $own | Add-Member -NotePropertyName $pr.Name -NotePropertyValue $pr.Value }
    }
    $own | ConvertTo-Json -Depth 4
  }
}
