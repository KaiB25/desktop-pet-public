# Bảng tùy chọn (chuột phải vào bé): ô bấm nhanh, kết nối, chọn bé bằng hình, thanh trượt kích thước, công tắc, ngôn ngữ.
# Các nhóm cách nhau bằng đường kẻ mảnh. Dot-source từ pet.ps1.
$sliderStyle = @'
  <Style TargetType="Slider"><Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Slider">
    <Grid Height="26" Background="Transparent">
      <Border Height="4" CornerRadius="2" Background="#30FFFFFF" VerticalAlignment="Center" Margin="8,0"/>
      <Track x:Name="PART_Track">
        <Track.DecreaseRepeatButton><RepeatButton Command="Slider.DecreaseLarge" Focusable="False"><RepeatButton.Template><ControlTemplate TargetType="RepeatButton">
          <Grid Background="Transparent"><Border Height="4" CornerRadius="2" VerticalAlignment="Center" Margin="8,0,0,0"><Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#50DC96" Offset="0"/><GradientStop Color="#F2D896" Offset="1"/></LinearGradientBrush></Border.Background></Border></Grid></ControlTemplate></RepeatButton.Template></RepeatButton></Track.DecreaseRepeatButton>
        <Track.IncreaseRepeatButton><RepeatButton Command="Slider.IncreaseLarge" Focusable="False"><RepeatButton.Template><ControlTemplate TargetType="RepeatButton"><Border Background="Transparent"/></ControlTemplate></RepeatButton.Template></RepeatButton></Track.IncreaseRepeatButton>
        <Track.Thumb><Thumb Cursor="Hand"><Thumb.Template><ControlTemplate TargetType="Thumb"><Ellipse Width="18" Height="18" Fill="{StaticResource GoldGrad}" Stroke="#FFFFF4D6" StrokeThickness="1"><Ellipse.Effect><DropShadowEffect Color="#ECC86E" BlurRadius="10" ShadowDepth="0" Opacity="0.7"/></Ellipse.Effect></Ellipse></ControlTemplate></Thumb.Template></Thumb></Track.Thumb>
      </Track>
    </Grid>
  </ControlTemplate></Setter.Value></Setter></Style>
</Window.Resources>
'@
$fade = [Windows.Media.RadialGradientBrush]::new(); foreach ($st in @('#FF000000', 0.0), @('#FF000000', 0.82), @('#00000000', 1.0)) { $fade.GradientStops.Add([Windows.Media.GradientStop]::new((To-Color $st[0]), $st[1])) }   # mép ảnh nhỏ mờ dần, không bị xén ngang
$iconFont = 'Segoe Fluent Icons, Segoe MDL2 Assets'
$script:optWin = $null; $script:petPics = $null

# ảnh nhỏ của từng bé, chụp từ chính hình vẽ (một lần)
function Get-PetPics {
  if ($script:petPics) { return $script:petPics }
  $script:petPics = @{}
  foreach ($id in $skins.Keys) {
    $cv = $skins[$id].Canvas; $was = $cv.Visibility; $cv.Visibility = 'Visible'; $w.UpdateLayout()
    $vb = [Windows.Media.VisualBrush]::new($cv); $vb.ViewboxUnits = 'Absolute'; $vb.Viewbox = [Windows.Rect]::new(-33, -42, 186, 186); $vb.Stretch = 'Uniform'
    $dv = [Windows.Media.DrawingVisual]::new(); $dc = $dv.RenderOpen(); $dc.DrawRectangle($vb, $null, [Windows.Rect]::new(0, 0, 112, 112)); $dc.Close()
    $bmp = [Windows.Media.Imaging.RenderTargetBitmap]::new(112, 112, 96, 96, [Windows.Media.PixelFormats]::Pbgra32); $bmp.Render($dv); $bmp.Freeze()
    $cv.Visibility = $was; $script:petPics[$id] = $bmp
  }
  $script:petPics
}

