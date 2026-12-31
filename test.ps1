$ErrorActionPreference = 'Stop'
# Chạy: pwsh -File test.ps1  → in "OK" nếu đúng
. "$PSScriptRoot\lib.ps1"
function Check($got, $want, $name) { if ($got -ne $want) { throw "FAIL $name : '$got' <> '$want'" } }

$now = [datetime]'2026-12-28 10:00'
Check (ConvertFrom-When '14:30' $now) ([datetime]'2026-12-28 14:30') 'hôm nay'
Check (ConvertFrom-When '9:00' $now) ([datetime]'2026-12-29 09:00') 'đã qua -> mai'
Check (ConvertFrom-When '14h30' $now) ([datetime]'2026-12-28 14:30') '14h30'
Check (ConvertFrom-When '16h' $now) ([datetime]'2026-12-28 16:00') '16h'
Check (ConvertFrom-When '+15' $now) ([datetime]'2026-12-28 10:15') '+15'
Check (ConvertFrom-When '31/12 8:00' $now) ([datetime]'2026-12-31 08:00') 'ngày/tháng'
Check (ConvertFrom-When '2/1/2027 7:05' $now) ([datetime]'2027-01-02 07:05') 'đủ năm'
Check (ConvertFrom-When 'abc' $now) $null 'rác'
Check (ConvertFrom-When '3 giờ chiều' $now) ([datetime]'2026-12-28 15:00') 'giờ chiều'
Check (ConvertFrom-When '9 giờ rưỡi' $now) ([datetime]'2026-12-29 09:30') 'rưỡi'
Check (ConvertFrom-When '14 giờ 5 phút' $now) ([datetime]'2026-12-28 14:05') 'giờ phút'

# lệnh bé tự làm
$c = ConvertFrom-Command 'Nhắc tôi lúc 14h30 họp team.' $now
Check $c.Kind 'remind' 'nhắc kind'; Check $c.At ([datetime]'2026-12-28 14:30') 'nhắc giờ'; Check $c.Msg 'họp team' 'nhắc msg'
$c = ConvertFrom-Command 'nhắc 3 giờ chiều gọi khách' $now
Check $c.At ([datetime]'2026-12-28 15:00') 'nhắc chiều'; Check $c.Msg 'gọi khách' 'nhắc chiều msg'
$c = ConvertFrom-Command 'nhắc sau 15 phút uống nước' $now
Check $c.At ([datetime]'2026-12-28 10:15') 'nhắc sau'; Check $c.Msg 'uống nước' 'nhắc sau msg'
$c = ConvertFrom-Command 'nhắc 31/12 8:00 gửi báo cáo' $now
Check $c.At ([datetime]'2026-12-31 08:00') 'nhắc ngày'
$c = ConvertFrom-Command 'Hẹn giờ 25 phút render' $now
Check $c.Kind 'timer' 'timer'; Check $c.Minutes 25 'timer phút'; Check $c.Msg 'render' 'timer msg'
Check (ConvertFrom-Command 'mở chat VS Code' $now).Kind 'openchat' 'mở chat'
Check (ConvertFrom-Command 'tóm tắt file kịch bản giúp tôi' $now) $null 'không phải lệnh'
Check (ConvertFrom-Command 'nhắc lại cho tôi ý chính' $now) $null 'nhắc không có giờ'

# mở an toàn
$sp = Split-Reply "Xong rồi.`nOPEN: https://example.com`nOPEN: $PSScriptRoot`nOPEN: C:\Windows\System32\calc.exe`nOPEN: code:$PSScriptRoot\lib.ps1`nOPEN: chat`nOPEN: C:\khong\co\gi"
Check $sp.Text 'Xong rồi.' 'bỏ dòng OPEN'
Check (($sp.Targets | ForEach-Object Kind) -join ',') 'url,path,code,chat' 'chặn exe + đường dẫn không có'

