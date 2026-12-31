# Tốc biến: bụi sáng vàng nổ ở chỗ cũ (bay về hướng đích), bé biến mất rồi hiện ra ở chỗ mới trong cột sáng.
# Hai cửa sổ hiệu ứng dựng sẵn, bấm xuyên qua được, chỉ hiện trong nửa giây. Dot-source từ pet.ps1.
$fxSize = 340.0; $script:fxHide = 0.0
function New-Flash {
  $win = [Windows.Window]@{ WindowStyle = 'None'; AllowsTransparency = $true; Background = 'Transparent'; Topmost = $true; ShowInTaskbar = $false; ResizeMode = 'NoResize'
    ShowActivated = $false; IsHitTestVisible = $false; Width = $fxSize; Height = $fxSize; Left = -9999; Top = 0 }
  $win.Add_SourceInitialized({ [PetGhost]::ClickThrough([Windows.Interop.WindowInteropHelper]::new($this).Handle) })
  $cv = [Windows.Controls.Canvas]::new(); $win.Content = $cv; $mid = $fxSize / 2
  # cột sáng
  $g = [Windows.Media.LinearGradientBrush]::new(); $g.StartPoint = '0,0'; $g.EndPoint = '1,0'
  foreach ($st in @('#00FFE36B', 0.0), @('#90FFE98A', 0.35), @('#D0FFFFFF', 0.5), @('#90FFE98A', 0.65), @('#00FFE36B', 1.0)) { $g.GradientStops.Add([Windows.Media.GradientStop]::new((To-Color $st[0]), $st[1])) }
  $m = [Windows.Media.LinearGradientBrush]::new((To-Color '#00000000'), (To-Color '#FF000000'), 90.0)
  $beam = [Windows.Shapes.Rectangle]@{ Width = 110; Height = $mid + 40; Fill = $g; OpacityMask = $m; Opacity = 0; RenderTransformOrigin = '0.5,1'; RenderTransform = [Windows.Media.ScaleTransform]::new() }
  [Windows.Controls.Canvas]::SetLeft($beam, $mid - 55); [void]$cv.Children.Add($beam)
  # quầng nổ
  $r = [Windows.Media.RadialGradientBrush]::new()
  foreach ($st in @('#FFFFFFFF', 0.0), @('#E0FFE24A', 0.3), @('#50FFB300', 0.65), @('#00FFB300', 1.0)) { $r.GradientStops.Add([Windows.Media.GradientStop]::new((To-Color $st[0]), $st[1])) }
  $glow = [Windows.Shapes.Ellipse]@{ Width = 200; Height = 200; Fill = $r; Opacity = 0; RenderTransformOrigin = '0.5,0.5'; RenderTransform = [Windows.Media.ScaleTransform]::new() }
  [Windows.Controls.Canvas]::SetLeft($glow, $mid - 100); [Windows.Controls.Canvas]::SetTop($glow, $mid - 100); [void]$cv.Children.Add($glow)
  # bụi sáng
  $dots = foreach ($i in 1..44) {
    $d = 2.5 + (Get-Random -Maximum 60) / 10
    $e = [Windows.Shapes.Ellipse]@{ Width = $d; Height = $d; Opacity = 0; Fill = @('#FFFBD6', '#FFE24A', '#FFC21F', '#FFA000')[$i % 4]; RenderTransform = [Windows.Media.TranslateTransform]::new() }
    [Windows.Controls.Canvas]::SetLeft($e, $mid - $d / 2); [Windows.Controls.Canvas]::SetTop($e, $mid - $d / 2); [void]$cv.Children.Add($e); $e
  }
  @{ Win = $win; Beam = $beam; Glow = $glow; Dots = $dots }
}
function Start-Anim($target, $prop, [double]$from, [double]$to, [double]$ms, [double]$wait = 0) {
  $a = [Windows.Media.Animation.DoubleAnimation]::new($from, $to, [Windows.Duration]::new([TimeSpan]::FromMilliseconds($ms)))
  $a.BeginTime = [TimeSpan]::FromMilliseconds($wait); $a.EasingFunction = $flashEase; $target.BeginAnimation($prop, $a)
}
$flashEase = [Windows.Media.Animation.CubicEase]@{ EasingMode = 'EaseOut' }
$pOpacity = [Windows.UIElement]::OpacityProperty; $pSX = [Windows.Media.ScaleTransform]::ScaleXProperty; $pSY = [Windows.Media.ScaleTransform]::ScaleYProperty
$pTX = [Windows.Media.TranslateTransform]::XProperty; $pTY = [Windows.Media.TranslateTransform]::YProperty

# nổ tại (cx, cy) tính theo điểm WPF; $aim: góc bay (radian) của bụi khi rời đi, $null = lúc hiện ra (có cột sáng, bụi toả tròn)
function Show-Flash($burst, [double]$cx, [double]$cy, $aim) {
  $k = $cfg.petScale; $burst.Win.Content.LayoutTransform = [Windows.Media.ScaleTransform]::new($k, $k); $burst.Win.Width = $burst.Win.Height = $fxSize * $k
  $burst.Win.Left = $cx - $fxSize * $k / 2; $burst.Win.Top = $cy - $fxSize * $k / 2; $burst.Win.Show()
  Start-Anim $burst.Glow $pOpacity 1 0 380; Start-Anim $burst.Glow.RenderTransform $pSX 0.25 1.15 300; Start-Anim $burst.Glow.RenderTransform $pSY 0.25 1.15 300
  if ($null -eq $aim) { Start-Anim $burst.Beam $pOpacity 1 0 420; Start-Anim $burst.Beam.RenderTransform $pSX 1.1 0.25 420 }
  foreach ($d in $burst.Dots) {
    $stream = $null -ne $aim -and (Get-Random -Maximum 10) -lt 6
    $a = $stream ? $aim + (Get-Random -Minimum -30 -Maximum 31) / 100 : (Get-Random -Maximum 628) / 100
    $far = $stream ? (Get-Random -Minimum 70 -Maximum 160) : (Get-Random -Minimum 35 -Maximum 115); $ms = Get-Random -Minimum 260 -Maximum 480
    Start-Anim $d.RenderTransform $pTX (12 * [Math]::Cos($a)) ($far * [Math]::Cos($a)) $ms
    Start-Anim $d.RenderTransform $pTY (12 * [Math]::Sin($a)) ($far * [Math]::Sin($a) - 8) $ms
    Start-Anim $d $pOpacity 1 0 $ms 40
  }
  $script:fxHide = $clock.Elapsed.TotalMilliseconds + 560
}
$flashOut = New-Flash; $flashIn = New-Flash
foreach ($q in $flashOut, $flashIn) { $q.Win.Show(); $q.Win.Hide() }   # tạo sẵn cửa sổ ngoài màn hình để lần tốc biến đầu không khựng