function New-Label([string]$text, [double]$size = 12.5, $color = '#F3EEE2') {
  [Windows.Controls.TextBlock]@{ Text = $text; FontSize = $size; Foreground = $color; VerticalAlignment = 'Center' }
}
function New-Glyph([int]$code, [double]$size = 15, $color = '#DCB862') {
  [Windows.Controls.TextBlock]@{ Text = [string][char]$code; FontFamily = $iconFont; FontSize = $size; Foreground = $color; HorizontalAlignment = 'Center'; VerticalAlignment = 'Center' }
}
# vùng bấm có nền sáng lên khi rê chuột; $run lấy dữ liệu từ $this.Tag
function New-Hit($content, [scriptblock]$run, $tag, $pad = '8,6') {
  $b = [Windows.Controls.Border]@{ Child = $content; Padding = $pad; CornerRadius = '10'; Background = 'Transparent'; Cursor = 'Hand'; Tag = $tag }
  $b.Add_MouseEnter({ $this.Background = '#26D9B45F' }); $b.Add_MouseLeave({ $this.Background = 'Transparent' }); $b.Add_MouseLeftButtonUp($run); $b
}
function Add-Line($sp) { [void]$sp.Children.Add([Windows.Shapes.Rectangle]@{ Height = 1; Margin = '6,7'; Fill = '#2EFFF4D6' }) }   # đường kẻ mảnh giữa các nhóm

# một hàng ô vuông: biểu tượng + chữ
function Add-Tiles($sp, $items) {
  $g = [Windows.Controls.Primitives.UniformGrid]@{ Rows = 1 }
  foreach ($it in $items) {
    $c = [Windows.Controls.StackPanel]::new(); [void]$c.Children.Add((New-Glyph $it[0] 18)); $t = New-Label (Tr $it[1]) 11; $t.HorizontalAlignment = 'Center'; $t.Margin = '0,5,0,0'; [void]$c.Children.Add($t)
    [void]$g.Children.Add((New-Hit $c { $go = $this.Tag; Close-Options; & $go } $it[2] '2,8'))
  }
  [void]$sp.Children.Add($g)
}
# một dòng: biểu tượng, chữ, phần bên phải (trạng thái / công tắc / nút)
function Add-Line2($sp, [int]$glyph, [string]$text, $right, [scriptblock]$run, $tag) {
  $d = [Windows.Controls.DockPanel]::new()
  if ($right) { [Windows.Controls.DockPanel]::SetDock($right, 'Right'); [void]$d.Children.Add($right) }
  $i = New-Glyph $glyph 14; $i.Width = 22; $i.Margin = '0,0,8,0'; [void]$d.Children.Add($i); [void]$d.Children.Add((New-Label (Tr $text)))
  $h = New-Hit $d $run $tag; [void]$sp.Children.Add($h); $h
}
function New-Switch([bool]$on) {
  $g = [Windows.Controls.Grid]@{ Width = 34; Height = 18; VerticalAlignment = 'Center' }
  [void]$g.Children.Add([Windows.Shapes.Rectangle]@{ RadiusX = 9; RadiusY = 9; Fill = ($on ? '#50DC96' : '#30FFFFFF') })
  [void]$g.Children.Add([Windows.Shapes.Ellipse]@{ Width = 14; Height = 14; Fill = 'White'; HorizontalAlignment = ($on ? 'Right' : 'Left'); Margin = '2,0' }); $g
}

