# Pin thiết bị không dây: hỏi thẳng thiết bị qua HID (chỉ đọc), chạy ở luồng nền để không khựng hoạt hình.
# Đọc được: chuột/bàn phím Logitech (HID++ 2.0), tai nghe Corsair VOID/HS70, bàn phím S98Pro 2.4 GHz, thiết bị Bluetooth mà Windows có báo pin.
# cứ 30 phút hỏi một lần (lần đầu sau 15 giây); gọi mỗi giây từ Update-EverySecond
$script:batts = @(); $script:battTask = $null; $script:battNext = (Get-Date).AddSeconds(15); $script:battTold = @{}
function Update-Battery([datetime]$now) {
  if (-not $cfg.battery) { return }
  if (-not $script:battTask -and $now -ge $script:battNext) { $script:battNext = $now.AddMinutes(30); $script:battTask = [PetBattery]::ReadAsync() }
  if (-not $script:battTask -or -not $script:battTask.IsCompleted) { return }
  if ($script:battTask.Status -eq 'RanToCompletion') {
    $script:batts = @($script:battTask.Result)
    if ($script:optWin) { Update-BatteryRows }
  }
  $script:battTask = $null
  foreach ($b in $script:batts) {
    $r = Test-LowBattery $b.Percent $b.Charging ([int]$script:battTold[$b.Id]); $script:battTold[$b.Id] = $r.Last
    if ($r.Warn) { Push-BatteryNote $b }
  }
}
# tên hãng đặt rất dài: bỏ phần mô tả chung
function Format-Device([string]$name) { $n = ($name -replace '(?i)\b(wireless|gaming|mouse|headset|keyboard|lightspeed|hands-free|ag)\b', ' ' -replace '\s+', ' ').Trim(); $n ? $n : $name }

function Push-BatteryNote($device) {
  $msg = (Tr '{0}: {1}% left. Time to charge it or change the battery!') -f (Format-Device $device.Name), $device.Percent
  Push-Note 'Low battery' $msg -Sound 'soft' -DeviceIcon (Get-BatteryIcon $device)
}
# Vector paths for the notification header. Match before Format-Device strips the device type.
function Get-BatteryIcon($device) {
  switch -Regex ("$(([string]$device.Id).Split('|')[0]) $($device.Name)") {
    'headset|headphone|earbuds?|airpods|HS70|tai nghe' { return 'M3,13 V11 A9,9 0 0 1 21,11 V13 M3,12 H7 V21 H5 Q3,21 3,19 Z M21,12 H17 V21 H19 Q21,21 21,19 Z' }
    'keyboard|S98Pro|bàn phím' { return 'M1,5 H23 V19 H1 Z M5,9 h0.5 M9,9 h0.5 M13,9 h0.5 M17,9 h0.5 M6,12 h0.5 M10,12 h0.5 M14,12 h0.5 M18,12 h0.5 M8,15.5 H16' }
    'mouse|G304|G305|chuột' { return 'M5,9 A7,7 0 0 1 19,9 V15 A7,7 0 0 1 5,15 Z M12,2 V10 M5,10 H19' }
    default { return 'M2,6 H20 V18 H2 Z M23,10 V14 M6,10 V14' }
  }
}
