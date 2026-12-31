# Ngôn ngữ giao diện: chữ gốc trong code là tiếng Anh, bảng này là bản tiếng Việt. Thêm chữ mới nhớ thêm ở đây (test.ps1 sẽ báo nếu thiếu).
# Tr 'English' → chữ theo ngôn ngữ đang chọn; không có trong bảng (tên task, câu trả lời của Claude…) thì giữ nguyên.
$viText = @{
  # tên bé
  'Flame Tofu' = 'Đậu Hũ Lửa'; 'Grumpy Ghost' = 'Ma Cọc Cằn'; 'Bubbly Axolotl' = 'Axolotl Bong Bóng'; 'Wukong' = 'Ngộ Không'
  'Flame Tofu reporting! Click me for shortcuts, right-click for options.' = 'Đậu Hũ Lửa có mặt! Bấm mình mở shortcut, chuột phải mở tùy chọn.'
  'Hmph, Grumpy Ghost here. Click for shortcuts, right-click for options.' = 'Hừm, Ma Cọc Cằn đây. Bấm mở shortcut, chuột phải mở tùy chọn.'
  'Blub! Bubbly Axolotl here. Click me for shortcuts, right-click for options.' = 'Blub! Axolotl đây. Bấm mình mở shortcut, chuột phải mở tùy chọn.'
  'The Monkey King has arrived! Click me for shortcuts, right-click for options.' = 'Lão Tôn tới đây! Bấm mở shortcut, chuột phải mở tùy chọn.'
  # lời nói lúc rảnh
  'Hot tofu coming through. Back to work!' = 'Đậu hũ đang nóng hổi, làm tiếp nào!'; 'Remember to Ctrl+S your project!' = 'Nhớ Ctrl+S project nhé!'
  'Have a sip of water to cool down.' = 'Uống ngụm nước cho hạ hỏa đi.'; 'Rest your eyes for 20 seconds. Look far away.' = 'Nghỉ mắt 20 giây, nhìn ra xa chút.'
  'Is the render done yet?' = 'Render xong chưa đó?'; 'Fire it up! Almost there!' = 'Cháy lên! Sắp xong rồi!'; 'Sit up straight!' = 'Thẳng lưng lên nào.'
  'I''m tofu, but I''m not soft!' = 'Mình là đậu hũ, nhưng không mềm yếu đâu nha!'
  'Hmph. Stop staring and get to work.' = 'Hứ. Làm việc đi chứ nhìn gì.'; 'Forgot to Ctrl+S again? Hmm.' = 'Lại quên Ctrl+S à? Hừm.'
  'Drink some water. Not that I care.' = 'Uống nước đi. Không phải vì tôi lo đâu.'; 'Rest your eyes for 20 seconds. That''s an order.' = 'Nghỉ mắt 20 giây. Đây là mệnh lệnh.'
  'This render is so slow... annoying.' = 'Render chậm thế... bực ghê.'; 'I''m not angry. Just a little annoyed.' = 'Tôi không giận. Chỉ hơi bực thôi.'
  'Sit up straight. You''re tiring me out.' = 'Ngồi thẳng lưng lên. Nhìn mà mệt.'; 'Don''t poke me... unless it''s important.' = 'Đừng chọc tôi... trừ khi có việc thật.'
  'Blub blub! Let''s make something cute.' = 'Blub blub! Làm gì đó dễ thương đi.'; 'Did you hit Ctrl+S? Pretty please?' = 'Bấm Ctrl+S chưa? Năn nỉ đó?'
  'Water break! I live in water, trust me.' = 'Uống nước nào! Mình sống dưới nước, tin mình đi.'; 'Blink blink. Rest your eyes for 20 seconds.' = 'Chớp chớp. Nghỉ mắt 20 giây nha.'
  'Rendering... I''ll blow bubbles while we wait.' = 'Đang render... mình thổi bong bóng chờ nha.'; 'You''re doing swimmingly!' = 'Bạn đang làm tốt lắm!'
  'Wiggle your shoulders like my gills!' = 'Lắc vai như mang của mình nè!'; 'I can regrow limbs. You can finish this edit.' = 'Mình mọc lại được cả tay. Bạn dựng xong được video này mà.'
  '72 transformations, and none of them saves your file. Ctrl+S!' = '72 phép biến hóa, không phép nào lưu file hộ. Ctrl+S đi!'
  'Even I rest on my cloud. Take 20 seconds.' = 'Lão Tôn còn nghỉ trên mây. Nghỉ mắt 20 giây đi.'; 'This render? I could ride to the West and back.' = 'Render này à? Lão Tôn đi Tây Thiên về còn kịp.'
  'Water! A thirsty hero wins nothing.' = 'Uống nước! Anh hùng khát nước thì đánh đấm gì.'; 'Straight back, like my golden staff!' = 'Lưng thẳng như gậy Như Ý nào!'
  'That deadline is just a small demon.' = 'Deadline chỉ là con yêu quái nhỏ thôi.'; 'One somersault, one more shot done!' = 'Một cú cân đẩu vân, xong thêm một shot!'; 'My eyes see everything. Including that typo.' = 'Hỏa nhãn kim tinh thấy hết. Kể cả lỗi chính tả kia.'
  # nhắc nhở, hẹn giờ, lịch
  'Reminder' = 'Nhắc nhở'; 'Timer' = 'Hẹn giờ'; 'Time''s up!' = 'Hết giờ!'; 'Your timer is done.' = 'Hẹn giờ đã xong.'; 'It''s time!' = 'Đến giờ rồi!'
  'Hmm · up next' = 'Hmm · sắp tới'; 'Calendar · up next' = 'Lịch · sắp tới'; 'Snooze 5''' = 'Báo lại 5'''; 'Click to expand' = 'Bấm để mở lại'
  'Okay, I''ll remind you again in 5 minutes.' = 'Ok, 5 phút nữa mình nhắc lại.'; 'Timer cancelled.' = 'Đã huỷ hẹn giờ.'
  'New reminder' = 'Nhắc nhở mới'; 'When? (14:30 · 3pm · 2:30 pm · 31/12 8:00 · +15 = in 15 minutes)' = 'Lúc nào? (14:30 · 14h30 · 3 giờ chiều · 31/12 8:00 · +15 = sau 15 phút)'; 'Remind me to…' = 'Nhắc gì?'
  'I don''t get that time. Try 14:30, 3pm, 31/12 8:00 or +15.' = 'Mình không hiểu giờ đó. Gõ kiểu 14:30, 14h30, 31/12 8:00 hoặc +15 nha.'
  'Okay, I''ll remind you at {0:HH:mm dd/MM}!' = 'Ok, {0:HH:mm dd/MM} mình nhắc nhé!'; 'Okay, I''ll remind you at {0:HH:mm dd/MM}: {1}' = 'Ok, {0:HH:mm dd/MM} mình nhắc: {1}'
  'How many minutes?' = 'Bao nhiêu phút?'; 'Note (optional)' = 'Ghi chú (không bắt buộc)'; 'Minutes must be greater than 0, e.g. 25.' = 'Số phút phải lớn hơn 0, ví dụ 25.'
  'Timer started: {0} min!' = 'Bắt đầu đếm {0} phút!'; 'Timer set: {0} min.' = 'Đã hẹn giờ {0} phút.'
  'Coming up' = 'Sắp tới'; '[Timer]' = '[Hẹn giờ]'; '[Reminder]' = '[Nhắc]'; '[Calendar]' = '[Lịch]'; 'all day' = 'cả ngày'; 'Nothing yet.' = 'Chưa có gì.'; 'Delete selected' = 'Xoá mục đã chọn'; 'Close' = 'Đóng'
  'Google Calendar not connected (right-click > Google Calendar).' = 'Chưa kết nối Google Calendar (chuột phải > Google Calendar).'; 'Calendar error: {0}' = 'Lỗi tải lịch: {0}'
  'Hmm-management not connected (right-click > Hmm-management).' = 'Chưa kết nối Hmm-management (chuột phải > Hmm-management).'; 'Hmm error: {0}' = 'Lỗi Hmm: {0}'
  'Connect Google Calendar' = 'Kết nối Google Calendar'; 'Notify how many minutes before?' = 'Báo trước bao nhiêu phút?'
  'Paste the "Secret address in iCal format" (Google Calendar > Settings > your calendar > Integrate calendar). Leave empty to turn off.' = 'Dán "Địa chỉ bí mật ở định dạng iCal" (Google Calendar > Cài đặt > chọn lịch > Tích hợp lịch). Để trống = tắt.'
  'Calendar connected, I''ll warn you before meetings!' = 'Đã nối lịch, mình sẽ báo trước giờ họp!'; 'Calendar alerts turned off.' = 'Đã tắt báo lịch.'
  'Connect Hmm-management' = 'Kết nối Hmm-management'; 'App URL' = 'Địa chỉ app'
  'Read-level pm_… token (Hmm > Account > MCP access > Create token). Leave empty to keep the current one; type "off" to disconnect.' = 'Token pm_… mức Đọc (Hmm > Tài khoản > Truy cập MCP > Tạo token). Để trống = giữ token đang dùng; gõ "off" để ngắt.'
  'Hmm disconnected.' = 'Đã ngắt Hmm.'; 'The Hmm token must start with pm_.' = 'Token Hmm phải bắt đầu bằng pm_ nha.'; 'Connecting to Hmm…' = 'Đang nối Hmm…'
  'token invalid, expired or disabled' = 'token sai, hết hạn hoặc đã tắt'; 'Could not read Hmm data' = 'Dữ liệu Hmm không đọc được'; 'Hmm connected: {0} tasks in the next 8 days.' = 'Đã nối Hmm: {0} task trong 8 ngày tới.'
  # chat, giọng nói
  'No VS Code chat session found.' = 'Chưa thấy phiên chat VS Code nào.'; 'Opening chat!' = 'Mở chat đây!'; 'Couldn''t open chat: {0}' = 'Không mở được chat: {0}'; 'Opening VS Code chat…' = 'Đang mở chat VS Code…'
  'Hang on, still answering the last one.' = 'Đợi mình trả lời câu trước đã nhé.'; 'Thinking…' = 'Đang nghĩ…'; 'Let me think…' = 'Để mình nghĩ chút…'; 'Ready' = 'Sẵn sàng'; '(done)' = '(xong)'
  'No microphone found.' = 'Không tìm thấy micro.'; 'Listening… press the red button when done' = 'Đang nghe… bấm nút đỏ khi nói xong'; 'I''m listening…' = 'Mình đang nghe…'; 'Transcribing…' = 'Đang chuyển giọng thành chữ…'
  'Error: {0}' = 'Lỗi: {0}'; '(click me to read)' = '(bấm mình để xem)'; 'Took over 5 minutes, I stopped it.' = 'Quá 5 phút chưa xong, mình dừng lại.'
  'Didn''t catch that, say it again?' = 'Mình không nghe rõ, nói lại nha.'; 'Speech error: {0}' = 'Lỗi nhận giọng: {0}'; 'Started a new conversation.' = 'Bắt đầu cuộc trò chuyện mới.'
  'New conversation' = 'Cuộc trò chuyện mới'; 'Hide' = 'Ẩn'; 'Speak a command' = 'Nói lệnh'; 'Send (Enter)' = 'Gửi (Enter)'; 'Open the latest Claude chat in VS Code' = 'Mở phiên chat Claude gần nhất trong VS Code'
  'Open Hmm-management' = 'Mở Hmm-management'; 'Cancel timer' = 'Huỷ hẹn giờ'; 'Minimize' = 'Thu nhỏ'
  # kho shortcut
  'Magnifier' = 'Kính lúp'; 'Add a shortcut…' = 'Thêm shortcut…'; 'Add a shortcut' = 'Thêm shortcut'; 'Opening {0}!' = 'Đang mở {0}!'; 'Couldn''t open {0}.' = 'Không mở được {0}.'
  'Remove {0}' = 'Bỏ {0}'; 'Removed {0}.' = 'Đã bỏ {0}.'; 'Search installed apps, then double-click one (or press Add).' = 'Gõ để tìm app đã cài, rồi bấm đúp (hoặc bấm Thêm).'
  'Browse file…' = 'Chọn file…'; 'Cancel' = 'Huỷ'; 'Add' = 'Thêm'; 'OK' = 'OK'; '{0} is already there.' = '{0} đã có rồi.'; 'Added {0}!' = 'Đã thêm {0}!'
  'That is a full house! Right-click an icon to remove one first.' = 'Hết chỗ rồi! Chuột phải vào một icon để bỏ bớt đã.'; 'Choose a program or file' = 'Chọn chương trình hoặc file'
  # kính lúp
  'Zoom out (or mouse wheel)' = 'Thu nhỏ (hoặc lăn chuột)'; 'Zoom in (or mouse wheel)' = 'Phóng to (hoặc lăn chuột)'; 'Pick another spot to watch' = 'Chọn điểm khác để soi'; 'Close magnifier' = 'Đóng kính lúp'
  'Pinned: always watching that spot. Click to look under the lens instead' = 'Đang ghim: luôn soi điểm đó. Bấm để soi ngay dưới kính'; 'Looking under the lens. Click to pin this spot' = 'Đang soi ngay dưới kính. Bấm để ghim điểm này'
  'Watching it! Drag me to any screen.' = 'Đang soi rồi! Kéo mình sang màn nào cũng được.'; 'Click the spot to watch. Esc = cancel.' = 'Bấm vào chỗ muốn soi. Esc = thôi.'
  # bảng tùy chọn
  'Shortcuts' = 'Shortcut'; 'Chat' = 'Chat'; 'VS Code' = 'VS Code'; 'Google Calendar' = 'Google Calendar'; 'Hmm-management' = 'Hmm-management'; 'Connected' = 'Đã nối'; 'Not connected' = 'Chưa nối'
  'Pet' = 'Pet'; 'Size' = 'Kích thước'; 'Dodge my active window' = 'Né cửa sổ đang làm việc'; 'Always on top' = 'Luôn trên cùng'; 'Language' = 'Ngôn ngữ'; 'Quit' = 'Thoát'
  'Okay, I''ll wait on the desktop.' = 'Ok, mình đợi ở desktop.'; 'Only one screen here, so I''ll stay put.' = 'Máy chỉ có một màn hình, cửa sổ full screen thì mình đứng yên nha.'
  'Enter the HTTPS app URL and a token for this server.' = 'Nhập URL HTTPS của ứng dụng và token cho máy chủ này.'
  'Haha!' = 'Haha!'; 'Sound' = 'Âm báo'; 'Mute' = 'Tắt tiếng'; 'Unmute' = 'Bật tiếng'; 'Button under the pet' = 'Nút dưới chân'
  'Low battery' = 'Pin yếu'
  '{0}: {1}% left. Time to charge it or change the battery!' = '{0}: còn {1}%. Sạc hoặc thay pin thôi!'
  'Low battery alerts' = 'Báo pin yếu'
  'Hmph!' = 'Hứ!'; 'Hmph' = 'Hứ'
}
function Tr([string]$s) { if ($cfg.lang -eq 'vi' -and $viText.ContainsKey($s)) { $viText[$s] } else { $s } }

