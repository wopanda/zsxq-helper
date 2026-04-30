param(
  [Parameter(Mandatory=$true)]
  [string]$ContentFile,

  [string]$GroupId = "88882145588452",
  [string]$GroupUrl = "https://wx.zsxq.com/group/88882145588452"
)

# opencli prints non-fatal notices to stderr. Keep native-command stderr from
# becoming a terminating PowerShell error; this script checks LASTEXITCODE itself.
$ErrorActionPreference = "Continue"
$PSNativeCommandUseErrorActionPreference = $false

if (!(Test-Path $ContentFile)) {
  throw "Content file not found: $ContentFile"
}

function Run-OpenCli {
  param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Args)
  & opencli @Args
  if ($LASTEXITCODE -ne 0) {
    throw "opencli failed: opencli $($Args -join ' ')"
  }
}

Write-Host "[zsxq] checking existing browser state..."
$state = (& opencli browser state 2>$null | Out-String)

if ($LASTEXITCODE -ne 0 -or $state -match "url: about:blank" -or $state -notmatch "wx\.zsxq\.com") {
  Write-Host "[zsxq] current tab is not a usable zsxq page, navigating current automation tab..."
  Run-OpenCli browser open $GroupUrl | Out-Host
  Start-Sleep -Seconds 2
} elseif ($state -notmatch [regex]::Escape("/group/$GroupId")) {
  Write-Host "[zsxq] zsxq is open but not target group, navigating current automation tab..."
  Run-OpenCli browser open $GroupUrl | Out-Host
  Start-Sleep -Seconds 2
} else {
  Write-Host "[zsxq] reusing current target group page."
}

$state = (& opencli browser state | Out-String)
if ($state -notmatch "点击发表主题") {
  throw "Target page loaded, but publish entry was not found. Check login/page state."
}

# Extract the publish entry ref from the state output. Prefer the div containing 点击发表主题.
$publishRef = $null
foreach ($line in ($state -split "`n")) {
  if ($line -match "\[(\d+)\].*点击发表主题") {
    $publishRef = $Matches[1]
    break
  }
}
if (-not $publishRef) {
  throw "Could not find publish entry ref."
}

Write-Host "[zsxq] opening editor via ref $publishRef..."
Run-OpenCli browser click $publishRef | Out-Host
Start-Sleep -Seconds 1

$b64 = node -e "const fs=require('fs'); process.stdout.write(Buffer.from(fs.readFileSync(process.argv[1],'utf8'),'utf8').toString('base64'))" $ContentFile
$js = @"
(()=>{const el=document.querySelector('.ql-editor'); if(!el) return {ok:false,error:'editor not found'}; const text=new TextDecoder('utf-8').decode(Uint8Array.from(atob('$b64'),c=>c.charCodeAt(0))); const esc=s=>s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); el.focus(); el.classList.remove('ql-blank'); el.innerHTML=text.split(/\r?\n/).map(line=>line?'<p>'+esc(line)+'</p>':'<p><br></p>').join(''); el.dispatchEvent(new InputEvent('input',{bubbles:true,inputType:'insertText',data:text})); return {ok:true,len:el.innerText.length,tail:el.innerText.slice(-80)};})()
"@

Write-Host "[zsxq] filling editor..."
Run-OpenCli browser eval $js | Out-Host
Start-Sleep -Seconds 1

$state = (& opencli browser state | Out-String)
$replacementChar = [char]0xFFFD
if ($state.Contains($replacementChar)) {
  throw "Detected replacement character in page state; aborting."
}
if ($state -notmatch "#") {
  throw "No hashtag found in draft; aborting."
}
if ($state -match "保存一份|commit|备份|回退") {
  throw "Draft contains forbidden generic risk wording; aborting."
}

$publishButton = $null
foreach ($line in ($state -split "`n")) {
  if ($line -match "\[(\d+)\]<div>发布</div>") {
    $publishButton = $Matches[1]
  }
}
if (-not $publishButton) {
  throw "Could not find publish button ref."
}

Write-Host "[zsxq] publishing via ref $publishButton..."
Run-OpenCli browser click $publishButton | Out-Host
Start-Sleep -Seconds 3

$final = (& opencli browser state | Out-String)
if ($final -notmatch "/tags/") {
  Write-Warning "Published or submitted, but hashtag link was not visible in state. Please verify manually."
} else {
  Write-Host "[zsxq] published and hashtag link detected."
}
