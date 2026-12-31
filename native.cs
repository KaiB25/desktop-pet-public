// Toàn bộ phần C# gọi Windows của pet. native.ps1 biên dịch file này một lần thành bin\*.dll.
using Microsoft.Win32.SafeHandles;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading.Tasks;
using System.Threading;
using System;

// ---- pet.ps1 ----
public static class DauHuDwm {
  [StructLayout(LayoutKind.Sequential)] public struct Margins { public int L, R, T, B; }
  [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int val, int size);
  [DllImport("dwmapi.dll")] static extern int DwmExtendFrameIntoClientArea(IntPtr h, ref Margins m);
  [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
  public static void Glass(IntPtr h) {
    int on = 1, round = 2, acrylic = 3;
    DwmSetWindowAttribute(h, 20, ref on, 4);      // nền tối
    DwmSetWindowAttribute(h, 33, ref round, 4);   // bo góc
    var m = new Margins { L = -1, R = -1, T = -1, B = -1 };
    DwmExtendFrameIntoClientArea(h, ref m);
    DwmSetWindowAttribute(h, 38, ref acrylic, 4); // acrylic
    SetWindowLong(h, -16, GetWindowLong(h, -16) & ~0x80000); // bỏ nút hệ thống (WS_SYSMENU)
  }
}

// ---- launcher.ps1 ----
public static class PetIcon {
  [StructLayout(LayoutKind.Sequential)] public struct SIZE { public int W, H; }
  [ComImport, Guid("bcc18b79-ba16-442f-80c4-8a59c30c463b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IFactory { [PreserveSig] int GetImage(SIZE s, int flags, out IntPtr bmp); }
  [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)]
  static extern void SHCreateItemFromParsingName(string path, IntPtr bc, [MarshalAs(UnmanagedType.LPStruct)] Guid iid, [MarshalAs(UnmanagedType.Interface)] out IFactory f);
  [DllImport("gdi32.dll")] public static extern bool DeleteObject(IntPtr o);
  public static IntPtr Get(string path, int size) {   // HBITMAP, người gọi phải DeleteObject
    IFactory f; IntPtr b; SHCreateItemFromParsingName(path, IntPtr.Zero, typeof(IFactory).GUID, out f);
    Marshal.ThrowExceptionForHR(f.GetImage(new SIZE { W = size, H = size }, 4, out b)); return b;   // 4 = chỉ icon, không thumbnail
  }
}

// ---- magnifier.ps1 ----
public static class PetScreen {
  [StructLayout(LayoutKind.Sequential)] struct POINT { public int X, Y; }
  [StructLayout(LayoutKind.Sequential)] struct BMI { public int Size, W, H; public short Planes, Bits; public int Comp, ImgSize, Xp, Yp, Used, Imp, Pal; }
  [DllImport("user32.dll")] public static extern bool SetWindowDisplayAffinity(IntPtr h, uint mode);
  [DllImport("user32.dll")] static extern bool GetCursorPos(out POINT p);
  [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
  [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr dc);
  [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr dc);
  [DllImport("gdi32.dll")] static extern IntPtr CreateDIBSection(IntPtr dc, ref BMI b, uint use, out IntPtr bits, IntPtr sec, uint off);
  [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr dc, IntPtr o);
  [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr o);
  [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr dc);
  [DllImport("gdi32.dll")] static extern bool GdiFlush();
  [DllImport("gdi32.dll")] static extern bool BitBlt(IntPtr d, int x, int y, int w, int h, IntPtr s, int sx, int sy, int rop);
  public static int[] Cursor() { POINT p; GetCursorPos(out p); return new[] { p.X, p.Y }; }
  // điểm ảnh BGR32 của vùng màn hình; null nếu Windows không cho chụp (màn hình khoá…). layered: kèm cửa sổ trong suốt (chỉ để soát giao diện)
  public static byte[] Grab(int x, int y, int w, int h, bool layered) {
    IntPtr scr = GetDC(IntPtr.Zero), mem = CreateCompatibleDC(scr), bits;
    var b = new BMI { Size = 40, W = w, H = -h, Planes = 1, Bits = 32 };
    IntPtr bmp = CreateDIBSection(mem, ref b, 0, out bits, IntPtr.Zero, 0), old = SelectObject(mem, bmp);
    byte[] buf = null;
    if (BitBlt(mem, 0, 0, w, h, scr, x, y, layered ? 0x40CC0020 : 0x00CC0020)) { GdiFlush(); buf = new byte[w * h * 4]; Marshal.Copy(bits, buf, 0, buf.Length); }
    SelectObject(mem, old); DeleteObject(bmp); DeleteDC(mem); ReleaseDC(IntPtr.Zero, scr);
    return buf;
  }
}

// ---- blink.ps1 ----
public static class PetGhost {
  [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] static extern int SetWindowLong(IntPtr h, int i, int v);
  public static void ClickThrough(IntPtr h) { SetWindowLong(h, -20, GetWindowLong(h, -20) | 0x08000020); }   // NOACTIVATE + TRANSPARENT
}

// ---- place.ps1 ----
public static class PetWin {
  [StructLayout(LayoutKind.Sequential)] struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
  // cửa sổ đang làm việc: { hwnd, trái, trên, phải, dưới }; null = desktop / chính bé / thanh tác vụ / Start…
  public static long[] Foreground(uint self) {
    IntPtr h = GetForegroundWindow(); if (h == IntPtr.Zero || IsIconic(h)) return null;
    uint pid; GetWindowThreadProcessId(h, out pid); if (pid == self) return null;
    var c = new StringBuilder(128); GetClassName(h, c, 128); string s = c.ToString();
    if (s == "Progman" || s == "WorkerW" || s == "Shell_TrayWnd" || s == "Shell_SecondaryTrayWnd" || s == "XamlExplorerHostIslandWindow" || s == "MultitaskingViewFrame" || s == "ForegroundStaging" || s == "Windows.UI.Core.CoreWindow") return null;
    RECT r; GetWindowRect(h, out r); return new long[] { h.ToInt64(), r.L, r.T, r.R, r.B };
  }
  [DllImport("user32.dll")] static extern IntPtr GetTopWindow(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint cmd);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int n);
  // tại điểm (x,y), bỏ qua cửa sổ của chính bé: thứ nằm trên cùng có phải nền desktop không?
  public static bool DesktopAt(int x, int y, uint self) {
    for (IntPtr h = GetTopWindow(IntPtr.Zero); h != IntPtr.Zero; h = GetWindow(h, 2)) {
      if (!IsWindowVisible(h) || IsIconic(h) || (GetWindowLong(h, -20) & 0x20) != 0) continue;   // 0x20: lớp phủ bấm xuyên qua được
      RECT r; GetWindowRect(h, out r); if (x < r.L || x >= r.R || y < r.T || y >= r.B) continue;
      uint pid; GetWindowThreadProcessId(h, out pid); if (pid == self) continue;
      int cloaked; if (DwmGetWindowAttribute(h, 14, out cloaked, 4) == 0 && cloaked != 0) continue;   // ẩn ở desktop ảo khác
      var c = new StringBuilder(128); GetClassName(h, c, 128); string s = c.ToString(); return s == "Progman" || s == "WorkerW";
    }
    return true;
  }
  public static void Move(IntPtr h, int x, int y) { SetWindowPos(h, IntPtr.Zero, x, y, 0, 0, 0x15); }   // chỉ dời chỗ, một lệnh cho cả hai trục
  public static void Behind(IntPtr h, IntPtr front) { SetWindowPos(h, front, 0, 0, 0, 0, 0x13); }   // xếp ngay dưới một cửa sổ khác
  public static void ToBottom(IntPtr h) { SetWindowPos(h, new IntPtr(1), 0, 0, 0, 0, 0x13); }   // không đổi cỡ, chỗ, focus
}

// ---- battery.ps1 ----
public class PetBatteryInfo { public string Id, Name; public int Percent; public bool Charging; }
public static class PetBattery {
  [StructLayout(LayoutKind.Sequential)] struct Attr { public int Size; public ushort Vid, Pid, Ver; }
  [StructLayout(LayoutKind.Sequential)] struct Caps { public ushort Usage, UsagePage, InLen, OutLen, FeatLen; [MarshalAs(UnmanagedType.ByValArray, SizeConst = 17)] public ushort[] R; public ushort a, b, c, d, e, f, g, h, i, j; }
  [StructLayout(LayoutKind.Sequential)] struct Key { public Guid G; public uint Id; public Key(string g, uint id) { G = new Guid(g); Id = id; } }
  [DllImport("hid.dll")] static extern void HidD_GetHidGuid(out Guid g);
  [DllImport("hid.dll")] static extern bool HidD_GetAttributes(SafeFileHandle h, ref Attr a);
  [DllImport("hid.dll")] static extern bool HidD_GetPreparsedData(SafeFileHandle h, out IntPtr p);
  [DllImport("hid.dll")] static extern bool HidD_FreePreparsedData(IntPtr p);
  [DllImport("hid.dll")] static extern int HidP_GetCaps(IntPtr p, out Caps c);
  [DllImport("hid.dll", CharSet = CharSet.Unicode)] static extern bool HidD_GetProductString(SafeFileHandle h, StringBuilder s, int len);
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern SafeFileHandle CreateFile(string n, uint acc, uint share, IntPtr sec, uint disp, uint flags, IntPtr t);
  [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_Interface_List_SizeW(out int len, ref Guid g, string id, uint fl);
  [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_Interface_ListW(ref Guid g, string id, char[] buf, int len, uint fl);
  [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_ID_List_SizeW(out int len, string filter, uint fl);
  [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_Device_ID_ListW(string filter, char[] buf, int len, uint fl);
  [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Locate_DevNodeW(out uint node, string id, uint fl);
  [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)] static extern int CM_Get_DevNode_PropertyW(uint node, ref Key k, out uint type, byte[] buf, ref int size, uint fl);

  static byte[] Prop(uint node, Key k) { var b = new byte[512]; int n = b.Length; uint t; return CM_Get_DevNode_PropertyW(node, ref k, out t, b, ref n, 0) == 0 && t != 0 ? b.Take(n).ToArray() : null; }

  // gửi một báo cáo rồi chờ câu trả lời khớp; bỏ qua các báo cáo khác (chuột đang di, G HUB / iCUE đang hỏi…)
  static byte[] Ask(FileStream s, byte[] msg, int outLen, int inLen, Func<byte[], bool> ok) {
    var o = new byte[Math.Max(outLen, msg.Length)]; Array.Copy(msg, o, msg.Length);
    using (var cts = new CancellationTokenSource(700)) {
      try {
        s.WriteAsync(o, 0, o.Length, cts.Token).GetAwaiter().GetResult();
        while (true) { var b = new byte[inLen]; if (s.ReadAsync(b, 0, inLen, cts.Token).GetAwaiter().GetResult() > 0 && ok(b)) return b; }
      } catch (OperationCanceledException) { return null; } catch (IOException) { return null; }
    }
  }
  // HID++ 2.0: hỏi số thứ tự tính năng rồi gọi hàm; 0x0D là mã riêng của bé để nhận ra câu trả lời của mình
  static byte[] Pp(FileStream s, Caps c, byte dev, byte feat, byte func, params byte[] args) {
    var m = new byte[20]; m[0] = 0x11; m[1] = dev; m[2] = feat; m[3] = (byte)(func << 4 | 0x0D); Array.Copy(args, 0, m, 4, args.Length);
    var r = Ask(s, m, c.OutLen, c.InLen, b => b[1] == dev && ((b[2] == feat && b[3] == m[3]) || (b[2] == 0xFF && b[3] == feat && b[4] == m[3])));
    return r == null || r[2] == 0xFF ? null : r.Skip(4).ToArray();
  }
  static void Logitech(FileStream s, Caps c, string path, List<PetBatteryInfo> found) {
    foreach (byte dev in new byte[] { 1, 2, 3, 0xFF }) {
      if (Pp(s, c, dev, 0, 0, 0, 1) == null) continue;   // không có thiết bị ở số này, khỏi hỏi tiếp
      Func<int, byte> feat = id => { var r = Pp(s, c, dev, 0, 0, (byte)(id >> 8), (byte)id); return r == null ? (byte)0 : r[0]; };
      int pct = -1; bool chg = false; byte f; byte[] v;
      if ((f = feat(0x1004)) != 0 && (v = Pp(s, c, dev, f, 1)) != null) { pct = v[0] > 0 ? v[0] : (v[1] >= 8 ? 90 : v[1] >= 4 ? 50 : v[1] >= 2 ? 15 : 5); chg = v[2] != 0; }
      else if ((f = feat(0x1000)) != 0 && (v = Pp(s, c, dev, f, 0)) != null) { pct = v[0]; chg = v[2] >= 1 && v[2] <= 4; }
      else if ((f = feat(0x1001)) != 0 && (v = Pp(s, c, dev, f, 0)) != null) { int mv = v[0] << 8 | v[1]; pct = Math.Max(1, Math.Min(100, (mv - 3500) * 100 / 650)); chg = (v[2] & 0x80) != 0; }   // shortcut: 3,5–4,15 V quy thẳng ra %, sai vài % ở giữa; cần chính xác thì thêm bảng đường xả
      if (pct <= 0) continue;
      string name = ""; if ((f = feat(0x0005)) != 0 && (v = Pp(s, c, dev, f, 0)) != null) { int n = v[0]; while (name.Length < n && (v = Pp(s, c, dev, f, 1, (byte)name.Length)) != null) { var part = Encoding.ASCII.GetString(v).Split('\0')[0]; if (part == "") break; name += part; } if (name.Length > n) name = name.Substring(0, n); }
      found.Add(new PetBatteryInfo { Id = "logi|" + dev + "|" + name, Name = name == "" ? "Logitech" : name.Trim(), Percent = pct, Charging = chg });
      if (dev == 0xFF) break;
    }
  }
  static void Corsair(FileStream s, Caps c, string name, List<PetBatteryInfo> found) {
    var r = Ask(s, new byte[] { 0xC9, 0x64 }, c.OutLen, c.InLen, b => b[0] == 0x64);
    if (r == null || r[4] == 0) return;   // 0 = tai nghe đang tắt
    int pct = r[2] & 0x7F; if (pct > 0) found.Add(new PetBatteryInfo { Id = "corsair|" + name, Name = name, Percent = Math.Min(100, pct), Charging = r[4] == 4 || r[4] == 5 });
  }
  // S98Pro 2.4 GHz: SONiX battery status, report ID 0, byte-sum checksum.
  // https://github.com/donglover69/sonix-keyboard-studio
  static void S98Pro(FileStream s, Caps c, List<PetBatteryInfo> found) {
    var query = new byte[33];
    query[1] = 0x20; query[2] = 1; query[32] = 0x21;
    var reply = Ask(s, query, c.OutLen, c.InLen, b =>
      b[0] == 0 && b[1] == 0x20 && b[2] == 1 && b[3] == 0 && b[4] <= 100 &&
      (b.Take(32).Sum(x => (int)x) & 255) == b[32]);
    if (reply != null) found.Add(new PetBatteryInfo {
      Id = "sonix|S98Pro", Name = "S98Pro", Percent = reply[4]
    });
  }
  static void Bluetooth(List<PetBatteryInfo> found) {
    var batt = new Key("104EA319-6EE2-4701-BD47-8DDBF425BBE5", 2); var cont = new Key("8C7ED206-3F8A-4827-B3AB-AE9E1FAEFC6C", 2); var conn = new Key("83DA6326-97A6-4088-9453-A1923F573B29", 15); var label = new Key("A45C254E-DF1C-4EFD-8020-67D146A850E0", 14);
    var off = new HashSet<string>(); var hits = new List<PetBatteryInfo>();
    foreach (var en in new[] { "BTHENUM", "BTHLE", "BTHLEDEVICE", "BTHHFENUM" }) {
      int len; if (CM_Get_Device_ID_List_SizeW(out len, en, 0x101) != 0 || len < 2) continue;   // 0x101: theo bộ liệt kê, chỉ thiết bị đang có mặt
      var buf = new char[len]; if (CM_Get_Device_ID_ListW(en, buf, len, 0x101) != 0) continue;
      foreach (var id in new string(buf).Split(new[] { '\0' }, StringSplitOptions.RemoveEmptyEntries)) {
        uint node; if (CM_Locate_DevNodeW(out node, id, 0) != 0) continue;
        var cb = Prop(node, cont); var box = cb == null ? id : BitConverter.ToString(cb);
        var on = Prop(node, conn); if (on != null && on[0] == 0) off.Add(box);
        var p = Prop(node, batt); if (p == null || p[0] == 0 || p[0] > 100) continue;
        var nm = Prop(node, label); hits.Add(new PetBatteryInfo { Id = "bt|" + box, Name = nm == null ? "Bluetooth" : Encoding.Unicode.GetString(nm).TrimEnd('\0'), Percent = p[0] });
      }
    }
    foreach (var g in hits.GroupBy(x => x.Id)) if (!off.Contains(g.Key.Substring(3))) found.Add(g.First());   // đã ngắt kết nối: số pin là số cũ, bỏ
  }
  public static PetBatteryInfo[] Read() {
    var found = new List<PetBatteryInfo>(); Guid g; HidD_GetHidGuid(out g); int len;
    if (CM_Get_Device_Interface_List_SizeW(out len, ref g, null, 0) == 0 && len > 1) {
      var buf = new char[len]; CM_Get_Device_Interface_ListW(ref g, null, buf, len, 0);
      foreach (var path in new string(buf).Split(new[] { '\0' }, StringSplitOptions.RemoveEmptyEntries)) {
        bool logi = path.IndexOf("vid_046d", StringComparison.OrdinalIgnoreCase) >= 0, cors = path.IndexOf("vid_1b1c", StringComparison.OrdinalIgnoreCase) >= 0;
        bool s98 = path.IndexOf("vid_05ac&pid_024f&mi_03", StringComparison.OrdinalIgnoreCase) >= 0;
        if (!logi && !cors && !s98) continue;
        try {
          using (var h = CreateFile(path, 0xC0000000, 3, IntPtr.Zero, 3, 0x40000000, IntPtr.Zero)) {
            if (h.IsInvalid) continue;
            IntPtr pre; Caps c; if (!HidD_GetPreparsedData(h, out pre)) continue; HidP_GetCaps(pre, out c); HidD_FreePreparsedData(pre);
            bool pp = logi && c.UsagePage >= 0xFF00 && c.InLen == 20 && c.OutLen == 20, voidFam = cors && c.UsagePage == 0xFFC5 && c.OutLen > 1;
            // Several unrelated keyboards share this VID/PID. Match both the product and battery interface.
            var sb = new StringBuilder(128);
            if (s98) {
              if (c.UsagePage != 0xFF60 || c.Usage != 0x61 || c.InLen != 33 || c.OutLen != 33) continue;
              if (!HidD_GetProductString(h, sb, 256) || !sb.ToString().Trim().Equals("S98Pro Dongle", StringComparison.OrdinalIgnoreCase)) continue;
            } else if (!pp && !voidFam) continue;
            using (var s = new FileStream(h, FileAccess.ReadWrite, 0, true)) {
              if (pp) Logitech(s, c, path, found);
              else if (s98) S98Pro(s, c, found);
              else {
                HidD_GetProductString(h, sb, 256);
                string name = sb.ToString().Trim();
                if (path.IndexOf("vid_1b1c&pid_0a38", StringComparison.OrdinalIgnoreCase) >= 0) name = "Corsair HS70";
                Corsair(s, c, name.Length == 0 ? "Corsair" : name, found);
              }
            }
          }
        } catch (Exception e) { LastError = e.Message; }   // một thiết bị lỗi không được chặn các thiết bị còn lại
      }
    }
    try { Bluetooth(found); } catch (Exception e) { LastError = e.Message; }
    return found.ToArray();
  }
  public static string LastError = "";
  public static Task<PetBatteryInfo[]> ReadAsync() { return Task.Run(() => Read()); }
}

// ---- sound.ps1 ----
public static class PetSound {
  // đọc file .wav, chỉnh mức đỉnh theo level (1 = sát mức to nhất mà không vỡ tiếng), trả về .wav mới; định dạng khác 16-bit PCM thì để nguyên
  public static byte[] Load(string path, double level) {
    var b = File.ReadAllBytes(path); int p = 12, bits = 0;
    while (p + 8 <= b.Length) {
      string id = Encoding.ASCII.GetString(b, p, 4); long size = BitConverter.ToUInt32(b, p + 4); int at = p + 8;
      if (id == "fmt ") bits = BitConverter.ToInt16(b, at + 14);
      if (id == "data") {
        if (bits != 16) return b;
        int end = (int)Math.Min(b.Length, at + size) - 1, peak = 1;
        for (int i = at; i < end; i += 2) peak = Math.Max(peak, Math.Abs((int)BitConverter.ToInt16(b, i)));
        double k = 29000.0 * Math.Max(0, Math.Min(1, level)) / peak;
        for (int i = at; i < end; i += 2) { short v = (short)(BitConverter.ToInt16(b, i) * k); b[i] = (byte)v; b[i + 1] = (byte)(v >> 8); }
        return b;
      }
      p = (int)Math.Min(int.MaxValue - 16, at + size + (size & 1));
    }
    return b;
  }
}
