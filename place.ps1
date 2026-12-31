# Chỗ đứng của bé: né cửa sổ đang làm việc ($cfg.dodge) và luôn-trên-cùng hay chỉ hiện ở desktop ($cfg.onTop).
# Dot-source từ pet.ps1; Update-Place được vòng hoạt hình gọi ở mỗi khung hình.
$script:fgSelf = [uint32]$PID; $script:fgFake = $null; $script:onDesk = $false; $script:isTop = $true
$script:lastFg = 0; $script:dodgeHold = 0; $script:dodgeSince = $null; $script:move = $null; $script:moves = 0

# ---------- dời bé: ease in/out 60% (kiểu After Effects), 6000 điểm/giây, tối thiểu 140 ms để mắt kịp thấy ----------
$ease60 = [Windows.Media.Animation.KeySpline]::new(0.6, 0, 0.4, 1)
function Move-Pet([double]$x, [double]$y, [switch]$Run, [string]$How = '') {   # $How: '' chạy, flash (blink.ps1), slide, portal (dash.ps1). Đừng đặt tên biến là Blink: trùng phép chớp mắt, khung hình chạy xen vào sẽ lấy nhầm
  Stop-Move
  $k = [Windows.PresentationSource]::FromVisual($w).CompositionTarget.TransformToDevice.M11
  $far = [Math]::Sqrt([Math]::Pow($x - $w.Left, 2) + [Math]::Pow($y - $w.Top, 2))
  $script:move = @{ X0 = $w.Left; Y0 = $w.Top; X1 = $x; Y1 = $y; K = $k; At = $clock.Elapsed.TotalMilliseconds; Dur = ($How -eq 'flash' ? 240.0 : ($How -eq 'portal' ? 1000.0 : ($How -eq 'slide' ? [Math]::Max(240.0, $far / 5) : [Math]::Max(140.0, $far / 6)))); Run = [bool]$Run; Last = 0.0
    How = $How; Gone = $false; Dir = ($x -lt $w.Left ? -1 : 1); H = [Windows.Interop.WindowInteropHelper]::new($w).Handle }
  $script:moves++
  $v = Get-BodyCenter; $cx = $w.Left + $v[0]; $cy = $w.Top + $v[1]
  switch ($How) {
    'flash' { Show-Flash $flashOut $cx $cy ([Math]::Atan2($y - $w.Top, $x - $w.Left)) }
    'slide' { Show-Trail $cx $cy ($x + $v[0]) ($y + $v[1]) }
    'portal' { Show-Portal $gateOut $cx $cy }
  }
}
function Get-BodyCenter { , @((125 * $cfg.petScale), (215 * $cfg.petScale)) }
function Get-BaseOpacity { $script:mag ? 1.0 : 0.85 }
function Stop-Move {
  switch ($script:move.How) {
    'flash' { $w.Opacity = Get-BaseOpacity }
    'slide' { End-Trail }
    'portal' { $w.Opacity = Get-BaseOpacity; $w.Content.RenderTransform = [Windows.Media.ScaleTransform]::new($cfg.petScale, $cfg.petScale); if (-not $script:move.Shut) { Close-Portal ($script:move.Gone ? $gateIn : $gateOut) } }
  }
  $script:move = $null
}
function Step-Move {
  $v = $script:move; $ms = $clock.Elapsed.TotalMilliseconds; if ($ms - $v.Last -lt 8) { return }; $v.Last = $ms   # dời cửa sổ làm nhịp quét gọi dồn: tối đa ~120 lần/giây
  $p = [Math]::Min(1.0, ($ms - $v.At) / $v.Dur)
  if ($v.How -eq 'portal') { if ($p -lt 1) { Step-Portal $v $p; return } }
  elseif ($v.How -eq 'flash') {   # mờ đi (30%) → nhảy thẳng tới đích → hiện ra
    if (-not $v.Gone -and $p -ge 0.3) { $v.Gone = $true; $w.Opacity = 0; $w.Left = $v.X1; $w.Top = $v.Y1; $c = Get-BodyCenter; Show-Flash $flashIn ($v.X1 + $c[0]) ($v.Y1 + $c[1]) $null }
    if ($p -lt 1) { $w.Opacity = (Get-BaseOpacity) * ($v.Gone ? ($p - 0.3) / 0.7 : 1 - $p / 0.3); return }
  } elseif ($p -lt 1) { $e = $ease60.GetSplineProgress($p); if ($v.How -eq 'slide') { Step-Trail $e }; [PetWin]::Move($v.H, [int](($v.X0 + ($v.X1 - $v.X0) * $e) * $v.K), [int](($v.Y0 + ($v.Y1 - $v.Y0) * $e) * $v.K)); return }
  $w.Left = $v.X1; $w.Top = $v.Y1; Stop-Move; if ($v.Run) { Start-Act 'hop' }
}
# ---------- tìm chỗ né ----------
# phần diện tích chung của 2 khung (px)
function Get-Overlap($a, $b) { $r = [Drawing.Rectangle]::Intersect($a, $b); [double]$r.Width * $r.Height }
# Góc trên trái mới cho khung $body: ngẫu nhiên, nằm gọn trong màn hình, không chạm cửa sổ $win. $head: khoảng chừa phía trên cho bảng hẹn giờ.
# Ưu tiên màn đang đứng (một trong những chỗ gần nhất, để chỉ dời vừa đủ); màn này hết chỗ (cửa sổ full screen) mới sang màn khác; không có thì $null.
function Find-Spot($areas, $here, $win, $body, [int]$head) {
  foreach ($a in @($here) + @($areas | Where-Object { $_ -ne $here } | Sort-Object { Get-Random })) {
    $x0 = $a.X; $x1 = $a.Right - $body.Width; $y0 = $a.Y + $head; $y1 = $a.Bottom - $body.Height
    # 4 dải trống: trái, phải, trên, dưới cửa sổ → mọi điểm lấy trong dải chắc chắn không bị đè
    $spots = foreach ($z in @($x0, [Math]::Min($x1, $win.X - $body.Width), $y0, $y1), @([Math]::Max($x0, $win.Right), $x1, $y0, $y1),
      @($x0, $x1, $y0, [Math]::Min($y1, $win.Y - $body.Height)), @($x0, $x1, [Math]::Max($y0, $win.Bottom), $y1)) {
      if ($z[0] -le $z[1] -and $z[2] -le $z[3]) { 1..12 | ForEach-Object { [Drawing.Point]::new((Get-Random -Minimum ([int]$z[0]) -Maximum ([int]$z[1] + 1)), (Get-Random -Minimum ([int]$z[2]) -Maximum ([int]$z[3] + 1))) } }
    }
    if (-not $spots) { continue }
    if ($a -eq $here) { $spots = @($spots | Sort-Object { [Math]::Pow($_.X - $body.X, 2) + [Math]::Pow($_.Y - $body.Y, 2) } | Select-Object -First ([Math]::Ceiling(@($spots).Count / 4))) }
    return ($spots | Get-Random)
  }
  $null
}