$ics = "BEGIN:VCALENDAR`r`nBEGIN:VEVENT`r`nUID:a1`r`nDTSTART:20261228T020000Z`r`nSUMMARY:Họp team\, sáng`r`nEND:VEVENT`r`n" +
  "BEGIN:VEVENT`r`nUID:a2`r`nDTSTART;VALUE=DATE:20261231`r`nSUMMARY:Giao thừa`r`nEND:VEVENT`r`n" +
  "BEGIN:VEVENT`r`nUID:a3`r`nDTSTART;TZID=Asia/Ho_Chi_Minh:20261228T150000`r`nSUMMARY:Gọi kh`r`n ách hàng`r`nEND:VEVENT`r`nEND:VCALENDAR"
$ev = @(ConvertFrom-Ics $ics)
Check $ev.Count 3 'số sự kiện'
Check $ev[0].At.ToUniversalTime() ([datetime]'2026-12-28 02:00') 'giờ UTC'
Check $ev[0].Msg 'Họp team, sáng' 'bỏ escape'
Check $ev[1].AllDay $true 'cả ngày'
Check $ev[1].At ([datetime]'2026-12-31') 'ngày cả ngày'
Check $ev[2].At.ToUniversalTime() ([datetime]'2026-12-28 08:00') 'TZID'
Check $ev[2].Msg 'Gọi khách hàng' 'dòng gập'
'OK'

