# Bản mặc định chỉ nạp các nhân vật vector.
$heroes = [ordered]@{}
$heroXaml = ''
if ($PrivatePack) {
  . "$PSScriptRoot\private-pack\heroes.ps1"
}
