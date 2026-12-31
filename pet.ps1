# Bé Đậu Hũ Lửa — pet nổi trên mọi cửa sổ, giao diện Liquid Glass neon (tông như Hmm Project Management).
# Kéo: di chuyển · Bấm: kho shortcut vòng cung (launcher.ps1), trong đó có Chat và Kính lúp (magnifier.ps1) · Bấm đúp: phiên chat Claude gần nhất trong VS Code · Nút tròn dưới chân: tùy chọn · Chuột phải: bảng tùy chọn (options.ps1)
# -Demo: chạy qua các trạng thái, lưu ảnh %TEMP%\pet_demo_*.png rồi tự thoát (để soát giao diện, không đụng data.json)
# -Demo -DemoSkin axo|ghost|tofu|neon|mini|launch|lens: bản thử ngắn chỉ cho phần đó
param([switch]$Demo, [string]$DemoSkin, [switch]$PrivatePack)
Add-Type -AssemblyName PresentationCore, PresentationFramework, System.Windows.Forms
# Vẽ bằng CPU: khi vẽ bằng GPU, cửa sổ trong suốt có lúc mất hình dù pet vẫn chạy
[Windows.Media.RenderOptions]::ProcessRenderMode = 'SoftwareOnly'
[cultureinfo]::CurrentCulture = 'en-GB'   # giờ:phút và ngày/tháng luôn dạng 18:40 28/12, không theo máy
. "$PSScriptRoot\native.ps1"
. "$PSScriptRoot\lib.ps1"
. "$PSScriptRoot\wukong.ps1"
. "$PSScriptRoot\heroes.ps1"
. "$PSScriptRoot\battery.ps1"

# Nút viên thuốc: hai đầu là nửa hình tròn → bán kính phải đúng bằng nửa chiều cao (XAML không tính được phép chia)
[Windows.EventManager]::RegisterClassHandler([Windows.Controls.Button], [Windows.FrameworkElement]::SizeChangedEvent, [Windows.SizeChangedEventHandler]{
  param($btn, $e)
  $r = $btn.Template.FindName('R', $btn)
  if ($r) { $r.RadiusX = $btn.ActualHeight / 2; $r.RadiusY = $btn.ActualHeight / 2 }
})

# Kính mờ thật của Windows 11 (acrylic) cho ô chat / hộp thoại
function Set-Glass($win) {
  try {
    $h = [Windows.Interop.WindowInteropHelper]::new($win).Handle
    [Windows.Interop.HwndSource]::FromHwnd($h).CompositionTarget.BackgroundColor = [Windows.Media.Colors]::Transparent
    [DauHuDwm]::Glass($h)
  } catch {}
}
function To-Color([string]$hex) { [Windows.Media.ColorConverter]::ConvertFromString($hex) }

# ---------- bộ style chung (màu lấy từ globals.css của Hmm: nền xanh thẫm, accent gold, neon xanh lá) ----------
$styles = @'
<Window.Resources>
  <LinearGradientBrush x:Key="Edge" StartPoint="0,0" EndPoint="1,1">
    <GradientStop Color="#61FFF4D6" Offset="0"/><GradientStop Color="#0FFFF4D6" Offset="0.38"/>
    <GradientStop Color="#05FFF4D6" Offset="0.62"/><GradientStop Color="#5AD9B45F" Offset="1"/>
  </LinearGradientBrush>
  <LinearGradientBrush x:Key="NeonEdge" StartPoint="0,0" EndPoint="1,1">
    <GradientStop Color="#F2D896" Offset="0"/><GradientStop Color="#40FFF4D6" Offset="0.5"/><GradientStop Color="#50DC96" Offset="1"/>
  </LinearGradientBrush>
  <LinearGradientBrush x:Key="GlassBg" StartPoint="0,0" EndPoint="0.4,1">
    <GradientStop Color="#9E1A3328" Offset="0"/><GradientStop Color="#B80D1714" Offset="1"/>
  </LinearGradientBrush>
  <LinearGradientBrush x:Key="SolidGlass" StartPoint="0,0" EndPoint="0.4,1">
    <GradientStop Color="#EB1C3629" Offset="0"/><GradientStop Color="#F20C1612" Offset="1"/>
  </LinearGradientBrush>
  <LinearGradientBrush x:Key="GoldGrad" StartPoint="0,0" EndPoint="0,1">
    <GradientStop Color="#F4DC9B" Offset="0"/><GradientStop Color="#DCB862" Offset="0.55"/><GradientStop Color="#BB9541" Offset="1"/>
  </LinearGradientBrush>
  <Style TargetType="Button">
    <Setter Property="Foreground" Value="#F3EEE2"/><Setter Property="FontSize" Value="12"/><Setter Property="FontWeight" Value="SemiBold"/>
    <Setter Property="Padding" Value="12,6"/><Setter Property="Cursor" Value="Hand"/><Setter Property="BorderBrush" Value="{StaticResource Edge}"/>
    <Setter Property="Background">
      <Setter.Value><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#21FFFFFF" Offset="0"/><GradientStop Color="#08FFFFFF" Offset="1"/></LinearGradientBrush></Setter.Value>
    </Setter>
    <Setter Property="Template"><Setter.Value>
      <ControlTemplate TargetType="Button">
        <Grid x:Name="B" RenderTransformOrigin="0.5,0.5">
          <!-- bán kính = nửa chiều cao, đặt bằng code (Set-PillRadius) → viên thuốc đúng -->
          <Rectangle x:Name="R" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1"/>
          <ContentPresenter Margin="{TemplateBinding Padding}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True">
            <Setter TargetName="B" Property="Effect"><Setter.Value><DropShadowEffect Color="#ECC86E" BlurRadius="14" ShadowDepth="0" Opacity="0.6"/></Setter.Value></Setter>
          </Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="B" Property="RenderTransform"><Setter.Value><ScaleTransform ScaleX="0.965" ScaleY="0.965"/></Setter.Value></Setter></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="B" Property="Opacity" Value="0.45"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value></Setter>
  </Style>
  <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
    <Setter Property="Background" Value="{StaticResource GoldGrad}"/><Setter Property="Foreground" Value="#1F1806"/><Setter Property="BorderBrush" Value="#99FFF4D6"/>
  </Style>
  <Style TargetType="TextBox">
    <Setter Property="Foreground" Value="#F3EEE2"/><Setter Property="CaretBrush" Value="#DCB862"/><Setter Property="FontSize" Value="14"/>
    <Setter Property="Template"><Setter.Value>
      <ControlTemplate TargetType="TextBox">
        <Border x:Name="B" Background="#38000000" BorderBrush="#2ED6C496" BorderThickness="1" CornerRadius="16" Padding="12,8">
          <ScrollViewer x:Name="PART_ContentHost" VerticalScrollBarVisibility="Hidden"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsKeyboardFocused" Value="True">
            <Setter TargetName="B" Property="BorderBrush" Value="#80D9B45F"/>
            <Setter TargetName="B" Property="Effect"><Setter.Value><DropShadowEffect Color="#50DC96" BlurRadius="12" ShadowDepth="0" Opacity="0.55"/></Setter.Value></Setter>
          </Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value></Setter>
  </Style>
  <Style x:Key="Msg" TargetType="TextBox">
    <Setter Property="Foreground" Value="#F3EEE2"/><Setter Property="FontSize" Value="13"/><Setter Property="IsReadOnly" Value="True"/><Setter Property="TextWrapping" Value="Wrap"/>
    <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="TextBox"><ScrollViewer x:Name="PART_ContentHost"/></ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style TargetType="ListBox"><Setter Property="Background" Value="Transparent"/><Setter Property="BorderThickness" Value="0"/></Style>
  <Style TargetType="ListBoxItem">
    <Setter Property="Foreground" Value="#F3EEE2"/><Setter Property="FontSize" Value="13"/>
    <Setter Property="Template"><Setter.Value>
      <ControlTemplate TargetType="ListBoxItem">
        <Border x:Name="B" CornerRadius="12" Padding="10,7" Margin="0,2" Background="#10FFFFFF"><ContentPresenter/></Border>
        <ControlTemplate.Triggers><Trigger Property="IsSelected" Value="True"><Setter TargetName="B" Property="Background" Value="#38D9B45F"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value></Setter>
  </Style>
  <Style TargetType="ContextMenu">
    <Setter Property="OverridesDefaultStyle" Value="True"/><Setter Property="HasDropShadow" Value="False"/>
    <Setter Property="Template"><Setter.Value>
      <ControlTemplate TargetType="ContextMenu">
        <Border Background="{StaticResource SolidGlass}" BorderBrush="{StaticResource NeonEdge}" BorderThickness="1" CornerRadius="16" Padding="6" Margin="10">
          <Border.Effect><DropShadowEffect Color="#50DC96" BlurRadius="16" ShadowDepth="0" Opacity="0.45"/></Border.Effect>
          <StackPanel IsItemsHost="True"/>
        </Border>
      </ControlTemplate>
    </Setter.Value></Setter>
  </Style>
  <Style TargetType="MenuItem">
    <Setter Property="OverridesDefaultStyle" Value="True"/>
    <Setter Property="Template"><Setter.Value>
      <ControlTemplate TargetType="MenuItem">
        <Border x:Name="B" CornerRadius="10" Padding="12,7" Background="Transparent">
          <ContentPresenter ContentSource="Header" TextBlock.Foreground="#F3EEE2" TextBlock.FontSize="13"/>
        </Border>
        <ControlTemplate.Triggers><Trigger Property="IsHighlighted" Value="True"><Setter TargetName="B" Property="Background" Value="#33D9B45F"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value></Setter>
  </Style>
</Window.Resources>
'@
$glassChrome = '<WindowChrome.WindowChrome><WindowChrome CaptionHeight="0" GlassFrameThickness="-1" ResizeBorderThickness="0" UseAeroCaptionButtons="False"/></WindowChrome.WindowChrome>'
$ns = 'xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"'

