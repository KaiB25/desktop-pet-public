# Nạp phần C# (native.cs) từ DLL biên dịch sẵn. Add-Type thẳng trong pet sẽ giữ cả bộ biên dịch trong RAM (~50 MB) suốt lúc chạy,
# nên lần đầu (hoặc khi native.cs đổi) thì nhờ một tiến trình PowerShell khác biên dịch ra bin\, các lần sau chỉ nạp DLL.
& {
  $src = "$PSScriptRoot\native.cs"; $bin = "$PSScriptRoot\bin"
  $id = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes([IO.File]::ReadAllText($src) + $PSVersionTable.PSVersion))).Substring(0, 16)
  $dll = "$bin\native-$id.dll"
  try {
    if (-not (Test-Path -LiteralPath $dll)) {
      [void](New-Item -ItemType Directory -Force $bin); $tmp = "$bin\build-$PID.dll"
      $cmd = "Add-Type -LiteralPath '{0}' -OutputAssembly '{1}' -OutputType Library" -f $src.Replace("'", "''"), $tmp.Replace("'", "''")
      & ([Environment]::ProcessPath) -NoProfile -EncodedCommand ([Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))) *> $null
      Get-ChildItem $bin -Filter 'native-*.dll' | Remove-Item -ErrorAction SilentlyContinue   # bản cũ; đang có pet khác dùng thì để lại
      Move-Item -LiteralPath $tmp $dll -Force -ErrorAction Stop
    }
    Add-Type -LiteralPath $dll -ErrorAction Stop
  } catch { Add-Type -LiteralPath $src }   # thư mục chỉ đọc, bị chặn…: biên dịch tại chỗ như trước, chỉ tốn RAM hơn
}