# chạy nháp một lần lúc mở bé: lần đầu PowerShell phải biên dịch (~80 ms), không để rơi vào lúc né thật
[void](Find-Spot @([Drawing.Rectangle]::new(0, 0, 900, 900)) ([Drawing.Rectangle]::new(0, 0, 900, 900)) ([Drawing.Rectangle]::new(300, 0, 600, 900)) ([Drawing.Rectangle]::new(400, 400, 200, 200)) 0)

function Update-Place([int]$n) {
  $fg = $script:fgFake ? (& $script:fgFake) : [PetWin]::Foreground($script:fgSelf)   # fgFake: chỉ bản thử dùng, để không phải giành focus của người dùng
  if ($fg) { $script:lastFg = $fg[0]; if ($fg[0] -ne $script:dodgeHold) { $script:dodgeHold = 0 } }
  $k = [Windows.PresentationSource]::FromVisual($w).CompositionTarget.TransformToDevice.M11

  # tắt "luôn trên cùng": có cửa sổ ở chỗ bé thì nằm dưới, chỗ đó trống (về desktop) mới hiện. Có thông báo / đang mở kính, kho icon thì vẫn tạm nổi lên
  if ($n % 4 -eq 0) { $script:onDesk = -not $cfg.onTop -and [PetWin]::DesktopAt([int](($w.Left + $w.Width / 2) * $k), [int](($w.Top + $w.Height * 0.65) * $k), $script:fgSelf) }
  $top = [bool]($cfg.onTop -or $script:onDesk -or $script:mag -or $script:notes.Count -or $script:launchWin)
  if ($top -ne $script:isTop) {
    $script:isTop = $top; $w.Topmost = $top
    if (-not $top) { [PetWin]::ToBottom([Windows.Interop.WindowInteropHelper]::new($w).Handle) }
  }
  if ($script:move -or $script:launchWin -or $script:pickWin -or [Windows.Input.Mouse]::LeftButton -eq 'Pressed') { return }

  # khung nhìn thấy của bé (cửa sổ có phần trong suốt phía trên, chỉ dùng khi có bảng / lời nói)
  $z = $k * $cfg.petScale; $lid = ($Board.Visibility -eq 'Visible' -or $Bubble.Visibility -eq 'Visible' -or $MiniPill.Visibility -eq 'Visible' -or $script:mag) ? 0 : 95 * $z
  $body = [Drawing.Rectangle]::new([int]($w.Left * $k + 28 * $z), [int]($w.Top * $k + $lid), [int](204 * $z), [int](330 * $z - $lid))
  if ($n % 20 -eq 0 -and -not ([Windows.Forms.Screen]::AllScreens | Where-Object { Get-Overlap $_.WorkingArea $body })) {   # màn hình bé đang đứng vừa bị rút: về màn chính
    $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $w.Left = $a.Right / $k - $w.Width - 10; $w.Top = $a.Bottom / $k - $w.Height; return
  }

  # né: cửa sổ đang làm việc đè lên bé quá 100 ms
  if (-not $cfg.dodge -or -not $cfg.onTop -or -not $fg -or $script:dodgeHold) { $script:dodgeSince = $null; return }
  $win = [Drawing.Rectangle]::FromLTRB($fg[1], $fg[2], $fg[3], $fg[4])
  if (-not (Get-Overlap $win $body)) { $script:dodgeSince = $null; return }
  $ms = $clock.Elapsed.TotalMilliseconds; if (-not $script:dodgeSince) { $script:dodgeSince = $ms; return }
  if ($ms - $script:dodgeSince -lt 30) { return }   # cộng các nhịp khung hình (~35 ms) → tổng khoảng 100 ms
  $areas = @([Windows.Forms.Screen]::AllScreens | ForEach-Object WorkingArea)
  $here = $areas | Sort-Object { Get-Overlap $_ $body } -Descending | Select-Object -First 1
  $to = Find-Spot $areas $here $win $body ([int]$lid)
  if (-not $to) { $script:dodgeSince = $ms + 1000; return }   # hết chỗ (1 màn hình, full screen): đứng yên, lát xem lại
  $script:dodgeSince = $null; Wake; $script:act = ''
  Move-Pet ($w.Left + ($to.X - $body.X) / $k) ($w.Top + ($to.Y - $body.Y) / $k) -Run -How ('', 'flash', 'slide', 'portal' | Get-Random)   # ngẫu nhiên: chạy, tốc biến, lướt điện, cổng lửa
}