# ---------- cửa sổ pet ----------
$petXaml = @'
<Window NS WindowStyle="None" AllowsTransparency="True" Background="Transparent" Topmost="True" ShowInTaskbar="False"
        ResizeMode="NoResize" Width="260" Height="336" Opacity="0.85" FontFamily="Segoe UI Variable Text, Segoe UI">
  STYLES
  <Canvas>
    <!-- hộp chứa bé + bóng + tàn lửa: thu còn 1/3 khi cầm kính lúp -->
    <Canvas x:Name="PetBox"><Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="BoxS" CenterX="125" CenterY="290"/><TranslateTransform x:Name="BoxT"/></TransformGroup></Canvas.RenderTransform>
    <Ellipse x:Name="Ground" Canvas.Left="60" Canvas.Top="276" Width="140" Height="26" IsHitTestVisible="False">
      <Ellipse.Fill><RadialGradientBrush><GradientStop Color="#B8FF7A2A" Offset="0"/><GradientStop Color="#40FF5A1F" Offset="0.55"/><GradientStop Color="#00FF5A1F" Offset="1"/></RadialGradientBrush></Ellipse.Fill>
    </Ellipse>
    <Canvas x:Name="Pet" Canvas.Left="65" Canvas.Top="150">
      <Canvas.RenderTransform><TransformGroup>
        <ScaleTransform x:Name="Squash" CenterX="60" CenterY="140"/>
        <RotateTransform x:Name="Tilt" CenterX="60" CenterY="140"/>
        <TranslateTransform x:Name="Bob"/>
      </TransformGroup></Canvas.RenderTransform>
      <!-- ===== Bé 1: Đậu Hũ Lửa ===== -->
      <Canvas x:Name="SkinTofu">

      <!-- lửa 3 lớp + quầng sáng -->
      <Canvas>
        <Canvas.RenderTransform><ScaleTransform x:Name="Flame" CenterX="62" CenterY="34"/></Canvas.RenderTransform>
        <Canvas.Effect><DropShadowEffect Color="#FF6A1F" BlurRadius="30" ShadowDepth="0" Opacity="0.95"/></Canvas.Effect>
        <Path Data="M 28,36 C 18,24 22,10 30,2 C 30,10 34,14 38,14 C 36,0 44,-14 52,-22 C 52,-12 56,-6 60,-4 C 60,-20 66,-34 62,-46 C 74,-36 80,-22 78,-8 C 82,-12 86,-18 86,-26 C 96,-12 98,4 92,16 C 96,14 100,10 102,4 C 106,18 102,30 94,36 Z">
          <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFB347" Offset="0"/><GradientStop Color="#FF7A1F" Offset="0.45"/><GradientStop Color="#E8381A" Offset="1"/></LinearGradientBrush></Path.Fill>
        </Path>
        <Path Data="M 38,36 C 30,26 34,14 40,8 C 41,14 44,17 47,17 C 46,6 52,-4 58,-12 C 59,-4 62,0 65,1 C 66,-10 70,-18 70,-26 C 80,-16 84,-4 80,8 C 84,6 88,2 89,-2 C 96,12 92,28 86,36 Z">
          <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFE07A" Offset="0"/><GradientStop Color="#FFA53A" Offset="0.6"/><GradientStop Color="#FF7A1F" Offset="1"/></LinearGradientBrush></Path.Fill>
        </Path>
        <Path Data="M 48,36 C 42,28 46,18 52,12 C 53,18 56,20 58,20 C 58,12 62,6 66,0 C 72,10 76,20 74,28 C 77,26 79,24 80,22 C 83,28 80,34 76,36 Z">
          <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFFDEB" Offset="0"/><GradientStop Color="#FFF0A0" Offset="0.5"/><GradientStop Color="#FFD060" Offset="1"/></LinearGradientBrush></Path.Fill>
        </Path>
      </Canvas>

      <!-- tay (vẽ trước thân để vai nằm sau khối) -->
      <Rectangle Canvas.Left="-6" Canvas.Top="74" Width="14" Height="30" RadiusX="7" RadiusY="7">
        <Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#E2CDA6" Offset="0"/><GradientStop Color="#FFF6E4" Offset="1"/></LinearGradientBrush></Rectangle.Fill>
        <Rectangle.RenderTransform><RotateTransform x:Name="ArmLRot" CenterX="7" CenterY="4"/></Rectangle.RenderTransform>
      </Rectangle>
      <Rectangle Canvas.Left="114" Canvas.Top="68" Width="13" Height="28" RadiusX="6.5" RadiusY="6.5">
        <Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#D9C298" Offset="0"/><GradientStop Color="#BFA474" Offset="1"/></LinearGradientBrush></Rectangle.Fill>
        <Rectangle.RenderTransform><RotateTransform x:Name="ArmRRot" CenterX="6.5" CenterY="4"/></Rectangle.RenderTransform>
      </Rectangle>

      <!-- chân + bóng tiếp đất -->
      <Ellipse Canvas.Left="26" Canvas.Top="134" Width="22" Height="7" Fill="#55000000"/>
      <Ellipse Canvas.Left="66" Canvas.Top="134" Width="22" Height="7" Fill="#55000000"/>
      <Rectangle Canvas.Left="28" Canvas.Top="120" Width="18" Height="18" RadiusX="6" RadiusY="6">
        <Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#F6EAD2" Offset="0"/><GradientStop Color="#CDB78E" Offset="1"/></LinearGradientBrush></Rectangle.Fill>
      </Rectangle>
      <Rectangle Canvas.Left="68" Canvas.Top="120" Width="18" Height="18" RadiusX="6" RadiusY="6">
        <Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#EFE1C6" Offset="0"/><GradientStop Color="#C4AC80" Offset="1"/></LinearGradientBrush></Rectangle.Fill>
      </Rectangle>

      <!-- khối đậu hũ: mặt trên (ánh lửa) · mặt bên (tối) · mặt trước (sáng góc trên trái) -->
      <!-- khối đậu hũ bo cạnh: lớp nền theo hình bao (bo góc) làm gờ cạnh; ba mặt lùi vào ~1.5 để lộ gờ, không chỗ nào hở -->
      <Path Data="M 8,119 L 8,45 Q 8,38 13.5,33.7 L 20.5,28.3 Q 26,24 33,24 L 111,24 Q 118,24 118,31 L 118,105 Q 118,112 112.5,116.3 L 105.5,121.7 Q 100,126 93,126 L 15,126 Q 8,126 8,119 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFF6E4" Offset="0"/><GradientStop Color="#EAD6B0" Offset="0.55"/><GradientStop Color="#BFA273" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Path Data="M 98.5,36.6 L 15,36.6 Q 10,36.6 13.8,33.6 L 20.8,28.2 Q 26,24.2 33,24.2 L 111,24.2 Q 116,24.2 112.4,27.2 Z">
        <Path.Fill><RadialGradientBrush Center="0.5,0.55" GradientOrigin="0.5,0.55" RadiusX="0.65" RadiusY="1"><GradientStop Color="#FFDCA6" Offset="0"/><GradientStop Color="#FDF0D6" Offset="0.7"/><GradientStop Color="#F8E8CB" Offset="1"/></RadialGradientBrush></Path.Fill>
      </Path>
      <Path Data="M 101.6,38.4 L 112.4,30.1 Q 117.8,26 117.8,32 L 117.8,105 Q 117.8,111 113,114.8 L 106.4,120 Q 101.6,123.7 101.6,118 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0.3"><GradientStop Color="#E4CEA5" Offset="0"/><GradientStop Color="#C7AC7E" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Line X1="117" Y1="30" X2="117" Y2="106" StrokeThickness="2"><Line.Stroke><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#CCFFA54A" Offset="0"/><GradientStop Color="#00FFA54A" Offset="1"/></LinearGradientBrush></Line.Stroke></Line>
      <Path Data="M 15,39.6 L 98.6,39.6 L 98.6,118.5 Q 98.6,124.6 92.5,124.6 L 16,124.6 Q 9.4,124.6 9.4,118 L 9.4,46 Q 9.4,39.6 15,39.6 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFFAEE" Offset="0"/><GradientStop Color="#F6E9CF" Offset="0.45"/><GradientStop Color="#E1CBA2" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Path IsHitTestVisible="False" Data="M 15,39.6 L 98.6,39.6 L 98.6,118.5 Q 98.6,124.6 92.5,124.6 L 16,124.6 Q 9.4,124.6 9.4,118 L 9.4,46 Q 9.4,39.6 15,39.6 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#70FFA64D" Offset="0"/><GradientStop Color="#00FFA64D" Offset="0.35"/><GradientStop Color="#00A07840" Offset="0.7"/><GradientStop Color="#40A07840" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Ellipse Canvas.Left="12" Canvas.Top="42" Width="40" Height="20" IsHitTestVisible="False">
        <Ellipse.Fill><RadialGradientBrush><GradientStop Color="#A0FFFFFF" Offset="0"/><GradientStop Color="#00FFFFFF" Offset="1"/></RadialGradientBrush></Ellipse.Fill>
      </Ellipse>
      <Path Data="M 15,38.3 L 99,38.3 L 111.5,28.6" Stroke="#C8FFFFFF" StrokeThickness="1.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
      <!-- lỗ đậu: viền sáng dưới + lõm tối -->
      <Ellipse Canvas.Left="16" Canvas.Top="105" Width="7" Height="6" Fill="#FFF8EA"/><Ellipse Canvas.Left="16" Canvas.Top="104" Width="7" Height="5.5" Fill="#D6BF94"/>
      <Ellipse Canvas.Left="86" Canvas.Top="99" Width="6" Height="5" Fill="#FBEFD8"/><Ellipse Canvas.Left="86" Canvas.Top="98" Width="6" Height="4.5" Fill="#CDB487"/>
      <Ellipse Canvas.Left="40" Canvas.Top="115" Width="5" Height="4.5" Fill="#F8EBD2"/><Ellipse Canvas.Left="40" Canvas.Top="114" Width="5" Height="4" Fill="#CCB285"/>
      <Ellipse Canvas.Left="78" Canvas.Top="113" Width="4" Height="4" Fill="#F5E6CA"/><Ellipse Canvas.Left="78" Canvas.Top="112" Width="4" Height="3.5" Fill="#C8AD7F"/>
      <Ellipse Canvas.Left="20" Canvas.Top="49" Width="5" Height="4" Fill="#E2CDA6"/>
      <Ellipse Canvas.Left="106" Canvas.Top="56" Width="4" Height="7" Fill="#B39769"/>
      <Ellipse Canvas.Left="110" Canvas.Top="96" Width="3" Height="6" Fill="#B39769"/>
      <!-- lửa nhỏ góc trái + huy hiệu lửa mặt bên -->
      <Path Data="M 6,50 C -2,40 2,30 6,22 C 7,30 12,32 13,38 C 15,44 11,52 6,50 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFE07A" Offset="0"/><GradientStop Color="#FF7A1F" Offset="1"/></LinearGradientBrush></Path.Fill>
        <Path.Effect><DropShadowEffect Color="#FF6A1F" BlurRadius="12" ShadowDepth="0" Opacity="0.9"/></Path.Effect>
      </Path>
      <Path Data="M 109,90 C 103,82 106,74 110,68 C 111,74 115,76 115,81 C 116,87 113,91 109,90 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFE07A" Offset="0"/><GradientStop Color="#FF6A1F" Offset="1"/></LinearGradientBrush></Path.Fill>
        <Path.Effect><DropShadowEffect Color="#FF6A1F" BlurRadius="10" ShadowDepth="0" Opacity="0.9"/></Path.Effect>
      </Path>
      <!-- ớt -->
      <Path Data="M 74,30 C 82,35 94,33 104,24 C 103,31 94,40 80,38 C 76,37 73,34 74,30 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF5A45" Offset="0"/><GradientStop Color="#B3160D" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Path Data="M 80,33 C 86,35 93,33 99,28" Stroke="#B0FFFFFF" StrokeThickness="1.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
      <Ellipse Canvas.Left="100" Canvas.Top="21" Width="7" Height="5" Fill="#3E9A2E"/>
      <Path Data="M 104,23 C 106,19 109,18 112,19" Stroke="#4CAF3A" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>

      <!-- mặt -->
      <Path Data="M 26,62 C 28,55 33,53 36,47 C 37,53 41,54 43,52 C 43,57 41,61 37,62 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFD060" Offset="0"/><GradientStop Color="#FF5A1F" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Path Data="M 84,62 C 82,55 77,53 74,47 C 73,53 69,54 67,52 C 67,57 69,61 73,62 Z">
        <Path.Fill><LinearGradientBrush StartPoint="0.5,1" EndPoint="0.5,0"><GradientStop Color="#FFD060" Offset="0"/><GradientStop Color="#FF5A1F" Offset="1"/></LinearGradientBrush></Path.Fill>
      </Path>
      <Canvas>
        <Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="Blink" CenterX="55" CenterY="73"/><TranslateTransform x:Name="Look"/></TransformGroup></Canvas.RenderTransform>
        <Canvas x:Name="EyeL">
          <Ellipse Canvas.Left="28" Canvas.Top="64" Width="16" Height="19"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.4,0.3"><GradientStop Color="#6B4630" Offset="0"/><GradientStop Color="#1A0D06" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
          <Ellipse Canvas.Left="31" Canvas.Top="67" Width="6" Height="6" Fill="White"/><Ellipse Canvas.Left="38" Canvas.Top="76" Width="3" Height="3" Fill="#CCFFFFFF"/>
        </Canvas>
        <Canvas x:Name="EyeR">
          <Ellipse Canvas.Left="66" Canvas.Top="64" Width="16" Height="19"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.4,0.3"><GradientStop Color="#6B4630" Offset="0"/><GradientStop Color="#1A0D06" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
          <Ellipse Canvas.Left="69" Canvas.Top="67" Width="6" Height="6" Fill="White"/><Ellipse Canvas.Left="76" Canvas.Top="76" Width="3" Height="3" Fill="#CCFFFFFF"/>
        </Canvas>
      </Canvas>
      <Path x:Name="ArcL" Data="M 28,76 Q 36,64 44,76" Stroke="#2A1A12" StrokeThickness="3.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
      <Path x:Name="ArcR" Data="M 66,76 Q 74,64 82,76" Stroke="#2A1A12" StrokeThickness="3.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
      <Path x:Name="LineL" Data="M 28,72 Q 36,79 44,72" Stroke="#2A1A12" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
      <Path x:Name="LineR" Data="M 66,72 Q 74,79 82,72" Stroke="#2A1A12" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
      <Ellipse Canvas.Left="13" Canvas.Top="83" Width="24" Height="13"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#B0FF8A96" Offset="0"/><GradientStop Color="#00FF8A96" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
      <Ellipse Canvas.Left="74" Canvas.Top="83" Width="24" Height="13"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#B0FF8A96" Offset="0"/><GradientStop Color="#00FF8A96" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
      <Path Data="M 19,91 l 2,-3.5 M 24,91 l 2,-3.5 M 29,91 l 2,-3.5 M 80,91 l 2,-3.5 M 85,91 l 2,-3.5 M 90,91 l 2,-3.5" Stroke="#D9707C" StrokeThickness="1.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
      <Canvas x:Name="MouthOpen">
        <Path Data="M 46,84 Q 55,101 64,84 Q 55,87 46,84 Z" Fill="#5B1717"/>
        <Ellipse Canvas.Left="51" Canvas.Top="90" Width="8" Height="5" Fill="#F27A8A"/>
      </Canvas>
      <Path x:Name="MouthSmile" Data="M 48,86 Q 55,92 62,86" Stroke="#4A1A12" StrokeThickness="2.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
      <Ellipse x:Name="MouthO" Canvas.Left="51" Canvas.Top="84" Width="8" Height="10" Fill="#5B1717" Visibility="Collapsed">
        <Ellipse.RenderTransform><ScaleTransform x:Name="MouthOS" CenterX="4" CenterY="5"/></Ellipse.RenderTransform>
      </Ellipse>
      <Path x:Name="MouthFlat" Data="M 50,88 Q 55,90 60,88" Stroke="#4A1A12" StrokeThickness="2.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
      </Canvas>
      <!-- ===== Bé 2: Ma Cọc Cằn — khối đậu hũ ma trắng xanh, vạt áo lượn sóng, hào quang, khoanh tay, 💢 ===== -->
      <Canvas x:Name="SkinGhost" Visibility="Collapsed">
        <Canvas><Canvas.RenderTransform><ScaleTransform x:Name="FlameG"/></Canvas.RenderTransform></Canvas>
        <!-- hào quang -->
        <Canvas>
          <Canvas.RenderTransform><TranslateTransform x:Name="HaloT"/></Canvas.RenderTransform>
          <Canvas.Effect><DropShadowEffect Color="#FFD34D" BlurRadius="18" ShadowDepth="0" Opacity="0.9"/></Canvas.Effect>
          <Ellipse Canvas.Left="22" Canvas.Top="-10" Width="84" Height="22" StrokeThickness="6">
            <Ellipse.Stroke><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFF3B0" Offset="0"/><GradientStop Color="#F5C542" Offset="0.5"/><GradientStop Color="#C8901E" Offset="1"/></LinearGradientBrush></Ellipse.Stroke>
          </Ellipse>
        </Canvas>
        <!-- khói bực bội -->
        <Canvas x:Name="Puff" Opacity="0">
          <Canvas.RenderTransform><TranslateTransform x:Name="PuffT"/></Canvas.RenderTransform>
          <Path Data="M -4,64 L 4,70 L 0,62 Z" Fill="#C9D3D7"/>
          <Ellipse Canvas.Left="-26" Canvas.Top="50" Width="16" Height="14" Fill="#C9D3D7"/>
          <Ellipse Canvas.Left="-18" Canvas.Top="44" Width="16" Height="16" Fill="#D7E0E3"/>
          <Ellipse Canvas.Left="-10" Canvas.Top="52" Width="14" Height="13" Fill="#C9D3D7"/>
        </Canvas>
        <!-- thân ma hình chuông: đỉnh tròn, nở dần, vạt lượn sóng; đổ bóng cầu (sáng trên-trái, tối dưới-phải), viền phát sáng -->
        <Canvas>
          <Canvas.Effect><DropShadowEffect Color="#8FE3EA" BlurRadius="24" ShadowDepth="0" Opacity="0.7"/></Canvas.Effect>
          <Path Stroke="#8DB6C0" StrokeThickness="1" Data="M 6,124 C 10,104 6,70 16,48 C 26,26 46,18 62,18 C 78,18 98,26 108,48 C 118,70 114,104 120,124 C 116,131 110,126 104,132 C 98,138 91,129 84,134 C 77,139 70,130 62,135 C 54,140 47,131 40,135 C 33,139 26,129 20,133 C 14,137 8,131 6,124 Z">
            <Path.Fill><RadialGradientBrush Center="0.38,0.28" GradientOrigin="0.32,0.2" RadiusX="0.85" RadiusY="0.95">
              <GradientStop Color="#FFFFFF" Offset="0"/><GradientStop Color="#EEF7F9" Offset="0.35"/><GradientStop Color="#C8DFE6" Offset="0.72"/><GradientStop Color="#93B6C0" Offset="1"/>
            </RadialGradientBrush></Path.Fill>
          </Path>
          <!-- bóng: tối dần về vạt áo + viền phải -->
          <Path IsHitTestVisible="False" Data="M 6,124 C 10,104 6,70 16,48 C 26,26 46,18 62,18 C 78,18 98,26 108,48 C 118,70 114,104 120,124 C 116,131 110,126 104,132 C 98,138 91,129 84,134 C 77,139 70,130 62,135 C 54,140 47,131 40,135 C 33,139 26,129 20,133 C 14,137 8,131 6,124 Z">
            <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0.25,1"><GradientStop Color="#00507A86" Offset="0.6"/><GradientStop Color="#50507A86" Offset="1"/></LinearGradientBrush></Path.Fill>
          </Path>
          <Path Data="M 104,52 C 112,70 112,96 114,116" Stroke="#60E8FBFD" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          <!-- nếp vạt áo -->
          <!-- khối thân: tối dần về phải + viền sáng xanh mép trái -->
          <Path IsHitTestVisible="False" Data="M 6,124 C 10,104 6,70 16,48 C 26,26 46,18 62,18 C 78,18 98,26 108,48 C 118,70 114,104 120,124 C 116,131 110,126 104,132 C 98,138 91,129 84,134 C 77,139 70,130 62,135 C 54,140 47,131 40,135 C 33,139 26,129 20,133 C 14,137 8,131 6,124 Z">
            <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#00507A86" Offset="0.5"/><GradientStop Color="#48507A86" Offset="1"/></LinearGradientBrush></Path.Fill>
          </Path>
          <Path Data="M 15,58 C 10,78 9,100 9,120" Stroke="#70E8FBFD" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          <!-- vạt áo bay: bóng mờ phía trên mép + nếp lõm tối + múi phồng sáng + viền mép sáng -->
          <Path IsHitTestVisible="False" Data="M 6,100 L 120,100 L 120,124 C 116,131 110,126 104,132 C 98,138 91,129 84,134 C 77,139 70,130 62,135 C 54,140 47,131 40,135 C 33,139 26,129 20,133 C 14,137 8,131 6,124 Z">
            <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#00507A86" Offset="0"/><GradientStop Color="#30507A86" Offset="0.6"/><GradientStop Color="#10507A86" Offset="1"/></LinearGradientBrush></Path.Fill>
          </Path>
          <Path IsHitTestVisible="False" Data="M 23,106 C 27,116 27,124 29,130 L 31,130 C 33,124 33,116 37,106 Z M 44,106 C 48,116 48,124 50,130 L 52,130 C 54,124 54,116 58,106 Z M 66,106 C 70,116 70,124 72,130 L 74,130 C 76,124 76,116 80,106 Z M 87,106 C 91,116 91,124 93,130 L 95,130 C 97,124 97,116 101,106 Z">
            <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#00557F8C" Offset="0"/><GradientStop Color="#55557F8C" Offset="1"/></LinearGradientBrush></Path.Fill>
            <Path.Effect><BlurEffect Radius="6"/></Path.Effect>
          </Path>
          <Path IsHitTestVisible="False" Data="M 14,110 C 16,120 16,128 18,133 L 22,133 C 24,128 24,120 26,110 Z M 34,110 C 36,120 36,128 38,133 L 42,133 C 44,128 44,120 46,110 Z M 56,110 C 58,120 58,128 60,133 L 64,133 C 66,128 66,120 68,110 Z M 78,110 C 80,120 80,128 82,133 L 86,133 C 88,128 88,120 90,110 Z M 98,110 C 100,120 100,128 102,133 L 106,133 C 108,128 108,120 110,110 Z">
            <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#00FFFFFF" Offset="0"/><GradientStop Color="#90FFFFFF" Offset="0.8"/><GradientStop Color="#30FFFFFF" Offset="1"/></LinearGradientBrush></Path.Fill>
            <Path.Effect><BlurEffect Radius="6"/></Path.Effect>
          </Path>
          <Path IsHitTestVisible="False" Data="M 120,124 C 116,131 110,126 104,132 C 98,138 91,129 84,134 C 77,139 70,130 62,135 C 54,140 47,131 40,135 C 33,139 26,129 20,133 C 14,137 8,131 6,124" Stroke="#B0FFFFFF" StrokeThickness="1.4" StrokeLineJoin="Round">
            <Path.RenderTransform><TranslateTransform Y="-1.6"/></Path.RenderTransform>
          </Path>
          <!-- bóng sáng đỉnh đầu -->
          <Ellipse Canvas.Left="22" Canvas.Top="28" Width="34" Height="18">
            <Ellipse.Fill><RadialGradientBrush><GradientStop Color="#E0FFFFFF" Offset="0"/><GradientStop Color="#00FFFFFF" Offset="1"/></RadialGradientBrush></Ellipse.Fill>
          </Ellipse>
          <Path Data="M 28,40 C 32,32 40,28 48,27" Stroke="#F5FFFFFF" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        </Canvas>
        <!-- mặt cau có -->
        <Path Data="M 25,57 L 44,64" Stroke="#33454B" StrokeThickness="3.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        <Path Data="M 85,57 L 66,64" Stroke="#33454B" StrokeThickness="3.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        <Canvas>
          <Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="BlinkG" CenterX="55" CenterY="73"/><TranslateTransform x:Name="LookG"/></TransformGroup></Canvas.RenderTransform>
          <Canvas x:Name="EyeLG">
            <Canvas Clip="M 26,72 Q 36.5,65.5 47,72 L 47,84 L 26,84 Z">
            <Ellipse Canvas.Left="27" Canvas.Top="66" Width="19" Height="15" Fill="White" Stroke="#33454B" StrokeThickness="1.6"/>
            <Ellipse Canvas.Left="32" Canvas.Top="69" Width="10" Height="11"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.4,0.3"><GradientStop Color="#4E6B73" Offset="0"/><GradientStop Color="#16252A" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
            <Ellipse Canvas.Left="34" Canvas.Top="71" Width="3.5" Height="3.5" Fill="White"/>
            </Canvas>
            <Path Data="M 26.5,72 Q 36.5,65.5 46.5,72" Stroke="#33454B" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          </Canvas>
          <Canvas x:Name="EyeRG">
            <Canvas Clip="M 63,72 Q 73.5,65.5 84,72 L 84,84 L 63,84 Z">
            <Ellipse Canvas.Left="64" Canvas.Top="66" Width="19" Height="15" Fill="White" Stroke="#33454B" StrokeThickness="1.6"/>
            <Ellipse Canvas.Left="68" Canvas.Top="69" Width="10" Height="11"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.4,0.3"><GradientStop Color="#4E6B73" Offset="0"/><GradientStop Color="#16252A" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
            <Ellipse Canvas.Left="70" Canvas.Top="71" Width="3.5" Height="3.5" Fill="White"/>
            </Canvas>
            <Path Data="M 63.5,72 Q 73.5,65.5 83.5,72" Stroke="#33454B" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          </Canvas>
        </Canvas>
        <Path x:Name="ArcLG" Data="M 28,76 Q 36,66 44,76" Stroke="#33454B" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Path x:Name="ArcRG" Data="M 66,76 Q 74,66 82,76" Stroke="#33454B" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Path x:Name="LineLG" Data="M 28,73 Q 36,77 44,73" Stroke="#33454B" StrokeThickness="2.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Path x:Name="LineRG" Data="M 66,73 Q 74,77 82,73" Stroke="#33454B" StrokeThickness="2.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Ellipse Canvas.Left="15" Canvas.Top="82" Width="22" Height="11"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#A0FF8A96" Offset="0"/><GradientStop Color="#00FF8A96" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
        <Ellipse Canvas.Left="73" Canvas.Top="82" Width="22" Height="11"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#A0FF8A96" Offset="0"/><GradientStop Color="#00FF8A96" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
        <Path x:Name="MouthOpenG" Data="M 48,92 Q 55,84 62,92" Stroke="#33454B" StrokeThickness="2.6" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        <Path x:Name="MouthSmileG" Data="M 49,89 Q 57,94 63,87" Stroke="#33454B" StrokeThickness="2.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Ellipse x:Name="MouthOG" Canvas.Left="51" Canvas.Top="85" Width="8" Height="10" Fill="#3A2C2C" Visibility="Collapsed">
          <Ellipse.RenderTransform><ScaleTransform x:Name="MouthOSG" CenterX="4" CenterY="5"/></Ellipse.RenderTransform>
        </Ellipse>
        <Path x:Name="MouthFlatG" Data="M 50,90 L 60,90" Stroke="#33454B" StrokeThickness="2.5" StrokeStartLineCap="Round" Visibility="Collapsed"/>
        <!-- 💢 -->
        <Canvas Canvas.Left="84" Canvas.Top="44">
          <Canvas.RenderTransform><ScaleTransform x:Name="AngerS" CenterX="6" CenterY="6"/></Canvas.RenderTransform>
          <Path Data="M 0,4.5 Q 4.5,4.5 4.5,0 M 7.5,0 Q 7.5,4.5 12,4.5 M 0,7.5 Q 4.5,7.5 4.5,12 M 7.5,12 Q 7.5,7.5 12,7.5" Stroke="#D63A3A" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        </Canvas>
        <!-- bé ma không có tay: giữ 2 phép xoay rỗng vì vòng hoạt hình dùng chung tên ArmLRot/ArmRRot -->
        <Canvas><Canvas.RenderTransform><TransformGroup><RotateTransform x:Name="ArmLRotG"/><RotateTransform x:Name="ArmRRotG"/></TransformGroup></Canvas.RenderTransform></Canvas>
      </Canvas>
      <!-- ===== Bé 3: Bubbly Axolotl — kỳ nhông hồng: mang san hô phất phơ, đuôi có màng, bong bóng (hậu tố A) ===== -->
      <Canvas x:Name="SkinAxo" Visibility="Collapsed">
        <Canvas><Canvas.RenderTransform><ScaleTransform x:Name="FlameA"/></Canvas.RenderTransform></Canvas>
        <Canvas x:Name="StarsA1"><Path Data="M 0,-6 Q 0.8,-0.8 5,0 Q 0.8,0.8 0,6 Q -0.8,0.8 -5,0 Q -0.8,-0.8 0,-6 Z" Fill="#FFE2A8"><Path.RenderTransform><TransformGroup><ScaleTransform ScaleX="1" ScaleY="1"/><TranslateTransform X="8" Y="6"/></TransformGroup></Path.RenderTransform></Path><Path Data="M 0,-6 Q 0.8,-0.8 5,0 Q 0.8,0.8 0,6 Q -0.8,0.8 -5,0 Q -0.8,-0.8 0,-6 Z" Fill="#FFE2A8"><Path.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.8" ScaleY="0.8"/><TranslateTransform X="134" Y="62"/></TransformGroup></Path.RenderTransform></Path></Canvas>
        <Canvas x:Name="StarsA2"><Path Data="M 0,-6 Q 0.8,-0.8 5,0 Q 0.8,0.8 0,6 Q -0.8,0.8 -5,0 Q -0.8,-0.8 0,-6 Z" Fill="#FFE2A8"><Path.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.9" ScaleY="0.9"/><TranslateTransform X="128" Y="4"/></TransformGroup></Path.RenderTransform></Path><Path Data="M 0,-6 Q 0.8,-0.8 5,0 Q 0.8,0.8 0,6 Q -0.8,0.8 -5,0 Q -0.8,-0.8 0,-6 Z" Fill="#FFE2A8"><Path.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.8" ScaleY="0.8"/><TranslateTransform X="-12" Y="88"/></TransformGroup></Path.RenderTransform></Path></Canvas>
        <Canvas>
          <Canvas.Effect><DropShadowEffect Color="#FF8F8F" BlurRadius="20" ShadowDepth="0" Opacity="0.55"/></Canvas.Effect>
          <!-- đuôi: màng trong + thịt đuôi -->
          <Canvas><Canvas.RenderTransform><RotateTransform x:Name="TailRot" CenterX="86" CenterY="128"/></Canvas.RenderTransform>
            <Path Data="M 84,136 C 98,139 110,133 117,124 C 122,117 124,109 132,104 C 138,100 138,92 131,90 C 122,88 116,93 111,99 C 106,102 102,104 92,108 Z" Fill="#90FFE6E8" Stroke="#D79AA2" StrokeThickness="1"/>
            <Path Data="M 104,126 L 112,125 M 110,119 L 119,117 M 115,111 L 124,108 M 119,104 L 128,99" Stroke="#80FFFFFF" StrokeThickness="1" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
            <Path Data="M 82,134 C 100,134 112,121 125,97 C 114,101 102,107 90,109 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0.6,1"><GradientStop Color="#FFDAD6" Offset="0"/><GradientStop Color="#E9A0A5" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
          </Canvas>
          <!-- mang -->
          <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="GillLS" CenterX="26" CenterY="58"/><RotateTransform x:Name="GillLRot" CenterX="26" CenterY="58"/></TransformGroup></Canvas.RenderTransform>
            <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.95" ScaleY="0.95"/><RotateTransform Angle="-114"/><TranslateTransform X="30" Y="41"/></TransformGroup></Canvas.RenderTransform>
              <Path Data="M 0,-3 L 1,-3.1 Q 3.9,-8.1 4.9,-5.6 Q 8.8,-10.3 9.7,-7.5 Q 13.6,-11.7 14.6,-8.4 Q 18.5,-12.1 19.4,-8.3 Q 23.4,-11.5 24.3,-7.2 Q 28.2,-9.9 29.1,-5.2 Q 33.1,-7.6 34,-2.6 Q 39,0 34,2.6 Q 33.1,7.6 29.1,5.2 Q 28.2,9.9 24.3,7.2 Q 23.4,11.5 19.4,8.3 Q 18.5,12.1 14.6,8.4 Q 13.6,11.7 9.7,7.5 Q 8.8,10.3 4.9,5.6 Q 3.9,8.1 0,3.1 Z" Stroke="#B9525A" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0.5" EndPoint="1,0.5"><GradientStop Color="#E0606A" Offset="0"/><GradientStop Color="#FF8F80" Offset="0.7"/><GradientStop Color="#FFB09C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
              <Path Data="M -6,-5.5 C 8,-5.5 18,-3.5 28,0 C 18,3.5 8,5.5 -6,5.5 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFE9E5" Offset="0"/><GradientStop Color="#F0A9AC" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            </Canvas>
            <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.95" ScaleY="0.95"/><RotateTransform Angle="-157"/><TranslateTransform X="20" Y="55"/></TransformGroup></Canvas.RenderTransform>
              <Path Data="M 0,-3 L 1,-3.1 Q 3.9,-8.1 4.9,-5.6 Q 8.8,-10.3 9.7,-7.5 Q 13.6,-11.7 14.6,-8.4 Q 18.5,-12.1 19.4,-8.3 Q 23.4,-11.5 24.3,-7.2 Q 28.2,-9.9 29.1,-5.2 Q 33.1,-7.6 34,-2.6 Q 39,0 34,2.6 Q 33.1,7.6 29.1,5.2 Q 28.2,9.9 24.3,7.2 Q 23.4,11.5 19.4,8.3 Q 18.5,12.1 14.6,8.4 Q 13.6,11.7 9.7,7.5 Q 8.8,10.3 4.9,5.6 Q 3.9,8.1 0,3.1 Z" Stroke="#B9525A" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0.5" EndPoint="1,0.5"><GradientStop Color="#E0606A" Offset="0"/><GradientStop Color="#FF8F80" Offset="0.7"/><GradientStop Color="#FFB09C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
              <Path Data="M -6,-5.5 C 8,-5.5 18,-3.5 28,0 C 18,3.5 8,5.5 -6,5.5 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFE9E5" Offset="0"/><GradientStop Color="#F0A9AC" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            </Canvas>
            <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.85" ScaleY="0.85"/><RotateTransform Angle="170"/><TranslateTransform X="20" Y="72"/></TransformGroup></Canvas.RenderTransform>
              <Path Data="M 0,-3 L 1,-3.1 Q 3.9,-8.1 4.9,-5.6 Q 8.8,-10.3 9.7,-7.5 Q 13.6,-11.7 14.6,-8.4 Q 18.5,-12.1 19.4,-8.3 Q 23.4,-11.5 24.3,-7.2 Q 28.2,-9.9 29.1,-5.2 Q 33.1,-7.6 34,-2.6 Q 39,0 34,2.6 Q 33.1,7.6 29.1,5.2 Q 28.2,9.9 24.3,7.2 Q 23.4,11.5 19.4,8.3 Q 18.5,12.1 14.6,8.4 Q 13.6,11.7 9.7,7.5 Q 8.8,10.3 4.9,5.6 Q 3.9,8.1 0,3.1 Z" Stroke="#B9525A" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0.5" EndPoint="1,0.5"><GradientStop Color="#E0606A" Offset="0"/><GradientStop Color="#FF8F80" Offset="0.7"/><GradientStop Color="#FFB09C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
              <Path Data="M -6,-5.5 C 8,-5.5 18,-3.5 28,0 C 18,3.5 8,5.5 -6,5.5 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFE9E5" Offset="0"/><GradientStop Color="#F0A9AC" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            </Canvas>
          </Canvas>
          <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="GillRS" CenterX="94" CenterY="58"/><RotateTransform x:Name="GillRRot" CenterX="94" CenterY="58"/></TransformGroup></Canvas.RenderTransform>
            <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.95" ScaleY="0.95"/><RotateTransform Angle="-66"/><TranslateTransform X="90" Y="41"/></TransformGroup></Canvas.RenderTransform>
              <Path Data="M 0,-3 L 1,-3.1 Q 3.9,-8.1 4.9,-5.6 Q 8.8,-10.3 9.7,-7.5 Q 13.6,-11.7 14.6,-8.4 Q 18.5,-12.1 19.4,-8.3 Q 23.4,-11.5 24.3,-7.2 Q 28.2,-9.9 29.1,-5.2 Q 33.1,-7.6 34,-2.6 Q 39,0 34,2.6 Q 33.1,7.6 29.1,5.2 Q 28.2,9.9 24.3,7.2 Q 23.4,11.5 19.4,8.3 Q 18.5,12.1 14.6,8.4 Q 13.6,11.7 9.7,7.5 Q 8.8,10.3 4.9,5.6 Q 3.9,8.1 0,3.1 Z" Stroke="#B9525A" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0.5" EndPoint="1,0.5"><GradientStop Color="#E0606A" Offset="0"/><GradientStop Color="#FF8F80" Offset="0.7"/><GradientStop Color="#FFB09C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
              <Path Data="M -6,-5.5 C 8,-5.5 18,-3.5 28,0 C 18,3.5 8,5.5 -6,5.5 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFE9E5" Offset="0"/><GradientStop Color="#F0A9AC" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            </Canvas>
            <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.95" ScaleY="0.95"/><RotateTransform Angle="-23"/><TranslateTransform X="100" Y="55"/></TransformGroup></Canvas.RenderTransform>
              <Path Data="M 0,-3 L 1,-3.1 Q 3.9,-8.1 4.9,-5.6 Q 8.8,-10.3 9.7,-7.5 Q 13.6,-11.7 14.6,-8.4 Q 18.5,-12.1 19.4,-8.3 Q 23.4,-11.5 24.3,-7.2 Q 28.2,-9.9 29.1,-5.2 Q 33.1,-7.6 34,-2.6 Q 39,0 34,2.6 Q 33.1,7.6 29.1,5.2 Q 28.2,9.9 24.3,7.2 Q 23.4,11.5 19.4,8.3 Q 18.5,12.1 14.6,8.4 Q 13.6,11.7 9.7,7.5 Q 8.8,10.3 4.9,5.6 Q 3.9,8.1 0,3.1 Z" Stroke="#B9525A" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0.5" EndPoint="1,0.5"><GradientStop Color="#E0606A" Offset="0"/><GradientStop Color="#FF8F80" Offset="0.7"/><GradientStop Color="#FFB09C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
              <Path Data="M -6,-5.5 C 8,-5.5 18,-3.5 28,0 C 18,3.5 8,5.5 -6,5.5 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFE9E5" Offset="0"/><GradientStop Color="#F0A9AC" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            </Canvas>
            <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.85" ScaleY="0.85"/><RotateTransform Angle="10"/><TranslateTransform X="100" Y="72"/></TransformGroup></Canvas.RenderTransform>
              <Path Data="M 0,-3 L 1,-3.1 Q 3.9,-8.1 4.9,-5.6 Q 8.8,-10.3 9.7,-7.5 Q 13.6,-11.7 14.6,-8.4 Q 18.5,-12.1 19.4,-8.3 Q 23.4,-11.5 24.3,-7.2 Q 28.2,-9.9 29.1,-5.2 Q 33.1,-7.6 34,-2.6 Q 39,0 34,2.6 Q 33.1,7.6 29.1,5.2 Q 28.2,9.9 24.3,7.2 Q 23.4,11.5 19.4,8.3 Q 18.5,12.1 14.6,8.4 Q 13.6,11.7 9.7,7.5 Q 8.8,10.3 4.9,5.6 Q 3.9,8.1 0,3.1 Z" Stroke="#B9525A" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0.5" EndPoint="1,0.5"><GradientStop Color="#E0606A" Offset="0"/><GradientStop Color="#FF8F80" Offset="0.7"/><GradientStop Color="#FFB09C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
              <Path Data="M -6,-5.5 C 8,-5.5 18,-3.5 28,0 C 18,3.5 8,5.5 -6,5.5 Z" Stroke="#C9737A" StrokeThickness="0.8"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFE9E5" Offset="0"/><GradientStop Color="#F0A9AC" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            </Canvas>
          </Canvas>
          <!-- thân + bụng sáng + bóng dưới cằm -->
          <Path Data="M 38,84 C 28,98 24,114 30,127 C 36,138 48,139 61,139 C 76,139 90,138 94,126 C 98,112 92,97 82,84 Z" Stroke="#B9696F" StrokeThickness="1.2"><Path.Fill><RadialGradientBrush Center="0.4,0.3" GradientOrigin="0.34,0.22" RadiusX="0.8" RadiusY="0.9"><GradientStop Color="#FFF7F4" Offset="0"/><GradientStop Color="#FFE0DE" Offset="0.45"/><GradientStop Color="#F6BDBF" Offset="0.8"/><GradientStop Color="#E39AA0" Offset="1"/></RadialGradientBrush></Path.Fill></Path>
          <Ellipse Canvas.Left="40" Canvas.Top="98" Width="42" Height="36"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#C0FFF6F0" Offset="0"/><GradientStop Color="#00FFF6F0" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
          <Ellipse Canvas.Left="35" Canvas.Top="86" Width="50" Height="17"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#90B9606A" Offset="0.3"/><GradientStop Color="#00B9606A" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
          <!-- bàn chân -->
          <Canvas><Canvas.RenderTransform><TransformGroup><RotateTransform Angle="-18"/><TranslateTransform X="20" Y="123"/></TransformGroup></Canvas.RenderTransform>
            <Path Data="M 0,6 Q 1,0 5,3 Q 8,-2 11,2 Q 15,-2 17,4 Q 21,3 20,9 C 21,17 17,22 10,22 C 3,22 -1,15 0,6 Z" Fill="#FFD6D3" Stroke="#B9696F" StrokeThickness="1.1"/><Ellipse Canvas.Left="4.5" Canvas.Top="8.5" Width="11" Height="10" Fill="#F2A7A9"/></Canvas>
          <Canvas><Canvas.RenderTransform><TransformGroup><RotateTransform Angle="8"/><TranslateTransform X="74" Y="118"/></TransformGroup></Canvas.RenderTransform>
            <Path Data="M 0,6 Q 1,0 5,3 Q 8,-2 11,2 Q 15,-2 17,4 Q 21,3 20,9 C 21,17 17,22 10,22 C 3,22 -1,15 0,6 Z" Fill="#FFD6D3" Stroke="#B9696F" StrokeThickness="1.1"/><Ellipse Canvas.Left="4.5" Canvas.Top="8.5" Width="11" Height="10" Fill="#F2A7A9"/></Canvas>
          <!-- đầu -->
          <Path Data="M 16,64 C 16,42 36,28 60,28 C 84,28 104,42 104,64 C 104,84 86,95 60,95 C 34,95 16,84 16,64 Z" Stroke="#B9696F" StrokeThickness="1.2"><Path.Fill><RadialGradientBrush Center="0.4,0.3" GradientOrigin="0.34,0.22" RadiusX="0.8" RadiusY="0.9"><GradientStop Color="#FFF7F4" Offset="0"/><GradientStop Color="#FFE0DE" Offset="0.45"/><GradientStop Color="#F6BDBF" Offset="0.8"/><GradientStop Color="#E39AA0" Offset="1"/></RadialGradientBrush></Path.Fill></Path>
          <Path Data="M 33,41 Q 38,35.5 46,34" Stroke="#F5FFFFFF" StrokeThickness="4.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          <Ellipse Canvas.Left="26.5" Canvas.Top="44" Width="4" Height="4" Fill="#E6FFFFFF"/>
          <Path Data="M 72,37 h 0.1 M 79,40 h 0.1 M 76,45 h 0.1 M 86,45 h 0.1 M 82,50 h 0.1" Stroke="#66E58B90" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          <Path Data="M 90,52 C 97,60 98,72 91,80" Stroke="#55FFFFFF" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        </Canvas>
        <!-- mặt -->
        <Ellipse Canvas.Left="19" Canvas.Top="68" Width="22" Height="13"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#C0FF8A86" Offset="0"/><GradientStop Color="#00FF8A86" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
        <Ellipse Canvas.Left="79" Canvas.Top="68" Width="22" Height="13"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#C0FF8A86" Offset="0"/><GradientStop Color="#00FF8A86" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
        <Path Data="M 26,76 l 2,-3.5 M 30,76 l 2,-3.5 M 34,76 l 2,-3.5 M 86,76 l 2,-3.5 M 90,76 l 2,-3.5 M 94,76 l 2,-3.5" Stroke="#E0727A" StrokeThickness="1.1" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        <Path Data="M 56.5,68 h 0.1 M 63.5,68 h 0.1" Stroke="#C9737A" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        <Canvas>
          <Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="BlinkA" CenterX="60" CenterY="62.5"/><TranslateTransform x:Name="LookA"/></TransformGroup></Canvas.RenderTransform>
          <Canvas x:Name="EyeLA"><Ellipse Canvas.Left="32" Canvas.Top="55" Width="13" Height="15"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.45,0.75"><GradientStop Color="#7A4A40" Offset="0"/><GradientStop Color="#1E0D0B" Offset="0.8"/></RadialGradientBrush></Ellipse.Fill></Ellipse><Ellipse Canvas.Left="34.2" Canvas.Top="57" Width="5" Height="5" Fill="White"/><Ellipse Canvas.Left="40" Canvas.Top="64.5" Width="2.4" Height="2.4" Fill="#D9FFFFFF"/></Canvas>
          <Canvas x:Name="EyeRA"><Ellipse Canvas.Left="75" Canvas.Top="55" Width="13" Height="15"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.45,0.75"><GradientStop Color="#7A4A40" Offset="0"/><GradientStop Color="#1E0D0B" Offset="0.8"/></RadialGradientBrush></Ellipse.Fill></Ellipse><Ellipse Canvas.Left="77.2" Canvas.Top="57" Width="5" Height="5" Fill="White"/><Ellipse Canvas.Left="83" Canvas.Top="64.5" Width="2.4" Height="2.4" Fill="#D9FFFFFF"/></Canvas>
        </Canvas>
        <Path x:Name="ArcLA" Data="M 31,66 Q 38.5,56 46,66" Stroke="#3A1B18" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Path x:Name="ArcRA" Data="M 74,66 Q 81.5,56 89,66" Stroke="#3A1B18" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Path x:Name="LineLA" Data="M 31,62 Q 38.5,68.5 46,62" Stroke="#3A1B18" StrokeThickness="2.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Path x:Name="LineRA" Data="M 74,62 Q 81.5,68.5 89,62" Stroke="#3A1B18" StrokeThickness="2.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Canvas x:Name="MouthOpenA">
          <Path Data="M 50,75 Q 60,71 70,75 Q 68,87 60,87 Q 52,87 50,75 Z" Fill="#8A2F36"/>
          <Path Data="M 53.5,83 Q 60,78 66.5,83 Q 64,87 60,87 Q 56,87 53.5,83 Z" Fill="#F28F8C"/>
          <Path Data="M 46,72.5 Q 48,76.5 52,75 Q 60,71.5 68,75 Q 72,76.5 74,72.5" Stroke="#8F4046" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
        </Canvas>
        <Path x:Name="MouthSmileA" Data="M 48,73.5 Q 54,81 60,75.5 Q 66,81 72,73.5" Stroke="#8F4046" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <Ellipse x:Name="MouthOA" Canvas.Left="56" Canvas.Top="73" Width="8" Height="10" Fill="#8A2F36" Visibility="Collapsed"><Ellipse.RenderTransform><ScaleTransform x:Name="MouthOSA" CenterX="4" CenterY="5"/></Ellipse.RenderTransform></Ellipse>
        <Path x:Name="MouthFlatA" Data="M 54,77 Q 60,79.5 66,77" Stroke="#8F4046" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
        <!-- tay nhỏ: buông trên bụng, xoay quanh vai -->
        <Path Canvas.Left="28" Canvas.Top="95" Data="M 0.5,4 C 0.5,-2 12.5,-2 12.5,4 L 12,17 Q 13,22 10,21.5 Q 9,25.5 6.5,22.5 Q 4,25.5 3,21.5 Q 0,22 1,17 Z" Stroke="#B9696F" StrokeThickness="1.1"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFF0ED" Offset="0"/><GradientStop Color="#F3B3B5" Offset="1"/></LinearGradientBrush></Path.Fill>
          <Path.RenderTransform><TransformGroup><RotateTransform Angle="-24" CenterX="6.5" CenterY="4"/><RotateTransform x:Name="ArmLRotA" CenterX="6.5" CenterY="4"/></TransformGroup></Path.RenderTransform></Path>
        <Path Canvas.Left="80" Canvas.Top="95" Data="M 0.5,4 C 0.5,-2 12.5,-2 12.5,4 L 12,17 Q 13,22 10,21.5 Q 9,25.5 6.5,22.5 Q 4,25.5 3,21.5 Q 0,22 1,17 Z" Stroke="#B9696F" StrokeThickness="1.1"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFE7E4" Offset="0"/><GradientStop Color="#EBA5A9" Offset="1"/></LinearGradientBrush></Path.Fill>
          <Path.RenderTransform><TransformGroup><RotateTransform Angle="24" CenterX="6.5" CenterY="4"/><RotateTransform x:Name="ArmRRotA" CenterX="6.5" CenterY="4"/></TransformGroup></Path.RenderTransform></Path>
        <!-- bong bóng thổi từ miệng (trò "bubble") -->
        <Canvas x:Name="Bub" Opacity="0"><Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="BubS"/><TranslateTransform x:Name="BubT"/></TransformGroup></Canvas.RenderTransform>
          <Ellipse Canvas.Left="-16" Canvas.Top="-16" Width="32" Height="32" Stroke="#C8E6FAFF" StrokeThickness="1.6"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#10BFEFFF" Offset="0.5"/><GradientStop Color="#80BFEFFF" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
          <Path Data="M -10,-5 Q -8,-10 -3,-11" Stroke="#F0FFFFFF" StrokeThickness="2.6" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas>
      </Canvas>
      <!--WUKONG-->
      <TextBlock x:Name="Fx" Canvas.Left="112" Canvas.Top="-24" FontSize="18" FontWeight="Bold" Foreground="#F2D896" Visibility="Collapsed">
        <TextBlock.Effect><DropShadowEffect Color="#ECC86E" BlurRadius="10" ShadowDepth="0" Opacity="0.9"/></TextBlock.Effect>
      </TextBlock>
    </Canvas>
    <Ellipse x:Name="E1" Width="4" Height="4" Fill="#FFB347" IsHitTestVisible="False"/>
    <Ellipse x:Name="E2" Width="3" Height="3" Fill="#FF8A2E" IsHitTestVisible="False"/>
    <Ellipse x:Name="E3" Width="3" Height="3" Fill="#FFD27A" IsHitTestVisible="False"/>
    <Ellipse x:Name="E4" Width="2.5" Height="2.5" Fill="#FFB347" IsHitTestVisible="False"/>
    <Ellipse x:Name="E5" Width="3.5" Height="3.5" Fill="#FF7A1F" IsHitTestVisible="False"/>
    </Canvas>

    <!-- Các khối có chữ: lớp nền phát sáng (Effect) tách riêng khỏi lớp chữ.
         Effect vẽ cả khối thành bitmap rồi mới thu nhỏ → chữ bị mờ khi pet ở cỡ 50/75%. -->
    <!-- bảng bé giơ lên đầu: thông báo / hẹn giờ đang chạy -->
    <Grid x:Name="Board" Canvas.Left="30" Canvas.Top="20" Width="200" Visibility="Collapsed">
      <Border CornerRadius="18" BorderThickness="1.2" Background="{StaticResource SolidGlass}" BorderBrush="{StaticResource NeonEdge}">
        <Border.Effect><DropShadowEffect x:Name="BoardGlow" Color="#ECC86E" BlurRadius="22" ShadowDepth="0" Opacity="0.85"/></Border.Effect>
      </Border>
      <!-- thời gian còn lại: vùng sáng vàng hạ dần (như ô task Lịch Hmm), mép trên là vạch "bây giờ" lượn sóng nhẹ — vẽ lại mỗi khung hình -->
      <Canvas x:Name="BoardFillV" Margin="1.2" Visibility="Collapsed" IsHitTestVisible="False">
        <Path x:Name="FillPath">
          <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
            <GradientStop Color="#C48A6420" Offset="0"/><GradientStop Color="#9A6E5428" Offset="0.5"/><GradientStop Color="#70342E20" Offset="1"/>
          </LinearGradientBrush></Path.Fill>
        </Path>
        <Path x:Name="WavePath" Stroke="#4D9BFF" StrokeThickness="1.8" StrokeLineJoin="Round"/>
      </Canvas>
      <!-- thuyền nhỏ nổi trên vạch sóng, gốc toạ độ = điểm chạm nước; nằm ngoài lớp cắt góc nên lúc còn đầy giờ thuyền nhô lên khỏi bảng -->
      <Canvas x:Name="Boat" Margin="1.2" Visibility="Collapsed" IsHitTestVisible="False">
        <Canvas>
          <Canvas.RenderTransform><TransformGroup><RotateTransform x:Name="BoatR"/><TranslateTransform x:Name="BoatT"/></TransformGroup></Canvas.RenderTransform>
          <Canvas x:Name="BoatHull"/>
        </Canvas>
      </Canvas>
      <StackPanel Margin="15,11,15,13">
        <DockPanel x:Name="BoardHead">
          <TextBlock x:Name="BoardCount" DockPanel.Dock="Right" Margin="5,0,0,0" Foreground="#979C8E" FontSize="11" VerticalAlignment="Center"/>
          <Ellipse x:Name="BoardDot" Width="8" Height="8" Fill="#50DC96" Margin="0,0,7,0" VerticalAlignment="Center"/>
          <!-- đồng hồ cát: cát trên vơi / dưới đầy theo thời gian đã qua -->
          <Canvas x:Name="Hourglass" Width="12" Height="16" Margin="0,0,7,0" VerticalAlignment="Center" Visibility="Collapsed">
            <Path Data="M 3,3.5 L 9,3.5 L 6,7.6 Z" Fill="#F2D896"><Path.RenderTransform><ScaleTransform x:Name="SandTop" CenterY="7.6"/></Path.RenderTransform></Path>
            <Path Data="M 6,9.5 L 9.2,13.8 L 2.8,13.8 Z" Fill="#F2D896"><Path.RenderTransform><ScaleTransform x:Name="SandBot" CenterY="13.8"/></Path.RenderTransform></Path>
            <Path Data="M 0.5,0.75 H 11.5 M 0.5,15.25 H 11.5 M 2,0.75 C 2,5 6,6.5 6,8 C 6,9.5 2,11 2,15.25 M 10,0.75 C 10,5 6,6.5 6,8 C 6,9.5 10,11 10,15.25"
                  Stroke="#DCB862" StrokeThickness="1.4" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
          </Canvas>
          <TextBlock x:Name="BoardTitle" Foreground="#DCB862" FontSize="11" FontWeight="Bold" TextTrimming="CharacterEllipsis"/>
        </DockPanel>
        <!-- đồng hồ lật: ô đen chữ trắng, dựng bằng Set-Flip -->
        <StackPanel x:Name="FlipClock" Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,6,0,6"/>
        <TextBlock x:Name="BoardBarText" Foreground="#E8DCC0" FontSize="12.5" FontWeight="SemiBold" Margin="0,0,0,4" Visibility="Collapsed"/>
        <!-- tên task / ghi chú: vệt highlight bút dạ (lớp chữ trong suốt có gạch dày) nằm DƯỚI lớp chữ thật, tự xuống dòng theo chữ -->
        <Grid x:Name="MsgBox" Margin="0,4,0,0">
          <TextBlock x:Name="BoardMsgHL" Text="{Binding Text, ElementName=BoardMsg}" Foreground="Transparent" FontSize="14" FontWeight="SemiBold" TextWrapping="Wrap" Visibility="Collapsed">
            <TextBlock.TextDecorations>
              <TextDecoration Location="Baseline" PenOffset="-0.18" PenOffsetUnit="FontRenderingEmSize" PenThicknessUnit="FontRenderingEmSize">
                <TextDecoration.Pen><Pen Thickness="0.48" Brush="#B3FFC83D"/></TextDecoration.Pen>
              </TextDecoration>
            </TextBlock.TextDecorations>
          </TextBlock>
          <TextBlock x:Name="BoardMsg" Foreground="#F3EEE2" FontSize="14" FontWeight="SemiBold" TextWrapping="Wrap"/>
        </Grid>
        <StackPanel x:Name="BoardBtns" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,10,0,0">
          <Button x:Name="BtnSnooze" Content="Snooze 5'" Margin="0,0,6,0"/>
          <Button x:Name="BtnOk" Content="OK" Style="{StaticResource Primary}" MinWidth="56"/>
        </StackPanel>
      </StackPanel>
      <!-- cột nút nhỏ sát cạnh phải: thu nhỏ ở trên, dưới là mở Hmm (task) hoặc huỷ (hẹn giờ) -->
      <StackPanel HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,7,6,0">
        <Button x:Name="BtnMin" Width="18" Height="18" Padding="0" Margin="0,0,0,4" ToolTip="Minimize" Visibility="Collapsed">
          <TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE921;" FontSize="8"/>
        </Button>
        <Button x:Name="BtnHmm" Width="18" Height="18" Padding="0" ToolTip="Open Hmm-management">
          <TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE8A7;" FontSize="9"/>
        </Button>
        <Button x:Name="BtnX" Width="18" Height="18" Padding="0" ToolTip="Cancel timer" Visibility="Collapsed">
          <TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE711;" FontSize="8"/>
        </Button>
      </StackPanel>
      <!-- nhiều việc cùng lúc: tam giác mờ sát hai cạnh để chuyển -->
      <Grid x:Name="NavPrev" Width="18" Height="36" Margin="0,24,0,0" HorizontalAlignment="Left" VerticalAlignment="Center" Background="Transparent" Cursor="Hand" Opacity="0.45" Visibility="Collapsed">
        <Path Data="M 8,0 L 0,7 L 8,14 Z" Fill="White" Stroke="#80000000" StrokeThickness="0.8" StrokeLineJoin="Round" HorizontalAlignment="Center" VerticalAlignment="Center"/></Grid>
      <Grid x:Name="NavNext" Width="18" Height="36" Margin="0,24,0,0" HorizontalAlignment="Right" VerticalAlignment="Center" Background="Transparent" Cursor="Hand" Opacity="0.45" Visibility="Collapsed">
        <Path Data="M 0,0 L 8,7 L 0,14 Z" Fill="White" Stroke="#80000000" StrokeThickness="0.8" StrokeLineJoin="Round" HorizontalAlignment="Center" VerticalAlignment="Center"/></Grid>
    </Grid>

    <!-- chân: nút tròn (chức năng chọn trong bảng tùy chọn) + đồng hồ -->
    <StackPanel Canvas.Left="0" Canvas.Top="298" Width="260">
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
        <Grid x:Name="Chip" Width="26" Height="26" Margin="0,0,5,0" Cursor="Hand">
          <Border CornerRadius="13" BorderThickness="1" Background="{StaticResource SolidGlass}" BorderBrush="{StaticResource NeonEdge}">
            <Border.Effect><DropShadowEffect Color="#50DC96" BlurRadius="10" ShadowDepth="0" Opacity="0.6"/></Border.Effect>
          </Border>
          <Border x:Name="ChipIcon"/>
        </Grid>
        <Border Height="26" CornerRadius="13" Padding="11,0" BorderThickness="1" Background="{StaticResource SolidGlass}" BorderBrush="{StaticResource NeonEdge}">
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
            <TextBlock x:Name="ClockTime" Foreground="#F2D896" FontSize="12.5" FontWeight="SemiBold"/>
            <Grid Width="20" Height="20" Margin="8,0,0,0">
              <Ellipse Stroke="#DCB862" StrokeThickness="1.2" Fill="#2EDCB862"/>
              <TextBlock x:Name="DateNum" Foreground="#F2D896" FontSize="10.5" FontWeight="Bold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Grid>
            <Rectangle Width="1" Height="12" Fill="#66DCB862" Margin="6,0,0,0" VerticalAlignment="Center"/>
            <TextBlock x:Name="ClockDate" Foreground="#C9C4B4" FontSize="11" FontWeight="SemiBold" Margin="6,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
        </Border>
      </StackPanel>
    </StackPanel>
    <!-- bảng hẹn giờ / task thu nhỏ: viên trên đầu bé, bấm để mở lại. Vùng màu còn lại co về bên trái, mép phải lượn sóng.
         Chữ vẽ 2 lớp trùng nhau: trắng ở dưới, đen ở trên và cắt đúng theo vùng màu → luôn đọc được khi mép sóng đi ngang chữ -->
    <Grid x:Name="MiniPill" Canvas.Left="70" Canvas.Top="88" Width="120" Height="30" Cursor="Hand" Visibility="Collapsed">
      <Border CornerRadius="15" Background="{StaticResource SolidGlass}">
        <Border.Effect><DropShadowEffect x:Name="MiniGlow" Color="#2F9BFF" BlurRadius="14" ShadowDepth="0" Opacity="0.85"/></Border.Effect>
      </Border>
        <Grid >
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center">
            <Viewbox Width="9" Height="12" Margin="0,0,7,0"><Path Data="M 0.5,0.75 H 11.5 M 0.5,15.25 H 11.5 M 2,0.75 C 2,5 6,6.5 6,8 C 6,9.5 2,11 2,15.25 M 10,0.75 C 10,5 6,6.5 6,8 C 6,9.5 10,11 10,15.25" Stroke="#FFFFFF" StrokeThickness="1.9"/></Viewbox>
            <TextBlock x:Name="MiniText" Foreground="#FFFFFF" FontSize="15" FontWeight="Bold" FontFamily="Segoe UI Variable Display, Segoe UI" Typography.NumeralAlignment="Tabular"/>
          </StackPanel>
        </Grid>
      <Canvas x:Name="MiniFillV" IsHitTestVisible="False"><Path x:Name="MiniFill"/><Path x:Name="MiniWave" StrokeThickness="1.8" StrokeLineJoin="Round"/></Canvas>
        <Grid x:Name="MiniDark" IsHitTestVisible="False">
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" VerticalAlignment="Center">
            <Viewbox Width="9" Height="12" Margin="0,0,7,0"><Path Data="M 0.5,0.75 H 11.5 M 0.5,15.25 H 11.5 M 2,0.75 C 2,5 6,6.5 6,8 C 6,9.5 2,11 2,15.25 M 10,0.75 C 10,5 6,6.5 6,8 C 6,9.5 10,11 10,15.25" Stroke="#141414" StrokeThickness="1.9"/></Viewbox>
            <TextBlock Text="{Binding Text, ElementName=MiniText}" Foreground="#141414" FontSize="15" FontWeight="Bold" FontFamily="Segoe UI Variable Display, Segoe UI" Typography.NumeralAlignment="Tabular"/>
          </StackPanel>
        </Grid>
      <Border CornerRadius="15" BorderThickness="1" BorderBrush="{StaticResource NeonEdge}" IsHitTestVisible="False"/>
      <!-- tàu lướt trên nóc viên, ngay mép thời gian còn lại -->
      <Canvas IsHitTestVisible="False"><Canvas x:Name="MiniBoat"><Canvas.RenderTransform><TransformGroup><RotateTransform x:Name="MiniBoatR"/><TranslateTransform x:Name="MiniBoatT"/></TransformGroup></Canvas.RenderTransform></Canvas></Canvas>
    </Grid>
    <Grid x:Name="Bubble" Canvas.Left="30" Canvas.Top="0" MaxWidth="200" Visibility="Hidden">
      <Border CornerRadius="16" BorderThickness="1" Background="{StaticResource SolidGlass}" BorderBrush="{StaticResource NeonEdge}">
        <Border.Effect><DropShadowEffect Color="#50DC96" BlurRadius="14" ShadowDepth="0" Opacity="0.5"/></Border.Effect>
      </Border>
      <TextBlock x:Name="Say" TextWrapping="Wrap" FontSize="12.5" Foreground="#F3EEE2" Margin="12,8"/>
    </Grid>
  </Canvas>
