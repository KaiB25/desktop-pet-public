# Hai kiểu né nữa: "slide" (lướt nhanh, để lại vệt sáng tím cam và tia điện) và "portal" (vòng lửa kiểu Dr. Strange: chui vào cổng này, ra ở cổng kia).
# Cửa sổ hiệu ứng dựng sẵn, bấm xuyên qua được, luôn nằm ngay SAU lưng bé. Dùng chung Start-Anim, fxHide với blink.ps1. Dot-source từ pet.ps1.
function New-FxWindow {
  $win = [Windows.Window]@{ WindowStyle = 'None'; AllowsTransparency = $true; Background = 'Transparent'; Topmost = $true; ShowInTaskbar = $false; ResizeMode = 'NoResize'
    ShowActivated = $false; IsHitTestVisible = $false; Width = $fxSize; Height = $fxSize; Left = -9999; Top = 0; Content = [Windows.Controls.Canvas]::new() }
  $win.Add_SourceInitialized({ [PetGhost]::ClickThrough([Windows.Interop.WindowInteropHelper]::new($this).Handle) }); $win
}
function Show-Behind($win) { $win.Show(); [PetWin]::Behind([Windows.Interop.WindowInteropHelper]::new($win).Handle, [Windows.Interop.WindowInteropHelper]::new($w).Handle) }
function New-Grad($from, $to, [object[]]$stops, [bool]$abs = $false) {
  $g = [Windows.Media.LinearGradientBrush]::new(); if ($abs) { $g.MappingMode = 'Absolute' }; $g.StartPoint = $from; $g.EndPoint = $to
  foreach ($st in $stops) { $g.GradientStops.Add([Windows.Media.GradientStop]::new((To-Color $st[0]), $st[1])) }; $g.Freeze(); $g
}
function Add-Ink($cv, [string]$d, $stroke, [double]$th) { $p = [Windows.Shapes.Path]@{ Data = [Windows.Media.Geometry]::Parse($d); Stroke = $stroke; StrokeThickness = $th; StrokeStartLineCap = 'Round'; StrokeEndLineCap = 'Round'; StrokeLineJoin = 'Round' }; [void]$cv.Children.Add($p); $p }
function Get-Rand([double]$a, [double]$b) { $a + ($b - $a) * $rnd.NextDouble() }

