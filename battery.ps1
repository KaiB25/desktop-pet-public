# Pin thiết bị không dây: hỏi thẳng thiết bị qua HID (chỉ đọc), chạy ở luồng nền để không khựng hoạt hình.
# Đọc được: chuột/bàn phím Logitech (HID++ 2.0), tai nghe Corsair VOID/HS70, thiết bị Bluetooth mà Windows có báo pin.
# cứ 5 phút hỏi một lần (lần đầu sau 15 giây); gọi mỗi giây từ Update-EverySecond
$script:batts = @(); $script:battTask = $null; $script:battNext = (Get-Date).AddSeconds(15); $script:battTold = @{}
function Update-Battery([datetime]$now) {
  if (-not $cfg.battery) { return }
  if (-not $script:battTask -and $now -ge $script:battNext) { $script:battNext = $now.AddMinutes(5); $script:battTask = [PetBattery]::ReadAsync() }
  if (-not $script:battTask -or -not $script:battTask.IsCompleted) { return }
  if ($script:battTask.Status -eq 'RanToCompletion') { $script:batts = @($script:battTask.Result) }
  $script:battTask = $null
  foreach ($b in $script:batts) {
    $r = Test-LowBattery $b.Percent $b.Charging ([int]$script:battTold[$b.Id]); $script:battTold[$b.Id] = $r.Last
    if ($r.Warn) { Push-Note 'Low battery' ((Tr '{0}: {1}% left. Time to charge it or change the battery!') -f (Format-Device $b.Name), $b.Percent) -Sound 'soft' }
  }
}
# tên hãng đặt rất dài: bỏ phần mô tả chung
function Format-Device([string]$name) { $n = ($name -replace '(?i)\b(wireless|gaming|mouse|headset|keyboard|lightspeed|hands-free|ag)\b', ' ' -replace '\s+', ' ').Trim(); $n ? $n : $name }