# chữ nằm sẵn trong XAML: (phần tử, thuộc tính, chữ gốc)
$staticText = @(
  @($BtnHmm, 'ToolTip', 'Open Hmm-management'), @($BtnX, 'ToolTip', 'Cancel timer'), @($BtnMin, 'ToolTip', 'Minimize'), @($BtnSnooze, 'Content', 'Snooze 5'''),
  @($BtnVs, 'ToolTip', 'Open the latest Claude chat in VS Code'), @($BtnNew, 'ToolTip', 'New conversation'),
  @($BtnClose, 'ToolTip', 'Hide'), @($BtnMic, 'ToolTip', 'Speak a command'), @($BtnSend, 'ToolTip', 'Send (Enter)'))
$weekVi = 'CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'
function Set-Lang([string]$code) {
  $cfg.lang = $code -eq 'vi' ? 'vi' : 'en'
  foreach ($it in $staticText) { if ($it[0]) { $it[0].($it[1]) = Tr $it[2] } }
  foreach ($b in $Tools.Children) { if ($b.Tag) { $b.ToolTip = Tr $b.Tag } }
  Update-PinBtn; Update-Chip; $PetName.Text = Tr $pet.Name
  if (-not $script:claudeJob -and -not $script:rec -and -not $script:sttJob) { Set-Status 'Ready' }
  Update-Clock (Get-Date); Update-Board
}
