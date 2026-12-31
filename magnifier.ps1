# Kính lúp: bé thu nhỏ còn 1/3, cầm kính to bằng bé. Dot-source từ pet.ps1 (dùng chung $w, Talk, Update-Board…).
#   ghim    : soi mãi 1 điểm trên màn hình, kéo bé đi đâu (kể cả màn khác) vẫn thấy điểm đó
#   bỏ ghim : soi đúng chỗ kính đang nằm đè lên
# Trong lúc soi, cửa sổ bé được loại khỏi mọi ảnh chụp (WDA_EXCLUDEFROMCAPTURE), nếu không kính sẽ soi chính nó.
# Hệ quả: khi đang mở kính, bé cũng không hiện trong video quay màn hình / ảnh chụp màn hình.
$lensXaml = @'
<Canvas NS Visibility="Collapsed">
  <!-- cán kính: đầu dưới nằm trong tay bé -->
  <Line X1="92" Y1="208" X2="70" Y2="250" StrokeThickness="12" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Stroke="#5A3320"/>
  <Line X1="92" Y1="208" X2="70" Y2="250" StrokeThickness="8.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Stroke="#A9683C"/>
  <Line X1="90" Y1="209" X2="69" Y2="248" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Stroke="#80FFE3C0"/>
  <Canvas x:Name="Lens" Canvas.Left="58" Canvas.Top="63" Width="164" Height="164">
    <Canvas.RenderTransform><ScaleTransform x:Name="LensS" CenterX="34" CenterY="146"/></Canvas.RenderTransform>
    <Ellipse Width="164" Height="164" Fill="#101815"><Ellipse.Effect><DropShadowEffect Color="#ECC86E" BlurRadius="18" ShadowDepth="0" Opacity="0.7"/></Ellipse.Effect></Ellipse>
    <Ellipse x:Name="Glass" Canvas.Left="4" Canvas.Top="4" Width="156" Height="156"/>
    <Ellipse Width="164" Height="164" StrokeThickness="7"><Ellipse.Stroke><LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#FFF3C4" Offset="0"/><GradientStop Color="#DCB862" Offset="0.45"/><GradientStop Color="#8E6B24" Offset="1"/></LinearGradientBrush></Ellipse.Stroke></Ellipse>
    <Ellipse Canvas.Left="6.5" Canvas.Top="6.5" Width="151" Height="151" StrokeThickness="1.2" Stroke="#90000000"/>
    <Path Data="M 24,58 A 64,64 0 0 1 58,24" Stroke="#70FFFFFF" StrokeThickness="4" StrokeStartLineCap="Round" StrokeEndLineCap="Round" IsHitTestVisible="False"/>
  </Canvas>
  <StackPanel x:Name="Tools" Canvas.Left="98" Canvas.Top="238" Orientation="Horizontal"/>
</Canvas>
'@
$lensRoot = [Windows.Markup.XamlReader]::Parse($lensXaml.Replace('NS', $ns))
foreach ($n in 'Lens', 'LensS', 'Glass', 'Tools') { Set-Variable $n $lensRoot.FindName($n) }
[void]$w.Content.Children.Insert($w.Content.Children.IndexOf($Board), $lensRoot)   # trên bé, dưới bảng / bong bóng
$lensBrush = [Windows.Media.ImageBrush]::new(); $lensBrush.Stretch = 'Fill'; $Glass.Fill = $lensBrush
[Windows.Media.RenderOptions]::SetBitmapScalingMode($Glass, 'Linear')

$script:mag = $false; $script:magPin = $null; $script:magZoom = 2.0; $script:pickWin = $null; $script:lensBmp = $null

# nút tròn nhỏ dưới kính
function Add-LensBtn([string]$glyph, [string]$tip, [scriptblock]$onClick) {
  $b = [Windows.Controls.Button]@{ Width = 24; Height = 24; Padding = '0'; Margin = '0,0,4,0'; ToolTip = $tip; Tag = $tip; Background = $w.FindResource('SolidGlass')
    Content = [Windows.Controls.TextBlock]@{ Text = $glyph; FontSize = 11; FontFamily = 'Segoe Fluent Icons, Segoe MDL2 Assets' } }
  $b.Add_Click($onClick); [void]$Tools.Children.Add($b); $b
}
[void](Add-LensBtn ([char]0xE71F) 'Zoom out (or mouse wheel)' { Set-Zoom -0.5 })
$zoomText = [Windows.Controls.TextBlock]@{ Width = 28; Margin = '0,0,4,0'; TextAlignment = 'Center'; VerticalAlignment = 'Center'; FontSize = 11; FontWeight = 'SemiBold'; Foreground = '#F2D896' }
[void]$Tools.Children.Add($zoomText)
[void](Add-LensBtn ([char]0xE8A3) 'Zoom in (or mouse wheel)' { Set-Zoom 0.5 })
[void](Add-LensBtn ([char]0xE1D2) 'Pick another spot to watch' { Start-Pick })
$pinBtn = Add-LensBtn ([char]0xE718) '' { if ($script:magPin) { $script:magPin = $null } else { $script:magPin = Get-LensCenter }; Update-PinBtn }
[void](Add-LensBtn ([char]0xE8BB) 'Close magnifier' { Stop-Magnifier })