# ---------- slide: vệt vẽ nằm ngang dài $trailLen, đầu vệt (chỗ bé tới) ở gốc toạ độ; lúc dùng thì xoay và co giãn cho khớp quãng đường ----------
$trailLen = 500.0
$trail = & {
  $win = New-FxWindow; $cv = [Windows.Controls.Canvas]::new(); [void]$win.Content.Children.Add($cv); $tail = [Windows.Point]::new(-$trailLen, 0); $head = [Windows.Point]::new(0, 0)
  $core = [Windows.Shapes.Path]@{ Data = [Windows.Media.Geometry]::Parse('M -430,6 C -300,-34 -120,-52 0,-40 C 16,-20 16,20 0,40 C -120,54 -300,40 -430,6 Z'); Fill = (New-Grad $tail $head @(@('#00B44DFF', 0.1), @('#50C850FF', 0.5), @('#A0FF9CF0', 0.8), @('#E0FFFFFF', 1.0)) $true) }
  [void]$cv.Children.Add($core)
  # dải sáng uốn lượn, gom theo màu cho nhẹ: mỗi màu một nét rộng mờ + một nét mảnh sáng
  foreach ($c in @('FF3DF0', 8), @('A64DFF', 7), @('FF9A3D', 6), @('FFFFFF', 8), @('FFB8F6', 6)) {
    $d = -join (1..$c[1] | ForEach-Object { $y0 = Get-Rand -72 72; $y1 = Get-Rand -46 46; $x0 = Get-Rand -500 -300; ('M {0:0},{1:0} C {2:0},{3:0} {4:0},{5:0} {6:0},{7:0} ' -f $x0, $y0, ($x0 + 130), ($y0 + (Get-Rand -26 26)), -150, ($y1 + (Get-Rand -22 22)), (Get-Rand -50 6), $y1) })
    foreach ($s in @('38', 7.0), @('F0', 1.6)) { [void](Add-Ink $cv $d (New-Grad $tail $head @(@("#00$($c[0])", 0.0), @("#$($s[0])$($c[0])", 0.45), @("#$($s[0])$($c[0])", 1.0)) $true) $s[1]) }
  }
  # tàn sáng: vạch ngắn văng ra hai bên
  $d = -join (1..30 | ForEach-Object { $x = Get-Rand -460 -30; $y = Get-Rand -86 86; 'M {0:0},{1:0} l {2:0.0},{3:0.0} ' -f $x, $y, (Get-Rand 4 15), (Get-Rand -4 4) }); [void](Add-Ink $cv $d ([Windows.Media.Brushes]::White) 1.8)
  # ba bộ tia điện thay nhau chớp
  $bolts = foreach ($i in 1..3) {
    $g = [Windows.Controls.Canvas]@{ Opacity = 0 }; [void]$cv.Children.Add($g)
    $d = -join (-40, 0, 40 | ForEach-Object {
      $base = $_ + (Get-Rand -14 14); $x = Get-Rand -480 -380; $s = 'M {0:0},{1:0} ' -f $x, $base
      while ($x -lt -20) { $x += Get-Rand 20 46; $y = $base + (Get-Rand -24 24); $s += 'L {0:0},{1:0} ' -f $x, $y; if ($rnd.Next(5) -eq 0) { $s += 'l {0:0},{1:0} l {2:0},{3:0} M {4:0},{5:0} ' -f (Get-Rand 8 22), (Get-Rand -26 26), (Get-Rand 6 18), (Get-Rand -14 14), $x, $y } }; $s })
    foreach ($s in @('#70A64DFF', 6.0), @('#E0FFC8FF', 2.6), @('#FFFFFFFF', 1.2)) { [void](Add-Ink $g $d ([Windows.Media.SolidColorBrush]::new((To-Color $s[0]))) $s[1]) }; $g
  }
  $thin = [Windows.Media.ScaleTransform]::new(); $size = [Windows.Media.ScaleTransform]::new(); $turn = [Windows.Media.RotateTransform]::new(); $at = [Windows.Media.TranslateTransform]::new()
  $tg = [Windows.Media.TransformGroup]::new(); foreach ($q in $thin, $size, $turn, $at) { $tg.Children.Add($q) }; $cv.RenderTransform = $tg
  @{ Win = $win; Art = $cv; Bolts = $bolts; Thin = $thin; Size = $size; Turn = $turn; At = $at; Clip = [Windows.Media.RectangleGeometry]::new() }
}
$trail.Art.Clip = $trail.Clip
# vệt từ (x0, y0) tới (x1, y1), tâm người bé; đi xa quá thì chỉ vẽ đoạn cuối cho nhẹ
function Show-Trail([double]$x0, [double]$y0, [double]$x1, [double]$y1) {
  $k = $cfg.petScale; $far = [Math]::Sqrt(($x1 - $x0) * ($x1 - $x0) + ($y1 - $y0) * ($y1 - $y0)); $len = [Math]::Max(60.0, [Math]::Min($far, 900.0)); $trail.Len = $len; $trail.Far = $far
  if ($far -gt $len) { $x0 = $x1 - ($x1 - $x0) * $len / $far; $y0 = $y1 - ($y1 - $y0) * $len / $far }
  $pad = 110 * $k; $l = [Math]::Min($x0, $x1) - $pad; $tp = [Math]::Min($y0, $y1) - $pad
  $trail.Win.Left = $l; $trail.Win.Top = $tp; $trail.Win.Width = [Math]::Abs($x1 - $x0) + 2 * $pad; $trail.Win.Height = [Math]::Abs($y1 - $y0) + 2 * $pad
  $trail.Size.ScaleX = $len / $trailLen; $trail.Size.ScaleY = $k * (($rnd.Next(2) * 2) - 1); $trail.Turn.Angle = [Math]::Atan2($y1 - $y0, $x1 - $x0) * 180 / [Math]::PI; $trail.At.X = $x1 - $l; $trail.At.Y = $y1 - $tp
  $trail.Thin.BeginAnimation($pSY, $null); $trail.Art.BeginAnimation($pOpacity, $null); $trail.Clip.Rect = [Windows.Rect]::Empty
  Show-Behind $trail.Win; $script:fxHide = $clock.Elapsed.TotalMilliseconds + 2000
}
function Step-Trail([double]$e) {   # hé vệt ra tới đúng chỗ bé đang ở, tia điện chớp ngẫu nhiên
  $x = - (1 - $e) * $trail.Far / $trail.Len * $trailLen
  if ($x -gt -$trailLen) { $trail.Clip.Rect = [Windows.Rect]::new(-$trailLen - 40, -110, $x + $trailLen + 40, 220) }
  $on = $rnd.Next(3); foreach ($i in 0..2) { $trail.Bolts[$i].Opacity = $i -eq $on ? 1.0 : 0.0 }
}
function End-Trail {   # tới nơi: vệt sáng xẹp thành sợi rồi tắt
  if (-not $trail.Win.IsVisible) { return }
  $trail.Clip.Rect = [Windows.Rect]::new(-$trailLen - 40, -110, $trailLen + 70, 220); Start-Anim $trail.Thin $pSY 1 0.12 420; Start-Anim $trail.Art $pOpacity 1 0 420 60; $script:fxHide = $clock.Elapsed.TotalMilliseconds + 520
}