</Window>
'@
$w = [Windows.Markup.XamlReader]::Parse($petXaml.Replace('<!--WUKONG-->', $wukongXaml + $heroXaml).Replace('NS', $ns).Replace('STYLES', $styles))
foreach ($n in 'Ground', 'Squash', 'Tilt', 'Bob', 'Flame', 'ArmLRot', 'ArmRRot', 'Blink', 'Look', 'EyeL', 'EyeR', 'ArcL', 'ArcR', 'LineL', 'LineR',
  'MouthOpen', 'MouthSmile', 'MouthO', 'MouthOS', 'MouthFlat', 'Fx', 'Board', 'BoardGlow', 'BoardDot', 'BoardTitle', 'BoardCount', 'BoardMsg', 'BoardMsgHL',
  'BtnSnooze', 'BtnOk', 'BtnX', 'BtnMin', 'NavPrev', 'NavNext', 'MiniPill', 'MiniText', 'MiniGlow', 'MiniFillV', 'MiniFill', 'MiniWave', 'MiniDark', 'Chip', 'ChipIcon', 'Bubble', 'Say', 'ClockTime', 'ClockDate', 'Hourglass', 'SandTop', 'SandBot', 'BoardFillV', 'FillPath', 'WavePath', 'Boat', 'BoatR', 'BoatT', 'BoatHull', 'MiniBoat', 'MiniBoatR', 'MiniBoatT', 'BoxS', 'BoxT', 'DateNum', 'BoardHead', 'MsgBox', 'FlipClock', 'BoardBarText', 'BtnHmm', 'BoardBtns') { Set-Variable $n $w.FindName($n) }