function Update-PinBtn {
  $pinBtn.Content.Foreground = $script:magPin ? '#50DC96' : '#F3EEE2'
  $pinBtn.ToolTip = Tr ($script:magPin ? 'Pinned: always watching that spot. Click to look under the lens instead' : 'Looking under the lens. Click to pin this spot')
}
function Set-Zoom([double]$step) {
  $script:magZoom = [Math]::Max(1.0, [Math]::Min(8.0, $script:magZoom + $step)); $zoomText.Text = '{0:0.#}×' -f $script:magZoom
}
function Get-LensCenter { $p = $Glass.PointToScreen([Windows.Point]::new(78, 78)); , @([int]$p.X, [int]$p.Y) }

function Set-Box([double]$k, [double]$x) {   # thu / phóng bé quanh bàn chân
  $dur = [Windows.Duration]::new([TimeSpan]::FromMilliseconds(260))
  foreach ($pr in [Windows.Media.ScaleTransform]::ScaleXProperty, [Windows.Media.ScaleTransform]::ScaleYProperty) { $BoxS.BeginAnimation($pr, [Windows.Media.Animation.DoubleAnimation]::new($k, $dur)) }
  $BoxT.BeginAnimation([Windows.Media.TranslateTransform]::XProperty, [Windows.Media.Animation.DoubleAnimation]::new($x, $dur))
}
function Set-Capture([bool]$visible) { [void][PetScreen]::SetWindowDisplayAffinity([Windows.Interop.WindowInteropHelper]::new($w).Handle, ($visible ? 0 : 0x11)) }
function Start-Magnifier {
  if ($script:mag) { Stop-Magnifier; return }
  Close-Launcher; Wake
  Set-Capture $false; $script:mag = $true; $script:magPin = $null; $w.Opacity = 1.0   # kính phải đọc được chữ: bỏ độ mờ của cửa sổ
  Set-Box (1 / 3) -77; $lensRoot.Visibility = 'Visible'; Set-Zoom 0; Update-PinBtn; Update-Board
  $pop = [Windows.Media.Animation.DoubleAnimation]::new(0.2, 1.0, [Windows.Duration]::new([TimeSpan]::FromMilliseconds(320)))
  $pop.EasingFunction = [Windows.Media.Animation.BackEase]@{ Amplitude = 0.5; EasingMode = 'EaseOut' }
  $LensS.BeginAnimation([Windows.Media.ScaleTransform]::ScaleXProperty, $pop); $LensS.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, $pop)
  if (-not $Demo) { Start-Pick }
}
function Stop-Magnifier {
  Stop-Pick; Set-Capture $true; $script:mag = $false; $lensRoot.Visibility = 'Collapsed'; $lensBrush.ImageSource = $null; $script:lensBmp = $null
  $w.Opacity = 0.85; Set-Box 1.0 0; Update-Board; Start-Act 'hop'
}

# chọn điểm: phủ lớp gần như trong suốt lên mọi màn hình, kính xem trước theo chuột; bấm trái = ghim, Esc / chuột phải = thôi
function Start-Pick {
  if ($script:pickWin) { return }
  $p = [Windows.Window]@{ WindowStyle = 'None'; AllowsTransparency = $true; Background = '#01000000'; Topmost = $true; ShowInTaskbar = $false; ResizeMode = 'NoResize'; Cursor = [Windows.Input.Cursors]::Cross
    Left = [Windows.SystemParameters]::VirtualScreenLeft; Top = [Windows.SystemParameters]::VirtualScreenTop; Width = [Windows.SystemParameters]::VirtualScreenWidth; Height = [Windows.SystemParameters]::VirtualScreenHeight }
  $p.Add_MouseLeftButtonDown({ $_.Handled = $true; $script:magPin = [PetScreen]::Cursor(); Stop-Pick; Update-PinBtn; Talk 'Watching it! Drag me to any screen.' })
  $p.Add_MouseRightButtonDown({ $_.Handled = $true; Stop-Pick })
  $p.Add_KeyDown({ if ($_.Key -eq 'Escape') { Stop-Pick } })
  $script:pickWin = $p; $p.Show(); [void]$p.Activate()
  Talk 'Click the spot to watch. Esc = cancel.'
}
function Stop-Pick { if ($script:pickWin) { $p = $script:pickWin; $script:pickWin = $null; $p.Close() } }

# gọi mỗi khung hình khi kính đang mở
function Update-Lens {
  $c = $script:pickWin ? [PetScreen]::Cursor() : ($script:magPin ? $script:magPin : (Get-LensCenter))
  $dpi = [Windows.PresentationSource]::FromVisual($w).CompositionTarget.TransformToDevice.M11
  $n = [int][Math]::Max(8, 156 * $cfg.petScale * $dpi / $script:magZoom)
  $buf = [PetScreen]::Grab($c[0] - [int]($n / 2), $c[1] - [int]($n / 2), $n, $n, $false)
  if (-not $buf) { return }   # không chụp được: giữ hình cũ
  if (-not $script:lensBmp -or $script:lensBmp.PixelWidth -ne $n) {
    $script:lensBmp = [Windows.Media.Imaging.WriteableBitmap]::new($n, $n, 96, 96, [Windows.Media.PixelFormats]::Bgr32, $null); $lensBrush.ImageSource = $script:lensBmp
  }
  $script:lensBmp.WritePixels([Windows.Int32Rect]::new(0, 0, $n, $n), $buf, $n * 4, 0)
}
$w.Add_MouseWheel({ if ($script:mag) { Set-Zoom ($_.Delta -gt 0 ? 0.5 : -0.5) } })
