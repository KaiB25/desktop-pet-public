# Tiếng báo, dùng file có sẵn của Windows. alarm (hết hẹn giờ): lặp tới khi bấm OK, tối đa 30 giây · bell (nhắc nhở, lịch): kêu một lần, 1 phút sau chưa bấm OK thì kêu thêm lần nữa
# · soft (pin yếu): nhẹ, một lần. Âm lượng: $cfg.volume (0–1), $cfg.mute. Dot-source từ pet.ps1.
$soundFiles = @{ alarm = 'Alarm01.wav'; bell = 'Windows Notify Calendar.wav'; soft = 'Windows Background.wav' }
$script:player = $null; $script:alarmEnd = $null; $script:lastSound = ''
function Play-Sound([string]$kind) {
  if ($cfg.mute -or $cfg.volume -le 0) { return }
  if ($script:alarmEnd -and $kind -ne 'alarm') { return }   # chuông báo thức đang kêu thì không chen ngang
  Stop-Sound; $script:lastSound = $kind
  if ($kind -eq 'alarm') { $script:alarmEnd = (Get-Date).AddSeconds(30) }
  if ($Demo) { return }   # bản thử không phát tiếng thật
  try {
    $level = $cfg.volume * $cfg.volume * ($kind -eq 'soft' ? 0.4 : 1.0)   # bình phương: tai nghe thấy to dần đều theo thanh trượt
    $script:player = [System.Media.SoundPlayer]::new([IO.MemoryStream]::new([PetSound]::Load("$env:WINDIR\Media\$($soundFiles[$kind])", $level)))
    if ($kind -eq 'alarm') { $script:player.PlayLooping() } else { $script:player.Play() }
  } catch { $script:alarmEnd = $null; [System.Media.SystemSounds]::Exclamation.Play() }   # máy thiếu file: dùng tiếng hệ thống
}
function Stop-Sound { if ($script:player) { $script:player.Stop(); $script:player.Dispose(); $script:player = $null }; $script:alarmEnd = $null }
function Update-Sound([datetime]$now) {   # mỗi giây
  if ($script:alarmEnd -and $now -ge $script:alarmEnd) { Stop-Sound }
  $late = @($script:notes | Where-Object { $_.Sound -eq 'bell' -and -not $_.Again -and ($now - $_.At).TotalSeconds -ge 60 })
  if ($late) { foreach ($n in $late) { $n.Again = $true }; Play-Sound 'bell' }
}