# ---------- nút tròn dưới chân bé: $cfg.chip = một việc dưới đây, hoặc { name; id } của app tùy chọn ----------
$chipActs = [ordered]@{
  chat = @{ Name = 'Chat'; Glyph = 0xE8F2; Run = { Toggle-Chat } }
  shortcuts = @{ Name = 'Shortcuts'; Glyph = 0xE71D; Run = { Toggle-Launcher } }
  lens = @{ Name = 'Magnifier'; Glyph = 0xE8A3; Run = { Start-Magnifier } }
  reminder = @{ Name = 'Reminder'; Glyph = 0xEA8F; Run = { New-Reminder } }
  timer = @{ Name = 'Timer'; Glyph = 0xE916; Run = { New-Timer } }
  vscode = @{ Name = 'Open the latest Claude chat in VS Code'; App = 'Microsoft.VisualStudioCode'; Glyph = 0xE943; Run = { Open-LastChat } }
}
$script:chipIcons = @{}
function Get-ChipName($c) { $c -is [string] ? (Tr $chipActs[$c].Name) : $c.name }
function New-ChipIcon($c, [double]$size) {   # logo thật của app; máy không cài app đó thì dùng biểu tượng / chữ cái đầu
  $a = $c -is [string] ? $chipActs[$c] : $null; $id = $a ? $a.App : $c.id
  if ($id) {
    if (-not $script:chipIcons.ContainsKey($id)) { $script:chipIcons[$id] = Get-AppIcon $id }
    if ($script:chipIcons[$id]) { $im = [Windows.Controls.Image]@{ Source = $script:chipIcons[$id]; Width = $size; Height = $size }; [Windows.Media.RenderOptions]::SetBitmapScalingMode($im, 'HighQuality'); return $im }
  }
  if ($a) { New-Glyph $a.Glyph ($size * 0.8) '#50DC96' } else { $t = New-Label $c.name.Substring(0, 1) ($size * 0.8) '#50DC96'; $t.HorizontalAlignment = 'Center'; $t }
}
function Update-Chip {
  if ($cfg.chip -is [string] -and -not $chipActs.Contains($cfg.chip)) { $cfg.chip = 'vscode' }
  $ChipIcon.Child = New-ChipIcon $cfg.chip 15; $Chip.ToolTip = Get-ChipName $cfg.chip
}
function Invoke-Chip { if ($cfg.chip -is [string]) { & $chipActs[$cfg.chip].Run } else { Open-App $cfg.chip } }