$PetX = 65; $PetY = 150
# ---------- chọn bé: các tên dùng trong vòng hoạt hình trỏ sang bộ hình đang chọn (xem Part trong $skins) ----------
$skinParts = 'Flame', 'ArmLRot', 'ArmRRot', 'Blink', 'Look', 'EyeL', 'EyeR', 'ArcL', 'ArcR', 'LineL', 'LineR', 'MouthOpen', 'MouthSmile', 'MouthO', 'MouthOS', 'MouthFlat'
foreach ($n in 'SkinTofu', 'SkinGhost', 'SkinAxo', 'SkinWukong', 'StaffRot', 'StaffBack', 'StaffFront', 'StaffSpin', 'CapeSk', 'TailRotW', 'CloudW', 'PuffsW', 'StarsW1', 'StarsW2', 'HaloT', 'AngerS', 'Puff', 'PuffT', 'GillLRot', 'GillRRot', 'GillLS', 'GillRS', 'TailRot', 'StarsA1', 'StarsA2', 'Bub', 'BubS', 'BubT', 'BalloonP') { Set-Variable $n $w.FindName($n) }
$embers = @(@($w.FindName('E1'), 30, 0), @($w.FindName('E2'), 50, 8), @($w.FindName('E3'), 64, 16), @($w.FindName('E4'), 80, 24), @($w.FindName('E5'), 94, 32))
$embers = @(foreach ($e in $embers) { ,($e + $e[0].Fill + $e[0].Width) })   # [3] màu gốc, [4] cỡ gốc
$rnd = [Random]::new()
$lines = @(
  'Hot tofu coming through. Back to work!'
  'Remember to Ctrl+S your project!'
  'Have a sip of water to cool down.'
  'Rest your eyes for 20 seconds. Look far away.'
  'Is the render done yet?'
  'Fire it up! Almost there!'
  'Sit up straight!'
  'I''m tofu, but I''m not soft!'
)
$linesGhost = @(
  'Hmph. Stop staring and get to work.'
  'Forgot to Ctrl+S again? Hmm.'
  'Drink some water. Not that I care.'
  'Rest your eyes for 20 seconds. That''s an order.'
  'This render is so slow... annoying.'
  'I''m not angry. Just a little annoyed.'
  'Sit up straight. You''re tiring me out.'
  'Don''t poke me... unless it''s important.'
)
$linesAxo = @(
  'Blub blub! Let''s make something cute.'
  'Did you hit Ctrl+S? Pretty please?'
  'Water break! I live in water, trust me.'
  'Blink blink. Rest your eyes for 20 seconds.'
  'Rendering... I''ll blow bubbles while we wait.'
  'You''re doing swimmingly!'
  'Wiggle your shoulders like my gills!'
  'I can regrow limbs. You can finish this edit.'
)
$linesWukong = @(
  '72 transformations, and none of them saves your file. Ctrl+S!'
  'Even I rest on my cloud. Take 20 seconds.'
  'This render? I could ride to the West and back.'
  'Water! A thirsty hero wins nothing.'
  'Straight back, like my golden staff!'
  'That deadline is just a small demon.'
  'One somersault, one more shot done!'
  'My eyes see everything. Including that typo.'
)
# Mỗi bé một dòng cấu hình; Part = hậu tố tên bộ phận trong XAML; ArmK: hệ số góc tay; Ember: màu hạt bay ($null = màu lửa gốc)
$brush = { param($a, $b) [Windows.Media.RadialGradientBrush]::new((To-Color $a), (To-Color $b)) }
$skins = [ordered]@{
  tofu  = @{ Name = 'Flame Tofu'; Part = ''; Canvas = $SkinTofu; Ground = $Ground.Fill; ArmK = 1.0; Ember = $null; Lines = $lines; Persona = ''
    Hello = 'Flame Tofu reporting! Click me for shortcuts, right-click for options.'
    Acts = 'hop', 'wave', 'look', 'dance', 'wink', 'surprise', 'yawn', 'spin', 'sneeze', 'stretch' }
  ghost = @{ Name = 'Grumpy Ghost'; Part = 'G'; Canvas = $SkinGhost; Ground = (& $brush '#7016262B' '#00162626'); ArmK = 1.0; Ember = '#BDF2F6'; Lines = $linesGhost
    Persona = 'Talk a bit grumpy and curt, grumble briefly, but still help thoroughly and accurately.'
    Hello = 'Hmph, Grumpy Ghost here. Click for shortcuts, right-click for options.'
    Acts = 'huff', 'glare', 'turnaway', 'sigh', 'tsun', 'float', 'look', 'wink', 'spin', 'surprise' }
  axo   = @{ Name = 'Bubbly Axolotl'; Part = 'A'; Canvas = $SkinAxo; Ground = (& $brush '#80E58B90' '#00E58B90'); ArmK = 0.85; Ember = '#66D5F3FF'; Lines = $linesAxo
    Persona = 'Be cheerful, sweet and playful, with an occasional "blub", but keep answers accurate and to the point.'
    Hello = 'Blub! Bubbly Axolotl here. Click me for shortcuts, right-click for options.'
    Acts = 'bubble', 'swim', 'flutter', 'bubble', 'swim', 'hop', 'wave', 'look', 'dance', 'wink', 'yawn', 'stretch' }
  wukong = @{ Name = 'Wukong'; Part = 'W'; Canvas = $SkinWukong; Ground = (& $brush '#66FFC24A' '#00FFC24A'); ArmK = 1.0; Ember = '#FFE27A'; Lines = $linesWukong; Rest = 58, -146
    Persona = 'You are the Monkey King: bold, witty and a little boastful, call yourself "Old Sun" now and then, but keep answers accurate and to the point.'
    Hello = 'The Monkey King has arrived! Click me for shortcuts, right-click for options.'
    Acts = 'staff', 'cloudride', 'scout', 'staff', 'cloudride', 'hop', 'look', 'dance', 'wink', 'spin', 'stretch' }
}
foreach ($id in $heroes.Keys) {   # các bé trong heroes.ps1: đổi tên bộ phận thành phần tử thật
  $o = $heroes[$id]; $o.Canvas = $w.FindName($o.Skin); $o.Ground = & $brush ('#66' + $o.Glow.Substring(1)) ('#00' + $o.Glow.Substring(1)); $o.ArmK = 1.0; $o.Rest = $o.Base, -$o.Base; $o.ArmZ = $w.FindName("ArmLZ$($o.Part)"), $w.FindName("ArmRZ$($o.Part)")
  $o.Pocket = foreach ($sd in 'L', 'R') { $pk = $w.FindName("Pocket$sd$($o.Part)"); if ($pk) { , @($pk, $w.FindName("Arm${sd}C$($o.Part)"), $w.FindName("Arm${sd}Rot$($o.Part)")) } }   # tay đút túi
  foreach ($m in $o.Moves) { $m[0] = $w.FindName($m[0]) }
  if ($o.Show) { foreach ($a in @($o.Show.Keys)) { $o.Show[$a] = $w.FindName($o.Show[$a]) } }
  if ($null -ne $o.Aura) { $o.AuraC = $w.FindName('Aura' + $o.Part); $o.AuraS = $w.FindName('AuraS' + $o.Part) }
  $skins[$id] = $o
}
$script:auraK = 0.0
function Set-Skin([string]$k) {
  if (-not $skins.Contains($k)) { $k = 'tofu' }
  $script:skin = $k; $script:pet = $skins[$k]
  foreach ($n in $skinParts) { Set-Variable $n $w.FindName($n + $pet.Part) -Scope Script }
  foreach ($o in $skins.Values) { $o.Canvas.Visibility = $o -eq $pet ? 'Visible' : 'Collapsed' }
  $Ground.Fill = $pet.Ground
  foreach ($e in $embers) { $e[0].Fill = $pet.Ember ? $pet.Ember : $e[3]; $e[0].Stroke = $k -eq 'axo' ? '#D9E6FAFF' : $null; $e[0].Width = $e[0].Height = $e[4] * ($k -eq 'axo' ? 2.2 : 1) }   # axolotl: hạt thành bong bóng
  $script:faceKey = ''; $cfg.petSkin = $k
  if ($PetName) { $PetName.Text = Tr $pet.Name }
}

# ---------- dữ liệu: nhắc nhở + link lịch + phiên chat, lưu ở data.json ----------
$dataFile = $Demo ? "$env:TEMP\pet_demo_data.json" : "$PSScriptRoot\data.json"
# chatModel: model của Claude ngầm (sonnet nhanh, ít tốn usage; đổi "opus" nếu cần); chatCwd: thư mục Claude ngầm làm việc
$cfg = @{ icalUrl = ''; leadMinutes = 10; chatSession = ''; chatModel = 'sonnet'; chatCwd = $env:USERPROFILE; petScale = 1.0; petSkin = 'tofu'; apps = $null; dodge = $true; onTop = $true; battery = $true; volume = 0.7; mute = $false; chip = 'vscode'; lang = 'en'; hmmUrl = ''; hmmToken = '' }
$script:rem = [Collections.ArrayList]::new()
if (-not $Demo -and (Test-Path $dataFile)) {
  $d = Get-Content $dataFile -Raw | ConvertFrom-Json
  foreach ($k in 'icalUrl', 'chatSession', 'chatModel', 'chatCwd', 'hmmUrl', 'hmmToken', 'petSkin', 'lang') { if ($d.$k) { $cfg[$k] = $d.$k } }
  if ($d.leadMinutes) { $cfg.leadMinutes = [int]$d.leadMinutes }
  if ($d.petScale) { $cfg.petScale = [double]$d.petScale }
  foreach ($k in 'dodge', 'onTop', 'battery', 'mute') { if ($null -ne $d.$k) { $cfg[$k] = [bool]$d.$k } }
  if ($null -ne $d.volume) { $cfg.volume = [Math]::Max(0.0, [Math]::Min(1.0, [double]$d.volume)) }
  if ($d.chip) { $cfg.chip = $d.chip }   # tên việc có sẵn, hoặc { name; id } của một app
  if ($null -ne $d.apps) { $cfg.apps = @($d.apps) }   # null = chưa từng mở kho shortcut
  foreach ($r in $d.reminders) { [void]$script:rem.Add([pscustomobject]@{ At = [datetime]$r.at; Msg = $r.msg; Kind = $r.kind; Start = ($r.start ? [datetime]$r.start : (Get-Date)) }) }
}
function Save-Data {
  @{ icalUrl = $cfg.icalUrl; leadMinutes = $cfg.leadMinutes; chatSession = $cfg.chatSession; chatModel = $cfg.chatModel; chatCwd = $cfg.chatCwd; petScale = $cfg.petScale; petSkin = $cfg.petSkin; apps = $cfg.apps; dodge = $cfg.dodge; onTop = $cfg.onTop; battery = $cfg.battery; volume = $cfg.volume; mute = $cfg.mute; chip = $cfg.chip; lang = $cfg.lang; hmmUrl = $cfg.hmmUrl; hmmToken = $cfg.hmmToken
     reminders = @($script:rem | ForEach-Object { @{ at = $_.At.ToString('o'); msg = $_.Msg; kind = $_.Kind; start = ($_.Start ? $_.Start.ToString('o') : $null) } }) } |
    ConvertTo-Json -Depth 4 | Set-Variable json
  # file có thể bị chương trình khác giữ tạm (đồng bộ / diệt virus): thử lại, không được thì mỗi giây thử tiếp
  for ($i = 0; $i -lt 5; $i++) {
    try { Set-Content $dataFile $json -Encoding utf8 -ErrorAction Stop; $script:saveLater = $false; return } catch { Start-Sleep -Milliseconds 150 }
  }
  $script:saveLater = $true
}
$script:saveLater = $false
function Add-Rem([datetime]$at, [string]$msg, [string]$kind) { [void]$script:rem.Add([pscustomobject]@{ At = $at; Msg = $msg; Kind = $kind; Start = (Get-Date) }); if ($kind -eq 'timer') { $script:pick = '' }; Save-Data; Update-Board }

# ---------- trạng thái hoạt hình ----------
$script:t = 0; $script:blinkAt = 40; $script:hideAt = -1; $script:chatAt = 2400
$script:act = ''; $script:actT = 0; $script:actLen = 1; $script:nextIdle = 120; $script:lastActive = 0; $script:asleep = $false
$script:fire = 1.0; $script:burst = 0.0; $script:boardFrac = 1.0; $script:minKey = ''; $script:boardKey = ''; $script:pick = ''; $script:liveKeys = @(); $script:faceKey = ''
$script:notes = [Collections.ArrayList]::new()
$actLens = @{ hop = 24; wave = 50; look = 50; dance = 80; wink = 22; surprise = 26; yawn = 50; spin = 28; sneeze = 34; stretch = 40
  huff = 36; glare = 60; turnaway = 50; sigh = 50; tsun = 48; float = 60
  bubble = 70; swim = 70; flutter = 40
  staff = 44; cloudride = 70; scout = 60
  laugh = 60; giantfist = 50; slash = 40; nap = 90; lost = 70; rasengan = 60; clones = 64; read = 100; chidori = 50; powerup = 56; fusion = 70; beam = 60; candy = 50; belly = 50
  eureka = 48 }   # dòng 2: riêng bé ma, dòng 3: riêng axolotl, dòng 4: riêng wukong, dòng 5: các bé trong heroes.ps1, dòng 6: mở kho shortcut
function Start-Act([string]$name) { $script:act = $name; $script:actT = 0; $script:actLen = $actLens[$name] }
function Wake { $script:lastActive = $script:t; if ($script:asleep) { $script:asleep = $false; Start-Act 'surprise' } }

function Talk([string]$text) {
  $pool = $pet.Lines
  $Say.Text = Tr ($text ? $text : $pool[$rnd.Next($pool.Count)])
  if ($Board.Visibility -ne 'Visible') { $Bubble.Visibility = 'Visible' }
  $script:hideAt = $script:t + 100
  if (-not $script:act -and -not $script:asleep) { Start-Act 'hop' }
}
function Set-Face([string]$eyes, [string]$mouth) {
  $key = "$eyes|$mouth"; if ($key -eq $script:faceKey) { return }; $script:faceKey = $key
  $EyeL.Visibility = ($eyes -in 'open', 'wink') ? 'Visible' : 'Collapsed'
  $EyeR.Visibility = ($eyes -eq 'open') ? 'Visible' : 'Collapsed'
  $ArcL.Visibility = ($eyes -eq 'happy') ? 'Visible' : 'Collapsed'
  $ArcR.Visibility = ($eyes -in 'happy', 'wink') ? 'Visible' : 'Collapsed'
  $LineL.Visibility = ($eyes -eq 'closed') ? 'Visible' : 'Collapsed'
  $LineR.Visibility = ($eyes -eq 'closed') ? 'Visible' : 'Collapsed'
  $MouthOpen.Visibility = ($mouth -eq 'open') ? 'Visible' : 'Collapsed'
  $MouthSmile.Visibility = ($mouth -eq 'smile') ? 'Visible' : 'Collapsed'
  $MouthO.Visibility = ($mouth -eq 'o') ? 'Visible' : 'Collapsed'
  $MouthFlat.Visibility = ($mouth -eq 'flat') ? 'Visible' : 'Collapsed'
}

# ---------- bảng thông báo / hẹn giờ trên đầu ----------
function Push-Note([string]$title, [string]$msg, [switch]$Snooze, [string]$Sound = 'bell') {   # $Sound: alarm, bell, soft (sound.ps1)
  Play-Sound $Sound
  [void]$script:notes.Add([pscustomobject]@{ Title = $title; Msg = $msg; Snooze = [bool]$Snooze; Sound = $Sound; At = (Get-Date); Again = $false })
  Wake; Start-Act 'surprise'; $script:burst = 0.8; Update-Board
}
function Format-Left([TimeSpan]$x) { if ($x.Ticks -lt 0) { $x = [TimeSpan]::Zero }; $x.TotalHours -ge 1 ? $x.ToString('h\:mm\:ss') : $x.ToString('mm\:ss') }
function Format-Min([double]$m) { $m = [Math]::Max(0.0, [Math]::Ceiling($m)); $m -ge 60 ? ('{0}h{1:00}' -f [int][Math]::Floor($m / 60), ($m % 60)) : "$m'" }
# Đồng hồ lật: mỗi chữ số một ô đen chữ trắng (không có khe ngang); chữ số đổi thì lật (co dọc rồi bung lại)
$flipBg = [Windows.Media.LinearGradientBrush]::new((To-Color '#303030'), (To-Color '#050505'), 90.0)
function New-FlipDigit {
  $tb = [Windows.Controls.TextBlock]@{ Foreground = 'White'; FontSize = 26; FontWeight = 'SemiBold'; FontFamily = 'Segoe UI Variable Display, Segoe UI'
    HorizontalAlignment = 'Center'; VerticalAlignment = 'Center'; RenderTransformOrigin = '0.5,0.5'; RenderTransform = [Windows.Media.ScaleTransform]::new() }
  [Windows.Controls.Border]@{ Width = 26; Height = 38; CornerRadius = '5'; Margin = '1.5,0'; BorderThickness = '1'; BorderBrush = '#38FFFFFF'; Background = $flipBg; Child = $tb }
}
function Set-Flip([string]$text) {
  if ($FlipClock.Tag -ne $text.Length) {   # mm:ss ↔ h:mm:ss: dựng lại các ô
    $FlipClock.Children.Clear()
    foreach ($ch in $text.ToCharArray()) {
      if ($ch -eq ':') { [void]$FlipClock.Children.Add([Windows.Controls.TextBlock]@{ Text = ':'; Foreground = '#F3EEE2'; FontSize = 24; FontWeight = 'Bold'; VerticalAlignment = 'Center'; Margin = '1,0,1,3' }) }
      else { [void]$FlipClock.Children.Add((New-FlipDigit)) }
    }
    $FlipClock.Tag = $text.Length; $z = $text.Length -gt 5 ? 0.84 : 1.0; $FlipClock.LayoutTransform = [Windows.Media.ScaleTransform]::new($z, $z)   # có giờ thì đồng hồ dài: thu lại, nhường thuyền và cột nút
  }
  for ($i = 0; $i -lt $text.Length; $i++) {
    $c = $FlipClock.Children[$i]; if ($c -isnot [Windows.Controls.Border]) { continue }
    $tb = $c.Child; $v = [string]$text[$i]
    if ($tb.Text -ne $v) {
      $flip = [bool]$tb.Text; $tb.Text = $v
      if ($flip) { $tb.RenderTransform.BeginAnimation([Windows.Media.ScaleTransform]::ScaleYProperty, [Windows.Media.Animation.DoubleAnimation]::new(0.0, 1.0, [Windows.Duration]::new([TimeSpan]::FromMilliseconds(180)))) }
    }
  }
}# Vùng thời gian còn lại: gradient neon theo màu mức còn lại; vạch sóng cùng màu, có quầng sáng
$script:neonCol = ''
function Set-Neon([string]$hex) {
  $script:neonCol = $hex; $c = To-Color $hex
  $g = [Windows.Media.LinearGradientBrush]::new(); $g.StartPoint = '0,0'; $g.EndPoint = '1,1'
  foreach ($st in @(@(0xD8, 0.0), @(0xB8, 0.5), @(0x90, 1.0))) {
    $g.GradientStops.Add([Windows.Media.GradientStop]::new([Windows.Media.Color]::FromArgb($st[0], $c.R, $c.G, $c.B), $st[1]))
  }
  $FillPath.Fill = $g
  $WavePath.Stroke = [Windows.Media.SolidColorBrush]::new($c)
  $WavePath.Effect = [Windows.Media.Effects.DropShadowEffect]@{ Color = $c; BlurRadius = 10; ShadowDepth = 0; Opacity = 1 }
  $MiniFill.Fill = $g; $MiniWave.Stroke = $WavePath.Stroke; $MiniGlow.Color = $c
}
# Chữ trên bảng chỉ trắng/đen, theo vị trí thật của vùng sáng: nằm trọn trong vùng sáng → đen, còn lại (hoặc nền đỏ) → trắng.
# Vệt highlight đi theo: chữ đen → màu sáng tương phản nền; chữ trắng → xanh navy.
$script:inkKey = ''
function Update-Ink([double]$top) {
  $red = $script:neonCol -eq '#FF3B4E'; $zero = [Windows.Point]::new(0, 0)
  $msgDark = -not $red -and $top -le $BoardMsg.TranslatePoint($zero, $BoardFillV).Y + 4
  $barDark = -not $red -and $top -le $BoardBarText.TranslatePoint($zero, $BoardFillV).Y + 4
  $titleDark = -not $red -and $top -le $BoardTitle.TranslatePoint($zero, $BoardFillV).Y + 4
  $key = "$script:neonCol|$msgDark|$barDark|$titleDark"; if ($key -eq $script:inkKey) { return }; $script:inkKey = $key
  $BoardMsg.Foreground = $msgDark ? '#141414' : '#FFFFFF'; $BoardBarText.Foreground = $barDark ? '#141414' : '#FFFFFF'; $BoardTitle.Foreground = $titleDark ? '#141414' : '#DCB862'
  $hl = To-Color ($msgDark ? @{ '#2F9BFF' = '#FFE04D'; '#22E07A' = '#FF5FD2'; '#FFD23F' = '#4DA3FF'; '#FF8A1F' = '#4DD9FF' }[$script:neonCol] : '#24307A')
  $td = [Windows.TextDecoration]::new(); $td.Location = 'Baseline'; $td.PenOffset = -0.18; $td.PenOffsetUnit = 'FontRenderingEmSize'; $td.PenThicknessUnit = 'FontRenderingEmSize'
  $td.Pen = [Windows.Media.Pen]::new([Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromArgb(($msgDark ? 0xB3 : 0xE0), $hl.R, $hl.G, $hl.B)), 0.48)
  $BoardMsgHL.TextDecorations = [Windows.TextDecorationCollection]::new([Windows.TextDecoration[]]@($td))
}
# Vùng sáng + vạch sóng: toạ độ ghép bằng chuỗi nội suy (không phụ thuộc dấu thập phân vi-VN)
function Update-Wave([double]$t) {
  $fw = $BoardFillV.ActualWidth; $fh = $BoardFillV.ActualHeight; $top = [Math]::Max(26.0, $fh * (1 - $script:boardFrac))   # chừa chỗ cho cánh buồm khi còn gần đầy giờ
  Update-Ink $top
  $pts = for ($k = 0; $k -le 24; $k++) { $px = [Math]::Round($fw * $k / 24, 2); $py = [Math]::Round($top + 2.2 * [Math]::Sin($px / 14 + $t / 5), 2); "$px,$py" }
  $wave = 'M ' + ($pts -join ' L ')
  $WavePath.Data = [Windows.Media.Geometry]::Parse($wave)
  $FillPath.Data = [Windows.Media.Geometry]::Parse("$wave L $([Math]::Round($fw, 2)),$([Math]::Round($fh, 2)) L 0,$([Math]::Round($fh, 2)) Z")
  $BoardFillV.Clip = [Windows.Media.RectangleGeometry]::new([Windows.Rect]::new(0, 0, $fw, $fh), 17, 17)   # cắt theo góc bo của bảng
  # thuyền: trôi nhẹ quanh khoảng trống bên trái, lên xuống và nghiêng theo độ dốc của sóng
  $bx = 20 + 2 * [Math]::Sin($t / 31); $BoatT.X = $bx; $BoatT.Y = $top + 2.2 * [Math]::Sin($bx / 14 + $t / 5); $BoatR.Angle = 11 * [Math]::Cos($bx / 14 + $t / 5)
}
# Bảng thu nhỏ: vùng màu tính từ mép trái, mép phải lượn sóng; lớp chữ đen cắt theo đúng vùng đó
function Update-MiniWave([double]$t) {
  $mw = $MiniPill.Width; $mh = $MiniPill.Height; $edge = $mw * $script:boardFrac
  $pts = for ($k = 0; $k -le 12; $k++) { $py = $mh * $k / 12; "$([Math]::Round($edge + 1.8 * [Math]::Sin($py / 4.5 + $t / 5), 2)),$py" }
  $MiniWave.Data = [Windows.Media.Geometry]::Parse('M ' + ($pts -join ' L '))
  $area = [Windows.Media.Geometry]::Parse("M 0,0 L $($pts -join ' L ') L 0,$mh Z"); $MiniFill.Data = $area; $MiniDark.Clip = $area
  $MiniBoatT.X = [Math]::Max(17.0, [Math]::Min($mw - 15.0, $edge)); $MiniBoatT.Y = -1.5 + 1.3 * [Math]::Sin($t / 6); $MiniBoatR.Angle = 5 * [Math]::Sin($t / 7 + 1)
  $MiniFillV.Clip = [Windows.Media.RectangleGeometry]::new([Windows.Rect]::new(0, 0, $mw, $mh), 15, 15)
}
# Thứ tự trên bảng: thông báo > hẹn giờ > task Hmm đang làm. Hẹn giờ + task cùng một kiểu bảng (đồng hồ cát, đồng hồ lật, sóng);
# bấm thu nhỏ → bảng thành viên nhỏ trên đầu, nhớ theo khoá của mục đó (mục mới thì bảng hiện lại)
function Update-Board {
  $now = Get-Date; $tn = Get-TaskNow $script:hmmEvents $now
  # mọi việc đang chạy: hẹn giờ trước, rồi task Hmm (sắp hết giờ đứng đầu); $script:pick = việc người dùng chuyển tới bằng nút tam giác
  $lives = @($script:rem | Where-Object Kind -eq 'timer' | Sort-Object At | ForEach-Object { @{ Mode = 'timer'; X = $_; Start = ($_.Start ? $_.Start : $now); End = $_.At; Key = "timer|$($_.At.Ticks)" } }) +
    @($tn.All | Where-Object { $_ } | ForEach-Object { @{ Mode = 'task'; X = $_; Start = $_.At; End = $_.End; Key = "task|$($_.Uid)" } })
  $script:liveKeys = @($lives | ForEach-Object { $_.Key }); $at = [Math]::Max(0, [array]::IndexOf($script:liveKeys, $script:pick)); $one = $lives.Count ? $lives[$at] : $null
  $mode = $script:notes.Count ? 'note' : ($one ? $one.Mode : '')
  $live = $mode -in 'timer', 'task'; $many = $live -and $lives.Count -gt 1
  if ($live) {
    $x = $one.X; $start = $one.Start; $end = $one.End; $key = $one.Key
    $rest = $many ? (@($lives | Where-Object { $_.Key -ne $key } | ForEach-Object { '{0:HH:mm} – {1:HH:mm}  {2}' -f $_.Start, $_.End, ($_.X.Msg ? $_.X.Msg : (Tr 'Timer')) }) -join "`n") : $null
    if ($key -ne $script:boardKey -or $script:t - $script:shipAt -gt 12000) { Switch-Ship }   # mục mới, hoặc cứ 10 phút: bốc thăm lại tàu
    $script:boardKey = $key; $left = $end - $now
    $total = ($end - $start).TotalSeconds
    $frac = $total -gt 0 ? [Math]::Max(0.0, [Math]::Min(1.0, $left.TotalSeconds / $total)) : 1.0
    $script:boardFrac = $frac   # vùng sáng vẽ trong vòng hoạt hình (cần bảng đã đo xong)
    $col = $frac -gt 0.8 ? '#2F9BFF' : ($frac -gt 0.6 ? '#22E07A' : ($frac -gt 0.35 ? '#FFD23F' : ($frac -gt 0.15 ? '#FF8A1F' : '#FF3B4E')))   # lam → lục → vàng → cam → đỏ khi sắp hết
    if ($script:neonCol -ne $col) { Set-Neon $col }    if ($key -eq $script:minKey -or $script:mag) {   # đang soi kính lúp: luôn dùng bản thu nhỏ để khỏi che kính
      $MiniText.Text = Format-Left $left; $MiniPill.Visibility = 'Visible'; $Board.Visibility = 'Collapsed'
      $MiniPill.ToolTip = (($x.Msg ? "$($x.Msg)`n" : '') + ('{0:HH:mm} – {1:HH:mm}' -f $start, $end) + ($rest ? "`n`n$rest" : '') + "`n$(Tr 'Click to expand')"); return
    }
  }
  $MiniPill.Visibility = 'Collapsed'
  if (-not $mode) { $Board.Visibility = 'Collapsed'; return }
  $lv = $live ? 'Visible' : 'Collapsed'; $nv = $live ? 'Collapsed' : 'Visible'
  $BoardFillV.Visibility = $lv; $Boat.Visibility = $lv; $BoardBarText.Visibility = $lv; $Hourglass.Visibility = $lv; $BtnMin.Visibility = $lv; $FlipClock.Visibility = $lv
  $BoardDot.Visibility = $nv; $BoardBtns.Visibility = $nv
  $NavPrev.Visibility = $NavNext.Visibility = $many ? 'Visible' : 'Collapsed'; $NavPrev.ToolTip = $NavNext.ToolTip = $rest; $BoardCount.Cursor = $many ? 'Hand' : $null
  $BtnHmm.Visibility = $mode -eq 'task' ? 'Visible' : 'Collapsed'; $BtnX.Visibility = $mode -eq 'timer' ? 'Visible' : 'Collapsed'
  $BoardBarText.HorizontalAlignment = 'Center'; $gap = $live ? 24 : 0; $BoardHead.Margin = "$gap,0,$($live ? 14 : 0),0"; $MsgBox.Margin = "$gap,4,0,0"   # cột trống bên trái cho thuyền
  if ($live) {
    if ($mode -eq 'task') { $BoardTitle.Text = $x.Project ? $x.Project.ToUpper() : ''; }
    else { $BoardTitle.Text = (Tr 'Timer').ToUpper(); $BtnX.Tag = $x }
    $BoardCount.Text = $many ? "$($at + 1)/$($lives.Count)" : ''; $BoardCount.ToolTip = $rest
    Set-Flip (Format-Left $left)
    $BoardMsg.Text = $x.Msg; $BoardMsg.Visibility = $x.Msg ? 'Visible' : 'Collapsed'; $BoardMsgHL.Visibility = $BoardMsg.Visibility
    $BoardBarText.Text = '{0:HH:mm} – {1:HH:mm}' -f $start, $end
    $SandTop.ScaleY = $frac; $SandBot.ScaleY = 1 - $frac; $BoardGlow.Color = To-Color $col
  } else {
    $n = $script:notes[0]
    $BoardTitle.Text = (Tr $n.Title).ToUpper(); $BoardMsg.Text = Tr $n.Msg; $BoardMsg.Visibility = 'Visible'; $BoardMsgHL.Visibility = 'Collapsed'; $BoardMsg.Foreground = '#F3EEE2'; $BoardTitle.Foreground = '#DCB862'; $script:inkKey = ''
    $BtnSnooze.Visibility = $n.Snooze ? 'Visible' : 'Collapsed'
    $BoardCount.Text = $script:notes.Count -gt 1 ? "+$($script:notes.Count - 1)" : ''; $BoardCount.ToolTip = $script:notes.Count -gt 1 ? (@($script:notes | Select-Object -Skip 1 | ForEach-Object { Tr $_.Msg }) -join "`n") : $null
    $BoardGlow.Color = To-Color '#FF7A1F'; $BoardDot.Fill = '#FF7A1F'
  }
  $Board.Visibility = 'Visible'; $Bubble.Visibility = 'Hidden'
}
function Move-Pick([int]$step) {
  $n = $script:liveKeys.Count; if ($n -lt 2 -or $script:notes.Count) { return }
  $script:pick = $script:liveKeys[([Math]::Max(0, [array]::IndexOf($script:liveKeys, $script:boardKey)) + $step + $n) % $n]; $script:minKey = ''; Update-Board
}
$NavPrev.Add_MouseLeftButtonDown({ $_.Handled = $true; Move-Pick -1 }); $NavNext.Add_MouseLeftButtonDown({ $_.Handled = $true; Move-Pick 1 })
$BoardCount.Add_MouseLeftButtonDown({ if ($this.Cursor) { $_.Handled = $true; Move-Pick 1 } })
foreach ($b in $NavPrev, $NavNext) { $b.Add_MouseEnter({ $this.Opacity = 1.0 }); $b.Add_MouseLeave({ $this.Opacity = 0.45 }) }
$BtnHmm.Add_Click({ if ($cfg.hmmUrl -match '^https://\S+$') { Start-Process $cfg.hmmUrl } else { Set-Hmm } })
$BtnMin.Add_Click({ $script:minKey = $script:boardKey; Update-Board })
$MiniPill.Add_MouseLeftButtonDown({ $_.Handled = $true; $script:minKey = ''; Update-Board })
$BtnOk.Add_Click({ Stop-Sound; if ($script:notes.Count) { $script:notes.RemoveAt(0) }; Wake; Update-Board })
$BtnSnooze.Add_Click({ Stop-Sound; $n = $script:notes[0]; $script:notes.RemoveAt(0); Add-Rem (Get-Date).AddMinutes(5) $n.Msg 'remind'; Talk 'Okay, I''ll remind you again in 5 minutes.' })
$BtnX.Add_Click({ [void]$script:rem.Remove($this.Tag); Save-Data; Update-Board; Talk 'Timer cancelled.' })
# ---------- hộp thoại kính ----------
$dlgXaml = @'
<Window NS Width="400" SizeToContent="Height" WindowStartupLocation="CenterScreen" Topmost="True" ResizeMode="NoResize"
        Background="Transparent" FontFamily="Segoe UI Variable Text, Segoe UI">
  CHROME
  STYLES
  <Border BorderBrush="{StaticResource NeonEdge}" BorderThickness="1" CornerRadius="8" Background="{StaticResource GlassBg}">
    <StackPanel x:Name="Panel" Margin="20,16,20,18">
      <StackPanel Orientation="Horizontal" Margin="0,0,0,12">
        <Ellipse Width="9" Height="9" Fill="#50DC96" VerticalAlignment="Center" Margin="0,0,9,0"><Ellipse.Effect><DropShadowEffect Color="#50DC96" BlurRadius="10" ShadowDepth="0"/></Ellipse.Effect></Ellipse>
        <TextBlock x:Name="DlgTitle" FontSize="16" FontWeight="SemiBold" Foreground="#F2D896"/>
      </StackPanel>
    </StackPanel>
  </Border>
