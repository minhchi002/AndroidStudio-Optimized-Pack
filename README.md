# Android Studio Optimized Pack (Windows)

Gói cấu hình tối ưu hiệu năng, giảm ngốn RAM, tăng tốc build Gradle, ổn định chiếu màn hình điện thoại (`Running Devices`) và tùy chọn cài giao diện **Antigravity Theme Studio v5.1.0 (Live Video GPU 0% CPU)**.

---

## Tải về nhanh (Download)

- **Tải file ZIP trực tiếp:** bấm **[Tải xuống ZIP (main.zip)](https://github.com/minhchi002/AndroidStudio-Optimized-Pack/archive/refs/heads/main.zip)** *(hoặc bấm nút **`<> Code` -> `Download ZIP`** ở góc trên bên phải)*.
- **Hoặc clone bằng Git:**
  ```bash
  git clone https://github.com/minhchi002/AndroidStudio-Optimized-Pack.git
  ```

---

## 1. Gói này tối ưu những gì?

- **Tự nhận diện cấu hình máy (`8 GB` / `12–16 GB` / `24+ GB` RAM):**
  - Tự động chọn mức `-Xmx`, `MaxDirectMemorySize`, `FilePageCache`, số luồng Indexer/Scanner và `Gradle workers` phù hợp với máy của người tải.
  - Bật G1GC thu hồi RAM định kỳ (`G1PeriodicGCInterval=15000`) + `StringDeduplication` + `UseCodeCacheFlushing` + `-XX:+IgnoreUnrecognizedVMOptions` (tương thích an toàn JDK 17 / 21 / 25).
  - Tắt `-ea` (`-da`) và giới hạn vùng đệm DirectMemory (`448m`–`512m`) để vừa nhẹ RAM vừa không lỗi tràn DirectMemory khi mirror màn hình.
- **Tăng tốc Gradle toàn cục (`~/.gradle/gradle.properties`):**
  - Bật `parallel`, `caching`, `vfs.watch`, giới hạn `MaxMetaspaceSize`, giảm thời gian giữ Daemon rỗi xuống `120s` để trả RAM sớm sau khi build.
- **Tắt 26 plugin ít dùng (`disabled_plugins.txt`):**
  - Tắt Mercurial, SVN, Perforce, NDK/C++, GitLab, Eclipse/NetBeans/VS keymaps, Mermaid, TextMate, Copyright, TestNG...
  - **Vẫn giữ nguyên:** Kotlin, Jetpack Compose, Flutter, Dart, Git, GitHub, Firebase Services, Logcat, Layout Inspector, Emulator.
- **Chiếu màn hình điện thoại ổn định (`Running Devices`):**
  - Dùng codec mặc định `VP8` (có FFmpeg dự phòng, tránh lỗi `OsVideoDecoder failed to decode avc stream` khi đóng/mở hoặc đổi kích thước tab `Running Devices`).
  - Tự kích hoạt mirror khi cắm máy / bấm Run app (`device.mirroring.xml`).
  - Tuỳ chọn tắt **Windows USB Selective Suspend** để cổng USB không tự ngắt khi đang cắm điện thoại.
- **Tuỳ chọn cài thêm Antigravity Theme Studio v5.1.0:**
  - Bộ 4 theme tối (`Furina`, `Gemini-chan`, `WLOP Cosmic`, `Midnight Obsidian`), hỗ trợ video nền GPU Direct3D 11 (tự dừng khi chuyển cửa sổ = 0% CPU nền), gắn chạy trên iGPU tiết kiệm pin và ẩn thanh `Sticky Lines`.

---

## 2. Cách cài đặt (cho người tải về)

1. Cài đặt **Android Studio bản chính thức** từ Google và **mở lên ít nhất 1 lần** rồi **đóng hẳn** Android Studio.
2. **Giải nén** file `AndroidStudio-Optimized-Pack.zip` (không chạy trực tiếp bên trong cửa sổ file nén `.zip`).
3. Nhấp đúp **`INSTALL.bat`**.
   - Nếu Windows hiện bảng xanh *"Windows protected your PC"*, bấm **More info** -> **Run anyway** (do script cộng đồng chưa mua chữ ký số).
4. Trong cửa sổ cài đặt:
   - Script tự sao lưu cấu hình cũ trước khi áp dụng.
   - Bấm `Enter` (hoặc `Y`) nếu muốn cài thêm **Antigravity Theme Studio v5.1.0** và tắt **USB Selective Suspend**; bấm `n` nếu muốn bỏ qua.
5. Mở lại Android Studio và sử dụng.
   - Nếu cài Theme: vào **Tools -> Antigravity Theme Studio...** (hoặc bấm góc dưới bên phải) để chọn video nền / theme yêu thích.

---

## 3. Cách gỡ cài đặt (khôi phục nguyên trạng 100%)

1. Đóng Android Studio hoàn toàn.
2. Nhấp đúp **`UNINSTALL.bat`**.
3. Script sẽ tự động khôi phục lại toàn bộ file cấu hình gốc từ thư mục `.optimized_pack_backup`, gỡ plugin theme và trả lại trạng thái `USB Selective Suspend` trước đó.

---

## 4. Mẹo dùng mượt hơn nữa

- **Cho từng project riêng lẻ:** Nếu project dùng Android Gradle Plugin (AGP 8.2+) mới, bạn có thể thêm 2 dòng sau vào file `gradle.properties` của *từng project* để Sync nhanh hơn nữa (không bật toàn cục để tránh xung đột project cũ):
  ```properties
  org.gradle.configuration-cache=true
  org.gradle.configureondemand=true
  ```
- **Khi chiếu màn hình điện thoại thật (`Samsung` / Android):** Vào **Developer options** trên điện thoại và bật **Stay awake** (*Luôn bật màn hình khi sạc*) để máy không tự khóa màn hình khi đang test app.
