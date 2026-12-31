# Hàm không có giao diện (test bằng test.ps1): đọc giờ người dùng gõ, đọc file lịch .ics

# "14:30" / "14h30" / "9h" / "3 giờ chiều" / "9 giờ rưỡi" = hôm nay (đã qua thì ngày mai);
# "31/12 8:00"; "31/12/2026 8:00"; "+15" = sau 15 phút
function ConvertFrom-When([string]$s, [datetime]$now = (Get-Date)) {
  $pm = $s -match '(chiều|tối)' -or $s -match '(?i)\d\s*pm\b'; $am = $s -match '(?i)\d\s*am\b'
  $s = $s -replace '(?i)\s*(am|pm)\b', ''
  $s = $s.Trim() -replace '\s*(sáng|trưa|chiều|tối)\b', '' -replace '(\d)\s*giờ\s*rưỡi', '$1:30' -replace '(\d)\s*giờ\s*(\d{1,2})(\s*phút)?', '$1:$2' -replace '(\d)\s*giờ', '$1:00'
  $s = ($s -replace '(\d)\s*[hH]\s*(\d{1,2})', '$1:$2') -replace '^(\d{1,2})\s*[hH]$', '$1:00'
  if ($s -match '^\+(\d+)$') { return $now.AddMinutes([int]$Matches[1]) }
  if (($pm -or $am) -and $s.Trim() -match '^\d{1,2}$') { $s = "$($s.Trim()):00" }   # "3pm"
  $dt = [datetime]::MinValue
  $ok = [datetime]::TryParseExact($s.Trim(), [string[]]@('H:m', 'd/M H:m', 'd/M/yyyy H:m'),
    [cultureinfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$dt)
  if (-not $ok) { return $null }
  if ($pm -and $dt.Hour -lt 12) { $dt = $dt.AddHours(12) }
  if ($am -and $dt.Hour -eq 12) { $dt = $dt.AddHours(-12) }
  if ($s -notmatch '/') { $dt = $now.Date + $dt.TimeOfDay; if ($dt -le $now) { $dt = $dt.AddDays(1) } }
  elseif ($s -notmatch '/\d{4}') { $dt = [datetime]::new($now.Year, $dt.Month, $dt.Day, $dt.Hour, $dt.Minute, 0) }
  $dt
}

# Các ngày lặp của một sự kiện (giờ treo tường của nó) nằm trong [from, to]. $until: hết hạn, cùng loại giờ.
# shortcut: chưa hiểu BYSETPOS và lặp theo giờ/phút (Google không tạo ra), gặp thì chỉ trả ngày đầu; cần thì viết thêm ở đây
function Get-Repeat([datetime]$start, [string]$rule, [datetime]$from, [datetime]$to, [datetime]$until = [datetime]::MaxValue) {
  $r = @{}; foreach ($p in $rule -split ';') { $k, $v = $p -split '=', 2; $r[$k] = $v }
  if ($r.BYSETPOS -or $r.FREQ -notin 'DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY') { return $start }
  # $r['COUNT'], không viết $r.COUNT: thiếu khoá thì PowerShell trả về số khoá của bảng
  $names = 'SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'; $step = [Math]::Max(1, [int]$r.INTERVAL); $max = $r['COUNT'] ? [int]$r['COUNT'] : [int]::MaxValue
  $by = @(if ($r.BYDAY) { foreach ($x in $r.BYDAY -split ',') { if ($x -match '^([+-]?\d+)?(\w\w)$') { , @([int]$Matches[1], [array]::IndexOf($names, $Matches[2])) } } })
  $mdays = @(if ($r.BYMONTHDAY) { $r.BYMONTHDAY -split ',' | ForEach-Object { [int]$_ } }); $months = @(if ($r.BYMONTH) { $r.BYMONTH -split ',' | ForEach-Object { [int]$_ } })
  if ($r.FREQ -eq 'WEEKLY' -and -not $by) { $by = , @(0, [int]$start.DayOfWeek) }
  if ($r.FREQ -in 'MONTHLY', 'YEARLY' -and -not $by -and -not $mdays) { $mdays = @($start.Day) }
  if ($r.FREQ -eq 'YEARLY' -and -not $months) { $months = @($start.Month) }
  $wk = $r.WKST ? [array]::IndexOf($names, $r.WKST) : 1; $weekOf = { param($d) $d.AddDays(-((([int]$d.DayOfWeek) - $wk + 7) % 7)) }; $week0 = & $weekOf $start.Date
  $d = $r['COUNT'] -or $from.Date -lt $start.Date ? $start.Date : $from.Date   # có COUNT thì phải đếm từ buổi đầu
  $end = $to -lt $until ? $to : $until; $n = 0
  for (; $d -le $end.Date; $d = $d.AddDays(1)) {
    $gap = switch ($r.FREQ) { 'DAILY' { ($d - $start.Date).Days } 'WEEKLY' { ((& $weekOf $d) - $week0).Days / 7 } 'MONTHLY' { ($d.Year - $start.Year) * 12 + $d.Month - $start.Month } 'YEARLY' { $d.Year - $start.Year } }
    if ($gap % $step -or ($months -and $d.Month -notin $months)) { continue }
    $len = [datetime]::DaysInMonth($d.Year, $d.Month)
    if ($mdays -and $d.Day -notin $mdays -and ($d.Day - $len - 1) -notin $mdays) { continue }
    if ($by) { $ok = $false; foreach ($x in $by) { if ($x[1] -eq [int]$d.DayOfWeek -and ($x[0] -eq 0 -or $x[0] -eq [Math]::Ceiling($d.Day / 7) -or $x[0] -eq -[Math]::Ceiling(($len - $d.Day + 1) / 7))) { $ok = $true } }; if (-not $ok) { continue } }
    if (++$n -gt $max) { return }
    $at = $d + $start.TimeOfDay; if ($at -ge $from -and $at -le $end) { $at }
  }
}
# một mốc giờ trong .ics: phần tham số (;TZID=…), ngày, giờ, có Z hay không → giờ treo tường + múi giờ của nó
$icsZones = @{}
function Get-IcsStamp([string]$param, [string]$day, [string]$time, [bool]$utc) {
  $zone = $utc ? [TimeZoneInfo]::Utc : [TimeZoneInfo]::Local
  if (-not $utc -and $param -match 'TZID="?([^;:"]+)') { $id = $Matches[1]; if (-not $icsZones.ContainsKey($id)) { $icsZones[$id] = try { [TimeZoneInfo]::FindSystemTimeZoneById($id) } catch { [TimeZoneInfo]::Local } }; $zone = $icsZones[$id] }
  @{ Wall = [datetime]::ParseExact($day + ($time ? $time : '000000'), 'yyyyMMddHHmmss', [cultureinfo]::InvariantCulture); Zone = $zone }
}
function ConvertTo-Here([datetime]$wall, $zone) {
  $wall = [datetime]::SpecifyKind($wall, 'Unspecified')   # ngày tính từ Get-Date mang nhãn Local, ConvertTime sẽ từ chối
  if ($zone -eq [TimeZoneInfo]::Local) { return $wall }
  if ($zone.IsInvalidTime($wall)) { $wall = $wall.AddHours(1) }   # rơi đúng giờ bị bỏ qua khi đổi giờ mùa hè
  [TimeZoneInfo]::ConvertTime($wall, $zone, [TimeZoneInfo]::Local)
}
# File lịch .ics → sự kiện theo giờ máy. Có khoảng [from, to] thì sự kiện lặp được trải ra trong khoảng đó, trừ buổi đã xoá (EXDATE) hoặc dời (RECURRENCE-ID)
function ConvertFrom-Ics([string]$text, $from = $null, $to = $null) {
  $text = $text -replace "\r?\n[ \t]", ''   # nối dòng bị gập
  $all = [regex]::Matches($text, '(?s)BEGIN:VEVENT(.*?)END:VEVENT'); $stamp = '(;[^:\r\n]*)?:(\d{8})(?:T(\d{6})(Z)?)?'
  $moved = [Collections.Generic.HashSet[string]]::new()
  foreach ($m in $all) {
    $b = $m.Groups[1].Value; $x = $b.Contains("`nRECURRENCE-ID") ? [regex]::Match($b, "(?m)^RECURRENCE-ID$stamp") : $null
    if ($x.Success) { $s = Get-IcsStamp $x.Groups[1].Value $x.Groups[2].Value $x.Groups[3].Value $x.Groups[4].Success; [void]$moved.Add([regex]::Match($b, '(?m)^UID:(.*?)\r?$').Groups[1].Value + '|' + (ConvertTo-Here $s.Wall $s.Zone).ToString('s')) }
  }
  foreach ($m in $all) {
    $b = $m.Groups[1].Value
    $d = [regex]::Match($b, "(?m)^DTSTART$stamp")
    if (-not $d.Success -or $b.Contains("`nSTATUS:CANCELLED")) { continue }
    $allDay = -not $d.Groups[3].Success
    $s = Get-IcsStamp $d.Groups[1].Value $d.Groups[2].Value $d.Groups[3].Value $d.Groups[4].Success
    $uid = [regex]::Match($b, '(?m)^UID:(.*?)\r?$').Groups[1].Value
    $times = @(ConvertTo-Here $s.Wall $s.Zone); $rule = $null -ne $from -and $b.Contains("`nRRULE:") ? [regex]::Match($b, '(?m)^RRULE:(.*?)\r?$').Groups[1].Value : ''
    if ($rule) {
      $until = [datetime]::MaxValue
      if ($rule -match 'UNTIL=(\d{8})(?:T(\d{6})(Z)?)?') {
        $until = [datetime]::ParseExact($Matches[1] + ($Matches[2] ? $Matches[2] : '235959'), 'yyyyMMddHHmmss', [cultureinfo]::InvariantCulture)
        if ($Matches[3] -and -not $allDay) { $until = [TimeZoneInfo]::ConvertTime($until, [TimeZoneInfo]::Utc, $s.Zone) }
      }
      if ($until -lt $from.AddDays(-1)) { continue }
      $gone = @{}
      foreach ($x in [regex]::Matches($b, '(?m)^EXDATE(;[^:\r\n]*)?:(.*?)\r?$')) { foreach ($v in $x.Groups[2].Value -split ',') { if ($v -match '^(\d{8})(?:T(\d{6})(Z)?)?$') { $z = Get-IcsStamp $x.Groups[1].Value $Matches[1] $Matches[2] ([bool]$Matches[3]); $gone[(ConvertTo-Here $z.Wall $z.Zone).ToString('s')] = 1 } } }
      $times = @(Get-Repeat $s.Wall $rule $from.AddDays(-1) $to.AddDays(1) $until | ForEach-Object { ConvertTo-Here $_ $s.Zone } | Where-Object { -not $gone.ContainsKey($_.ToString('s')) -and -not $moved.Contains("$uid|$($_.ToString('s'))") })
    }
    $sum = $null
    foreach ($at in $times) {
      if ($null -ne $from -and ($at -lt $from -or $at -gt $to)) { continue }
      if ($null -eq $sum) { $sum = [regex]::Match($b, '(?m)^SUMMARY[^:\r\n]*:(.*?)\r?$').Groups[1].Value -replace '\\n', ' ' -replace '\\(.)', '$1' }
      [pscustomobject]@{ At = $at; Msg = $sum; AllDay = $allDay; Uid = $uid }
    }
  }
}
# Nhiều sự kiện cùng giờ → một thông báo: mỗi việc một dòng, tối đa 3 dòng rồi "+N"; cùng tên (có ở cả Google lẫn Hmm) chỉ tính một
function Format-Alert($events) {
  $names = @($events.Msg | Select-Object -Unique); $h = '{0:HH:mm}' -f $events[0].At
  if ($names.Count -eq 1) { return "$($names[0]) — $h" }
  $show = @($names | Select-Object -First 3 | ForEach-Object { "$h · " + ($_.Length -gt 17 ? $_.Substring(0, 16).TrimEnd() + '…' : $_) })
  ($show + @(if ($names.Count -gt 3) { "+$($names.Count - 3)" })) -join "`n"
}

# Lệnh bé tự làm (không cần Claude): "mở chat", "hẹn giờ 25 phút ...", "nhắc (tôi) (lúc) 14h30 họp", "nhắc sau 15 phút gọi khách"
function ConvertFrom-Command([string]$text, [datetime]$now = (Get-Date)) {
  $s = $text.Trim().TrimEnd('.', '!', '?', ' ')
  if ($s -match '^mở\s+(phiên\s+)?chat(\s+(vs\s*code|claude))?$' -or $s -match '^(?i)open\s+(the\s+)?((vs\s*code|claude)\s+)?chat(\s+in\s+vs\s*code)?$') { return @{ Kind = 'openchat' } }
  # English: "timer 25 min render", "set a timer for 25 minutes", "remind me at 3pm call client", "remind me in 15 min to drink water"
  if ($s -match '^(?i)(set\s+)?(a\s+)?timer\s+(for\s+)?(\d+(?:[.,]\d+)?)\s*(m|min|mins|minute|minutes)?\b\s*(.*)$') {
    return @{ Kind = 'timer'; Minutes = [double]($Matches[4] -replace ',', '.'); Msg = ($Matches[6] -replace '^(?i)(to|for)\s+', '').Trim() }
  }
  if ($s -match '^(?i)remind\s+me\s+(.+)$') {
    $rest = $Matches[1]
    if ($rest -match '^(?i)in\s+(\d+)\s*(m|min|mins|minute|minutes)\b\s*(.*)$') { return @{ Kind = 'remind'; At = $now.AddMinutes([int]$Matches[1]); Msg = ($Matches[3] -replace '^(?i)(to|that|about)\s+', '').Trim() } }
    $w = @(($rest -replace '^(?i)(at|on)\s+', '') -split '\s+')
    for ($n = [Math]::Min(3, $w.Count); $n -ge 1; $n--) {
      $at = ConvertFrom-When ($w[0..($n - 1)] -join ' ') $now
      if ($at) { return @{ Kind = 'remind'; At = $at; Msg = (($w | Select-Object -Skip $n) -join ' ') -replace '^(?i)(to|that|about)\s+', '' } }
    }
  }
  if ($s -match '^(hẹn giờ|đếm ngược|bấm giờ)\s+(\d+(?:[.,]\d+)?)\s*(phút|p)?\s*(.*)$') {
    return @{ Kind = 'timer'; Minutes = [double]($Matches[2] -replace ',', '.'); Msg = $Matches[4].Trim() }
  }
  if ($s -match '^nhắc(\s+(tôi|mình|em|anh|chị))?\s+(.+)$') {
    $rest = $Matches[3]
    if ($rest -match '^sau\s+(\d+)\s*(phút|p)\s*(.*)$') { return @{ Kind = 'remind'; At = $now.AddMinutes([int]$Matches[1]); Msg = $Matches[3].Trim() } }
    $w = @(($rest -replace '^(vào\s+)?lúc\s+|^vào\s+', '') -split '\s+')
    for ($n = [Math]::Min(4, $w.Count); $n -ge 1; $n--) {   # thử 4, 3, 2, 1 chữ đầu làm giờ
      $at = ConvertFrom-When ($w[0..($n - 1)] -join ' ') $now
      if ($at) { return @{ Kind = 'remind'; At = $at; Msg = (($w | Select-Object -Skip $n) -join ' ') -replace '^(để|là)\s+', '' } }
    }
  }
  $null
}

# Claude ngầm chỉ được "xin" mở bằng dòng OPEN: ...; bé tự kiểm tra rồi mới mở.
# Cho phép: URL http(s), file/thư mục có thật (trừ file chạy được), code:<đường dẫn> (mở trong VS Code), chat.
$script:BlockedExt = '\.(exe|bat|cmd|com|ps1|psm1|vbs|vbe|js|jse|wsf|wsh|msi|msp|lnk|url|scr|reg|hta|cpl|pif|jar|py|pyw|appref-ms)$'
function Resolve-OpenTarget([string]$t) {
  $t = $t.Trim().Trim('`', '"', "'")
  if ($t -eq 'chat') { return @{ Kind = 'chat' } }
  if ($t -match '^https?://\S+$') { return @{ Kind = 'url'; Target = $t } }
  $code = $t -match '^code:\s*(.+)$'
  if ($code) { $t = $Matches[1].Trim().Trim('"') }
  if ($t -notmatch '^[a-zA-Z]:\\' -or -not (Test-Path -LiteralPath $t)) { return $null }
  if (-not $code -and $t -match $script:BlockedExt) { return $null }
  @{ Kind = ($code ? 'code' : 'path'); Target = $t }
}
function Split-Reply([string]$reply) {
  $targets = @(); $keep = @()
  foreach ($l in $reply -split '\r?\n') {
    if ($l -match '^\s*OPEN:\s*(.+)$') { $r = Resolve-OpenTarget $Matches[1]; if ($r) { $targets += $r } } else { $keep += $l }
  }
  @{ Text = ($keep -join "`n").Trim(); Targets = $targets }
}

# Hmm-management /api/widget → task/khung giờ (start/end là ms UTC) thành giờ máy
function ConvertFrom-HmmFeed([string]$json) {
  foreach ($e in ($json | ConvertFrom-Json).events) {
    [pscustomobject]@{
      At = [DateTimeOffset]::FromUnixTimeMilliseconds([long]$e.start).LocalDateTime
      End = [DateTimeOffset]::FromUnixTimeMilliseconds([long]$e.end).LocalDateTime
      Msg = [string]$e.title; Project = [string]$e.project; AllDay = [bool]$e.allDay; Done = [bool]$e.done
      Color = $e.color ? [string]$e.color : '#50DC96'; Uid = "hmm|$($e.title)|$($e.start)"; Src = 'Hmm'
    }
  }
}
# Pin yếu: nhắc một lần khi xuống 20%, thêm một lần khi xuống 10%; sạc hoặc thay pin (trên 25%) thì tính lại từ đầu.
# $last = mức đã nhắc (0 = chưa); trả về mức mới và có cần nhắc không
function Test-LowBattery([int]$pct, [bool]$charging, [int]$last) {
  if ($charging -or $pct -gt 25) { return @{ Last = 0; Warn = $false } }
  $lv = $pct -le 10 ? 10 : ($pct -le 20 ? 20 : 0)
  if ($lv -and (-not $last -or $lv -lt $last)) { return @{ Last = $lv; Warn = $true } }
  @{ Last = $last; Warn = $false }
}
# Task đang chạy (có giờ, chưa xong, now nằm trong [At, End)) và task kế tiếp trong 2 giờ tới
function Get-TaskNow($events, [datetime]$now) {
  $timed = @($events | Where-Object { -not $_.AllDay -and -not $_.Done })
  $run = @($timed | Where-Object { $_.At -le $now -and $now -lt $_.End } | Sort-Object End)
  $next = $timed | Where-Object { $_.At -gt $now -and $_.At -le $now.AddHours(2) } | Sort-Object At | Select-Object -First 1
  @{ Running = $run | Select-Object -First 1; All = $run; Count = $run.Count; Next = $next }
}
