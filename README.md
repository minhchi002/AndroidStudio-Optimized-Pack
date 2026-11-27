# Android Studio Optimized Pack

Bộ cấu hình tối ưu hiệu năng Android Studio trên Windows: giảm mức tiêu thụ RAM, tăng tốc build Gradle, ổn định tính năng chiếu màn hình thiết bị (`Running Devices`) và tùy chọn giao diện nền động GPU (**Hydro Live Theme**).

## Tải về

- **Tải nhanh (ZIP):** [AndroidStudio-Optimized-Pack.zip](https://github.com/minhchi002/AndroidStudio-Optimized-Pack/archive/refs/heads/main.zip) *(hoặc chọn **`<> Code` -> `Download ZIP`**)*
- **Clone qua Git:**
  ```bash
  git clone https://github.com/minhchi002/AndroidStudio-Optimized-Pack.git
  ```

---

## Tính năng chính

- **Tự điều chỉnh theo cấu hình phần cứng:** Tự động phát hiện dung lượng RAM và số luồng CPU để áp dụng thông số JVM (`studio64.exe.vmoptions`) và Gradle (`~/.gradle/gradle.properties`) phù hợp, tương thích JDK 17 / 21 / 25.
- **Giảm lag & tiết kiệm RAM:** Bật G1GC thu hồi bộ nhớ định kỳ, `StringDeduplication`, `UseCodeCacheFlushing`, tinh chỉnh luồng Indexer/Scanner và tắt 26 plugin ít dùng *(giữ nguyên Kotlin, Jetpack Compose, Flutter, Dart, Firebase, Git, GitHub, Logcat, Layout Inspector, Emulator)*.
- **Tăng tốc Gradle toàn cục:** Bật `parallel`, `build cache`, `VFS watch` và giảm thời gian chờ giải phóng Gradle Daemon xuống 2 phút.
- **Chiếu màn hình thiết bị ổn định (`Running Devices`):** Sử dụng codec mặc định VP8 ổn định khi đóng/mở hoặc đổi kích thước cửa sổ, tự kích hoạt mirroring khi kết nối thiết bị và hỗ trợ tắt **Windows USB Selective Suspend** để hạn chế rớt kết nối ADB.
- **Giao diện Hydro Live Theme v5.2.0 *(Tùy chọn)*:** 4 bảng màu tối (`Hydro Dark`, `Hydro Violet`, `Hydro Cosmic`, `Hydro Obsidian`), hỗ trợ video nền Direct3D 11 chạy trên GPU tiết kiệm điện và tự tạm dừng khi không focus.
- **An toàn & dễ hoàn nguyên:** Tự động sao lưu cấu hình gốc trước khi áp dụng và hỗ trợ gỡ cài đặt về nguyên trạng.

---

## Cấu hình tự động theo dung lượng RAM

| Dung lượng RAM máy | Studio Heap (`-Xmx`) | Direct Memory | Gradle / Kotlin Heap | Gradle Workers |
|---|---|---|---|---|
| **≤ 10 GB** *(máy 8 GB)* | `1152m` | `448m` | `768m` / `512m` | `2` |
| **12 – 18 GB** *(máy 16 GB)* | `1536m` | `512m` | `1280m` / `768m` | `2 – 4` |
| **> 18 GB** *(24 GB trở lên)* | `2048m` | `512m` | `1792m` / `1024m` | `2 – 6` |

---

## Yêu cầu & Hướng dẫn cài đặt

**Yêu cầu:**
- Windows 10 / 11 (64-bit)
- Đã cài đặt Android Studio chính thức và mở lên ít nhất 1 lần trước đó

**Các bước cài đặt:**
1. Tải và **giải nén** toàn bộ gói về máy.
2. **Đóng hoàn toàn** Android Studio.
3. Nhấp đúp chạy **`INSTALL.bat`**.
   - *Nếu Windows SmartScreen hiện cảnh báo tệp lạ, chọn **More info** -> **Run anyway**.*
4. Chọn `Y` hoặc `n` theo nhu cầu khi được hỏi về **Hydro Live Theme** và tắt **USB Selective Suspend**, sau đó mở lại Android Studio.
   - *Nếu cài giao diện, mở tùy chỉnh tại **Tools -> Hydro Theme Studio...** hoặc thanh trạng thái góc dưới bên phải.*

---

## Gỡ cài đặt (Khôi phục mặc định)

1. Đóng hoàn toàn Android Studio.
2. Nhấp đúp chạy **`UNINSTALL.bat`** để khôi phục lại toàn bộ cấu hình cũ, gỡ plugin giao diện (nếu đã cài) và trả lại thiết lập USB trước đó.

---

## Cấu trúc thư mục

```text
AndroidStudio-Optimized-Pack/
├── INSTALL.bat                    # Trình cài đặt nhanh trên Windows
├── UNINSTALL.bat                  # Khôi phục cấu hình gốc
├── configs/
│   ├── studio64.exe.vmoptions     # Mẫu tối ưu JVM cho Android Studio
│   ├── gradle.properties          # Mẫu cấu hình Gradle toàn cục
│   ├── disabled_plugins.txt       # Danh sách 26 plugin ít dùng được tắt
│   └── device.mirroring.xml       # Bật tự động Running Devices mirroring
├── scripts/
│   ├── install.ps1                # Script cài đặt, tự nhận diện RAM/CPU & sao lưu
│   └── uninstall.ps1              # Script hoàn nguyên từ bản sao lưu
└── theme/
    └── hydro-live-theme-v5.2.0.zip
```

## Mẹo sử dụng

- Đối với các project sử dụng Android Gradle Plugin mới (AGP 8.2+), có thể bật thêm `org.gradle.configuration-cache=true` trong file `gradle.properties` của riêng project đó để tăng tốc Gradle Sync.
- Khi debug bằng điện thoại thật qua USB, nên bật **Stay awake** trong *Developer options* trên điện thoại để tránh màn hình tự khóa khi đang chiếu.