</Window>
'@.Replace('NS', $ns).Replace('CHROME', $glassChrome).Replace('STYLES', $styles)
function New-Dlg([string]$title) {
  $win = [Windows.Markup.XamlReader]::Parse($dlgXaml)
  $win.Title = Tr $title; $win.FindName('DlgTitle').Text = Tr $title
  $win.Add_SourceInitialized({ Set-Glass $this })
  $win.Add_MouseLeftButtonDown({ try { $this.DragMove() } catch {} })
  @{ Win = $win; Panel = $win.FindName('Panel') }
}
function Add-Row($panel) {
  $row = [Windows.Controls.StackPanel]@{ Orientation = 'Horizontal'; HorizontalAlignment = 'Right'; Margin = '0,8,0,0' }
  [void]$panel.Children.Add($row); $row
}
function Add-Btn($row, [string]$text, [scriptblock]$onClick, $tag, [switch]$Primary) {
  $b = [Windows.Controls.Button]@{ Content = (Tr $text); Margin = '8,0,0,0'; Tag = $tag }
  if ($Primary) { $b.Style = $row.FindResource('Primary') }
  $b.Add_Click($onClick); [void]$row.Children.Add($b); $b
}
function Add-Text($panel, [string]$text, $color = '#C9C4B4') {
  [void]$panel.Children.Add([Windows.Controls.TextBlock]@{ Text = (Tr $text); TextWrapping = 'Wrap'; Foreground = $color; FontSize = 12.5; Margin = '2,0,0,6' })
}

# Hộp nhập: trả về mảng chuỗi, hoặc $null nếu huỷ
function Ask([string]$title, [string[]]$labels, [string[]]$defaults) {
  $d = New-Dlg $title; $boxes = @()
  for ($i = 0; $i -lt $labels.Count; $i++) {
    Add-Text $d.Panel $labels[$i]
    $tb = [Windows.Controls.TextBox]@{ Text = $defaults[$i]; Margin = '0,0,0,12' }
    [void]$d.Panel.Children.Add($tb); $boxes += $tb
  }
  $row = Add-Row $d.Panel
  (Add-Btn $row 'Cancel' { [Windows.Window]::GetWindow($this).DialogResult = $false }).IsCancel = $true
  (Add-Btn $row 'OK' { [Windows.Window]::GetWindow($this).DialogResult = $true } -Primary).IsDefault = $true
  $d.Win.Tag = $boxes[0]
  $d.Win.Add_Loaded({ [Windows.Input.Keyboard]::Focus($this.Tag) | Out-Null })
  if ($d.Win.ShowDialog()) { return , @($boxes | ForEach-Object Text) }
  $null
}