# lịch lặp: trải ra trong khoảng cần, bỏ buổi đã xoá, dời hoặc huỷ
$day = { param($rule, $start, $a, $b, $until = [datetime]::MaxValue) (@(Get-Repeat ([datetime]$start) $rule ([datetime]$a) ([datetime]$b) $until) | ForEach-Object { $_.ToString('d\/M') }) -join ' ' }
Check (& $day 'FREQ=WEEKLY;WKST=MO;BYDAY=MO,WE' '2026-01-05 09:00' '2026-12-28' '2027-01-04 23:00') '28/12 30/12 4/1' 'hằng tuần'
Check (& $day 'FREQ=WEEKLY' '2026-12-01 09:00' '2026-12-28' '2027-01-06') '29/12 5/1' 'hằng tuần, theo thứ của buổi đầu'
Check (& $day 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU' '2026-12-01 09:00' '2026-12-01' '2027-01-01') '1/12 15/12 29/12' 'cách tuần'
Check (& $day 'FREQ=WEEKLY;COUNT=4;BYDAY=FR,SA' '2026-12-18 09:00' '2026-12-20' '2027-02-01') '25/12 26/12' 'đếm số buổi từ đầu'
Check (& $day 'FREQ=DAILY;INTERVAL=3' '2026-12-01 09:00' '2026-12-27' '2027-01-01') '28/12 31/12' '3 ngày một lần'
Check (& $day 'FREQ=DAILY' '2026-12-01 09:00' '2026-12-27' '2027-01-05' ([datetime]'2026-12-28 09:00')) '27/12 28/12' 'hết hạn, tính cả buổi cuối'
Check (& $day 'FREQ=MONTHLY;BYMONTHDAY=31' '2026-08-31 09:00' '2026-09-01' '2027-01-31 23:00') '31/10 31/12 31/1' 'hằng tháng ngày 31, tháng thiếu thì bỏ'
Check (& $day 'FREQ=MONTHLY;BYDAY=-1FR' '2026-10-30 09:00' '2026-11-01' '2026-12-31') '27/11 25/12' 'thứ sáu cuối tháng'
Check (& $day 'FREQ=YEARLY' '2020-12-30 09:00' '2026-12-01' '2027-01-31') '30/12' 'hằng năm'
$ics = "BEGIN:VCALENDAR`r`nBEGIN:VEVENT`r`nUID:w`r`nDTSTART;TZID=Asia/Ho_Chi_Minh:20261201T090000`r`nRRULE:FREQ=DAILY;UNTIL=20261231T020000Z`r`nEXDATE;TZID=Asia/Ho_Chi_Minh:20261229T090000`r`nSUMMARY:Họp`r`nEND:VEVENT`r`n" +
  "BEGIN:VEVENT`r`nUID:w`r`nRECURRENCE-ID;TZID=Asia/Ho_Chi_Minh:20261230T090000`r`nDTSTART;TZID=Asia/Ho_Chi_Minh:20261230T150000`r`nSUMMARY:Họp (dời)`r`nEND:VEVENT`r`n" +
  "BEGIN:VEVENT`r`nUID:c`r`nSTATUS:CANCELLED`r`nDTSTART:20261229T020000Z`r`nSUMMARY:Huỷ`r`nEND:VEVENT`r`nEND:VCALENDAR"
$got = @(ConvertFrom-Ics $ics ([datetime]::SpecifyKind([datetime]'2026-12-28', 'Local')) ([datetime]'2027-01-04') | Sort-Object At | ForEach-Object { $_.At.ToUniversalTime().ToString('dd HH:mm ') + $_.Msg }) -join ', '
Check $got '28 02:00 Họp, 30 08:00 Họp (dời), 31 02:00 Họp' 'xoá, dời, huỷ, hết hạn'
$la = "BEGIN:VEVENT`r`nUID:la`r`nDTSTART;TZID=America/Los_Angeles:20261201T180000`r`nRRULE:FREQ=WEEKLY`r`nSUMMARY:LA`r`nEND:VEVENT"
Check @(ConvertFrom-Ics $la ([datetime]::SpecifyKind([datetime]'2026-12-28', 'Local')) ([datetime]'2027-01-02'))[0].At.ToUniversalTime() ([datetime]'2026-12-30 02:00') 'lặp ở múi giờ khác'
$same = 'A', 'B', 'A', 'C', 'D', 'E' | ForEach-Object { [pscustomobject]@{ At = [datetime]'2026-12-28 09:00'; Msg = $_ } }
Check (Format-Alert $same) "09:00 · A`n09:00 · B`n09:00 · C`n+2" 'gộp thông báo cùng giờ'
Check (Format-Alert @($same[0])) 'A — 09:00' 'một sự kiện'
'OK lich lap'

# Hmm feed
$ms = { param($s) [DateTimeOffset]::new([datetime]$s).ToUnixTimeMilliseconds() }
$feed = @{ now = 0; events = @(
  @{ title = 'Dựng V2'; start = (& $ms '2026-12-28 09:30'); end = (& $ms '2026-12-28 10:30'); color = '#e76624'; project = 'DQM' },
  @{ title = 'Xong rồi'; start = (& $ms '2026-12-28 09:00'); end = (& $ms '2026-12-28 11:00'); done = $true; color = '#338ced' },
  @{ title = 'Cả ngày'; start = (& $ms '2026-12-28'); end = (& $ms '2026-12-29'); allDay = $true; color = '#338ced' },
  @{ title = 'Họp'; start = (& $ms '2026-12-28 11:15'); end = (& $ms '2026-12-28 12:00'); color = '#00a888' }) } | ConvertTo-Json -Depth 4
$hm = @(ConvertFrom-HmmFeed $feed)
Check $hm.Count 4 'hmm số'
Check $hm[0].At ([datetime]'2026-12-28 09:30') 'hmm giờ'
Check $hm[0].Project 'DQM' 'hmm dự án'
$tn = Get-TaskNow $hm ([datetime]'2026-12-28 10:00')
Check $tn.Running.Msg 'Dựng V2' 'đang chạy (bỏ task xong + cả ngày)'
Check $tn.Count 1 'số đang chạy'; Check @($tn.All).Count 1 'danh sách đang chạy'
Check $tn.Next.Msg 'Họp' 'kế tiếp trong 2h'
Check (Get-TaskNow $hm ([datetime]'2026-12-28 07:00')).Next $null 'ngoài 2h thì không có'
'OK hmm'

# English commands
Check (ConvertFrom-When '3pm' $now) ([datetime]'2026-12-28 15:00') '3pm'
Check (ConvertFrom-When '2:30 pm' $now) ([datetime]'2026-12-28 14:30') '2:30 pm'
Check (ConvertFrom-When '12 am' $now) ([datetime]'2026-12-29 00:00') '12 am'
$c = ConvertFrom-Command 'Remind me at 3pm call the client.' $now
Check $c.Kind 'remind' 'en remind'; Check $c.At ([datetime]'2026-12-28 15:00') 'en remind at'; Check $c.Msg 'call the client' 'en remind msg'
$c = ConvertFrom-Command 'remind me in 15 minutes to drink water' $now
Check $c.At ([datetime]'2026-12-28 10:15') 'en remind in'; Check $c.Msg 'drink water' 'en remind in msg'
$c = ConvertFrom-Command 'set a timer for 25 minutes render' $now
Check $c.Kind 'timer' 'en timer'; Check $c.Minutes 25 'en timer min'; Check $c.Msg 'render' 'en timer msg'
$c = ConvertFrom-Command 'timer 10 min' $now
Check $c.Minutes 10 'en timer short'; Check $c.Msg '' 'en timer no msg'
Check (ConvertFrom-Command 'open chat' $now).Kind 'openchat' 'en open chat'
Check (ConvertFrom-Command 'summarize the DQM script for me' $now) $null 'en not a command'
'OK en'

# pin yếu: nhắc ở 20% và 10%, mỗi mức một lần; sạc xong thì tính lại
$told = 0; $warned = foreach ($p in 40, 20, 19, 15, 10, 9, 5, 22, 18, 90, 20) { $r = Test-LowBattery $p $false $told; $told = $r.Last; if ($r.Warn) { $p } }
Check ($warned -join ',') '20,10,20' 'các mức nhắc pin'
Check (Test-LowBattery 5 $true 0).Warn $false 'đang sạc thì không nhắc'
'OK pin'

# tiếng báo: âm lượng chỉnh đúng mức đỉnh, file vẫn là .wav hợp lệ và phát được
. "$PSScriptRoot\native.ps1"
foreach ($f in 'Alarm01', 'Windows Notify Calendar', 'Windows Background') {
  foreach ($v in 1.0, 0.25) {
    $wav = [PetSound]::Load("$env:WINDIR\Media\$f.wav", $v); $at = [Text.Encoding]::Latin1.GetString($wav).IndexOf('data') + 8; $n = [BitConverter]::ToInt32($wav, $at - 4)
    $s = [int16[]]::new($n / 2); [Buffer]::BlockCopy($wav, $at, $s, 0, $n - $n % 2); $m = $s | Measure-Object -Maximum -Minimum; Check ([Math]::Abs([Math]::Max($m.Maximum, -$m.Minimum) - 29000 * $v) -le 2) $true "$f mức $v"
  }
  [System.Media.SoundPlayer]::new([IO.MemoryStream]::new([PetSound]::Load("$env:WINDIR\Media\$f.wav", 0.0))).Load()
}
'OK am bao'

# vòng cung icon: đối xứng trái–phải, tối đa 9 icon vòng trong, 22 icon thì sang vòng ngoài
. "$PSScriptRoot\native.ps1"
. "$PSScriptRoot\launcher.ps1"
$a = Get-ArcPoints 8
Check $a.Count 8 'arc số icon'
Check ([Math]::Round($a[0][0] + $a[7][0], 6)) 0 'arc đối xứng'
Check ([Math]::Round([Math]::Sqrt($a[3][0] * $a[3][0] + $a[3][1] * $a[3][1]))) 140 'arc bán kính'
$b = Get-ArcPoints 22
Check $b.Count 22 'arc 2 vòng'
Check ([Math]::Round([Math]::Sqrt($b[9][0] * $b[9][0] + $b[9][1] * $b[9][1]))) 200 'arc vòng ngoài'
'OK arc'

# né cửa sổ: chỗ mới ngẫu nhiên, không bị đè, nằm gọn trong màn hình; full screen mới sang màn khác
Add-Type -AssemblyName System.Drawing, PresentationCore
. "$PSScriptRoot\place.ps1"
$m1 = [Drawing.Rectangle]::new(0, 0, 1920, 1160); $m2 = [Drawing.Rectangle]::new(1920, -362, 1200, 1880); $pet = [Drawing.Rectangle]::new(1690, 900, 204, 235)
$half = [Drawing.Rectangle]::new(900, 100, 1020, 1060); $full = [Drawing.Rectangle]::new(-8, -8, 1936, 1176); $seen = @{}
foreach ($i in 1..60) {
  $p = Find-Spot @($m1, $m2) $m1 $half $pet 95; $b = [Drawing.Rectangle]::new($p, $pet.Size); $seen["$p"] = 1
  Check (Get-Overlap $b $half) 0 'cửa sổ thường: không bị đè'; Check ($m1.Contains($b)) $true 'cửa sổ thường: ở lại màn 1'
  $p = Find-Spot @($m1, $m2) $m1 $full $pet 95; $b = [Drawing.Rectangle]::new($p, $pet.Size)
  Check (Get-Overlap $b $full) 0 'full screen: không bị đè'; Check ($m2.Contains($b)) $true 'full screen: sang màn 2'
}
Check ($seen.Count -gt 10) $true 'vị trí ngẫu nhiên'
Check (Find-Spot @($m1) $m1 $full $pet 95) $null '1 màn hình + full screen: đứng yên'
Check ($ease60.GetSplineProgress(0.1) -lt 0.05 -and $ease60.GetSplineProgress(0.9) -gt 0.95) $true 'ease in/out'
'OK place'

# bản dịch: mọi chữ hiện cho người dùng phải có tiếng Việt, và giữ đủ {0} {1}
$cfg = @{ lang = 'vi' }; $src = [IO.File]::ReadAllText("$PSScriptRoot\i18n.ps1"); $end = $src.IndexOf('function Tr('); . ([scriptblock]::Create($src.Substring(0, $end)))
$show = 'Talk', 'Tr', 'Set-Status', 'New-Dlg', 'Ask', 'Add-Btn', 'Add-Text', 'Add-Msg', 'Push-Note', 'Add-LensBtn', 'Add-Tiles', 'Add-Line2'
$missing = foreach ($name in 'pet', 'heroes', 'battery', 'launcher', 'magnifier', 'place', 'options', 'sound') {
  $ast = [Management.Automation.Language.Parser]::ParseFile("$PSScriptRoot\$name.ps1", [ref]$null, [ref]$null)
  $texts = foreach ($cmd in $ast.FindAll({ $args[0] -is [Management.Automation.Language.CommandAst] -and $args[0].GetCommandName() -in $show }, $true)) {
    foreach ($el in $cmd.CommandElements | Select-Object -Skip 1) { $el.FindAll({ $args[0] -is [Management.Automation.Language.StringConstantExpressionAst] -and $args[0].StringConstantType -ne 'BareWord' }, $false) | ForEach-Object Value }
  }
  $texts += foreach ($m in $ast.FindAll({ $args[0] -is [Management.Automation.Language.AssignmentStatementAst] -and $args[0].Left.Extent.Text -match '^\$lines' }, $true)) { $m.Right.FindAll({ $args[0] -is [Management.Automation.Language.StringConstantExpressionAst] -and $args[0].StringConstantType -ne 'BareWord' }, $true) | ForEach-Object Value }
  $texts | Where-Object { $_ -cmatch '[A-Z][a-z]+.*' -and $_ -notmatch '^#|^\{0|^\$|^[A-Z][a-z]+(Visible|Collapsed)|wav|Segoe|^E:|^http|^Msg$|^Visible$|^Hidden$|^Hmm$' -and -not $viText.ContainsKey($_) } | Sort-Object -Unique | ForEach-Object { "${name}: $_" }
}
$missing = @($missing) + @([regex]::Matches([IO.File]::ReadAllText("$PSScriptRoot\heroes.ps1"), "(?:Name|Hello) = '((?:[^']|'')+)'") | ForEach-Object { $_.Groups[1].Value.Replace("''", "'") } | Where-Object { -not $viText.ContainsKey($_) })
# bỏ qua dữ liệu mẫu của các bản thử
$missing = @($missing | Where-Object { $_ -notmatch 'Team meeting|Render V2|Summarize|remind me at|call the client|Edit DQM|Task [ABC]' })
Check ($missing -join ' | ') '' 'thiếu bản dịch'
foreach ($k in $viText.Keys) { $a = ([regex]::Matches($k, '\{\d') | ForEach-Object Value | Sort-Object) -join ''; $b = ([regex]::Matches($viText[$k], '\{\d') | ForEach-Object Value | Sort-Object) -join ''; Check $b $a "số chỗ trống trong '$k'" }
"OK i18n ($($viText.Count))"