# ---------- portal: vòng lửa tròn, bên trong là thiên hà tối xoay chậm (art/galaxy.png) ----------
$galaxy = [Windows.Media.Imaging.BitmapImage]::new(); $galaxy.BeginInit(); $galaxy.CacheOption = 'OnLoad'; $galaxy.UriSource = [Uri]::new("$PSScriptRoot\art\galaxy.png"); $galaxy.EndInit(); $galaxy.Freeze()
function New-Portal {
  $win = New-FxWindow; $mid = $fxSize / 2; $cv = [Windows.Controls.Canvas]::new(); [void]$win.Content.Children.Add($cv)   # gốc toạ độ = tâm cổng
  $sky = [Windows.Media.ImageBrush]::new($galaxy); $sky.Stretch = 'UniformToFill'; $swirl = [Windows.Media.RotateTransform]::new(0, 0.5, 0.5); $sky.RelativeTransform = $swirl
  $in = [Windows.Media.RadialGradientBrush]::new(); foreach ($st in @('#00000000', 0.0), @('#00000000', 0.62), @('#90100818', 0.86), @('#C0FF7A1F', 1.0)) { $in.GradientStops.Add([Windows.Media.GradientStop]::new((To-Color $st[0]), $st[1])) }
  $ell = { param($r, $fill, $ink, $th) $e = [Windows.Shapes.Ellipse]@{ Width = 2 * $r; Height = 2 * $r; Fill = $fill; Stroke = $ink; StrokeThickness = $th }; [Windows.Controls.Canvas]::SetLeft($e, -$r); [Windows.Controls.Canvas]::SetTop($e, -$r); [void]$cv.Children.Add($e) }
  & $ell 98 $sky $null 0; & $ell 98 $in $null 0
  foreach ($q in @(112, '#30FF6A10', 28), @(106, '#60FF8A1F', 16), @(102, '#C0FFA83A', 8), @(99, '#FFFFE9B8', 3)) { & $ell $q[0] $null $q[1] $q[2] }
  # tia lửa văng theo tiếp tuyến, hai lớp quay khác tốc độ
  $spins = foreach ($lay in 0, 1) {
    $g = [Windows.Controls.Canvas]::new(); $rot = [Windows.Media.RotateTransform]::new(); $g.RenderTransform = $rot; [void]$cv.Children.Add($g)
    foreach ($c in @('#D0FF7A1F', 2.4, 26, 62), @('#F0FFB84A', 1.7, 24, 50), @('#FFFFF3CF', 1.2, 18, 34)) {
      $d = -join (1..$c[2] | ForEach-Object { $a = Get-Rand 0 6.283; $r = Get-Rand 93 104; $n = Get-Rand 10 $c[3]; $u = $a + 1.5708 - (Get-Rand 0.1 0.85); $x = $r * [Math]::Cos($a); $y = $r * [Math]::Sin($a)
        'M {0:0.0},{1:0.0} q {2:0.0},{3:0.0} {4:0.0},{5:0.0} ' -f $x, $y, ($n * 0.5 * [Math]::Cos($u + 0.25)), ($n * 0.5 * [Math]::Sin($u + 0.25)), ($n * [Math]::Cos($u)), ($n * [Math]::Sin($u)) })
      [void](Add-Ink $g $d ([Windows.Media.SolidColorBrush]::new((To-Color $c[0]))) $c[1])
    }
    $rot
  }
  $open = [Windows.Media.ScaleTransform]::new(0, 0); $at = [Windows.Media.TranslateTransform]::new($mid, $mid); $tg = [Windows.Media.TransformGroup]::new(); $tg.Children.Add($open); $tg.Children.Add($at); $cv.RenderTransform = $tg
  @{ Win = $win; Open = $open; Spins = $spins; Swirl = $swirl }
}
function Show-Portal($gate, [double]$cx, [double]$cy) {
  $k = $cfg.petScale; $gate.Win.Content.LayoutTransform = [Windows.Media.ScaleTransform]::new($k, $k); $gate.Win.Width = $gate.Win.Height = $fxSize * $k; $gate.Win.Left = $cx - $fxSize * $k / 2; $gate.Win.Top = $cy - $fxSize * $k / 2
  Start-Anim $gate.Open $pSX 0 1 240; Start-Anim $gate.Open $pSY 0 1 240; Start-Anim $gate.Swirl ([Windows.Media.RotateTransform]::AngleProperty) (Get-Rand 0 360) (Get-Rand 380 420) 1300
  $i = 0; foreach ($r in $gate.Spins) { Start-Anim $r ([Windows.Media.RotateTransform]::AngleProperty) 0 (420 + 260 * $i) 1100; $i++ }
  Show-Behind $gate.Win; $script:fxHide = $clock.Elapsed.TotalMilliseconds + 2000
}
function Close-Portal($gate) { Start-Anim $gate.Open $pSX 1 0 260; Start-Anim $gate.Open $pSY 1 0 260; $script:fxHide = $clock.Elapsed.TotalMilliseconds + 320 }
# thu bé về phía tâm người: 1 = cỡ thường, 0 = biến mất
function Set-Shrink([double]$z) { $k = $cfg.petScale; $w.Content.RenderTransform = [Windows.Media.MatrixTransform]::new($k * $z, 0, 0, $k * $z, $k * (1 - $z) * 125, $k * (1 - $z) * 215) }
function Step-Portal($v, [double]$p) {   # 0–0,24 cổng mở · –0,44 bé bị hút vào · nhảy sang đích, cổng hai mở · 0,62–0,84 bé bước ra · cổng đóng
  if ($p -lt 0.24) { return }
  if ($p -lt 0.44) { $e = ($p - 0.24) / 0.2; Set-Shrink ([Math]::Max(0.01, 1 - $e * $e)); return }
  if (-not $v.Gone) { $v.Gone = $true; $w.Opacity = 0; $w.Left = $v.X1; $w.Top = $v.Y1; Close-Portal $gateOut; $c = Get-BodyCenter; Show-Portal $gateIn ($v.X1 + $c[0]) ($v.Y1 + $c[1]) }
  if ($p -lt 0.62) { return }
  $e = [Math]::Min(1.0, ($p - 0.62) / 0.22); $w.Opacity = Get-BaseOpacity; Set-Shrink ([Math]::Max(0.01, 1 - [Math]::Pow(1 - $e, 3)))
  if ($e -ge 1 -and -not $v.Shut) { $v.Shut = $true; Close-Portal $gateIn }
}
$gateOut = New-Portal; $gateIn = New-Portal
foreach ($q in $trail, $gateOut, $gateIn) { $q.Win.Show(); $q.Win.Hide() }   # tạo sẵn ngoài màn hình để lần đầu không khựng
$fxWins = $flashOut.Win, $flashIn.Win, $trail.Win, $gateOut.Win, $gateIn.Win