# ---------- tính năng ----------
function New-Reminder {
  $a = Ask 'New reminder' @('When? (14:30 · 3pm · 2:30 pm · 31/12 8:00 · +15 = in 15 minutes)', 'Remind me to…') @('', '')
  if (-not $a) { return }
  $at = ConvertFrom-When $a[0]
  if (-not $at) { Talk 'I don''t get that time. Try 14:30, 3pm, 31/12 8:00 or +15.'; return }
  Add-Rem $at ($a[1] ? $a[1] : 'It''s time!') 'remind'
  Talk ((Tr 'Okay, I''ll remind you at {0:HH:mm dd/MM}!') -f $at)
}
function New-Timer {
  $a = Ask 'Timer' @('How many minutes?', 'Note (optional)') @('25', '')
  if (-not $a) { return }
  $min = 0.0
  if (-not [double]::TryParse(($a[0] -replace ',', '.'), [Globalization.NumberStyles]::Float, [cultureinfo]::InvariantCulture, [ref]$min) -or $min -le 0) {
    Talk 'Minutes must be greater than 0, e.g. 25.'; return
  }
  Add-Rem (Get-Date).AddSeconds($min * 60) $a[1] 'timer'
  Talk ((Tr 'Timer started: {0} min!') -f $a[0])
}
function Show-Upcoming {
  $d = New-Dlg 'Coming up'
  $lb = [Windows.Controls.ListBox]@{ Height = 240 }
  $today = (Get-Date).Date; $now = Get-Date
  $rows = @($script:rem | ForEach-Object { @{ At = $_.At; Rem = $_; Text = "$(Tr ($_.Kind -eq 'timer' ? '[Timer]' : '[Reminder]'))  $($_.Msg)" } }) +
    @($script:events | Where-Object { $_.At -ge $today -and $_.At -lt $today.AddDays(3) } | ForEach-Object { @{ At = $_.At; AllDay = $_.AllDay; Text = "$(Tr '[Calendar]')  $($_.Msg)" } }) +
    @($script:hmmEvents | Where-Object { -not $_.Done -and $_.End -gt $now -and $_.At -lt $today.AddDays(3) } | ForEach-Object { @{ At = $_.At; AllDay = $_.AllDay; Text = "[Hmm]  $($_.Msg)" + ($_.Project ? " · $($_.Project)" : '') } })
  foreach ($r in $rows | Sort-Object { $_.At.Date }, { -not $_.AllDay }, { $_.At }) {   # theo giờ, việc cả ngày đứng đầu ngày đó
    [void]$lb.Items.Add([Windows.Controls.ListBoxItem]@{ Tag = $r.Rem; Content = ('{0}  {1}' -f ($r.AllDay ? $r.At.ToString('dd/MM ') + (Tr 'all day') : $r.At.ToString('HH:mm dd/MM')), $r.Text) })
  }
  if ($lb.Items.Count -eq 0) { [void]$lb.Items.Add([Windows.Controls.ListBoxItem]@{ Content = (Tr 'Nothing yet.') }) }
  [void]$d.Panel.Children.Add($lb)
  if (-not $cfg.icalUrl) { Add-Text $d.Panel 'Google Calendar not connected (right-click > Google Calendar).' '#979C8E' }
  elseif ($script:calErr) { Add-Text $d.Panel ((Tr 'Calendar error: {0}') -f $script:calErr) '#F27A7A' }
  if (-not (Get-HmmToken)) { Add-Text $d.Panel 'Hmm-management not connected (right-click > Hmm-management).' '#979C8E' }
  elseif ($script:hmmErr) { Add-Text $d.Panel ((Tr 'Hmm error: {0}') -f $script:hmmErr) '#F27A7A' }
  $row = Add-Row $d.Panel
  [void](Add-Btn $row 'Delete selected' {
    $sel = $this.Tag.SelectedItem
    if ($sel.Tag) { [void]$script:rem.Remove($sel.Tag); Save-Data; Update-Board; $this.Tag.Items.Remove($sel) }
  } $lb)
  [void](Add-Btn $row 'Close' { [Windows.Window]::GetWindow($this).Close() } -Primary)
  [void]$d.Win.ShowDialog()
}
function Set-Calendar {
  $a = Ask 'Connect Google Calendar' @(
    'Paste the "Secret address in iCal format" (Google Calendar > Settings > your calendar > Integrate calendar). Leave empty to turn off.',
    'Notify how many minutes before?') @($cfg.icalUrl, "$($cfg.leadMinutes)")
  if (-not $a) { return }
  $cfg.icalUrl = $a[0].Trim(); $lead = 0
  if ([int]::TryParse($a[1], [ref]$lead) -and $lead -ge 0) { $cfg.leadMinutes = $lead }
  Save-Data; $script:events = @(); $script:calErr = $null; $script:nextFetch = 0
  Talk ($cfg.icalUrl ? 'Calendar connected, I''ll warn you before meetings!' : 'Calendar alerts turned off.')
}
function Open-LastChat {
  try {
    $f = Get-ChildItem "$env:USERPROFILE\.claude\projects\*\*.jsonl" | Sort-Object LastWriteTime -Descending | Select-Object -First 30 |
      Where-Object { ((Get-Content $_.FullName -TotalCount 40) -join "`n") -match '"entrypoint":"claude-vscode"' } | Select-Object -First 1
    if (-not $f) { Talk 'No VS Code chat session found.'; return }
    $head = (Get-Content $f.FullName -TotalCount 40) -join "`n"
    $cwd = ('"' + [regex]::Match($head, '"cwd":"((?:[^"\\]|\\.)*)"').Groups[1].Value + '"') | ConvertFrom-Json
    Start-Process code -ArgumentList "`"$cwd`"" -WindowStyle Hidden   # mở/đưa lên cửa sổ VS Code của thư mục đó
    Start-Sleep -Milliseconds 1500
    Start-Process "vscode://anthropic.claude-code/open?session=$($f.BaseName)"
    Talk 'Opening chat!'
  } catch { Talk ((Tr 'Couldn''t open chat: {0}') -f $_.Exception.Message) }
}

# ---------- ô chat kính: gõ / nói lệnh ----------
$chatXaml = @'
<Window NS Title="Flame Tofu" Width="390" Height="500" Topmost="True" ShowInTaskbar="False" ResizeMode="NoResize"
        Background="Transparent" FontFamily="Segoe UI Variable Text, Segoe UI">
  CHROME
  STYLES
  <Border BorderBrush="{StaticResource NeonEdge}" BorderThickness="1" CornerRadius="8" Background="{StaticResource GlassBg}">
    <Grid>
      <Canvas IsHitTestVisible="False" ClipToBounds="True">
        <Ellipse Canvas.Left="170" Canvas.Top="-120" Width="320" Height="260"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#33AA1E8C" Offset="0"/><GradientStop Color="#00AA1E8C" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
        <Ellipse Canvas.Left="-140" Canvas.Top="300" Width="320" Height="260"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#2E0096B4" Offset="0"/><GradientStop Color="#000096B4" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
      </Canvas>
      <Grid Margin="14,12,14,14">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <DockPanel x:Name="Header" Background="Transparent" Margin="0,0,0,10">
          <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
            <Button x:Name="BtnVs" Margin="0,0,6,0" ToolTip="Open the latest Claude chat in VS Code">
              <StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE8BD;" Margin="0,1,6,0"/><TextBlock Text="VS Code"/></StackPanel>
            </Button>
            <Button x:Name="BtnNew" Margin="0,0,6,0" ToolTip="New conversation">
              <TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE710;"/>
            </Button>
            <Button x:Name="BtnClose" ToolTip="Hide">
              <TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE8BB;" FontSize="10"/>
            </Button>
          </StackPanel>
          <Ellipse x:Name="StatusDot" Width="9" Height="9" Fill="#50DC96" VerticalAlignment="Center" Margin="2,0,9,0">
            <Ellipse.Effect><DropShadowEffect Color="#50DC96" BlurRadius="10" ShadowDepth="0"/></Ellipse.Effect>
          </Ellipse>
          <StackPanel VerticalAlignment="Center">
            <TextBlock x:Name="PetName" Text="Flame Tofu" FontSize="15" FontWeight="SemiBold" Foreground="#F2D896"/>
            <TextBlock x:Name="Status" Text="Ready" FontSize="11" Foreground="#979C8E"/>
          </StackPanel>
        </DockPanel>
        <ScrollViewer x:Name="Scroll" Grid.Row="1" VerticalScrollBarVisibility="Hidden"><StackPanel x:Name="Msgs"/></ScrollViewer>
        <Grid Grid.Row="2" Margin="0,10,0,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
          <TextBox x:Name="ChatInput" TextWrapping="Wrap" MaxHeight="96"/>
          <Button x:Name="BtnMic" Grid.Column="1" Margin="6,0,0,0" Width="42" Height="38" ToolTip="Speak a command">
            <TextBlock x:Name="MicIcon" FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE720;" FontSize="14"/>
          </Button>
          <Button x:Name="BtnSend" Grid.Column="2" Margin="6,0,0,0" Width="42" Height="38" Style="{StaticResource Primary}" ToolTip="Send (Enter)">
            <TextBlock FontFamily="Segoe Fluent Icons, Segoe MDL2 Assets" Text="&#xE724;" FontSize="14"/>
          </Button>
        </Grid>
      </Grid>
    </Grid>
  </Border>
</Window>
'@
$chat = [Windows.Markup.XamlReader]::Parse($chatXaml.Replace('NS', $ns).Replace('CHROME', $glassChrome).Replace('STYLES', $styles))
foreach ($n in 'Header', 'PetName', 'BtnVs', 'BtnNew', 'BtnClose', 'StatusDot', 'Status', 'Scroll', 'Msgs', 'ChatInput', 'BtnMic', 'MicIcon', 'BtnSend') { Set-Variable $n $chat.FindName($n) }
$chat.Add_SourceInitialized({ Set-Glass $this })
$chat.Add_Closing({ $_.Cancel = $true; $chat.Hide() })   # chỉ ẩn
$Header.Add_MouseLeftButtonDown({ try { $chat.DragMove() } catch {} })
$BtnClose.Add_Click({ $chat.Hide() })

# vùng làm việc (trừ taskbar) của màn hình bé đang đứng
function Get-Area {
  $k = [Windows.PresentationSource]::FromVisual($w).CompositionTarget.TransformToDevice.M11
  $a = [Windows.Forms.Screen]::FromHandle([Windows.Interop.WindowInteropHelper]::new($w).Handle).WorkingArea
  [Windows.Rect]::new($a.X / $k, $a.Y / $k, $a.Width / $k, $a.Height / $k)
}
function Toggle-Chat {
  $script:unread = $false
  if ($chat.IsVisible) { $chat.Hide(); return }
  $wa = Get-Area
  $chat.Left = [Math]::Max($wa.Left, $w.Left - $chat.Width + 20)
  $chat.Top = [Math]::Max($wa.Top, [Math]::Min($w.Top + $w.Height - $chat.Height - 10, $wa.Bottom - $chat.Height))
  $chat.Show(); $chat.Activate() | Out-Null; $ChatInput.Focus() | Out-Null
}
function Add-Msg([string]$text, [bool]$mine) {
  if (-not $mine) { $text = Tr $text }
  $tb = [Windows.Controls.TextBox]@{ Text = $text; Style = $chat.FindResource('Msg') }
  $b = [Windows.Controls.Border]@{ Child = $tb; CornerRadius = ($mine ? '16,16,4,16' : '16,16,16,4'); Padding = '12,7'; BorderThickness = '1'
    Margin = ($mine ? '48,4,0,4' : '0,4,48,4'); HorizontalAlignment = ($mine ? 'Right' : 'Left')
    Background = ($mine ? '#30D9B45F' : '#14FFFFFF'); BorderBrush = ($mine ? '#70D9B45F' : '#26D6C496') }
  [void]$Msgs.Children.Add($b); $Scroll.ScrollToEnd(); $tb
}
function Set-Status([string]$text, [string]$color = '#50DC96') {
  $Status.Text = Tr $text; $StatusDot.Fill = $color; $StatusDot.Effect.Color = To-Color $color
}

# Bản cài npm chỉ có claude.cmd (Process.Start không chạy được), và python đầu PATH có thể là bản giả của Microsoft Store
$claudeExe = "$env:APPDATA\npm\node_modules\@anthropic-ai\claude-code\bin\claude.exe"; if (-not (Test-Path $claudeExe)) { $claudeExe = 'claude' }
$pythonExe = (Get-Command python -All -CommandType Application -ErrorAction SilentlyContinue | Where-Object Source -notlike '*\WindowsApps\*' | Select-Object -First 1).Source ?? 'python'

# Chạy tiến trình nền, đọc stdout/stderr không chặn giao diện
function Start-Bg([string]$exe, [string[]]$argv, [string]$cwd = $PSScriptRoot, [switch]$KeepStdin) {
  $psi = [Diagnostics.ProcessStartInfo]::new($exe)
  foreach ($a in $argv) { $psi.ArgumentList.Add($a) }
  $psi.WorkingDirectory = $cwd; $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
  $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.RedirectStandardInput = $true
  $psi.StandardOutputEncoding = [Text.Encoding]::UTF8; $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
  $psi.Environment['PYTHONIOENCODING'] = 'utf-8'
  $p = [Diagnostics.Process]::Start($psi)
  if (-not $KeepStdin) { $p.StandardInput.Close() }
  @{ P = $p; Out = $p.StandardOutput.ReadToEndAsync(); Err = $p.StandardError.ReadToEndAsync(); Start = (Get-Date) }
}

$sysPrompt = @'
You are "Flame Tofu", a small assistant living on the user's desktop. Reply in English, briefly (a few sentences, no tables).
You may only read files, search and browse the web; never edit files or run commands. For anything that needs editing/running, tell the user to open the VS Code chat.
When something should be opened so the user can continue, add at the END of the reply, one command per line:
OPEN: <absolute path to a file/folder, or an https URL>   (opens with the default app / Explorer / browser)
OPEN: code:<absolute path>   (opens in VS Code)
OPEN: chat   (opens the most recent Claude chat in VS Code)
Only open things when asked or when truly useful.
'@
$script:unread = $false; $script:claudeJob = $null; $script:pendingTb = $null; $script:rec = $null; $script:sttJob = $null; $script:micName = $null

function Send-Chat([string]$text) {
  $text = $text.Trim(); if (-not $text) { return }
  Wake; $ChatInput.Text = ''; [void](Add-Msg $text $true)
  $c = ConvertFrom-Command $text
  if ($c) {
    $reply = switch ($c.Kind) {
      'openchat' { Open-LastChat; 'Opening VS Code chat…' }
      'timer' { Add-Rem (Get-Date).AddSeconds($c.Minutes * 60) $c.Msg 'timer'; (Tr 'Timer set: {0} min.') -f $c.Minutes }
      'remind' { Add-Rem $c.At ($c.Msg ? $c.Msg : 'It''s time!') 'remind'; (Tr 'Okay, I''ll remind you at {0:HH:mm dd/MM}: {1}') -f $c.At, $c.Msg }
    }
    [void](Add-Msg $reply $false); Talk $reply; return
  }
  if ($script:claudeJob) { [void](Add-Msg 'Hang on, still answering the last one.' $false); return }
  $session = $cfg.chatSession ? @('--resume', $cfg.chatSession) : @('--session-id', ($cfg.chatSession = [guid]::NewGuid().ToString()))
  $argv = @('-p', $text, '--output-format', 'json', '--model', $cfg.chatModel, '--append-system-prompt', $sysPrompt,
    '--allowedTools', 'Read,Glob,Grep,WebSearch,WebFetch', '--disallowedTools', 'Bash,Edit,Write,NotebookEdit,PowerShell',
    '--strict-mcp-config') + $session
  $argv[7] = $sysPrompt.Replace('Flame Tofu', (Tr $pet.Name)).Replace('Reply in English', ($cfg.lang -eq 'vi' ? 'Reply in Vietnamese' : 'Reply in English')) + "`n" + $pet.Persona
  $script:claudeJob = Start-Bg $claudeExe $argv $cfg.chatCwd
  $script:pendingTb = Add-Msg 'Thinking…' $false
  $BtnSend.IsEnabled = $false; Set-Status 'Thinking…' '#ECC86E'; Talk 'Let me think…'
}
function Open-Target($t) {
  switch ($t.Kind) {
    'chat' { Open-LastChat }
    'code' { Start-Process code -ArgumentList "`"$($t.Target)`"" -WindowStyle Hidden }
    default { Start-Process $t.Target }
  }
}

function Toggle-Mic {
  if ($script:rec) { Stop-Mic; return }
  if ($script:sttJob) { return }
  if (-not $script:micName) {
    $m = [regex]::Match((ffmpeg -hide_banner -list_devices true -f dshow -i dummy 2>&1 | Out-String), '"([^"]+)" \(audio\)')
    if (-not $m.Success) { [void](Add-Msg 'No microphone found.' $false); return }
    $script:micName = $m.Groups[1].Value
  }
  Wake
  $script:wav = "$env:TEMP\dauhu_rec.wav"
  $script:rec = Start-Bg 'ffmpeg' @('-hide_banner', '-loglevel', 'error', '-y', '-f', 'dshow', '-i', "audio=$script:micName", '-ac', '1', '-ar', '16000', $script:wav) -KeepStdin
  $MicIcon.Text = [char]0xE71A; $BtnMic.Background = '#CCD62C1F'; Set-Status 'Listening… press the red button when done' '#F27A7A'
  Talk 'I''m listening…'
}
function Stop-Mic {
  $r = $script:rec; $script:rec = $null
  try { $r.P.StandardInput.Write('q'); $r.P.StandardInput.Flush() } catch {}
  if (-not $r.P.WaitForExit(3000)) { $r.P.Kill() }
  $MicIcon.Text = [char]0xE720; $BtnMic.ClearValue([Windows.Controls.Control]::BackgroundProperty); $BtnMic.IsEnabled = $false
  Set-Status 'Transcribing…' '#ECC86E'
  $script:sttJob = Start-Bg $pythonExe @("$PSScriptRoot\stt.py", $script:wav)
}

# gọi 4 lần/giây: nhận kết quả Claude / ghi âm / chuyển giọng thành chữ
function Update-Jobs {
  $j = $script:claudeJob
  if ($j -and $j.P.HasExited -and $j.Out.IsCompleted) {
    $script:claudeJob = $null; $BtnSend.IsEnabled = $true; Set-Status 'Ready'
    $json = ($j.Out.Result -split "`n" | Where-Object { $_ -match '^\s*\{' } | Select-Object -Last 1)
    try {
      $r = $json | ConvertFrom-Json
      if ($r.session_id) { $cfg.chatSession = $r.session_id }
      $text = $r.is_error ? (Tr 'Error: {0}') -f $r.result : [string]$r.result
    } catch { $text = (Tr 'Error: {0}') -f ($j.Err.Result + $j.Out.Result).Trim() }
    if ($text -match 'No conversation found') { $cfg.chatSession = '' }   # phiên cũ mất thì lần sau tạo mới
    Save-Data
    $sp = Split-Reply $text
    $script:pendingTb.Text = $sp.Text ? $sp.Text : (Tr '(done)'); $Scroll.ScrollToEnd()
    foreach ($t in $sp.Targets) { Open-Target $t }
    if (-not $chat.IsVisible) { $script:unread = $true; Talk ($sp.Text.Length -gt 90 ? $sp.Text.Substring(0, 90) + '… ' + (Tr '(click me to read)') : $sp.Text) }
    else { Start-Act 'wink' }
  } elseif ($j -and ((Get-Date) - $j.Start).TotalMinutes -gt 5) {
    $j.P.Kill($true); $script:pendingTb.Text = Tr 'Took over 5 minutes, I stopped it.'; $script:claudeJob = $null; $BtnSend.IsEnabled = $true; Set-Status 'Ready'
  }
  if ($script:rec -and ((Get-Date) - $script:rec.Start).TotalSeconds -gt 60) { Stop-Mic }   # ghi tối đa 60 giây
  $s = $script:sttJob
  if ($s -and $s.P.HasExited -and $s.Out.IsCompleted) {
    $script:sttJob = $null; $BtnMic.IsEnabled = $true; Set-Status 'Ready'
    $heard = $s.Out.Result.Trim()
    if ($heard) { Send-Chat $heard } else { Talk 'Didn''t catch that, say it again?'; if ($s.Err.Result -match 'Error') { [void](Add-Msg ((Tr 'Speech error: {0}') -f $s.Err.Result.Trim()) $false) } }
  }
}

$BtnSend.Add_Click({ Send-Chat $ChatInput.Text })
$BtnMic.Add_Click({ Toggle-Mic })
$BtnVs.Add_Click({ Open-LastChat })
$BtnNew.Add_Click({ $cfg.chatSession = ''; Save-Data; $Msgs.Children.Clear(); [void](Add-Msg 'Started a new conversation.' $false) })
$ChatInput.Add_KeyDown({ if ($_.Key -eq 'Return' -and -not [Windows.Input.Keyboard]::Modifiers.HasFlag([Windows.Input.ModifierKeys]::Shift)) { $_.Handled = $true; Send-Chat $ChatInput.Text } })

# ---------- lịch Google (tải nền mỗi 10 phút) + nhắc nhở đến hạn ----------
$http = [System.Net.Http.HttpClient]::new(); $http.Timeout = [TimeSpan]::FromSeconds(20)
$script:icsTask = $null; $script:events = @(); $script:nextFetch = 0; $script:calErr = $null
$notified = [Collections.Generic.HashSet[string]]::new()

# ---------- Hmm-management: task của tôi qua /api/widget (token pm_ mức Đọc, tải mỗi 5 phút) ----------
$hmmHttp = [System.Net.Http.HttpClient]::new(); $hmmHttp.Timeout = [TimeSpan]::FromSeconds(20)
$script:hmmTask = $null; $script:hmmBody = $null; $script:hmmEvents = @(); $script:hmmNext = 0; $script:hmmErr = $null
$en = [cultureinfo]::GetCultureInfo('en-US')
# token lưu mã hoá DPAPI (chỉ tài khoản Windows này giải được)
function Get-HmmToken {
  if ($Demo -or $cfg.hmmUrl -notmatch '^https://\S+$') { return $null }
  if ($cfg.hmmToken) { try { return [Net.NetworkCredential]::new('', (ConvertTo-SecureString $cfg.hmmToken)).Password } catch {} }
  return $null
}
function Set-Hmm {
  $a = Ask 'Connect Hmm-management' @(
    'Read-level pm_… token (Hmm > Account > MCP access > Create token). Leave empty to keep the current one; type "off" to disconnect.',
    'App URL') @('', $cfg.hmmUrl)
  if (-not $a) { return }
  $tok = $a[0].Trim()
  $url = $a[1].Trim().TrimEnd('/')
  if ($tok -ne 'off' -and ($url -cnotmatch '^https://[^/?#@\s]+(?:/[^?#\s]*)?$' -or
      -not [Uri]::IsWellFormedUriString($url, 'Absolute') -or
      (-not $tok -and ($url -cne $cfg.hmmUrl -or -not $cfg.hmmToken)))) {
    Talk 'Enter the HTTPS app URL and a token for this server.'
    return
  }
  if ($tok -eq 'off') { $cfg.hmmToken = ''; $script:hmmEvents = @(); Talk 'Hmm disconnected.' }
  elseif ($tok) {
    if ($tok -notmatch '^pm_\S+$') { Talk 'The Hmm token must start with pm_.'; return }
    $cfg.hmmToken = ConvertTo-SecureString $tok -AsPlainText -Force | ConvertFrom-SecureString
  }
  if ($tok -ne 'off') { $cfg.hmmUrl = $url }
  Save-Data; $script:hmmErr = $null; $script:hmmNext = 0
  if ($tok -ne 'off') { Talk 'Connecting to Hmm…' }
}
function Update-Clock([datetime]$now) {
  $vi = $cfg.lang -eq 'vi'; $ClockTime.Text = $now.ToString('HH:mm'); $DateNum.Text = $now.ToString('dd'); $ClockDate.Text = $vi ? $weekVi[[int]$now.DayOfWeek] : $now.ToString('ddd', $en).ToUpper()
  $ClockTime.Parent.ToolTip = $now.ToString('dddd, d MMMM yyyy', ($vi ? [cultureinfo]'vi-VN' : $en))
}
function Update-Hmm([datetime]$now) {
  # tải nền: SendAsync → đọc nội dung → phân tích
  if (-not $script:hmmTask -and -not $script:hmmBody -and $script:t -ge $script:hmmNext) {
    $script:hmmNext = $script:t + 20 * 300
    $tok = Get-HmmToken
    if ($tok) {
      $req = [Net.Http.HttpRequestMessage]::new([Net.Http.HttpMethod]::Get, "$($cfg.hmmUrl)/api/widget")
      $req.Headers.Authorization = [Net.Http.Headers.AuthenticationHeaderValue]::new('Bearer', $tok)
      $script:hmmTask = $hmmHttp.SendAsync($req)
    }
  }
  if ($script:hmmTask -and $script:hmmTask.IsCompleted) {
    if ($script:hmmTask.Status -ne 'RanToCompletion') { $script:hmmErr = $script:hmmTask.Exception.InnerException.Message }
    elseif ($script:hmmTask.Result.IsSuccessStatusCode) { $script:hmmBody = $script:hmmTask.Result.Content.ReadAsStringAsync() }
    else {
      $code = [int]$script:hmmTask.Result.StatusCode
      $script:hmmErr = "HTTP $code" + ($code -in 401, 403 ? ' — ' + (Tr 'token invalid, expired or disabled') : '')
    }
    $script:hmmTask = $null
  }
  if ($script:hmmBody -and $script:hmmBody.IsCompleted) {
    $first = $script:hmmEvents.Count -eq 0 -and -not $script:hmmErr
    try { $script:hmmEvents = @(ConvertFrom-HmmFeed $script:hmmBody.Result); $script:hmmErr = $null } catch { $script:hmmErr = Tr 'Could not read Hmm data' }
    $script:hmmBody = $null
    if ($first -and -not $script:hmmErr) { Talk ((Tr 'Hmm connected: {0} tasks in the next 8 days.') -f @($script:hmmEvents | Where-Object { -not $_.Done }).Count) }
  }
  # chân: đồng hồ + ngày
  Update-Clock $now
}

# trả RAM thừa về cho Windows sau việc nặng (đóng bảng, đọc lịch…): đợi vài giây cho lắng rồi dọn một lần lúc bé rảnh, ~40 ms
$script:trimAt = 200
function Request-Trim { $script:trimAt = $script:t + 60 }
function Update-EverySecond {
  $now = Get-Date
  if ($script:trimAt -and $script:t -ge $script:trimAt -and -not $script:move -and -not $script:act -and -not $script:optWin -and -not $script:launchWin) { $script:trimAt = 0; [GC]::Collect(2, 'Aggressive', $true, $true) }
  $due = @($script:rem | Where-Object { $_.At -le $now })   # cả cái lỡ khi pet tắt
  foreach ($r in $due) {
    [void]$script:rem.Remove($r)
    if ($r.Kind -eq 'timer') { Push-Note 'Time''s up!' ($r.Msg ? $r.Msg : 'Your timer is done.') -Sound 'alarm' } else { Push-Note 'Reminder' $r.Msg -Snooze }
  }
  if ($due -or $script:saveLater) { Save-Data }
  Update-Sound $now
  Update-Board
  if ($cfg.icalUrl -and -not $script:icsTask -and $script:t -ge $script:nextFetch) {
    $script:icsTask = $http.GetStringAsync($cfg.icalUrl); $script:nextFetch = $script:t + 20 * 600
  }
  if ($script:icsTask -and $script:icsTask.IsCompleted) {
    if ($script:icsTask.Status -eq 'RanToCompletion') {
      $script:events = @(ConvertFrom-Ics $script:icsTask.Result $now.AddDays(-1) $now.AddDays(7))
      $script:calErr = $null; Request-Trim
    } else { $script:calErr = $script:icsTask.Exception.InnerException.Message }
    $script:icsTask = $null
  }
  Update-Hmm $now
  if (-not $Demo) { Update-Battery $now }
  $hit = foreach ($e in @($script:events) + @($script:hmmEvents)) {
    if ($e.AllDay -or $e.Done -or -not $e.At) { continue }
    if ($now -ge $e.At.AddMinutes(-$cfg.leadMinutes) -and $now -lt $e.At.AddMinutes(1) -and $notified.Add("$($e.Uid)|$($e.At)")) { $e }
  }
  foreach ($g in $hit | Sort-Object At | Group-Object At) {   # cùng giờ thì gộp một thông báo
    $hmm = @($g.Group | Where-Object Src -eq 'Hmm').Count
    Push-Note ($hmm -eq 0 ? 'Calendar · up next' : ($hmm -eq $g.Count ? 'Hmm · up next' : 'Coming up')) (Format-Alert $g.Group)
  }
}

# ---------- ảnh soát giao diện (chỉ -Demo) ----------
function Save-Snap([string]$name, [int]$dpi = 192) {
  $w.UpdateLayout()   # không có thì ảnh chụp hình của khung trước
  $W2 = [int]$w.Width; $H2 = [int]$w.Height; $k = $dpi / 96
  $r = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]($W2 * $k), [int]($H2 * $k), $dpi, $dpi, [Windows.Media.PixelFormats]::Pbgra32)
  $dv = [Windows.Media.DrawingVisual]::new(); $dc = $dv.RenderOpen()
  $dc.DrawRectangle([Windows.Media.BrushConverter]::new().ConvertFromString('#1D2622'), $null, [Windows.Rect]::new(0, 0, $W2, $H2)); $dc.Close()
  $r.Render($dv); $r.Render($w.Content)
  $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new(); $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($r))
  $fs = [IO.File]::Create("$env:TEMP\pet_demo_$name.png"); $enc.Save($fs); $fs.Close()
}
function Write-Cpu([string]$what) { [Console]::Error.WriteLine(('CPU of one core, {0}: {1:P0}' -f $what, (((Get-Process -Id $PID).TotalProcessorTime - $script:cpu).TotalSeconds / ((Get-Date) - $script:cpuT).TotalSeconds))) }
function Save-Lens([string]$name) {   # đúng nội dung đang hiện trong mặt kính
  $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new(); $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($script:lensBmp)); $fs = [IO.File]::Create("$env:TEMP\pet_demo_lens_$name.png"); $enc.Save($fs); $fs.Close()
}
function Save-Screen([string]$name) {   # vùng 620x620 quanh bé, đúng như mắt thấy
  $c = $w.PointToScreen([Windows.Point]::new($w.Width / 2, $w.Height / 2)); $n = 620
  $buf = [PetScreen]::Grab([int]$c.X - 310, [int]$c.Y - 400, $n, $n, $true)
  $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new(); $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create([Windows.Media.Imaging.BitmapSource]::Create($n, $n, 96, 96, [Windows.Media.PixelFormats]::Bgr32, $null, $buf, $n * 4)))
  $fs = [IO.File]::Create("$env:TEMP\pet_demo_$name.png"); $enc.Save($fs); $fs.Close()
}
function Save-ChatShot {
  Add-Type -AssemblyName System.Drawing
  $k = [Windows.PresentationSource]::FromVisual($chat).CompositionTarget.TransformToDevice.M11
  $bmp = [Drawing.Bitmap]::new([int]($chat.ActualWidth * $k), [int]($chat.ActualHeight * $k)); $g = [Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen([int]($chat.Left * $k), [int]($chat.Top * $k), 0, 0, $bmp.Size); $bmp.Save("$env:TEMP\pet_demo_chat.png"); $g.Dispose(); $bmp.Dispose()
}
function Step-Demo([int]$t) {
  if ($DemoSkin -in 'neon', 'mini') {   # 5 màu theo thời gian còn lại
    if ($t % 10 -ne 0 -or $t -gt 60) { return }
    if ($t -gt 10) { Save-Snap "$DemoSkin$($t / 10 - 1)" }
    if ($t -eq 60) { $w.Close(); return }
    $left = @(39, 28, 20, 9, 4)[$t / 10 - 1]; $script:rem.Clear()
    [void]$script:rem.Add([pscustomobject]@{ At = (Get-Date).AddMinutes($left); Msg = 'Render V2 and export the final TVC master'; Kind = 'timer'; Start = (Get-Date).AddMinutes($left - 40) }); Update-Board
    if ($DemoSkin -eq 'mini') { Set-Skin @('tofu', 'ghost', 'axo', 'tofu', 'axo')[$t / 10 - 1]; $script:minKey = $script:boardKey; Update-Board; if ($t -eq 50) { Talk 'Have a sip of water to cool down.' } }
    return
  }
  if ($DemoSkin -eq 'edges') {   # suốt lúc bung icon, không điểm ảnh nào được chạm mép cửa sổ (chạm = bị cắt)
    if ($t -eq 1) { $script:cut = @{}; $script:round = -1 }
    $q = $t % 60
    if ($q -eq 5) { $script:round++; if ($script:round -eq $skins.Count * 2) { [Console]::Error.WriteLine('edges checked, cut: ' + ($script:cut.Count ? (($script:cut.GetEnumerator() | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Value)" }) -join '; ') : 'none')); $w.Close(); return }
      $script:big = $script:round -lt $skins.Count; Set-Skin @($skins.Keys)[$script:round % $skins.Count]; Set-PetSize ($script:big ? 1 : 0.5); $w.Left = 800; $w.Top = 450
      $all = @(Get-InstalledApps); $cfg.apps = @($all | Select-Object -First ($script:big ? 6 : 19)); Toggle-Launcher }
    if ($q -gt 5 -and $q -lt 55) {
      foreach ($win in @($w, $script:launchWin)) { if (-not $win) { continue }
        $win.UpdateLayout(); $pw = [int]$win.Width; $ph = [int]$win.Height; $bmp = [Windows.Media.Imaging.RenderTargetBitmap]::new($pw, $ph, 96, 96, [Windows.Media.PixelFormats]::Pbgra32); $bmp.Render($win.Content)
        $px = [byte[]]::new($pw * $ph * 4); $bmp.CopyPixels($px, $pw * 4, 0); $side = @{ top = 0; bottom = 0; left = 0; right = 0 }
        for ($i = 0; $i -lt $pw; $i += 2) { $side.top = [Math]::Max($side.top, [int]$px[$i * 4 + 3]); $side.bottom = [Math]::Max($side.bottom, [int]$px[(($ph - 1) * $pw + $i) * 4 + 3]) }
        for ($i = 0; $i -lt $ph; $i += 2) { $side.left = [Math]::Max($side.left, [int]$px[$i * $pw * 4 + 3]); $side.right = [Math]::Max($side.right, [int]$px[($i * $pw + $pw - 1) * 4 + 3]) }
        foreach ($sd in $side.Keys) { if ($side[$sd] -gt 12) { $id = "$(($win -eq $w) ? 'pet' : 'icons') $($script:skin) x$($cfg.petScale) $sd"; $script:cut[$id] = [Math]::Max([int]$script:cut[$id], $side[$sd]) } } }
    }
    if ($q -eq 30 -and ($script:skin -eq 'wukong' -or $heroes.Contains($script:skin))) { Start-Act $pet.Acts[$script:big ? 1 : 0] }
    if ($q -eq 55) { Close-Launcher }
    return
  }
  if ($DemoSkin -eq 'place') {
    function Test-It([bool]$ok, [string]$what) { [Console]::Error.WriteLine(($ok ? 'ok   ' : 'FAIL ') + $what) }
    function Get-Here { [Windows.Forms.Screen]::FromHandle([Windows.Interop.WindowInteropHelper]::new($w).Handle).DeviceName }
    switch ($t) {
      1 { $script:fgSelf = [uint32]0; $cfg.dodge = $false   # 0: để cửa sổ mẫu của chính bản thử được tính là cửa sổ làm việc
          $script:tw = [Windows.Window]@{ Title = 'place test'; Left = 700; Top = 100; Width = 1150; Height = 950; Background = '#22332C' }
          $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $w.Left = $a.Right - $w.Width - 20; $w.Top = $a.Bottom - $w.Height - 60; $script:tw.ShowActivated = $false; $script:tw.Show(); $script:h0 = Get-Here
          $script:fgFake = { $o = $script:tw; if ($script:fullNow) { $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds; 7, ($b.X - 8), ($b.Y - 8), ($b.Right + 8), ($b.Bottom + 8) } else { 7, [int]$o.Left, [int]$o.Top, [int]($o.Left + $o.Width), [int]($o.Top + $o.Height) } } }
      32 { Test-It ((Get-Here) -eq $script:h0) 'dodge off: stays put' }
      33 { $cfg.dodge = $true; $script:onAt = $clock.Elapsed.TotalMilliseconds; $script:firstMove = 0.0; $script:gaps = [Collections.Generic.List[double]]::new(); $script:lastV = 0.0; $script:path = [Collections.Generic.List[double]]::new()
           $script:watch = [EventHandler]{ $m = $clock.Elapsed.TotalMilliseconds; if ($script:move) { $script:path.Add($w.Left); if (-not $script:firstMove) { $script:firstMove = $script:move.At - $script:onAt; $script:firstDur = $script:move.Dur } }; if ($script:frameAt -ne $script:lastV) { $script:gaps.Add($script:frameAt - $script:lastV); $script:lastV = $script:frameAt } }
           [Windows.Media.CompositionTarget]::add_Rendering($script:watch) }
      60 { Test-It ($script:moves -gt 0 -and -not $script:move) ('dodge on: reacted after {0:N0} ms, move took {1:N0} ms' -f $script:firstMove, $script:firstDur); Test-It ((Get-Here) -eq $script:h0) 'normal window: stays on this screen'
           $r1 = [Drawing.Rectangle]::new([int]$w.Left + 28, [int]$w.Top + 95, 204, 235); $r2 = [Drawing.Rectangle]::new([int]$script:tw.Left, [int]$script:tw.Top, [int]$script:tw.Width, [int]$script:tw.Height); Test-It ((Get-Overlap $r1 $r2) -eq 0) 'new spot is clear of the window'
           $script:fullNow = $true }
      110 { [Windows.Media.CompositionTarget]::remove_Rendering($script:watch); $g = @($script:gaps | Select-Object -Skip 2 | Sort-Object)
            [Console]::Error.WriteLine(('frames: {0:N0} fps, median {1:N0} ms, worst 5% {2:N0} ms; positions during moves: {3}' -f (1000 / ($g | Measure-Object -Average).Average), $g[[int]($g.Count / 2)], $g[[int]($g.Count * 0.95)], $script:path.Count))
            Test-It (-not $script:move -and (Get-Here) -ne $script:h0) "full screen: ran to $(Get-Here)"; $script:fullNow = $false
            $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $w.Left = $a.Right - $w.Width - 20; $w.Top = $a.Bottom - $w.Height - 60; $script:dodgeHold = $script:lastFg }
      145 { Test-It ((Get-Here) -eq $script:h0) 'dragged back by hand: respects that'; $cfg.onTop = $false }
      155 { Test-It (-not $w.Topmost) 'not on top while a window covers it'; $script:fgSelf = [uint32]$PID   # từ đây bỏ qua cửa sổ mẫu; tìm một chỗ đang lộ nền desktop, không động vào cửa sổ của người dùng
            $script:spot = $null; foreach ($sc in [Windows.Forms.Screen]::AllScreens.WorkingArea) { for ($x = $sc.X + 130; $x -lt $sc.Right - 130; $x += 60) { for ($y = $sc.Y + 220; $y -lt $sc.Bottom - 120; $y += 60) { if (-not $script:spot -and [PetWin]::DesktopAt($x, $y, $PID)) { $script:spot = @($x, $y) } } } }
            if ($script:spot) { $w.Left = $script:spot[0] - $w.Width / 2; $w.Top = $script:spot[1] - $w.Height * 0.65 } }
      180 { if ($script:spot) { Test-It ($w.Topmost -and $script:onDesk) 'shows up where the desktop is visible' } else { [Console]::Error.WriteLine('skip  no visible desktop right now') }
            $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; $w.Left = $a.Right - $w.Width - 20; $w.Top = $a.Bottom - $w.Height - 60; $script:fgSelf = [uint32]0 }
      215 { Test-It (-not $w.Topmost) 'hides again when back at work'; Push-Note 'Reminder' 'test' }
      225 { Test-It ($w.Topmost) 'a reminder still comes to the front'; $script:tw.Close(); $w.Close() }
    }
    return
  }
  if ($DemoSkin -eq 'blink') {   # chụp liên tiếp lúc tốc biến + 2 tàu ở bảng và viên thu nhỏ
    switch ($t) {
      2 { $script:tw = [Windows.Window]@{ Title = 'blink test'; WindowStyle = 'None'; Left = 100; Top = 60; Width = 1000; Height = 620; Topmost = $true; ShowActivated = $false; Background = '#1D2622' }; $script:tw.Show(); $w.Topmost = $false; $w.Topmost = $true; $w.Left = 180; $w.Top = 240 }
      20 { $script:shots = @(); $script:t0 = $clock.Elapsed.TotalMilliseconds; Move-Pet 700 200 -Run -How 'flash'
           $script:cam = [Windows.Threading.DispatcherTimer]::new(); $script:cam.Interval = [TimeSpan]::FromMilliseconds(40); $script:cam.Add_Tick({ $script:shots += , @(($clock.Elapsed.TotalMilliseconds - $script:t0), [PetScreen]::Grab(100, 60, 1000, 620, $true)); if ($script:shots.Count -ge 9) { $script:cam.Stop() } }); $script:cam.Start() }
      45 { [Console]::Error.WriteLine("landed: $([int]$w.Left),$([int]$w.Top) opacity $($w.Opacity), effect windows hidden: $(-not $flashOut.Win.IsVisible -and -not $flashIn.Win.IsVisible)"); $q = 0
           foreach ($x in $script:shots) { $q++; $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new(); $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create([Windows.Media.Imaging.BitmapSource]::Create(1000, 620, 96, 96, [Windows.Media.PixelFormats]::Bgr32, $null, $x[1], 4000))); $fs = [IO.File]::Create("$env:TEMP\pet_demo_blink$q.png"); $enc.Save($fs); $fs.Close(); [Console]::Error.WriteLine("shot $q at $([int]$x[0]) ms") }
           $script:tw.Close(); [void]$script:rem.Add([pscustomobject]@{ At = (Get-Date).AddMinutes(20); Msg = 'Render V2 and export master'; Kind = 'timer'; Start = (Get-Date).AddMinutes(-20) }); Update-Board; Set-Ship 'coral' }
      55 { Save-Snap 'ship1' 288; Set-Ship 'mint' }
      60 { Save-Snap 'ship2' 288; $script:minKey = $script:boardKey; Update-Board; Set-Ship 'coral' }
      66 { Save-Snap 'ship3' 288; Set-Ship 'mint'; Talk 'Have a sip of water to cool down.' }
      72 { Save-Snap 'ship4' 288; $w.Close() }
    }
    return
  }
  if ($DemoSkin -in 'slide', 'portal') {   # chụp liên tiếp một lần né; lần hai bị ngắt giữa chừng (người dùng nắm lấy bé) thì mọi thứ phải về như cũ
    switch ($t) {
      2 { $script:tw = [Windows.Window]@{ Title = 'dash test'; WindowStyle = 'None'; Left = 100; Top = 60; Width = 1000; Height = 620; Topmost = $true; ShowActivated = $false; Background = '#1D2622' }; $script:tw.Show(); $w.Topmost = $false; $w.Topmost = $true; Set-Skin 'ghost'; $w.Left = 130; $w.Top = 250 }
      20 { $script:shots = @(); $script:n0 = $script:frames; $script:t0 = $clock.Elapsed.TotalMilliseconds; Move-Pet 740 170 -Run -How $DemoSkin; $script:cost = $clock.Elapsed.TotalMilliseconds - $script:t0
           $script:cam = [Windows.Threading.DispatcherTimer]::new(); $script:cam.Interval = [TimeSpan]::FromMilliseconds(($DemoSkin -eq 'slide' ? 40 : 85)); $script:cam.Add_Tick({ $script:shots += , @(($clock.Elapsed.TotalMilliseconds - $script:t0), [PetScreen]::Grab(100, 60, 1000, 620, $true)); if ($script:shots.Count -ge 15) { $script:cam.Stop() } }); $script:cam.Start() }
      60 { $ok = [int]$w.Left -eq 740 -and [int]$w.Top -eq 170 -and [Math]::Abs($w.Opacity - 0.85) -lt 0.01 -and $w.Content.RenderTransform.Value.M11 -eq $cfg.petScale -and -not @($fxWins | Where-Object IsVisible).Count
           [Console]::Error.WriteLine(($ok ? 'ok   ' : 'FAIL ') + "landed, full size, effects gone (start cost $([int]$script:cost) ms)"); $q = 0
           foreach ($x in $script:shots) { $q++; $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new(); $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create([Windows.Media.Imaging.BitmapSource]::Create(1000, 620, 96, 96, [Windows.Media.PixelFormats]::Bgr32, $null, $x[1], 4000))); $fs = [IO.File]::Create(("$env:TEMP\pet_demo_$DemoSkin{0:00}.png" -f $q)); $enc.Save($fs); $fs.Close() }
           [Console]::Error.WriteLine('shots at ' + (($script:shots | ForEach-Object { [int]$_[0] }) -join ', ') + ' ms') }
      68 { Move-Pet 200 250 -Run -How $DemoSkin }
      ($DemoSkin -eq 'slide' ? 71 : 75) { Stop-Move }
      105 { $ok = [Math]::Abs($w.Opacity - 0.85) -lt 0.01 -and $w.Content.RenderTransform.Value.M11 -eq $cfg.petScale -and -not @($fxWins | Where-Object IsVisible).Count; [Console]::Error.WriteLine(($ok ? 'ok   ' : 'FAIL ') + 'interrupted halfway: pet is whole again, effects gone'); $script:tw.Close(); $w.Close() }
    }
    return
  }
  if ($DemoSkin -eq 'tasks') {   # nhiều việc cùng lúc: chuyển qua lại, gộp thông báo, danh sách theo giờ
    function Test-It([bool]$ok, [string]$what) { [Console]::Error.WriteLine(($ok ? 'ok   ' : 'FAIL ') + $what) }
    function Send-Down($el) { $a = [Windows.Input.MouseButtonEventArgs]::new([Windows.Input.Mouse]::PrimaryDevice, 0, 'Left'); $a.RoutedEvent = [Windows.UIElement]::MouseLeftButtonDownEvent; $el.RaiseEvent($a) }
    $ev = { param($msg, $a, $b, $src = 'Hmm') $o = (Get-Date -Second 0 -Millisecond 0); [pscustomobject]@{ At = $o.AddMinutes($a); End = $o.AddMinutes($b); Msg = $msg; Project = 'Errands and shopping'; AllDay = $false; Done = $false; Color = '#e76624'; Uid = "demo|$msg"; Src = $src } }
    switch ($t) {
      5 { Set-Skin 'axo'; $script:hmmEvents = @((& $ev 'Task A' -20 25), (& $ev 'Task B' -10 40), (& $ev 'Task C' -5 60)); Update-Board; Test-It ($BoardMsg.Text -eq 'Task A' -and $BoardCount.Text -eq '1/3' -and $NavNext.Visibility -eq 'Visible') 'three tasks: soonest end first, 1/3' }
      12 { Save-Snap 'tasks1'; Send-Down $NavNext; Test-It ($BoardMsg.Text -eq 'Task B' -and $BoardCount.Text -eq '2/3' -and $BoardCount.ToolTip -match 'Task A' -and $BoardCount.ToolTip -match 'Task C' -and $BoardCount.ToolTip -notmatch 'Task B') 'right triangle: next task, tooltip lists the others' }
      14 { Update-EverySecond; Test-It ($BoardMsg.Text -eq 'Task B') 'stays on the chosen task'; Send-Down $NavPrev; Send-Down $NavPrev; Test-It ($BoardMsg.Text -eq 'Task C') 'left triangle wraps around'; Send-Down $BoardCount; Test-It ($BoardMsg.Text -eq 'Task A') 'clicking the count also moves on' }
      16 { Add-Rem (Get-Date).AddMinutes(20) 'render' 'timer'; Test-It ($BoardMsg.Text -eq 'render' -and $BoardCount.Text -eq '1/4') 'a new timer shows first'; $script:rem[0].At = (Get-Date).AddMinutes(95); Update-Board }
      17 { Save-Snap 'tasks3'; Send-Down $NavNext; Test-It ($BoardMsg.Text -eq 'Task A' -and $BtnX.Visibility -ne 'Visible') 'tasks can be reached behind the timer' }
      18 { $BtnMin.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent)); Test-It ($MiniPill.Visibility -eq 'Visible' -and $MiniPill.ToolTip -match 'Task B') 'minimized pill lists the others too' }
      20 { $script:rem.Clear(); $script:hmmEvents = @(& $ev 'Task A' -20 25); $script:minKey = ''; Update-Board; Test-It ($BoardCount.Text -eq '' -and $NavNext.Visibility -ne 'Visible') 'one task: no triangles' }
      22 { $script:events = @((& $ev 'Weekly review' 5 30 'cal'), (& $ev 'Client call about the DQM 3PN edit' 5 30 'cal'), (& $ev 'Standup' 5 30 'cal')); $script:hmmEvents = @((& $ev 'Standup' 5 30), (& $ev 'Export V2' 5 30)); Update-EverySecond; Test-It ($script:notes.Count -eq 1 -and $script:notes[0].Title -eq 'Coming up' -and @($script:notes[0].Msg -split "`n").Count -eq 4) 'same start: one merged notice, duplicate counted once'; Update-EverySecond; Test-It ($script:notes.Count -eq 1) 'announced only once' }
      24 { Test-It ($script:lastSound -eq 'bell') 'calendar notice rings the bell'; $script:lastSound = ''; $script:notes[0].At = (Get-Date).AddSeconds(-61); Update-EverySecond; $r1 = $script:lastSound; $script:lastSound = ''; $script:notes[0].At = (Get-Date).AddSeconds(-200); Update-EverySecond; Test-It ($r1 -eq 'bell' -and -not $script:lastSound) 'rings once more after a minute, then stops' }
      26 { Add-Rem (Get-Date).AddSeconds(-1) 'done' 'timer'; Update-EverySecond; $on = $script:lastSound -eq 'alarm' -and $script:alarmEnd; Play-Sound 'soft'; Test-It ($on -and $script:lastSound -eq 'alarm') 'timer starts the alarm, softer sounds do not cut in'
           $BtnOk.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent)); Test-It (-not $script:alarmEnd) 'OK stops the alarm'; Play-Sound 'alarm'; $script:alarmEnd = (Get-Date).AddSeconds(-1); Update-EverySecond; Test-It (-not $script:alarmEnd) 'alarm stops by itself after 30 s' }
      30 { Save-Snap 'tasks2'; $script:notes.Clear(); Add-Rem (Get-Date).AddMinutes(3) 'early' 'remind'
           $script:probe = [Windows.Threading.DispatcherTimer]::new(); $script:probe.Interval = [TimeSpan]::FromMilliseconds(500)
           $script:probe.Add_Tick({ $script:probe.Stop(); $dlg = [Windows.PresentationSource]::CurrentSources | ForEach-Object RootVisual | Where-Object { $_ -is [Windows.Window] -and $_.Title -eq 'Coming up' }
             $box = $dlg.FindName('Panel').Children | Where-Object { $_ -is [Windows.Controls.ListBox] }; $got = @($box.Items | ForEach-Object { [string]$_.Content }); Test-It ($got.Count -eq 6 -and $got[0] -match 'early' -and -not (Compare-Object $got ($got | Sort-Object { $_.Substring(0, 5) }) -SyncWindow 0)) 'coming up: one list in time order'; $dlg.Close() })
           $script:probe.Start(); Show-Upcoming; $w.Close() }
    }
    return
  }
  if ($DemoSkin -eq 'options') {   # bấm giả lập trong bảng tùy chọn
    function Test-It([bool]$ok, [string]$what) { [Console]::Error.WriteLine(($ok ? 'ok   ' : 'FAIL ') + $what) }
    function Find-In($v, [scriptblock]$test) { for ($q = 0; $q -lt [Windows.Media.VisualTreeHelper]::GetChildrenCount($v); $q++) { $c = [Windows.Media.VisualTreeHelper]::GetChild($v, $q); if (& $test $c) { $c } else { Find-In $c $test } } }
    function Send-Up($el) { $a = [Windows.Input.MouseButtonEventArgs]::new([Windows.Input.Mouse]::PrimaryDevice, 0, 'Left'); $a.RoutedEvent = [Windows.UIElement]::MouseLeftButtonUpEvent; $el.RaiseEvent($a) }
    function Save-Panel([string]$name) {
      $o = $script:optWin; $o.UpdateLayout(); $pw = [int]$o.ActualWidth; $ph = [int]$o.ActualHeight; $bmp = [Windows.Media.Imaging.RenderTargetBitmap]::new($pw * 2, $ph * 2, 192, 192, [Windows.Media.PixelFormats]::Pbgra32)
      $dv = [Windows.Media.DrawingVisual]::new(); $dc = $dv.RenderOpen(); $dc.DrawRectangle([Windows.Media.Brushes]::DimGray, $null, [Windows.Rect]::new(0, 0, $pw, $ph)); $dc.Close(); $bmp.Render($dv); $bmp.Render($o.Content)
      $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new(); $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp)); $fs = [IO.File]::Create("$env:TEMP\pet_demo_$name.png"); $enc.Save($fs); $fs.Close()
    }
    if ($script:optWin -eq $null -and $t -gt 6 -and $t -lt 40) { Show-Options }   # người dùng bấm chỗ khác làm bảng tự đóng
    switch ($t) {
      5 { $script:batts = @([PetBatteryInfo]@{ Id = 'a'; Name = 'G304 Lightspeed Wireless Gaming Mouse'; Percent = 90 }, [PetBatteryInfo]@{ Id = 'b'; Name = 'CORSAIR HS70 Wireless Gaming Headset'; Percent = 15 }); $cfg.apps = @([pscustomobject]@{ name = 'File Explorer'; id = 'Microsoft.Windows.Explorer' }, [pscustomobject]@{ name = 'Visual Studio Code'; id = 'Microsoft.VisualStudioCode' }); $w.Left = 900; $w.Top = 500; Show-Options; Test-It ([bool]$script:optWin) 'panel opens' }
      10 { Save-Panel 'opt-en'; $b = Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'wukong' }; Send-Up $b; Test-It ($script:skin -eq 'wukong') 'picking a pet picture switches pet' }
      15 { $sl = Find-In $script:optWin { $args[0] -is [Windows.Controls.Slider] -and $args[0].Maximum -gt 1 }; $edge = $w.Left + $w.Width; $sl.Value = 0.8; Test-It ($cfg.petScale -eq 0.8 -and [Math]::Abs($w.Width - $baseW * 0.8) -lt 1 -and [Math]::Abs($w.Left + $w.Width - $edge) -lt 1) 'slider resizes, bottom-right corner stays' }
      20 { $b = Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'dodge' }; Send-Up $b; Test-It (-not $cfg.dodge) 'switch turns dodge off' }
      25 { $b = Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'vi' }; Send-Up $b; Talk 'Sit up straight!'; Test-It ($Say.Text -eq 'Thẳng lưng lên nào.' -and $BtnSnooze.Content -eq "Báo lại 5'" -and $ClockDate.Text -match '^(T\d|CN)$') "Vietnamese everywhere: '$($Say.Text)', $($ClockDate.Text)" }
      32 { Save-Panel 'opt-vi'; $b = @(Find-In $script:optWin { $args[0] -is [Windows.Controls.TextBlock] -and $args[0].Text -eq 'Hẹn giờ' }); Test-It ($b.Count -eq 1) 'tiles are translated' }
      34 { $grip = Find-In $script:optWin { $args[0].Cursor -eq [Windows.Input.Cursors]::SizeAll }; $no = @(Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -in 'wukong', 'close', 'timer', 'dodge', 'vi' }) + @(Find-In $script:optWin { $args[0] -is [Windows.Controls.Slider] })
           Test-It ($grip -and (Test-DragSpot $grip) -and $no.Count -eq 7 -and -not @($no | Where-Object { Test-DragSpot $_ }).Count) 'panel drags from empty space, not from buttons or slider' }
      35 { $sl = Find-In $script:optWin { $args[0] -is [Windows.Controls.Slider] -and $args[0].Maximum -eq 1 }; $sl.Value = 0.35; Send-Up (Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'mute' }); $script:lastSound = ''; Play-Sound 'bell'; $quiet = $cfg.mute -and -not $script:lastSound
           Send-Up (Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'mute' }); Test-It ($quiet -and -not $cfg.mute -and $cfg.volume -eq 0.35 -and $script:lastSound -eq 'bell') 'volume slider, mute silences, unmuting plays a sample' }
      36 { $was = $ChipIcon.Child -is [Windows.Controls.Image]; Send-Up (Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'timer' }); Test-It ($was -and $cfg.chip -eq 'timer' -and $Chip.ToolTip -eq 'Hẹn giờ' -and $ChipIcon.Child -is [Windows.Controls.TextBlock]) 'round button: VS Code logo by default, switches to timer'
           Send-Up (Find-In $script:optWin { $args[0].Tag -is [pscustomobject] -and $args[0].Tag.id -eq 'Microsoft.Windows.Explorer' }); Test-It ($Chip.ToolTip -eq 'File Explorer' -and $ChipIcon.Child -is [Windows.Controls.Image]) 'round button: can be an app' }
      42 { Send-Up (Find-In $script:optWin { $args[0].Tag -is [string] -and $args[0].Tag -eq 'close' }); Test-It (-not $script:optWin) 'close button closes the panel'; $d = Get-Content $dataFile -Raw | ConvertFrom-Json; Test-It ($d.lang -eq 'vi' -and $d.petSkin -eq 'wukong' -and $d.petScale -eq 0.8 -and -not $d.dodge -and $d.chip.id -eq 'Microsoft.Windows.Explorer' -and $d.volume -eq 0.35 -and $d.mute -eq $false) 'choices are saved'; $w.Close() }
    }
    return
  }
  if ($DemoSkin -eq 'clicks') {   # giả lập cú bấm bằng sự kiện WPF, không đụng chuột thật
    function Test-It([bool]$ok, [string]$what) { [Console]::Error.WriteLine(($ok ? 'ok   ' : 'FAIL ') + $what) }
    function Send-Click($el, $ev) { $a = [Windows.Input.MouseButtonEventArgs]::new([Windows.Input.Mouse]::PrimaryDevice, 0, 'Left'); $a.RoutedEvent = $ev; $el.RaiseEvent($a) }
    switch ($t) {
      10 { $w.Left = 700; $w.Top = 400; Toggle-Launcher; Test-It ([bool]$script:launchWin) 'launcher opens'; Test-It (@($cfg.apps).Count -ge 3) "default apps: $(@($cfg.apps).name -join ', ')"
           Test-It (-not @($script:launchWin.Content.Children | Where-Object { $_.Tag.app -and $_.Children[1] -isnot [Windows.Controls.Image] })) 'every app has a real icon' }
      30 { if (-not $script:launchWin) { $script:launchClosed = [datetime]::MinValue; Toggle-Launcher }   # người dùng vừa bấm chỗ khác nên kho tự đóng: mở lại
           Send-Click ($script:launchWin.Content.Children | Where-Object { $_.Tag.name -eq 'Magnifier' }) ([Windows.UIElement]::MouseLeftButtonUpEvent); Test-It ($script:mag -and -not $script:launchWin) 'Magnifier icon starts the lens and closes the launcher' }
      35 { Start-Pick; Test-It ([bool]$script:pickWin) 'pick layer shows' }
      38 { Send-Click $script:pickWin ([Windows.UIElement]::MouseLeftButtonDownEvent); Test-It ($script:magPin -and -not $script:pickWin) 'click pins the spot' }
      45 { Stop-Magnifier; $n = @($cfg.apps).Count; $x = Get-InstalledApps | Where-Object { $_.id -notin $cfg.apps.id } | Select-Object -First 1; Save-Shortcut $x; Save-Shortcut $x; Test-It (@($cfg.apps).Count -eq $n + 1) 'adding twice keeps one'
           Test-It (@((Get-Content $dataFile -Raw | ConvertFrom-Json).apps).Count -eq $n + 1) 'shortcuts are saved' }
      50 { $script:unread = $true; Toggle-Chat; Test-It ($chat.IsVisible -and -not $script:unread) 'chat opens and marks the reply as read'; $chat.Hide() }
      55 { $script:probe = [Windows.Threading.DispatcherTimer]::new(); $script:probe.Interval = [TimeSpan]::FromMilliseconds(700)
           $script:probe.Add_Tick({ $script:probe.Stop(); $dlg = [Windows.PresentationSource]::CurrentSources | ForEach-Object RootVisual | Where-Object { $_ -is [Windows.Window] -and $_.Title -eq 'Add a shortcut' }
             $list = $dlg.Tag.Tag; $all = $list.Items.Count; $dlg.Tag.Text = 'chrome'; Test-It ($all -gt 20 -and $list.Items.Count -ge 1 -and $list.Items.Count -lt 10) "picker lists $all apps, search 'chrome' finds $($list.Items.Count)"; $dlg.Close() })
           $script:probe.Start(); Add-Shortcut; $w.Close() }
    }
    return
  }
  if ($DemoSkin -eq 'mem') {   # RAM: vừa mở, sau khi dùng đủ các bảng và hiệu ứng, sau khi dọn
    function Write-Mem([string]$n) { $q = Get-Process -Id $PID; [Console]::Error.WriteLine(('{0,-12} working set {1,4} MB, private {2,4} MB' -f $n, [int]($q.WorkingSet64 / 1MB), [int]($q.PrivateMemorySize64 / 1MB))) }
    switch ($t) {
      2 { Set-Skin 'tofu'; Set-PetSize 1.5; $script:trimAt = 0 }
      40 { Write-Mem 'idle'; $script:bt = [PetBattery]::ReadAsync() }
      90 { Show-Options } 105 { Close-Options } 115 { Toggle-Launcher } 140 { Close-Launcher }
      155 { Move-Pet 300 300 -Run -How 'slide' } 175 { Move-Pet 900 300 -Run -How 'portal' }
      205 { foreach ($s in @($skins.Keys)) { Set-Skin $s }; Write-Mem 'after use'; Request-Trim }
      340 { Write-Mem 'trimmed'; [Console]::Error.WriteLine("trim done: $($script:trimAt -eq 0)"); $w.Close() }
    }
    return
  }
  if ($DemoSkin -like 'cpu-*') {   # đứng yên 4 giây sau khi khởi động xong
    switch ($t) { 2 { Set-Skin $DemoSkin.Substring(4) } 60 { $script:cpu = (Get-Process -Id $PID).TotalProcessorTime; $script:cpuT = Get-Date; $script:frames = 0 } 140 { Write-Cpu $DemoSkin; [Console]::Error.WriteLine(('   {0:N1} frames/s' -f ($script:frames / ((Get-Date) - $script:cpuT).TotalSeconds))); $w.Close() } }
    return
  }
  if ($DemoSkin -eq 'launch') {
    switch ($t) {
      10 { Set-PetSize 0.75; $w.Left = (Get-Area).Right - $w.Width - 5; $w.Top = (Get-Area).Bottom - $w.Height; $script:homeWas = $w.Left; Toggle-Launcher }
      24 { Save-Screen 'launch1' }
      46 { Save-Screen 'launch2' }
      60 { Close-Launcher }
      85 { [Console]::Error.WriteLine("back home: $([Math]::Abs($w.Left - $script:homeWas) -lt 1)"); $w.Close() }
    }
    return
  }
  if ($DemoSkin -eq 'lens') {   # cửa sổ mẫu có số ô; kính phải hiện đúng ô được ghim / ô nằm dưới kính, không lẫn hình bé
    switch ($t) {
      5 { $g = [Windows.Controls.Primitives.UniformGrid]@{ Columns = 12 }; 1..96 | ForEach-Object { [void]$g.Children.Add([Windows.Controls.TextBlock]@{ Text = "$_"; FontSize = 26; TextAlignment = 'Center'; Background = ($_ % 2 ? '#FFFFFF' : '#FFD9A0') }) }
          $script:tw = [Windows.Window]@{ Left = 200; Top = 150; Width = 1000; Height = 700; Topmost = $true; Content = $g; ShowActivated = $false; Title = 'lens test' }; $script:tw.Show(); $w.Topmost = $false; $w.Topmost = $true
          Set-Skin 'axo'; $w.Left = 560; $w.Top = 330 }
      10 { $script:cpu = (Get-Process -Id $PID).TotalProcessorTime; $script:cpuT = Get-Date }
      50 { Write-Cpu 'idle pet'
           Start-Magnifier; $o = $script:tw.Content.Children[0].PointToScreen([Windows.Point]::new(40, 18)); $script:magPin = @([int]$o.X, [int]$o.Y); Update-PinBtn }
      60 { $script:cpu = (Get-Process -Id $PID).TotalProcessorTime; $script:cpuT = Get-Date }
      100 { Write-Cpu 'magnifying'; Save-Lens 'pinned'; $script:magPin = $null; Update-PinBtn }
      106 { Save-Lens 'under'; Stop-Magnifier }
      112 { Save-Screen 'after'; $w.Close() }
    }
    return
  }
  if ($DemoSkin) {
    switch ($t) {
      2 { Set-Skin $DemoSkin; Set-PetSize 1.5 }
      15 { Save-Snap "$DemoSkin-idle"; Start-Act $pet.Acts[0] }
      50 { Save-Snap "$DemoSkin-act1"; Start-Act $pet.Acts[1] }
      75 { Save-Snap "$DemoSkin-act2"; $script:act = ''; Push-Note 'Reminder' 'Team meeting 14:30' -Snooze }
      105 { Save-Snap "$DemoSkin-note"; $script:notes.Clear(); Update-Board; $script:act = ''; $script:asleep = $true }
      135 { Save-Snap "$DemoSkin-sleep"; $w.Close() }
    }
    return
  }
  switch ($t) {
    5 { $script:hmmEvents = @([pscustomobject]@{ At = (Get-Date).AddMinutes(-20); End = (Get-Date).AddMinutes(25); Msg = 'Edit DQM 3PN TVC v2'; Project = 'DQM'; AllDay = $false; Done = $false; Color = '#e76624'; Uid = 'demo'; Src = 'Hmm' }) }
    20 { Save-Snap 'idle'; Start-Act 'wave' }
    32 { Save-Snap 'task' }
    60 { Set-PetSize 0.75 }
    36 { Save-Snap 'wave'; Push-Note 'Reminder' 'Team meeting 14:30 — prep the DQM edit' -Snooze }
    80 { Save-Snap 'note75' 96; Set-PetSize 1; $script:notes.Clear(); [void]$script:rem.Add([pscustomobject]@{ At = (Get-Date).AddMinutes(25); Msg = 'Render V2 and export the final TVC master'; Kind = 'timer'; Start = (Get-Date).AddMinutes(-15) }); Update-Board }
    110 { Save-Snap 'timer' }
    161 { $script:rem.Clear(); Update-Board; Start-Act 'dance' }
    172 { Save-Snap 'dance'; Start-Act 'sneeze'; Set-PetSize 1.5 }
    192 { Save-Snap 'sneeze'; Toggle-Chat
          [void](Add-Msg 'remind me at 3pm call the client' $true); [void](Add-Msg 'Okay, I''ll remind you at 15:00 28/12: call the client' $false)
          [void](Add-Msg 'Summarize the DQM 3PN script for me' $true); [void](Add-Msg 'Thinking…' $false); Set-Status 'Thinking…' '#ECC86E' }
    225 { Save-ChatShot; $chat.Hide(); Set-Skin 'ghost'; $script:notes.Clear(); $script:hmmEvents = @(); Update-Board }
    245 { Save-Snap 'ghost' }
    246 { Start-Act 'huff' }
    258 { Save-Snap 'ghosthuff'; Start-Act 'tsun' }
    264 { Save-Snap 'ghosttsun'; $script:hmmEvents = @([pscustomobject]@{ At = (Get-Date).AddMinutes(-20); End = (Get-Date).AddMinutes(25); Msg = 'Edit DQM 3PN TVC v2'; Project = 'DQM'; AllDay = $false; Done = $false; Color = '#e76624'; Uid = 'demo'; Src = 'Hmm' }); Push-Note 'Reminder' 'Team meeting 14:30' -Snooze }
    290 { Save-Snap 'ghostnote'; $script:notes.Clear(); Update-Board }
    320 { Save-Snap 'ghosttask'; $w.Close() }
  }
}

