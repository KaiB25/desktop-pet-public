# Thuyền buồm nhỏ, gốc tọa độ ở mặt nước.
$shipArt = [ordered]@{}
foreach ($style in @('coral', '#FF7558', '#FFDE8B'), @('mint', '#22BFAB', '#B4F9EC')) {
  $shipArt[$style[0]] = @"
<Canvas NS>
  <Path Data="M 0,-24 V -3" Stroke="#523D41" StrokeThickness="1.3"/>
  <Path Data="M 0,-24 L 8,-22 L 0,-19 Z" Fill="$($style[1])"/>
  <Path Data="M -1,-21 Q -10,-14 -13,-7 L -1,-7 Z" Fill="#FFF7DF" Stroke="#61484A" StrokeThickness="0.6"/>
  <Path Data="M 1,-18 Q 10,-15 11,-7 L 1,-7 Z" Fill="$($style[2])" Stroke="#61484A" StrokeThickness="0.6"/>
  <Path Data="M -16,-5 L 14,-5 Q 12,3 6,3 H -6 Q -11,3 -16,-5 Z" Fill="$($style[1])" Stroke="#523D41" StrokeThickness="1"/>
  <Path Data="M -12,-3 H 12" Stroke="#FFF7DF" StrokeThickness="1.5"/>
  <Path Data="M -6,0 H -5 M 0,0 H 1 M 6,0 H 7" Stroke="#523D41" StrokeThickness="1.7" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
</Canvas>
"@
}
$script:ship = ''; $script:shipAt = 0
function Set-Ship([string]$name) {
  $script:ship = $name; $script:shipAt = $script:t
  foreach ($spot in $BoatHull, $MiniBoat) { $spot.Children.Clear(); [void]$spot.Children.Add([Windows.Markup.XamlReader]::Parse($shipArt[$name].Replace('NS', $ns))) }
}
function Switch-Ship { Set-Ship ($shipArt.Keys | Get-Random) }
