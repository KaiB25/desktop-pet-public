# Hình bé 3: Wukong (hậu tố bộ phận W). pet.ps1 chèn chuỗi này vào khung vẽ chung trước khi dựng cửa sổ.
# Lớp từ sau ra trước: mây nhỏ, sao → gậy → áo choàng → đuôi → cân đẩu vân → thân, chân → tai, đầu, mặt → khăn → tay
$rc = 'StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"'
$wkFoot = 'M 0,6 Q 1,0 5,3 Q 8,-2 11,2 Q 15,-2 17,4 Q 21,3 20,9 C 21,17 17,22 10,22 C 3,22 -1,15 0,6 Z'
$wkStar = 'M 0,-7 Q 0.9,-0.9 5.4,0 Q 0.9,0.9 0,7 Q -0.9,0.9 -5.4,0 Q -0.9,-0.9 0,-7 Z'
$wkPuff = 'M 0,8 C -6,8 -7,1 -1,1 C 0,-6 9,-6 10,0 C 15,-1 16,5 12,7 C 16,8 20,7 24,5 C 19,11 10,10 0,8 Z'
$wkEye = foreach ($x in 35, 70) { @"
<Ellipse Canvas.Left="$x" Canvas.Top="54" Width="15" Height="17" Fill="#2A1608"/>
<Ellipse Canvas.Left="$($x + 1.4)" Canvas.Top="56" Width="12.2" Height="14"><Ellipse.Fill><RadialGradientBrush GradientOrigin="0.5,0.8"><GradientStop Color="#FFE27A" Offset="0"/><GradientStop Color="#D9960F" Offset="0.6"/><GradientStop Color="#7A4A08" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
<Ellipse Canvas.Left="$($x + 4.2)" Canvas.Top="58.5" Width="6.6" Height="8.4" Fill="#2A1608"/>
<Ellipse Canvas.Left="$($x + 2.6)" Canvas.Top="56.6" Width="5" Height="5" Fill="White"/><Ellipse Canvas.Left="$($x + 9)" Canvas.Top="65" Width="2.4" Height="2.4" Fill="#D9FFFFFF"/>
"@ }
$wkFur = '<LinearGradientBrush StartPoint="0.3,0" EndPoint="0.6,1"><GradientStop Color="#EFC07A" Offset="0"/><GradientStop Color="#C98F4C" Offset="0.5"/><GradientStop Color="#9A6431" Offset="1"/></LinearGradientBrush>'
$wkSkin = '<RadialGradientBrush Center="0.42,0.35" GradientOrigin="0.4,0.3" RadiusX="0.75" RadiusY="0.8"><GradientStop Color="#FFF0DF" Offset="0"/><GradientStop Color="#FFDDBF" Offset="0.6"/><GradientStop Color="#F0B48C" Offset="1"/></RadialGradientBrush>'
$wkGold = '<LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFF3B8" Offset="0"/><GradientStop Color="#F2BE3A" Offset="0.5"/><GradientStop Color="#B57A14" Offset="1"/></LinearGradientBrush>'
$wkStaff = @"
            <Rectangle Canvas.Left="4" Canvas.Top="76.4" Width="112" Height="7.2" Stroke="#6E1512" StrokeThickness="0.8"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#F0574A" Offset="0"/><GradientStop Color="#B3231C" Offset="0.6"/><GradientStop Color="#7E1512" Offset="1"/></LinearGradientBrush></Rectangle.Fill></Rectangle>
            <Rectangle Canvas.Left="-14" Canvas.Top="75" Width="25" Height="10" RadiusX="2.6" RadiusY="2.6" Stroke="#8A5A10" StrokeThickness="0.8"><Rectangle.Fill>$wkGold</Rectangle.Fill></Rectangle>
            <Rectangle Canvas.Left="109" Canvas.Top="75" Width="25" Height="10" RadiusX="2.6" RadiusY="2.6" Stroke="#8A5A10" StrokeThickness="0.8"><Rectangle.Fill>$wkGold</Rectangle.Fill></Rectangle>
            <Path Data="M -9,75.6 V 84.4 M 7.4,75.6 V 84.4 M 112.6,75.6 V 84.4 M 129,75.6 V 84.4" Stroke="#8A5A10" StrokeThickness="0.9"/>
            <Path Data="M -6,81.6 Q -3.4,76.6 -1,80 T 4.6,78.4 M 115.6,81.6 Q 118.2,76.6 120.6,80 T 126.2,78.4" Stroke="#A06C14" StrokeThickness="0.9" $rc/>
"@   # dùng 2 lần: sau lưng và khi múa trên tay
$wukongXaml = @"
      <!-- ===== Bé 3: Wukong ===== -->
      <Canvas x:Name="SkinWukong" Visibility="Collapsed">
        <Canvas><Canvas.RenderTransform><ScaleTransform x:Name="FlameW"/></Canvas.RenderTransform></Canvas>
        <Canvas x:Name="StarsW1"><Path Canvas.Left="4" Canvas.Top="22" Data="$wkStar" Fill="#FFE9A8"/><Path Canvas.Left="124" Canvas.Top="56" Data="$wkStar" Fill="#FFE9A8" Opacity="0.8"/></Canvas>
        <Canvas x:Name="StarsW2"><Path Canvas.Left="112" Canvas.Top="8" Data="$wkStar" Fill="#FFE9A8"/><Path Canvas.Left="-8" Canvas.Top="42" Data="$wkStar" Fill="#FFE9A8" Opacity="0.8"/></Canvas>
        <Canvas><Canvas.RenderTransform><TranslateTransform x:Name="PuffsW"/></Canvas.RenderTransform>
          <Path Canvas.Left="-32" Canvas.Top="66" Data="$wkPuff" Fill="#FFF3C4" Stroke="#CFA552" StrokeThickness="0.8"/>
          <Path Canvas.Left="124" Canvas.Top="126" Data="$wkPuff" Fill="#FFF3C4" Stroke="#CFA552" StrokeThickness="0.8"/></Canvas>
        <Canvas>
          <Canvas.Effect><DropShadowEffect Color="#FFC24A" BlurRadius="18" ShadowDepth="0" Opacity="0.55"/></Canvas.Effect>
          <!-- gậy như ý: xoay quanh giữa thân -->
          <Canvas x:Name="StaffBack"><Canvas.RenderTransform><TransformGroup><RotateTransform Angle="-33" CenterX="60" CenterY="80"/><RotateTransform x:Name="StaffRot" CenterX="60" CenterY="80"/></TransformGroup></Canvas.RenderTransform>
$wkStaff
          </Canvas>
          <!-- áo choàng -->
          <Path Data="M 78,88 C 96,78 110,88 122,78 C 129,73 134,76 138,80 C 131,84 132,92 126,99 C 116,108 100,104 84,108 Z" Stroke="#7E1512" StrokeThickness="0.9">
            <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0.4,1"><GradientStop Color="#F25A48" Offset="0"/><GradientStop Color="#A81E1A" Offset="1"/></LinearGradientBrush></Path.Fill>
            <Path.RenderTransform><SkewTransform x:Name="CapeSk" CenterX="80" CenterY="95"/></Path.RenderTransform></Path>
          <!-- đuôi -->
          <Canvas><Canvas.RenderTransform><RotateTransform x:Name="TailRotW" CenterX="88" CenterY="124"/></Canvas.RenderTransform>
            <Path Data="M 86,124 C 106,128 104,114 112,107 C 118,102 124,104 126,109" Stroke="#6E4520" StrokeThickness="9" $rc/>
            <Path Data="M 86,124 C 106,128 104,114 112,107 C 118,102 124,104 126,109" Stroke="#B67B3E" StrokeThickness="7" $rc/>
            <Path Data="M 98,122 C 104,118 104,112 111,106.4 C 116,103 120,103 123,105" Stroke="#E0AE68" StrokeThickness="2" $rc/></Canvas>
          <!-- cân đẩu vân -->
          <Canvas><Canvas.RenderTransform><TranslateTransform x:Name="CloudW"/></Canvas.RenderTransform>
            <Path Data="M 14,134 C 3,134 -1,121 10,118 C 8,107 22,103 28,110 C 34,102 48,104 50,110 C 58,104 72,104 76,111 C 84,104 98,108 97,117 C 104,118 104,122 102,125 C 109,126 115,122 121,116 C 120,130 109,138 98,136 C 92,143 78,143 72,139 C 62,146 46,145 40,139 C 30,143 18,141 14,134 Z" Stroke="#C79A48" StrokeThickness="1.1">
              <Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFDEB" Offset="0"/><GradientStop Color="#FFF0BC" Offset="0.55"/><GradientStop Color="#EFCB7C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
            <Path Data="M 56,136 C 50,136 50,128 56,128 C 61,128 61,134 57,133.4 M 18,126 C 14,122 18,117 22,119 M 88,132 C 94,132 95,126 91,124" Stroke="#D9AE5C" StrokeThickness="1.1" $rc/></Canvas>
          <!-- đùi, áo da hổ, váy, đai -->
          <Ellipse Canvas.Left="22" Canvas.Top="112" Width="28" Height="19" Stroke="#6E4520" StrokeThickness="0.9"><Ellipse.Fill>$wkFur</Ellipse.Fill></Ellipse>
          <Ellipse Canvas.Left="72" Canvas.Top="112" Width="28" Height="19" Stroke="#6E4520" StrokeThickness="0.9"><Ellipse.Fill>$wkFur</Ellipse.Fill></Ellipse>
          <Path Data="M 42,86 C 36,97 34,107 36,118 C 50,123 72,123 86,118 C 88,107 84,97 78,86 Z" Stroke="#8A5A10" StrokeThickness="1"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0.3,1"><GradientStop Color="#FFCB5C" Offset="0"/><GradientStop Color="#E0912A" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
          <Path Data="M 39,101 L 47,103 L 39.5,105 Z M 38.4,94.5 L 45,97 L 38,98 Z M 82,101 L 73,103.4 L 82.6,105 Z M 81,94.5 L 75,97 L 82,98 Z M 56,105 L 64,106.6 L 56,108 Z" Fill="#5A3318"/>
          <Path Data="M 70,90 L 50,112" Stroke="#8A5A10" StrokeThickness="5.4"/><Path Data="M 70,90 L 50,112" Stroke="#FFDF7E" StrokeThickness="3.8"/>
          <Path Data="M 35.6,112 L 86.4,112 L 93,122 L 79,121.4 L 72,127 L 61,121 L 50,127 L 43,121.4 L 29,122 Z" Fill="#EFA93A" Stroke="#8A5A10" StrokeThickness="0.9" $rc/>
          <Path Data="M 42,115.4 L 47,119 M 54,115.4 L 56,119.6 M 68,115.4 L 66,119.6 M 80,115.4 L 76,119" Stroke="#5A3318" StrokeThickness="1.8" $rc/>
          <Path Data="M 35.6,111 C 50,115 72,115 86.4,111" Stroke="#7E1512" StrokeThickness="5" $rc/><Path Data="M 35.6,111 C 50,115 72,115 86.4,111" Stroke="#DD3B30" StrokeThickness="3.6" $rc/>
          <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.86" ScaleY="0.86"/><RotateTransform Angle="-16"/><TranslateTransform X="22" Y="119"/></TransformGroup></Canvas.RenderTransform>
            <Path Data="$wkFoot" Fill="#FFCFB4" Stroke="#A8613E" StrokeThickness="1.1"/><Ellipse Canvas.Left="5" Canvas.Top="9" Width="10" Height="9.6" Fill="#F2A78A"/></Canvas>
          <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.86" ScaleY="0.86"/><RotateTransform Angle="12"/><TranslateTransform X="76" Y="116"/></TransformGroup></Canvas.RenderTransform>
            <Path Data="$wkFoot" Fill="#FFCFB4" Stroke="#A8613E" StrokeThickness="1.1"/><Ellipse Canvas.Left="5" Canvas.Top="9" Width="10" Height="9.6" Fill="#F2A78A"/></Canvas>
          <!-- tai -->
          <Ellipse Canvas.Left="5" Canvas.Top="52" Width="22" Height="27" Stroke="#6E4520" StrokeThickness="1" Fill="#F7C6A2"/><Ellipse Canvas.Left="9" Canvas.Top="57" Width="13" Height="17" Fill="#E58C74"/>
          <Ellipse Canvas.Left="95" Canvas.Top="52" Width="22" Height="27" Stroke="#6E4520" StrokeThickness="1" Fill="#F7C6A2"/><Ellipse Canvas.Left="99" Canvas.Top="57" Width="13" Height="17" Fill="#E58C74"/>
          <!-- lông đầu -->
          <Path Data="M 17,66 C 14,52 18,40 24,34 L 21,27 L 29,29 C 32,23 36,20 40,18 L 38.5,10.5 L 46,14.6 C 52,9 60,6.6 66,-1 C 67,5 68,8 71,11 C 75,9.4 78,10 81,8.4 C 80,12 81,14 83,16 C 88,19 93,22 100,22.4 C 96.6,26 97,28 99.4,31 C 103,34 105,37 108.4,39.6 C 103.6,41 103,43 104,46 C 107,54 106,62 103,70 L 107,75.6 L 100,76.6 C 94,88 78,95 60,95 C 42,95 26,88 20,76.6 L 13,75.6 Z" Stroke="#6E4520" StrokeThickness="1.2" StrokeLineJoin="Round"><Path.Fill>$wkFur</Path.Fill></Path>
          <Path Data="M 46,22 Q 54,15 62,10 M 56,25 Q 66,18 71,17 M 70,25 Q 80,20 88,24 M 34,30 Q 38,25 43,23 M 86,31 Q 94,31 98,36" Stroke="#8FFFE3AE" StrokeThickness="1.8" $rc/>
          <!-- mặt + mảng đỏ quanh mắt -->
          <Path Data="M 60,45 C 54,39 40,38 32,45 C 24,52 23,62 25,70 C 28,84 44,91.5 60,91.5 C 76,91.5 92,84 95,70 C 97,62 96,52 88,45 C 80,38 66,39 60,45 Z" Stroke="#B9764A" StrokeThickness="0.8"><Path.Fill>$wkSkin</Path.Fill></Path>
          <Path Data="M 60,55 C 50,47 36,48 30,56 C 26,66 34,75 44,74 C 52,73 56,69 60,69 C 64,69 68,73 76,74 C 86,75 94,66 90,56 C 84,48 70,47 60,55 Z" Fill="#B8EC6A52"/>
          <!-- vòng kim cô -->
          <Path Data="M 18.6,46 C 32,37 46,35 54,37 C 60,37 61,29 55,28 C 51,27.6 50,32 53.4,32 M 104.6,46 C 90,37 76,35 66,37 C 60,37 59,29 65,28 C 69,27.6 70,32 66.6,32" Stroke="#8A5A10" StrokeThickness="5.4" $rc/>
          <Path Data="M 18.6,46 C 32,37 46,35 54,37 C 60,37 61,29 55,28 C 51,27.6 50,32 53.4,32 M 104.6,46 C 90,37 76,35 66,37 C 60,37 59,29 65,28 C 69,27.6 70,32 66.6,32" Stroke="#F6C544" StrokeThickness="3.8" $rc/>
          <Path Data="M 22,43 C 33,36.6 44,35.2 52,36 M 100,42.6 C 90,37 78,35.2 69,36" Stroke="#FFF6C8" StrokeThickness="1.1" $rc/>
        </Canvas>
        <Path Data="M 36.4,48.6 L 44,51.6 M 83.6,48.6 L 76,51.6" Stroke="#6E3E1C" StrokeThickness="2.8" $rc/>
        <Path Data="M 57,72.4 Q 60,75.4 63,72.4" Stroke="#C9704E" StrokeThickness="1.6" $rc/>
        <Path Data="M 28,79 l 2,-3.5 M 32,80 l 2,-3.5 M 36,81 l 2,-3.5 M 82,81 l 2,-3.5 M 86,80 l 2,-3.5 M 90,79 l 2,-3.5" Stroke="#E58A6C" StrokeThickness="1.1" $rc/>
        <Canvas><Canvas.RenderTransform><TransformGroup><ScaleTransform x:Name="BlinkW" CenterX="60" CenterY="62.5"/><TranslateTransform x:Name="LookW"/></TransformGroup></Canvas.RenderTransform>
          <Canvas x:Name="EyeLW">$($wkEye[0])</Canvas><Canvas x:Name="EyeRW">$($wkEye[1])</Canvas></Canvas>
        <Path x:Name="ArcLW" Data="M 35,66 Q 42.5,55 50,66" Stroke="#3A1B0C" StrokeThickness="3.2" $rc Visibility="Collapsed"/>
        <Path x:Name="ArcRW" Data="M 70,66 Q 77.5,55 85,66" Stroke="#3A1B0C" StrokeThickness="3.2" $rc Visibility="Collapsed"/>
        <Path x:Name="LineLW" Data="M 35,62 Q 42.5,68.5 50,62" Stroke="#3A1B0C" StrokeThickness="3" $rc Visibility="Collapsed"/>
        <Path x:Name="LineRW" Data="M 70,62 Q 77.5,68.5 85,62" Stroke="#3A1B0C" StrokeThickness="3" $rc Visibility="Collapsed"/>
        <Canvas x:Name="MouthOpenW">
          <Path Data="M 49.4,78.4 Q 60,74.6 70.6,78.4 Q 69,89.6 60,89.6 Q 51,89.6 49.4,78.4 Z" Fill="#7E2220"/>
          <Path Data="M 53.4,86 Q 60,81 66.6,86 Q 64,89.6 60,89.6 Q 56,89.6 53.4,86 Z" Fill="#F28F80"/>
          <Path Data="M 51,78 L 52.8,82 L 55,77 Z M 69,78 L 67.2,82 L 65,77 Z" Fill="#FFFFFF"/>
          <Path Data="M 45.6,75.6 Q 48,79.4 52,78.2 Q 60,75 68,78.2 Q 72,79.4 74.4,75.6" Stroke="#8A3A22" StrokeThickness="1.8" $rc/></Canvas>
        <Path x:Name="MouthSmileW" Data="M 48,77 Q 58,86 72,76" Stroke="#8A3A22" StrokeThickness="2.3" $rc Visibility="Collapsed"/>
        <Ellipse x:Name="MouthOW" Canvas.Left="56" Canvas.Top="76.5" Width="8" Height="10" Fill="#7E2220" Visibility="Collapsed"><Ellipse.RenderTransform><ScaleTransform x:Name="MouthOSW" CenterX="4" CenterY="5"/></Ellipse.RenderTransform></Ellipse>
        <Path x:Name="MouthFlatW" Data="M 53,80.5 Q 60,83 67,80.5" Stroke="#8A3A22" StrokeThickness="2.3" $rc Visibility="Collapsed"/>
        <!-- khăn -->
        <Path Data="M 58,97 L 49,108 L 56.4,107 L 59.6,112 L 61.6,99 Z M 63,97 L 73,107.4 L 65.6,107 L 63,112 L 59.6,99 Z" Fill="#C42A22" Stroke="#7E1512" StrokeThickness="0.8" StrokeLineJoin="Round"/>
        <Path Data="M 37,88 C 46,96 74,96 83,88 L 85.4,93 C 75,102 45,102 34.6,93 Z" Stroke="#7E1512" StrokeThickness="0.9" StrokeLineJoin="Round"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#F25A48" Offset="0"/><GradientStop Color="#B3231C" Offset="1"/></LinearGradientBrush></Path.Fill></Path>
        <Ellipse Canvas.Left="55.4" Canvas.Top="93" Width="10.4" Height="8" Fill="#E0453A" Stroke="#7E1512" StrokeThickness="0.9"/>
        <!-- tay: vẽ buông thẳng, xoay quanh vai; tay phải giơ hai ngón -->
        <Canvas Canvas.Left="29" Canvas.Top="94"><Canvas.RenderTransform><RotateTransform x:Name="ArmLRotW" CenterX="6.5" CenterY="4"/></Canvas.RenderTransform>
          <Path Data="M 0,4 C 0,-2.4 13,-2.4 13,4 L 13.4,15 L 10.6,17 L 8.4,15.4 L 6.4,17.6 L 4.4,15.4 L 2,17 L -0.4,15 Z" Stroke="#6E4520" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill>$wkFur</Path.Fill></Path>
          <Path Data="M 1.6,18 C 1,14.6 12,14.6 11.6,18 C 12.4,24 9.6,25.6 6.6,25.6 C 3.4,25.6 1,24 1.6,18 Z M 4.6,20.6 V 24.6 M 8,20.6 V 24.8" Fill="#FFCFB4" Stroke="#A8613E" StrokeThickness="0.9"/></Canvas>
        <Canvas Canvas.Left="79" Canvas.Top="94"><Canvas.RenderTransform><RotateTransform x:Name="ArmRRotW" CenterX="6.5" CenterY="4"/></Canvas.RenderTransform>
          <Path Data="M 4.6,21 L 2.6,31 M 8.6,21 L 11,30.6" Stroke="#A8613E" StrokeThickness="4.8" $rc/><Path Data="M 4.6,21 L 2.6,31 M 8.6,21 L 11,30.6" Stroke="#FFCFB4" StrokeThickness="3.2" $rc/>
          <Path Data="M 0,4 C 0,-2.4 13,-2.4 13,4 L 13.4,15 L 10.6,17 L 8.4,15.4 L 6.4,17.6 L 4.4,15.4 L 2,17 L -0.4,15 Z" Stroke="#6E4520" StrokeThickness="1" StrokeLineJoin="Round"><Path.Fill>$wkFur</Path.Fill></Path>
          <Path Data="M 1.6,18 C 1,14.6 12,14.6 11.6,18 C 12.4,23 9.6,24.6 6.6,24.6 C 3.4,24.6 1,23 1.6,18 Z" Fill="#FFCFB4" Stroke="#A8613E" StrokeThickness="0.9"/></Canvas>
        <!-- gậy múa: xoay quanh bàn tay phải (102, 74) -->
        <Canvas x:Name="StaffFront" Visibility="Collapsed"><Canvas.RenderTransform><TransformGroup><ScaleTransform ScaleX="0.78" ScaleY="0.78" CenterX="60" CenterY="80"/><RotateTransform x:Name="StaffSpin" CenterX="60" CenterY="80"/><TranslateTransform X="42" Y="-6"/></TransformGroup></Canvas.RenderTransform>
$wkStaff
        </Canvas>
      </Canvas>
"@