# ---------- vòng hoạt hình: vẽ 30 khung/giây, bám nhịp quét màn hình ----------
# $script:t đếm nhịp 50 ms (lịch hẹn, bản thử…); $t trong khung hình là cùng thang đó nhưng có phần lẻ nên chuyển động liền mạch
$wa = [System.Windows.SystemParameters]::WorkArea
$baseW = $w.Width; $baseH = $w.Height
$w.Left = $Demo ? $wa.Left + ($DemoSkin ? 1000 : 420) : $wa.Right - $w.Width - 10; $w.Top = $Demo ? $wa.Top + 20 : $wa.Bottom - $w.Height
$PI = [Math]::PI

$clock = [Diagnostics.Stopwatch]::StartNew(); $script:frameAt = 0.0; $script:tf = 0.0; $script:odd = $false; $script:frames = 0
$onFrame = [EventHandler]{
  if ($script:move) { Step-Move }   # dời cửa sổ ở mọi nhịp quét
  if ($script:fxHide -and $clock.Elapsed.TotalMilliseconds -gt $script:fxHide) { $script:fxHide = 0.0; foreach ($q in $fxWins) { $q.Hide() } }
  $ms = $clock.Elapsed.TotalMilliseconds; if ($ms - $script:frameAt -lt 24) { return }   # nhịp quét 16,7 ms → cứ 2 nhịp vẽ 1 khung; đặt 30 thì hay lỡ thành 3 nhịp (20 khung/giây)
  $dt = [Math]::Min(4.0, ($ms - $script:frameAt) / 50); $script:frameAt = $ms; $script:odd = -not $script:odd; $script:frames++
  $prev = $script:t; $script:tf += $dt; $t = $script:tf; $script:t = [int][Math]::Floor($t)
  $noteOn = $script:notes.Count -gt 0
  $boardOn = $Board.Visibility -eq 'Visible'
  $busy = [bool]$script:claudeJob; $listen = [bool]$script:rec
  if (-not $script:asleep -and -not $noteOn -and -not $busy -and -not $listen -and -not $Demo -and $t - $script:lastActive -gt 3600) { $script:asleep = $true; $script:act = '' }

  # lửa: thông báo bốc to nhất, hẹn giờ to, đang nghĩ/nghe hơi to, ngủ nhỏ lại
  $target = $noteOn ? 1.9 : ($boardOn ? 1.4 : (($busy -or $listen) ? 1.2 : ($script:asleep ? 0.55 : 1.0)))
  $script:fire += ($target - $script:fire) * (1 - [Math]::Pow(0.92, $dt))
  $f = $script:fire + $script:burst; $script:burst *= [Math]::Pow(0.9, $dt)
  $Flame.ScaleY = $f * (1 + 0.07 * [Math]::Sin($t / 2.3) + 0.04 * [Math]::Sin($t / 1.3) + ($noteOn ? 0.1 * [Math]::Sin($t / 0.8) : 0))
  $Flame.ScaleX = [Math]::Pow($f, ($boardOn ? 0.95 : 0.55)) * (1 + 0.03 * [Math]::Sin($t / 1.7))   # có bảng: lửa toả ngang lộ ra hai bên
  $Ground.Opacity = [Math]::Min(1.0, 0.45 + 0.3 * $f)

  # tư thế mặc định
  $eyes = 'open'; $mouth = 'open'; $fxT = ''; $lookX = 0; $lookY = 0; $eyeScale = 1; $squint = 1
  $y = [Math]::Sin($t / 6) * 3; $sx = 1; $sy = 1; $tiltA = 0
  $armL = 8 * [Math]::Sin($t / 9); $armR = -8 * [Math]::Sin($t / 9 + 1)
  if ($script:asleep) { $eyes = 'closed'; $mouth = 'flat'; $fxT = 'z'; $y = 0; $sy = 1 + 0.03 * [Math]::Sin($t / 12); $sx = 1 - 0.015 * [Math]::Sin($t / 12) }
  elseif ($noteOn) { $eyeScale = 1.12; $fxT = '!' }
  elseif ($listen) { $eyeScale = 1.12; $mouth = 'o' }
  elseif ($busy) { $lookY = -3; $lookX = 2 * [Math]::Sin($t / 10); $mouth = 'smile'; $fxT = '…' }
  $up = $pet.Up ? $pet.Up : 160; if ($boardOn) { $armL = $up + 4 * [Math]::Sin($t / 5); $armR = -$up - 4 * [Math]::Sin($t / 5) }

  elseif ($pet.Rest -and ($null -ne $pet.Base -or -not $script:asleep)) { $armL = $pet.Rest[0] + 4 * [Math]::Sin($t / 9); $armR = $pet.Rest[1] + 5 * [Math]::Sin($t / 7) }   # dáng tay riêng của từng bé

  # trò mèo khi rảnh (6–14 giây một lần); có thông báo thì nhảy liên tục
  if (-not $script:act -and -not $script:asleep -and -not $busy -and -not $listen -and $t -ge $script:nextIdle) {
    $pool = $noteOn ? @('hop') : ($boardOn ? @('look', 'wink', 'hop', 'surprise') : $pet.Acts)
    Start-Act $pool[$rnd.Next($pool.Count)]
    $script:nextIdle = $t + ($noteOn ? 50 : $rnd.Next(120, 280))
  }
  if ($script:act) {
    $was = $script:actT; $script:actT += $dt; $at = $script:actT; $p = $at / $script:actLen; $s = [Math]::Sin($p * $PI)
    switch ($script:act) {
      'hop' { $y -= $s * 26; if ($p -lt 0.15 -or $p -gt 0.85) { $sy = 0.9; $sx = 1.08 }; $eyes = 'happy' }
      'wave' { if (-not $boardOn) { $armL = 140 + 25 * [Math]::Sin($at / 2.5) }; $eyes = 'happy' }
      'look' { $lookX = -4 * [Math]::Sin($p * 2 * $PI); $mouth = 'smile' }
      'dance' { $tiltA = 10 * [Math]::Sin($at / 4); $y -= [Math]::Abs([Math]::Sin($at / 4)) * 6; $eyes = 'happy'; $fxT = '♪'
                if (-not $boardOn) { $armL = 40 * [Math]::Sin($at / 4) + 30; $armR = 40 * [Math]::Sin($at / 4) - 30 } }
      'wink' { $eyes = 'wink'; $mouth = 'smile'; $tiltA = 6 * $s }
      'surprise' { $eyeScale = 1.18; $mouth = 'o'; $fxT = '!'; $sy = 1 + 0.08 * $s; $sx = 1 - 0.05 * $s; if ($was -lt 1 -and $at -ge 1) { $script:burst = [Math]::Max($script:burst, 0.5) } }
      'yawn' { $eyes = 'closed'; $mouth = 'o'; $MouthOS.ScaleX = 1 + 0.5 * $s; $MouthOS.ScaleY = 1 + 0.9 * $s; $sy = 1 + 0.06 * $s
               if (-not $boardOn) { $armL = 60 * $s; $armR = -60 * $s } }
      'spin' { $sx = [Math]::Cos($p * 2 * $PI); $y -= $s * 10 }
      'sneeze' { if ($p -lt 0.5) { $eyes = 'closed'; $sy = 1 - 0.1 * ($p / 0.5); $sx = 1 + 0.05 * ($p / 0.5) }
                 else { $eyes = 'happy'; $mouth = 'o'; $sy = 1 + 0.08 * [Math]::Sin(($p - 0.5) * 2 * $PI); if ($was -lt $script:actLen / 2) { $script:burst = 1.0 } } }
      # --- bé ma ---
      'huff' { $eyes = $p -lt 0.4 ? 'closed' : 'open'; $squint = 0.7; $mouth = 'o'; $sy = 1 + 0.06 * $s; $fxT = 'Hmph!' }
      'glare' { $squint = 0.5; $lookX = 4 * [Math]::Sin($p * $PI); $mouth = 'flat' }
      'turnaway' { $tiltA = -8 * $s; $lookX = 5 * $s; $mouth = 'flat'; $fxT = 'Hmph!' }
      'sigh' { $eyes = 'closed'; $mouth = 'o'; $MouthOS.ScaleX = 0.7; $MouthOS.ScaleY = 0.6; $sy = 1 - 0.05 * $s; $y += 3 * $s; $fxT = '…' }
      'tsun' { if ($p -lt 0.5) { $eyes = 'happy'; $mouth = 'smile'; $fxT = '♡' } else { $squint = 0.55; $mouth = 'flat'; $lookX = 4; $fxT = 'Hmph' } }
      'float' { $y -= 14 * $s; $tiltA = 4 * [Math]::Sin($at / 6) }
      # mở kho shortcut: nhắm mắt lấy đà → phấn khích run lên → "eureka!" giơ hai tay
      'eureka' {
        if ($p -lt 0.22) { $eyes = 'closed'; $mouth = 'smile'; $sy = 1 - 0.14 * [Math]::Sin($p / 0.22 * $PI); $sx = 1 + 0.09 * [Math]::Sin($p / 0.22 * $PI) }
        elseif ($p -lt 0.5) { $eyeScale = 1.22; $mouth = 'o'; $fxT = '?!'; $tiltA = 5 * [Math]::Sin($at * 1.7); $y -= 5 * [Math]::Abs([Math]::Sin($at / 1.4)); if ($was -lt 12 -and $at -ge 12) { $script:burst = 0.45 } }
        else { $eyes = 'happy'; $mouth = 'open'; $fxT = '💡'; $armL = 150; $armR = -150; $y -= 22 * [Math]::Sin(($p - 0.5) / 0.5 * $PI) }
      }
      # --- wukong ---
      'staff' { $eyes = 'happy'; $y -= 10 * $s; if (-not $boardOn) { $armL = 150 } }   # múa gậy trên tay phải (gậy xoay ở phần wukong bên dưới)
      'cloudride' { $y -= 12 * $s; $tiltA = 9 * [Math]::Cos($p * 2 * $PI) * $s; $eyes = 'happy' }     # cưỡi mây lượn một vòng
      'scout' { $squint = 0.72; $lookX = 4 * [Math]::Sin($p * 2 * $PI); $mouth = 'smile'; $fxT = '?'; if (-not $boardOn) { $armR = -168 } }   # che tay nhìn xa
      # --- heroes.ps1 ---
      'laugh' { $eyes = $p -lt 0.8 ? 'open' : 'happy'; $j = [Math]::Abs([Math]::Sin($at / 2.4)); $sy = 1 - 0.12 * $j; $sx = 1 + 0.09 * $j; $y -= 9 * (1 - $j) * $s; $tiltA = 4 * [Math]::Sin($at / 4.8); $fxT = 'Haha!'; if (-not $boardOn) { $armL = 100 + 30 * [Math]::Sin($at / 2.4); $armR = -100 + 30 * [Math]::Sin($at / 2.4) } }
      'giantfist' { $sy = 1 + 0.06 * $s; if (-not $boardOn) { $armR = -118 } }
      'slash' { $squint = 0.8; $go = $ease60.GetSplineProgress([Math]::Min(1.0, $p / 0.5)); $tiltA = -10 + 20 * $go; if ($p -gt 0.8) { $tiltA = 10 * (1 - $p) * 5 }; if (-not $boardOn) { $armL = 100 - 110 * $go; $armR = -10 - 95 * $go } }
      'nap' { $eyes = 'closed'; $mouth = 'flat'; $fxT = 'z'; $y = 2; $tiltA = 6 * $s; $sy = 1 + 0.03 * [Math]::Sin($at / 6); if (-not $boardOn) { $armL = 12; $armR = -12 } }
      'lost' { $lookX = 5 * [Math]::Sin($p * 4 * $PI); $tiltA = 5 * [Math]::Sin($p * 2 * $PI); $mouth = 'flat'; $fxT = '?' }
      'rasengan' { $squint = 0.85; if (-not $boardOn) { $armR = -112 } }
      'clones' { $eyes = $p -gt 0.4 ? 'happy' : 'closed' }
      'read' { $eyes = ($at % 40) -gt 28 ? 'happy' : 'open'; $lookY = 2; $mouth = 'smile'; if (-not $boardOn) { $armL = -34; $armR = 34 }; if ($p -gt 0.6) { $fxT = '♡' } }
      'chidori' { $squint = 0.85; $tiltA = 5 * $s; $sx = 1 + 0.02 * [Math]::Sin($at * 2); if (-not $boardOn) { $armR = -78 } }
      'powerup' { $squint = 0.85; $tiltA = 1.6 * [Math]::Sin($at * 2.1); $y -= 6 * $s; $sy = 1 + 0.05 * $s; if ($was -lt 14 -and $at -ge 14) { $script:burst = 0.8 }; if (-not $boardOn) { $armL = 40; $armR = -40 } }
      'fusion' { $side = $p -lt 0.5 ? 1 : -1; $tiltA = 11 * $side * [Math]::Abs([Math]::Sin($p * 2 * $PI)); $eyes = 'happy'; if (-not $boardOn) { $armL = 95 * $side; $armR = 95 * $side } }
      'beam' { $squint = 0.85; $tiltA = -5 * $s; if (-not $boardOn) { $armR = -92; $armL = 30 } }
      'candy' { $eyes = 'happy'; $y -= 8 * [Math]::Abs([Math]::Sin($at / 4)); if (-not $boardOn) { $armR = -120 } }
      'belly' { $j = [Math]::Sin($at / 2) * $s; $sx = 1 + 0.09 * $j; $sy = 1 - 0.07 * $j; $eyes = 'happy'; $fxT = '♪'; if (-not $boardOn) { $armL = 60; $armR = -60 } }
      # --- axolotl ---
      'bubble' { if ($p -lt 0.6) { $mouth = 'o'; $MouthOS.ScaleX = 0.75; $MouthOS.ScaleY = 0.65; $sx = 1 + 0.03 * $s } elseif ($p -lt 0.9) { $mouth = 'smile'; $lookX = 3; $lookY = -3 } else { $eyes = 'happy' } }
      'swim' { $y -= 12 * $s; $tiltA = 7 * [Math]::Sin($at / 3.5) * $s; $sx = 1 + 0.03 * [Math]::Sin($at / 3); $eyes = 'happy'; $fxT = '~'; if (-not $boardOn) { $armL = 60 * $s + 20 * [Math]::Sin($at / 2.5); $armR = -60 * $s + 20 * [Math]::Sin($at / 2.5) } }
      'flutter' { $eyes = 'happy'; $mouth = 'smile'; $fxT = '♡'; $sy = 1 + 0.03 * [Math]::Sin($at / 1.6) }
      'stretch' { $sy = 1 + 0.12 * $s; $sx = 1 - 0.06 * $s; $eyes = 'happy'; if (-not $boardOn) { $armL = 150 * $s; $armR = -150 * $s } }
    }
    if ($at -ge $script:actLen) { $script:act = ''; $MouthOS.ScaleX = 1; $MouthOS.ScaleY = 1 }
  }

  if ($script:move.Run -and $script:move.How -eq 'portal') { $mouth = 'o'; $eyeScale = 1.12; $fxT = '' }
  elseif ($script:move.Run) {   # phóng đi: chúi người theo hướng chạy, kéo dài thân, nhấc chân ở giữa quãng
    $go = [Math]::Sin([Math]::Min(1.0, ($ms - $script:move.At) / $script:move.Dur) * $PI)
    $eyes = 'happy'; $mouth = 'open'; $fxT = ''; $tiltA = 14 * $go * $script:move.Dir; $sx = 1 + 0.1 * $go; $sy = 1 - 0.07 * $go; $y = -8 * $go
    if ($script:move.How -eq 'slide') { $tiltA *= 1.6; $sx += 0.06; $sy -= 0.05; $y = 0; $squint = 0.8; $eyes = 'open' }   # lướt: rạp người sát đất
  }
  if ($script:mag) { $armR = -115 / $pet.ArmK }   # tay phải giữ cán kính

  # chớp mắt (chỉ khi mắt mở bình thường)
  if ($t -ge $script:blinkAt + 3) { $script:blinkAt = $t + $rnd.Next(50, 140) }
  if ($eyes -eq 'open' -and $eyeScale -eq 1 -and $squint -eq 1) { $Blink.ScaleX = 1; $Blink.ScaleY = ($t -ge $script:blinkAt) ? 0.12 : 1 }
  else { $Blink.ScaleX = $eyeScale; $Blink.ScaleY = $eyeScale * $squint }   # squint: lim dim / liếc
  Set-Face $eyes $mouth
  $Look.X = $lookX; $Look.Y = $lookY
  $Bob.Y = $y; $Squash.ScaleX = $sx; $Squash.ScaleY = $sy; $Tilt.Angle = $tiltA
  $armL *= $pet.ArmK; $armR *= $pet.ArmK
  if ($pet.Up) {   # chibi đầu to: tay giơ vừa phải, và khi giơ thì nằm trước mặt thay vì khuất sau đầu
    $lim = $pet.Up + 12; $armL = [Math]::Clamp($armL, -$lim, $lim); $armR = [Math]::Clamp($armR, -$lim, $lim)
    [Windows.Controls.Panel]::SetZIndex($pet.ArmZ[0], ([Math]::Abs($armL) -gt 60 ? 1 : 0)); [Windows.Controls.Panel]::SetZIndex($pet.ArmZ[1], (($script:skin -eq 'pipo' -or [Math]::Abs($armR) -gt 60) ? 1 : 0))
  }
  if ($pet.Base) { $armL -= $pet.Base; $armR += $pet.Base }   # tay trong hình đã dang sẵn
  if ($script:skin -eq 'pipo') {   # giữ bóng trước tóc, tay cầm dây chỉ đưa nhẹ
    $armR = [Math]::Clamp($armR, -14.0, 14.0)
  }
  $ak = 1 - [Math]::Pow(0.65, $dt); $ArmLRot.Angle += ($armL - $ArmLRot.Angle) * $ak; $ArmRRot.Angle += ($armR - $ArmRRot.Angle) * $ak
  if ($script:skin -eq 'axo') {
    # axolotl: mang phất phơ + xoè khi phấn khích, đuôi vẫy, sao nhấp nháy, bong bóng thổi từ miệng rồi vỡ
    $fast = $script:act -in 'flutter', 'swim' -or $noteOn
    $gw = ($fast ? 13 : 5) * [Math]::Sin($t / ($fast ? 1.6 : 7)); $GillLRot.Angle = $gw; $GillRRot.Angle = -$gw
    $gs = 1 + [Math]::Min(0.22, ($f - 1) * 0.22) + ($fast ? 0.06 : 0); $GillLS.ScaleX = $gs; $GillLS.ScaleY = $gs; $GillRS.ScaleX = $gs; $GillRS.ScaleY = $gs
    $TailRot.Angle = ($fast ? 14 : 6) * [Math]::Sin($t / ($fast ? 2.2 : 8))
    $StarsA1.Opacity = 0.55 + 0.45 * [Math]::Sin($t / 9); $StarsA2.Opacity = 0.55 - 0.45 * [Math]::Sin($t / 9)
    if ($script:act -eq 'bubble') {
      $q = $script:actT / $script:actLen; $grow = [Math]::Min(1.0, $q / 0.6); $away = [Math]::Max(0.0, ($q - 0.6) / 0.3)
      $pop = $q -gt 0.9; $bs = $pop ? 1.35 : 0.1 + 0.75 * $grow; $BubS.ScaleX = $bs; $BubS.ScaleY = $bs
      $Bub.Opacity = $pop ? [Math]::Max(0.0, (1 - $q) * 5) : 1.0
      $BubT.X = 60 + 13 * $grow + 26 * [Math]::Min(1.0, $away); $BubT.Y = 79 - 2 * $grow - 34 * [Math]::Min(1.0, $away)
    } else { $Bub.Opacity = 0 }
  }
  $Bob.X = 0
  if ($script:skin -eq 'wukong') {
    # đuôi vẫy, áo choàng bay, mây dập dềnh, sao nhấp nháy; gậy lắc nhẹ hoặc quay 2 vòng khi múa
    $q = $script:actT / $script:actLen
    $TailRotW.Angle = 7 * [Math]::Sin($t / 7); $CapeSk.AngleY = 5 * [Math]::Sin($t / 5) + ($script:act -eq 'cloudride' ? 7 : 0); $CloudW.Y = 1.2 * [Math]::Sin($t / 8 + 1); $PuffsW.X = 5 * [Math]::Sin($t / 23)
    $StarsW1.Opacity = 0.55 + 0.45 * [Math]::Sin($t / 9); $StarsW2.Opacity = 0.55 - 0.45 * [Math]::Sin($t / 9)
    $twirl = $script:act -eq 'staff' -and -not $boardOn; $StaffRot.Angle = 1.5 * [Math]::Sin($t / 9)
    $StaffFront.Visibility = $twirl ? 'Visible' : 'Collapsed'; $StaffBack.Visibility = $twirl ? 'Collapsed' : 'Visible'
    if ($twirl) { $StaffSpin.Angle = -33 + 1080 * $ease60.GetSplineProgress([Math]::Min(1.0, $q)) }
    if ($script:act -eq 'cloudride') { $Bob.X = 20 * [Math]::Sin([Math]::Min(1.0, $q) * 2 * $PI) }
  }
  if ($pet.Pocket) { foreach ($k in 0, 1) { $a = $pet.Pocket[$k]; $out = [Math]::Abs(($armL, $armR)[$k]) -gt 20 -or [Math]::Abs($a[2].Angle) -gt 20; $a[1].Visibility = $out ? 'Visible' : 'Collapsed'; $a[0].Visibility = $out ? 'Collapsed' : 'Visible' } }
  # heroes.ps1: bộ phận đung đưa, hình riêng của trò, hào quang
  foreach ($m in $pet.Moves) { $m[0].($m[1]) = $m[2] + $m[3] * [Math]::Sin($t / $m[4] + $m[5]) + $m[6] * $t }
  if ($script:skin -eq 'pipo') { $BalloonP.Angle -= $ArmRRot.Angle }
  if ($pet.Show) {
    foreach ($a in $pet.Show.Keys) {
      $el = $pet.Show[$a]; $on = $script:act -eq $a -and -not $boardOn; $el.Visibility = $on ? 'Visible' : 'Collapsed'
      if ($on) { $q = $script:actT / $script:actLen; $k = [Math]::Min(1.0, $q / 0.35); $k = 1 - [Math]::Pow(1 - $k, 3); $el.Opacity = [Math]::Max(0.0, [Math]::Min(1.0, (1 - $q) / 0.2)); $el.RenderTransform.ScaleX = $el.RenderTransform.ScaleY = $k * (1 + 0.04 * [Math]::Sin($t * 1.6)) }
    }
  }
  if ($pet.AuraC) {
    $on = $noteOn -or $script:act -in 'powerup', 'beam', 'rasengan'; $script:auraK += (($on ? 1.0 : ($script:asleep ? 0.0 : $pet.Aura)) - $script:auraK) * (1 - [Math]::Pow(0.8, $dt)); $pet.AuraC.Opacity = $script:auraK
    $pet.AuraS.ScaleX = 0.9 + 0.08 * $script:auraK + 0.02 * [Math]::Sin($t / 1.9); $pet.AuraS.ScaleY = 0.88 + 0.12 * $script:auraK + 0.03 * [Math]::Sin($t / 1.4)
  }
  if ($script:skin -eq 'ghost') {
    # ma: lơ lửng thêm, hào quang bay lên khi phấn khích, 💢 đập, thỉnh thoảng phì khói
    $Bob.Y += [Math]::Sin($t / 9) * 3 - 4
    $HaloT.Y = 2 * [Math]::Sin($t / 10) - ($f - 1) * 12
    $huff = $script:act -eq 'huff'
    $ang = $huff ? 1 + 0.3 * [Math]::Abs([Math]::Sin($t / 1.5)) : 1 + 0.12 * [Math]::Max(0.0, [Math]::Sin($t / 3)); $AngerS.ScaleX = $ang; $AngerS.ScaleY = $ang
    $q = $huff ? $script:actT / $script:actLen : ($t % 110) / 30   # phì khói: tự lặp, hoặc to hơn khi đang "huff"
    $Puff.Opacity = $q -lt 1 ? [Math]::Sin($q * $PI) : 0.0; $PuffT.X = ($huff ? -16 : -6) * $q; $PuffT.Y = ($huff ? -6 : -3) * $q
  }
  if ($fxT) {
    $Fx.Text = $fxT -eq 'z' ? ((($t / 20) % 2 -lt 1) ? 'z Z' : 'Z z') : (Tr $fxT)
    [Windows.Controls.Canvas]::SetTop($Fx, -24 + 4 * [Math]::Sin($t / 8)); $Fx.Visibility = 'Visible'
  } else { $Fx.Visibility = 'Collapsed' }

  # tàn lửa bay lên (nhanh + cao hơn khi lửa to)
  foreach ($e in $embers) {
    $q = (($t * [Math]::Max(0.6, $f) + $e[2]) % 40) / 40
    [Windows.Controls.Canvas]::SetLeft($e[0], $PetX + $e[1] + [Math]::Sin(($t + $e[2]) / 4) * 4)
    [Windows.Controls.Canvas]::SetTop($e[0], $PetY + 24 + $y - $q * 60 * $f)
    $e[0].Opacity = (1 - $q) * [Math]::Min(1.0, $f)
  }
  # bảng / bong bóng neo theo đáy
  if ($boardOn -and $BoardFillV.Visibility -eq 'Visible' -and $BoardFillV.ActualWidth -gt 3) { Update-Wave $t }
  $dim = $script:launchWin ? 0.0 : 1.0; $Board.Opacity = $dim; $MiniPill.Opacity = $dim   # nhường chỗ cho vòng icon
  if ($script:mag -and $script:odd) { Update-Lens }   # 15 hình/giây: chụp màn hình phải chờ nhịp quét
  if ($boardOn) { [Windows.Controls.Canvas]::SetTop($Board, [Math]::Max(0.0, 142 + $y * 0.5 - $Board.ActualHeight)) }
  $miniOn = $MiniPill.Visibility -eq 'Visible'
  if ($miniOn) { [Windows.Controls.Canvas]::SetTop($MiniPill, ($script:mag ? 24 : 88 + $y * 0.5)); Update-MiniWave $t }
  if ($Bubble.Visibility -eq 'Visible') { [Windows.Controls.Canvas]::SetTop($Bubble, [Math]::Max(0.0, ($script:mag ? 60 : ($miniOn ? 58 + $y * 0.5 : 118)) - $Bubble.ActualHeight)) }
  if ($script:hideAt -ge 0 -and $t -ge $script:hideAt) { $Bubble.Visibility = 'Hidden'; $script:hideAt = -1 }
  if ($t -ge $script:chatAt) { if (-not $script:asleep) { Talk }; $script:chatAt = $t + $rnd.Next(1800, 3600) } # tự nói mỗi 1.5–3 phút
  if (-not $Demo -or $DemoSkin -eq 'place') { Update-Place $script:t }   # mỗi khung hình: né phải phản ứng trong ~100 ms
  for ($n = $prev + 1; $n -le $script:t; $n++) {
    if ($n % 5 -eq 0) { Update-Jobs }
    if ($Demo) { Step-Demo $n }
  }
}
# nhắc nhở, lịch, đồng hồ: bộ hẹn giờ riêng để vẫn chạy khi màn hình tắt và không còn nhịp quét
$second = [Windows.Threading.DispatcherTimer]::new(); $second.Interval = [TimeSpan]::FromSeconds(1); $second.Add_Tick({ Update-EverySecond })

