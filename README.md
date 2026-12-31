# Desktop Pet

Pet nổi trên mọi cửa sổ Windows, viết bằng PowerShell + WPF. Bốn nhân vật được vẽ bằng vector trong mã nguồn.

![Axolotl](docs/preview_axolotl.png)

## Có gì

- **4 bé** gồm Flame Tofu, Grumpy Ghost, Bubbly Axolotl và Wukong. Mỗi bé có biểu cảm, trò khi rảnh và giọng nói riêng.
- **Kho shortcut:** bấm vào bé, icon ứng dụng bung ra theo vòng cung. Bấm `+` để thêm, chuột phải vào icon để bỏ.
- **Kính lúp:** ghim một điểm trên màn hình rồi mang bé sang màn khác để vừa làm việc vừa theo dõi. Lăn chuột để phóng to.
- **Né cửa sổ đang làm việc:** bị đè lên thì bé tự né tới chỗ trống gần đó, ngẫu nhiên một trong bốn kiểu: chạy, tốc biến, lướt để lại vệt sáng và tia điện, hoặc chui qua cổng lửa; cửa sổ full screen thì sang màn hình khác. Bật tắt trong menu chuột phải.
- **Luôn trên cùng** hoặc chỉ hiện khi về desktop, chọn trong menu chuột phải.
- **Bảng tùy chọn** (chuột phải, kéo chỗ trống để dời): chọn bé, thanh trượt kích thước, giao diện tiếng Anh hoặc tiếng Việt.
- **Nút tròn dưới chân:** mặc định là logo VS Code, mở phiên chat Claude gần nhất. Đổi sang chat, shortcut, kính lúp, nhắc nhở, hẹn giờ hoặc một app trong kho shortcut ở bảng tùy chọn.
- **Nhắc nhở, hẹn giờ, lịch:** Google Calendar (link iCal, gồm cả sự kiện lặp lại) và Hmm-management. Nhiều việc chạy cùng lúc thì bấm tam giác ở cạnh bảng để chuyển; nhiều sự kiện cùng giờ được gộp vào một thông báo.
- **Báo pin yếu** (20% và 10%): chuột/bàn phím không dây Logitech, tai nghe Corsair VOID/HS70, thiết bị Bluetooth mà Windows có báo pin. Xem số pin trong bảng tùy chọn.
- **Tiếng báo:** hết hẹn giờ thì chuông kêu tới khi bấm OK (tối đa 30 giây); nhắc nhở và lịch kêu một lần, sau 1 phút chưa bấm OK thì kêu thêm lần nữa. Chỉnh âm lượng hoặc tắt tiếng trong bảng tùy chọn.
- **Chat / giọng nói:** hỏi Claude ở chế độ chỉ đọc; lệnh nhanh như `timer 25 min render`, `remind me at 3pm call client`.

## Cài đặt

Cần **Windows 11** và **PowerShell 7** (bản có sẵn trong Windows là 5.1, không chạy được).

1. Cài PowerShell 7: mở Terminal, chạy `winget install Microsoft.PowerShell`.
2. Tải pet về, chọn một cách:
   - `git clone https://github.com/KaiB25/desktop-pet-public.git`
   - Hoặc bấm **Code > Download ZIP** rồi giải nén. Kiểm tra mã nguồn trước khi chạy script tải từ mạng.
3. Bấm đúp `Mo Pet.vbs`. Bé hiện ở góc dưới bên phải màn hình sau vài giây.

**Tự mở cùng Windows:** bấm `Win + R`, gõ `shell:startup`, rồi tạo shortcut của `Mo Pet.vbs` trong thư mục vừa mở.

**Cập nhật:** thoát bé, chạy `git pull` (hoặc chép đè bản mới, giữ lại `data.json`), rồi mở lại.

**Gỡ:** thoát bé, xóa thư mục và shortcut trong `shell:startup`. Pet không ghi gì vào registry.

Cài thêm khi cần tính năng tương ứng:

| Tính năng | Cần cài |
|---|---|
| Chat | [Claude Code CLI](https://code.claude.com/docs) (lệnh `claude`), đã đăng nhập |
| Giọng nói | `ffmpeg`, Python và `pip install faster-whisper`. Card NVIDIA: thêm `pip install nvidia-cublas-cu12 nvidia-cudnn-cu12` để nhận giọng nhanh hơn. Lần đầu dùng sẽ tải model nhận giọng, khá nặng |

**Không thấy bé hiện lên?** Mở PowerShell 7 trong thư mục pet, chạy `pwsh -STA -File pet.ps1` để đọc thông báo lỗi. Thiếu thư mục `art/` thì pet không chạy.

## Lưu ý sử dụng

- **Thao tác:** kéo để di chuyển, bấm để mở shortcut, bấm đúp để mở phiên chat Claude gần nhất trong VS Code, chuột phải để mở tùy chọn và thoát.
- **Nhắc nhở và hẹn giờ chỉ báo khi pet đang chạy.** Mục bị lỡ lúc pet tắt sẽ báo khi mở lại. Đừng dùng pet làm công cụ nhắc duy nhất cho việc quan trọng.
- **Quay hoặc chụp màn hình:** khi kính lúp đang mở, bé và kính không xuất hiện trong ảnh chụp và video quay màn hình.
- **Chat:** câu hỏi được gửi tới Claude qua tài khoản của bạn và tính vào hạn mức sử dụng. Claude có thể đọc tệp, tìm kiếm trên web và yêu cầu ứng dụng tự mở liên kết, tệp hoặc thư mục. Chỉ dùng với nội dung bạn tin cậy.
- **Giọng nói** được chuyển thành chữ ngay trên máy, sau đó chữ được gửi tới Claude nếu không phải lệnh nhanh.
- **Báo pin** chỉ đọc số liệu từ thiết bị. Thiết bị không hỗ trợ hoặc đang tắt thì không hiện, số pin có thể lệch vài phần trăm.
- Pet được cung cấp nguyên trạng, không có bảo hành. Bạn tự chịu trách nhiệm khi sử dụng.

## File

| File | Việc |
|---|---|
| `pet.ps1` | Cửa sổ, hình vẽ, hoạt hình, bảng hẹn giờ, chat |
| `launcher.ps1` | Kho shortcut |
| `magnifier.ps1` | Kính lúp |
| `place.ps1` | Né cửa sổ, luôn trên cùng |
| `blink.ps1` | Hiệu ứng tốc biến |
| `dash.ps1` | Hiệu ứng lướt điện và cổng lửa |
| `ships.ps1` | Thuyền buồm trên bảng thời gian |
| `options.ps1` | Bảng tùy chọn |
| `i18n.ps1` | Bản dịch tiếng Việt |
| `wukong.ps1` | Hình vẽ Wukong |
| `heroes.ps1` | Nạp gói nhân vật tùy chọn |
| `art/galaxy.py` | Tạo nền thiên hà trong cổng lửa (`art/galaxy.png`) |
| `sound.ps1` | Tiếng báo |
| `battery.ps1` | Đọc pin thiết bị không dây (chỉ đọc) |
| `native.cs`, `native.ps1` | Phần C# gọi Windows; tự biên dịch một lần vào `bin/` ở lần chạy đầu |
| `lib.ps1` | Đọc giờ, lệnh nhanh, lịch (không giao diện) |
| `stt.py` | Giọng nói thành chữ |
| `test.ps1` | Kiểm thử: `pwsh -File test.ps1` |

Thử giao diện: `pwsh -STA -File pet.ps1 -Demo -DemoSkin axo` (hoặc tên bé khác như `tofu`, `ghost`, `wukong`; hoặc `options`, `neon`, `mini`, `launch`, `lens`, `clicks`, `edges`, `place`). Ảnh lưu ở `%TEMP%\pet_demo_*.png`.

## Tích hợp tùy chọn

Hmm-management mặc định tắt. Để kết nối, mở tùy chọn và nhập URL HTTPS của máy chủ bạn tin cậy cùng token chỉ đọc cho máy chủ đó. Nhập `off` vào ô token để ngắt kết nối.

Nếu có gói nhân vật riêng, đặt thư mục `private-pack` cạnh `pet.ps1` và chạy `pwsh -STA -File pet.ps1 -PrivatePack`. Gói có chứa mã PowerShell nên chỉ dùng gói đã kiểm tra. Cách mở mặc định chỉ tải bốn nhân vật tích hợp.

## Dữ liệu cá nhân

Cấu hình nằm trong `data.json`, tự tạo khi chạy và **đã được `.gitignore` bỏ qua**. File này chứa nhắc nhở, link lịch bí mật và token (token được mã hóa theo tài khoản Windows, link lịch thì không). Đừng gửi file này cho ai hoặc đưa lên GitHub. Nếu lỡ lộ, hãy đặt lại link iCal trong Google Calendar và tạo token mới.

## Giấy phép

Mã nguồn được phát hành theo [giấy phép MIT](LICENSE). Giấy phép này không bao gồm gói nhân vật cài riêng hoặc nhãn hiệu của bên thứ ba.
