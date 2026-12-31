# Kho shortcut: bấm vào bé → icon bung ra theo vòng cung trên đầu. Dot-source từ pet.ps1.
# Mỗi app trong $cfg.apps = { name; id }, id là AppUserModelID (danh sách ứng dụng của Windows) hoặc đường dẫn file / thư mục.
function Get-ShellPath([string]$id) { $id -match '^[a-zA-Z]:\\|^\\\\' ? $id : "shell:AppsFolder\$id" }
function Get-AppIcon([string]$id) {
  $h = [IntPtr]::Zero
  try {
    $h = [PetIcon]::Get((Get-ShellPath $id), 96)
    $img = [Windows.Interop.Imaging]::CreateBitmapSourceFromHBitmap($h, [IntPtr]::Zero, [Windows.Int32Rect]::Empty, [Windows.Media.Imaging.BitmapSizeOptions]::FromEmptyOptions()); $img.Freeze(); $img
  } catch { $null } finally { if ($h -ne [IntPtr]::Zero) { [void][PetIcon]::DeleteObject($h) } }
}
function Get-InstalledApps {
  if (-not $script:appList) {
    $script:appList = @((New-Object -ComObject Shell.Application).NameSpace('shell:AppsFolder').Items() | ForEach-Object { [pscustomobject]@{ name = $_.Name; id = $_.Path } } | Sort-Object name)
  }
  $script:appList
}
# lần đầu chưa có cấu hình: lấy vài app quen thuộc đang cài trên máy (bản mới nhất)
function Get-DefaultApps {
  foreach ($p in 'Google Chrome', 'File Explorer', 'Visual Studio Code', 'Adobe Premiere Pro*', 'Adobe After Effects*', 'Adobe Photoshop*') {
    Get-InstalledApps | Where-Object name -like $p | Select-Object -Last 1
  }
}
function Open-App($app) {
  try {
    if ($app.id -match '^[a-zA-Z]:\\|^\\\\') { Start-Process $app.id -ErrorAction Stop } else { Start-Process explorer.exe "shell:AppsFolder\$($app.id)" -ErrorAction Stop }
    Talk ((Tr 'Opening {0}!') -f $app.name)
  } catch { Talk ((Tr 'Couldn''t open {0}.') -f $app.name) }
}

# ---------- vị trí icon: vòng cung đối xứng quanh đỉnh đầu, vòng trong tối đa 9, vòng ngoài tối đa 13 ----------
function Get-ArcPoints([int]$n) {
  $out = @(); $r = 140; $cap = 9
  while ($n -gt 0) {
    $m = [Math]::Min($n, $cap); $step = 56 / $r
    for ($i = 0; $i -lt $m; $i++) { $a = [Math]::PI / 2 + ($m - 1) / 2 * $step - $i * $step; $out += , @(($r * [Math]::Cos($a)), (-$r * [Math]::Sin($a))) }
    $n -= $m; $r += 60; $cap = 13
  }
  , $out
}