# ---------- chuột ----------
$w.Add_MouseLeftButtonDown({
  Wake
  if ($_.ClickCount -eq 2) { Open-LastChat; return }
  $l = $w.Left; $tp = $w.Top; Stop-Move
  $w.DragMove()
  if ([Math]::Abs($w.Left - $l) + [Math]::Abs($w.Top - $tp) -ge 3) { $script:dodgeHold = $script:lastFg }   # tự tay đặt bé ở đây: đừng né cửa sổ này nữa
  else {   # không kéo = bấm: có câu trả lời chưa đọc thì mở chat, còn lại mở kho shortcut
    if ($script:unread) { Toggle-Chat } elseif (-not $script:mag) { Toggle-Launcher }
  }
})
$Chip.Add_MouseLeftButtonDown({ $_.Handled = $true; Invoke-Chip })
$w.Add_MouseEnter({ if (-not $Demo) { Wake } })

. "$PSScriptRoot\sound.ps1"
. "$PSScriptRoot\launcher.ps1"
. "$PSScriptRoot\magnifier.ps1"
. "$PSScriptRoot\blink.ps1"
. "$PSScriptRoot\place.ps1"
. "$PSScriptRoot\dash.ps1"
. "$PSScriptRoot\ships.ps1"
. "$PSScriptRoot\i18n.ps1"
if ($PrivatePack) { $viText += Import-PowerShellDataFile "$PSScriptRoot\private-pack\vi.psd1" }
. "$PSScriptRoot\options.ps1"


# cỡ bé: giữ nguyên góc dưới phải
function Set-PetSize([double]$k) {
  $right = $w.Left + $w.Width; $bottom = $w.Top + $w.Height
  $w.Content.RenderTransform = [Windows.Media.ScaleTransform]::new($k, $k)
  $w.Width = $baseW * $k; $w.Height = $baseH * $k; $w.Left = $right - $w.Width; $w.Top = $bottom - $w.Height
  $cfg.petScale = $k
}
Set-PetSize $cfg.petScale
Set-Skin $cfg.petSkin
Set-Lang $cfg.lang

$w.Add_Loaded({ [Windows.Media.CompositionTarget]::add_Rendering($onFrame); $second.Start(); Update-Board; Update-Hmm (Get-Date); if (-not $Demo) { Talk $pet.Hello } })
[void]$w.ShowDialog()
$http.Dispose()