function Close-Options {
  if (-not $script:optWin) { return }
  $o = $script:optWin; $script:optWin = $null; $script:batteryRows = $null; $o.Close(); Save-Data; Request-Trim
}
# kéo bảng ở mọi chỗ trống; trên nút và thanh trượt thì không (DragMove nuốt mất cú nhả chuột nên nút sẽ không chạy)
function Test-DragSpot($el) {
  while ($el -and $el -isnot [Windows.Window]) {
    if ($el -is [Windows.Controls.Slider] -or $el.Cursor -eq [Windows.Input.Cursors]::Hand) { return $false }
    $el = $el -is [Windows.Media.Visual] ? [Windows.Media.VisualTreeHelper]::GetParent($el) : $el.Parent
  }
  $true
}
function Update-BatteryRows {
  $script:batteryRows.Children.Clear()
  if (!$cfg.battery) { return }
  foreach ($b in $script:batts) {   # pin các thiết bị đọc được
    $col = $b.Charging -or $b.Percent -gt 50 ? '#50DC96' : ($b.Percent -gt 20 ? '#FFD23F' : '#FF6B6B')
    $row = Add-Line2 $script:batteryRows 0xE83F (Format-Device $b.Name) (New-Label ("$($b.Percent)%" + ($b.Charging ? ' ⚡' : '')) 11 $col) { } $null; $row.Cursor = 'Arrow'; $row.ToolTip = $b.Name
  }
}
function Show-Options {
  Close-Launcher; Close-Options; $pics = Get-PetPics
  $xaml = "<Window $ns WindowStyle=`"None`" AllowsTransparency=`"True`" Background=`"Transparent`" Topmost=`"True`" ShowInTaskbar=`"False`" ResizeMode=`"NoResize`" SizeToContent=`"WidthAndHeight`" FontFamily=`"Segoe UI Variable Text, Segoe UI`">" + $styles.Replace('</Window.Resources>', $sliderStyle) +
    '<Grid Margin="16"><Border CornerRadius="20" Background="{StaticResource SolidGlass}" BorderBrush="{StaticResource NeonEdge}" BorderThickness="1"><Border.Effect><DropShadowEffect Color="#50DC96" BlurRadius="16" ShadowDepth="0" Opacity="0.45"/></Border.Effect></Border><StackPanel x:Name="Body" Width="276" Margin="10,10,10,10"/></Grid></Window>'
  $o = [Windows.Markup.XamlReader]::Parse($xaml); $script:optWin = $o
  Update-Options
  $at = [PetScreen]::Cursor(); $k = [Windows.PresentationSource]::FromVisual($w).CompositionTarget.TransformToDevice.M11
  $o.Left = -9999; $o.Top = 0; $o.Show(); $area = Get-Area   # hiện ngoài màn hình trước để biết cao bao nhiêu
  $px = $Demo ? $w.Left - 260 : $at[0] / $k; $py = $Demo ? $w.Top - 200 : $at[1] / $k
  $o.Left = [Math]::Max($area.Left, [Math]::Min($px - 16, $area.Right - $o.ActualWidth)); $o.Top = [Math]::Max($area.Top, [Math]::Min($py - 16, $area.Bottom - $o.ActualHeight))
  $o.Add_MouseLeftButtonDown({ if (Test-DragSpot $_.OriginalSource) { $this.DragMove() } })
  $o.Add_Deactivated({ Close-Options }); $o.Add_KeyDown({ if ($_.Key -eq 'Escape') { Close-Options } }); [void]$o.Activate()
}
# dựng lại toàn bộ nội dung (gọi lại khi đổi bé, công tắc, ngôn ngữ)
function Update-Options {
  $sp = $script:optWin.FindName('Body'); $sp.Children.Clear()
  $x = New-Hit (New-Glyph 0xE8BB 10 '#C9C4B4') { Close-Options } 'close' '8,6'; $x.HorizontalAlignment = 'Right'; $x.ToolTip = Tr 'Close'
  $head = [Windows.Controls.Grid]@{ Background = 'Transparent'; Cursor = 'SizeAll' }; [void]$head.Children.Add([Windows.Shapes.Rectangle]@{ Width = 40; Height = 4; RadiusX = 2; RadiusY = 2; Fill = '#50FFF4D6'; VerticalAlignment = 'Center' })
  [void]$head.Children.Add($x); [void]$sp.Children.Add($head)
  Add-Tiles $sp @(@(0xE71D, 'Shortcuts', { Toggle-Launcher }), @(0xE8F2, 'Chat', { Toggle-Chat }), @(0xE943, 'VS Code', { Open-LastChat }), @(0xE8A3, 'Magnifier', { Start-Magnifier }))
  Add-Line $sp
  Add-Tiles $sp @(@(0xEA8F, 'Reminder', { New-Reminder }), @(0xE916, 'Timer', { New-Timer }), @(0xE787, 'Coming up', { Show-Upcoming }))
  Add-Line $sp
  $connected = [bool]$cfg.icalUrl
  $status = New-Label (Tr ($connected ? 'Connected' : 'Not connected')) 11 ($connected ? '#50DC96' : '#979C8E')
  [void](Add-Line2 $sp 0xE71B 'Google Calendar' $status { Close-Options; Set-Calendar } $null)
  $script:batteryRows = [Windows.Controls.StackPanel]::new()
  [void]$sp.Children.Add($script:batteryRows)
  Update-BatteryRows
  Add-Line $sp
  # chọn bé bằng hình
  $cap = New-Label (Tr $pet.Name) 12 '#F2D896'; $cap.FontWeight = 'SemiBold'; $cap.HorizontalAlignment = 'Center'; $cap.Margin = '0,0,0,6'; [void]$sp.Children.Add($cap)
  $row = [Windows.Controls.Primitives.UniformGrid]@{ Columns = [Math]::Min(6, $skins.Count) }
  foreach ($id in $skins.Keys) {
    $me = $id -eq $script:skin
    $g = [Windows.Controls.Grid]@{ Width = 44; Height = 44; Margin = '0,1'; Cursor = 'Hand'; Tag = $id; ToolTip = (Tr $skins[$id].Name); Background = 'Transparent'; Opacity = ($me ? 1.0 : 0.72) }
    [void]$g.Children.Add([Windows.Shapes.Ellipse]@{ Fill = ($me ? '#33DCB862' : '#14FFFFFF'); Stroke = ($me ? '#F2D896' : '#30FFF4D6'); StrokeThickness = ($me ? 2 : 1) })
    $im = [Windows.Controls.Image]@{ Source = $script:petPics[$id]; Width = 38; Height = 38 }; [Windows.Media.RenderOptions]::SetBitmapScalingMode($im, 'HighQuality'); $im.OpacityMask = $fade; [void]$g.Children.Add($im)
    $g.Add_MouseEnter({ $this.Opacity = 1.0 }); $g.Add_MouseLeave({ $this.Opacity = $this.Tag -eq $script:skin ? 1.0 : 0.72 })
    $g.Add_MouseLeftButtonUp({ Set-Skin $this.Tag; Start-Act 'surprise'; Talk; Update-Options }); [void]$row.Children.Add($g)
  }
  [void]$sp.Children.Add($row)
  # thanh trượt kích thước
  $d = [Windows.Controls.DockPanel]@{ Margin = '8,8,8,0' }
  $pct = New-Label ('{0:P0}' -f $cfg.petScale) 12 '#F2D896'; $pct.FontWeight = 'SemiBold'; $pct.Width = 40; $pct.TextAlignment = 'Right'; [Windows.Controls.DockPanel]::SetDock($pct, 'Right'); [void]$d.Children.Add($pct)
  $lab = New-Label (Tr 'Size') 12 '#C9C4B4'; $lab.Margin = '0,0,8,0'; [void]$d.Children.Add($lab)
  $sl = [Windows.Controls.Slider]@{ Minimum = 0.5; Maximum = 2.0; TickFrequency = 0.05; IsSnapToTickEnabled = $true; LargeChange = 0.25; SmallChange = 0.05; Value = $cfg.petScale; Tag = $pct }
  $sl.Add_ValueChanged({ Set-PetSize ([Math]::Round($this.Value, 2)); $this.Tag.Text = '{0:P0}' -f $cfg.petScale }); [void]$d.Children.Add($sl); [void]$sp.Children.Add($d)
  Add-Line $sp
  $lab = New-Label (Tr 'Button under the pet') 12 '#C9C4B4'; $lab.Margin = '8,0,0,6'; [void]$sp.Children.Add($lab)
  $row = [Windows.Controls.Primitives.UniformGrid]@{ Columns = 8; Margin = '4,0' }
  $explorer = [pscustomobject]@{ name = 'File Explorer'; id = 'Microsoft.Windows.Explorer' }
  $custom = $cfg.chip -isnot [string] -and $cfg.chip.id -ne $explorer.id
  foreach ($c in @('chat', 'shortcuts', 'lens', 'reminder', 'timer', $explorer, 'vscode', 'chooseApp')) {
    if ($c -eq 'chooseApp') {
      $me = $custom
      $tip = Tr 'Choose an app'
      if ($custom) { $tip += " ($($cfg.chip.name))" }
      $icon = New-Glyph 0xE710 15 '#50DC96'
    } else {
      $me = $c -is [string] ? ($cfg.chip -eq $c) : ($cfg.chip.id -eq $c.id)
      $tip = Get-ChipName $c
      $icon = New-ChipIcon $c 17
    }
    $b = [Windows.Controls.Border]@{ Width = 30; Height = 30; CornerRadius = '15'; Margin = '0,2'; Cursor = 'Hand'; Tag = $c; ToolTip = $tip; Child = $icon; BorderThickness = ($me ? 2 : 1); BorderBrush = ($me ? '#F2D896' : '#30FFF4D6'); Background = ($me ? '#33DCB862' : '#14FFFFFF') }
    $b.Add_MouseLeftButtonUp({
      if ($this.Tag -eq 'chooseApp') {
        Close-Options
        $app = Select-DesktopApp -ForChip
        if ($app) { $cfg.chip = $app; Update-Chip; Save-Data }
      } else {
        $cfg.chip = $this.Tag; Update-Chip; Update-Options
      }
    })
    [void]$row.Children.Add($b)
  }
  [void]$sp.Children.Add($row)
  Add-Line $sp
  foreach ($c in @(0xE7C2, 'Dodge my active window', 'dodge'), @(0xE718, 'Always on top', 'onTop'), @(0xE83F, 'Low battery alerts', 'battery')) {
    [void](Add-Line2 $sp $c[0] $c[1] (New-Switch $cfg[$c[2]]) { Set-Toggle $this.Tag (-not $cfg[$this.Tag]); Update-Options } $c[2])
  }
  # âm lượng tiếng báo: bấm loa để tắt / bật tiếng, thả thanh trượt thì nghe thử
  $d = [Windows.Controls.DockPanel]@{ Margin = '0,2,8,0' }
  $mu = New-Hit (New-Glyph ($cfg.mute ? 0xE74F : 0xE767) 14 ($cfg.mute ? '#979C8E' : '#DCB862')) { $cfg.mute = -not $cfg.mute; if ($cfg.mute) { Stop-Sound } else { Play-Sound 'bell' }; Update-Options } 'mute' '8,6'; $mu.Width = 38; $mu.ToolTip = Tr ($cfg.mute ? 'Unmute' : 'Mute'); [void]$d.Children.Add($mu)
  $lab = New-Label (Tr 'Sound'); $lab.Margin = '0,0,10,0'; [void]$d.Children.Add($lab)
  $pct = New-Label ('{0:P0}' -f $cfg.volume) 12 '#F2D896'; $pct.FontWeight = 'SemiBold'; $pct.Width = 40; $pct.TextAlignment = 'Right'; [Windows.Controls.DockPanel]::SetDock($pct, 'Right'); [void]$d.Children.Add($pct)
  $sl = [Windows.Controls.Slider]@{ Minimum = 0; Maximum = 1; TickFrequency = 0.05; IsSnapToTickEnabled = $true; LargeChange = 0.2; SmallChange = 0.05; Value = $cfg.volume; Tag = $pct; Opacity = ($cfg.mute ? 0.4 : 1.0) }
  $sl.Add_ValueChanged({ $cfg.volume = [Math]::Round($this.Value, 2); $this.Tag.Text = '{0:P0}' -f $cfg.volume })
  $sl.Add_PreviewMouseLeftButtonUp({ if ($cfg.mute) { $cfg.mute = $false; Update-Options }; Play-Sound 'bell' }); [void]$d.Children.Add($sl); [void]$sp.Children.Add($d)
  Add-Line $sp
  # ngôn ngữ: hai nút cạnh nhau
  $seg = [Windows.Controls.StackPanel]@{ Orientation = 'Horizontal' }
  foreach ($c in @('en', 'English'), @('vi', 'Tiếng Việt')) {
    $on = $cfg.lang -eq $c[0]; $t = New-Label $c[1] 11.5 ($on ? '#1F1806' : '#C9C4B4'); $t.FontWeight = 'SemiBold'
    $b = [Windows.Controls.Border]@{ Child = $t; Padding = '10,3'; CornerRadius = '11'; Tag = $c[0]; Cursor = 'Hand'; Background = ($on ? $script:optWin.FindResource('GoldGrad') : 'Transparent') }
    $b.Add_MouseLeftButtonUp({ $_.Handled = $true; Set-Lang $this.Tag; Update-Options }); [void]$seg.Children.Add($b)
  }
  $hold = [Windows.Controls.Border]@{ Child = $seg; CornerRadius = '12'; Background = '#24FFFFFF'; Padding = '1' }
  (Add-Line2 $sp 0xF2B7 'Language' $hold { } $null).Cursor = 'Arrow'
  Add-Line $sp
  [void](Add-Line2 $sp 0xE7E8 'Quit' $null { Close-Options; $w.Close() } $null)
}

function Set-Toggle([string]$key, [bool]$on) {
  $cfg[$key] = $on
  if ($key -eq 'onTop' -and -not $on) { Talk 'Okay, I''ll wait on the desktop.' }
  if ($key -eq 'dodge' -and $on -and [Windows.Forms.Screen]::AllScreens.Count -lt 2) { Talk 'Only one screen here, so I''ll stay put.' }
}
$w.Add_MouseRightButtonUp({ $_.Handled = $true; Wake; Show-Options })