$script:launchWin = $null; $script:launchClosed = [datetime]::MinValue; $script:homePos = $null
function Close-Launcher {
  if (-not $script:launchWin) { return }
  $l = $script:launchWin; $script:launchWin = $null; $script:launchClosed = Get-Date; $l.Close(); Request-Trim
  if ($script:homePos) { Move-Pet $script:homePos[0] $script:homePos[1]; $script:homePos = $null }   # bé về chỗ cũ
}
function Toggle-Launcher {
  # bấm vào bé khi kho đang mở: cửa sổ kho tự đóng trước (mất focus) → đừng mở lại ngay
  if ($script:launchWin -or ((Get-Date) - $script:launchClosed).TotalMilliseconds -lt 350) { Close-Launcher; return }
  if ($null -eq $cfg.apps) { $cfg.apps = @(Get-DefaultApps); Save-Data }
  $items = @(
    @{ name = 'Chat'; glyph = [char]0xE8F2; run = { Toggle-Chat } }
    @{ name = 'Magnifier'; glyph = [char]0xE8A3; run = { Start-Magnifier } }
    foreach ($a in $cfg.apps) { @{ name = $a.name; app = $a } }
    @{ name = 'Add a shortcut…'; glyph = [char]0xE710; run = { Add-Shortcut } }
  )
  $pts = Get-ArcPoints $items.Count
  $k = [Math]::Max(0.75, $cfg.petScale)                               # bé quá nhỏ thì icon vẫn đủ lớn để bấm
  # bán kính vòng ngoài cùng + 15% bung quá đà + nửa icon + quầng sáng khi rê chuột: thiếu là bị cắt ở mép cửa sổ
  $half = (($items.Count -gt 9 ? 200 : 140) * 1.15 + 25 + 28) * $k
  # bé đứng sát mép: trượt vào vừa đủ để vòng cung nằm giữa đầu bé mà không bị cắt
  $area = Get-Area; $cx = $w.Left + 125 * $cfg.petScale; $cy = $w.Top + 215 * $cfg.petScale
  $dx = [Math]::Max(0.0, $area.Left + $half - $cx) - [Math]::Max(0.0, $cx + $half - $area.Right); $dy = [Math]::Max(0.0, $area.Top + $half - $cy)
  $script:homePos = $null
  if ($dx -or $dy) { $script:homePos = @($w.Left, $w.Top); Move-Pet ($w.Left + $dx) ($w.Top + $dy) }

  $l = [Windows.Markup.XamlReader]::Parse("<Window $ns WindowStyle=`"None`" AllowsTransparency=`"True`" Background=`"Transparent`" Topmost=`"True`" ShowInTaskbar=`"False`" ResizeMode=`"NoResize`" FontFamily=`"Segoe UI Variable Text, Segoe UI`">$styles<Canvas/></Window>")
  $l.Width = $l.Height = 2 * $half; $l.Left = $cx + $dx - $half; $l.Top = $cy + $dy - $half
  for ($i = 0; $i -lt $items.Count; $i++) {
    $it = $items[$i]
    $g = [Windows.Controls.Grid]@{ Width = 50; Height = 50; Cursor = 'Hand'; ToolTip = ($it.app ? $it.name : (Tr $it.name)); Tag = $it; RenderTransformOrigin = '0.5,0.5' }
    [Windows.Controls.ToolTipService]::SetInitialShowDelay($g, 0)
    [void]$g.Children.Add([Windows.Shapes.Ellipse]@{ Fill = $l.FindResource('SolidGlass'); Stroke = $l.FindResource('NeonEdge'); StrokeThickness = 1.2
      Effect = [Windows.Media.Effects.DropShadowEffect]@{ Color = (To-Color '#50DC96'); BlurRadius = 12; ShadowDepth = 0; Opacity = 0.55 } })
    $img = $it.app ? (Get-AppIcon $it.app.id) : $null
    if ($img) { $ic = [Windows.Controls.Image]@{ Source = $img; Width = 30; Height = 30 }; [Windows.Media.RenderOptions]::SetBitmapScalingMode($ic, 'HighQuality') }
    else { $ic = [Windows.Controls.TextBlock]@{ Text = ($it.glyph ? $it.glyph : $it.name.Substring(0, 1)); FontSize = 19; Foreground = '#F2D896'; HorizontalAlignment = 'Center'; VerticalAlignment = 'Center' }
      if ($it.glyph) { $ic.FontFamily = 'Segoe Fluent Icons, Segoe MDL2 Assets' } }
    [void]$g.Children.Add($ic)
    # bung từ người bé ra vị trí trên cung, lần lượt từng icon
    $sc = [Windows.Media.ScaleTransform]::new(0.0, 0.0); $tr = [Windows.Media.TranslateTransform]::new($half - 25, $half - 25)
    $tg = [Windows.Media.TransformGroup]::new(); $tg.Children.Add($sc); $tg.Children.Add($tr); $g.RenderTransform = $tg
    [void]$l.Content.Children.Add($g)
    $ease = [Windows.Media.Animation.BackEase]@{ Amplitude = 0.55; EasingMode = 'EaseOut' }
    foreach ($an in @($sc, [Windows.Media.ScaleTransform]::ScaleXProperty, $k), @($sc, [Windows.Media.ScaleTransform]::ScaleYProperty, $k),
      @($tr, [Windows.Media.TranslateTransform]::XProperty, ($half - 25 + $pts[$i][0] * $k)), @($tr, [Windows.Media.TranslateTransform]::YProperty, ($half - 25 + $pts[$i][1] * $k))) {
      $da = [Windows.Media.Animation.DoubleAnimation]::new($an[2], [Windows.Duration]::new([TimeSpan]::FromMilliseconds(360)))
      $da.BeginTime = [TimeSpan]::FromMilliseconds(220 + 40 * $i); $da.EasingFunction = $ease; $an[0].BeginAnimation($an[1], $da)
    }
    $g.Add_MouseEnter({ $this.Children[0].Effect.Color = To-Color '#ECC86E'; $this.Children[0].Effect.BlurRadius = 24; $this.Children[0].Effect.Opacity = 1 })
    $g.Add_MouseLeave({ $this.Children[0].Effect.Color = To-Color '#50DC96'; $this.Children[0].Effect.BlurRadius = 12; $this.Children[0].Effect.Opacity = 0.55 })
    $g.Add_MouseLeftButtonUp({ $_.Handled = $true; $it = $this.Tag; Close-Launcher; if ($it.app) { Open-App $it.app } else { & $it.run } })
    if ($it.app) {
      $cm = [Windows.Controls.ContextMenu]::new(); $cm.Style = $l.FindResource([Windows.Controls.ContextMenu])
      $mi = [Windows.Controls.MenuItem]@{ Header = ((Tr 'Remove {0}') -f $it.name); Tag = $it.app; Style = $l.FindResource([Windows.Controls.MenuItem]) }
      $mi.Add_Click({ $gone = $this.Tag; $cfg.apps = @($cfg.apps | Where-Object { $_.id -ne $gone.id }); Save-Data; Close-Launcher; Talk ((Tr 'Removed {0}.') -f $gone.name) })
      [void]$cm.Items.Add($mi); $g.ContextMenu = $cm
    }
  }
  $l.Add_Deactivated({ Close-Launcher })
  $l.Add_KeyDown({ if ($_.Key -eq 'Escape') { Close-Launcher } })
  $script:launchWin = $l; $l.Show(); [void]$l.Activate()
  $Bubble.Visibility = 'Hidden'; Start-Act 'eureka'
}

# ---------- thêm shortcut: chọn từ mọi ứng dụng đã cài (có ô tìm) hoặc duyệt file ----------
function Add-Shortcut {
  $app = Select-DesktopApp
  if ($app) { Save-Shortcut $app }
}
function Select-DesktopApp([switch]$ForChip) {
  $d = New-Dlg ($ForChip ? 'Choose an app' : 'Add a shortcut')
  Add-Text $d.Panel ($ForChip ? 'Search installed apps or browse for a file.' : 'Search installed apps, then double-click one (or press Add).')
  $q = [Windows.Controls.TextBox]@{ Margin = '0,0,0,8' }; $lb = [Windows.Controls.ListBox]@{ Height = 260 }
  [void]$d.Panel.Children.Add($q); [void]$d.Panel.Children.Add($lb); $q.Tag = $lb
  $fill = { param($list, $text) $list.Items.Clear(); foreach ($a in (Get-InstalledApps | Where-Object { -not $text -or $_.name.IndexOf($text, [StringComparison]::OrdinalIgnoreCase) -ge 0 })) { [void]$list.Items.Add([Windows.Controls.ListBoxItem]@{ Content = $a.name; Tag = $a }) } }
  $q.Resources['fill'] = $fill; & $fill $lb ''
  $q.Add_TextChanged({ & $this.Resources['fill'] $this.Tag $this.Text })
  $lb.Add_MouseDoubleClick({ if ($this.SelectedItem) { $win = [Windows.Window]::GetWindow($this); $win.Tag = $this.SelectedItem.Tag; $win.DialogResult = $true } })
  $row = Add-Row $d.Panel
  [void](Add-Btn $row 'Browse file…' {
    $o = [Microsoft.Win32.OpenFileDialog]@{ Title = (Tr 'Choose a program or file'); Filter = '*.*|*.*'; DereferenceLinks = $true }
    if ($o.ShowDialog([Windows.Window]::GetWindow($this))) { $win = [Windows.Window]::GetWindow($this); $win.Tag = [pscustomobject]@{ name = [IO.Path]::GetFileNameWithoutExtension($o.FileName); id = $o.FileName }; $win.DialogResult = $true }
  })
  (Add-Btn $row 'Cancel' { [Windows.Window]::GetWindow($this).Close() }).IsCancel = $true
  [void](Add-Btn $row ($ForChip ? 'Select' : 'Add') { if ($this.Tag.SelectedItem) { $win = [Windows.Window]::GetWindow($this); $win.Tag = $this.Tag.SelectedItem.Tag; $win.DialogResult = $true } } $lb -Primary)
  $d.Win.Tag = $q; $d.Win.Add_Loaded({ [void][Windows.Input.Keyboard]::Focus($this.Tag) })
  if ($d.Win.ShowDialog()) { return $d.Win.Tag }
}
function Save-Shortcut($app) {
  if ($cfg.apps | Where-Object id -eq $app.id) { Talk ((Tr '{0} is already there.') -f $app.name); return }
  if (@($cfg.apps).Count -ge 19) { Talk 'That is a full house! Right-click an icon to remove one first.'; return }   # 9 + 13 chỗ trừ 3 nút cố định
  $cfg.apps = @($cfg.apps) + [pscustomobject]@{ name = $app.name; id = $app.id }; Save-Data; Talk ((Tr 'Added {0}!') -f $app.name)
}
