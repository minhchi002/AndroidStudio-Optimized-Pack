# Android Studio Optimized Pack

![Platform](https://img.shields.io/badge/OS-Windows%2010%20%2F%2011%20(64--bit)-0078D4)
![Android Studio](https://img.shields.io/badge/Android%20Studio-2024.1%2B-3DDC84)
![Theme](https://img.shields.io/badge/Theme-Hydro%20Live%20Theme%20v5.2.0-38BDF8)
![JDK](https://img.shields.io/badge/Gradle%20JDK-17%20%2F%2021%20%2F%2025-ED8B00)
![Version](https://img.shields.io/badge/Version-v1.0.1-7C3AED)

Bộ cấu hình tối ưu hiệu năng Android Studio trên Windows: tự cân chỉnh RAM/JVM theo phần cứng, tăng tốc build Gradle, ổn định tính năng chiếu màn hình thiết bị (`Running Devices`) và tùy chọn cài giao diện nền động GPU **Hydro Live Theme v5.2.0**.

---

## Tải về

- **Tải bản ổn định `v1.0.1` (ZIP):** [AndroidStudio-Optimized-Pack-v1.0.1.zip](https://github.com/minhchi002/AndroidStudio-Optimized-Pack/archive/refs/tags/v1.0.1.zip)
- **Tải nhánh mới nhất (`main` ZIP):** [AndroidStudio-Optimized-Pack-main.zip](https://github.com/minhchi002/AndroidStudio-Optimized-Pack/archive/refs/heads/main.zip) *(hoặc bấm **`<> Code` -> `Download ZIP`**)*
- **Xem tất cả phiên bản:** [GitHub Tags](https://github.com/minhchi002/AndroidStudio-Optimized-Pack/tags)
- **Clone bằng Git:**
  ```bash
  git clone https://github.com/minhchi002/AndroidStudio-Optimized-Pack.git
  ```

---

## Tính năng chính

- **Tự điều chỉnh theo cấu hình phần cứng:** Tự động phát hiện dung lượng RAM và số luồng CPU để thiết lập thông số JVM (`studio64.exe.vmoptions`) và Gradle (`~/.gradle/gradle.properties`) tối ưu, tương thích an toàn JDK 17 / 21 / 25.
- **Giảm lag & tiết kiệm RAM:** Bật G1GC thu hồi bộ nhớ định kỳ, `StringDeduplication`, `UseCodeCacheFlushing`, tinh chỉnh luồng Indexer/Scanner và tắt 26 plugin ít dùng *(giữ nguyên Kotlin, Jetpack Compose, Flutter, Dart, Firebase Services, Git, GitHub, Logcat, Layout Inspector, Emulator)*.
- **Tăng tốc Gradle toàn cục:** Bật `parallel`, `build cache`, `VFS watch`, giới hạn `MaxMetaspaceSize` và giảm thời gian chờ Gradle Daemon xuống 2 phút.
- **Chiếu màn hình thiết bị ổn định (`Running Devices`):** Dùng codec mặc định VP8 ổn định khi đóng/mở hoặc đổi kích thước tab `Running Devices`, tự bật mirroring khi kết nối thiết bị và hỗ trợ tắt **Windows USB Selective Suspend** để hạn chế rớt kết nối ADB.
- **Giao diện Hydro Live Theme v5.2.0 *(Tùy chọn)*:** 4 bảng màu tối (`Hydro Dark`, `Hydro Violet`, `Hydro Cosmic`, `Hydro Obsidian`) kèm video nền GPU Direct3D 11 (`HydroVideoOverlay.exe`) lọc tối Smart Glow và tự tạm dừng khi ẩn cửa sổ (`0% CPU` nền).
- **An toàn & dễ hoàn nguyên:** Tự động sao lưu toàn bộ file gốc trước khi áp dụng để khôi phục 100% bất kỳ lúc nào.

---

## Cấu hình tự động theo dung lượng RAM

| Dung lượng RAM máy | Studio Heap (`-Xmx`) | Direct Memory | File Page Cache | Gradle / Kotlin Heap | Gradle Workers |
|---|---|---|---|---|---|
| **≤ 10 GB** *(máy 8 GB)* | `1152m` | `448m` | `100 MB` | `768m` / `512m` | `2` |
| **12 – 18 GB** *(máy 16 GB)* | `1536m` | `512m` | `150 MB` | `1280m` / `768m` | `2 – 4` |
| **> 18 GB** *(24 GB trở lên)* | `2048m` | `512m` | `200 MB` | `1792m` / `1024m` | `2 – 6` |

---

## Hướng dẫn cài đặt

**Yêu cầu:**
- Windows 10 / 11 (64-bit)
- Đã cài đặt Android Studio chính thức và mở lên ít nhất 1 lần trước đó

### Cách 1: Cài trọn bộ tối ưu + giao diện (Khuyên dùng)
1. Tải và **giải nén** tệp `.zip` vừa tải về *(không chạy trực tiếp bên trong cửa sổ nén)*.
2. **Đóng hoàn toàn** Android Studio.
3. Nhấp đúp chạy **`INSTALL.bat`**.
   - *Nếu Windows SmartScreen hiện cảnh báo tệp tải từ Internet, chọn **More info** -> **Run anyway**.*
4. Chọn `Y` hoặc `n` khi được hỏi về cài **Hydro Live Theme v5.2.0** và tắt **USB Selective Suspend**.
5. Mở lại Android Studio. Nếu đã cài giao diện, vào **Tools -> Hydro Theme Studio...** hoặc bấm ở thanh trạng thái góc dưới bên phải để tùy chỉnh.

### Cách 2: Chỉ cài riêng plugin giao diện Hydro Live Theme
1. Mở Android Studio -> vào **Settings** (`Ctrl + Alt + S`) -> **Plugins**.
2. Bấm biểu tượng **⚙️** -> **Install Plugin from Disk...**.
3. Chọn tệp **`theme/hydro-live-theme-v5.2.0.zip`** -> bấm **OK** -> **Restart IDE**.

---

## Gỡ cài đặt (Khôi phục mặc định)

- **Gỡ trọn bộ gói tối ưu:** Đóng hoàn toàn Android Studio và nhấp đúp chạy **`UNINSTALL.bat`** để khôi phục lại toàn bộ cấu hình gốc từ bản sao lưu, gỡ plugin giao diện và trả lại thiết lập USB trước đó.
- **Nếu chỉ cài riêng plugin ở Cách 2:** Vào **Settings -> Plugins -> Installed -> Hydro Live Theme -> Uninstall**.

---

## Cấu trúc thư mục

```text
AndroidStudio-Optimized-Pack/
├── INSTALL.bat                    # Trình cài đặt nhanh trên Windows
├── UNINSTALL.bat                  # Khôi phục cấu hình gốc
├── README.md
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

## Mẹo sử dụng & Khắc phục nhanh

- **Dự án Gradle mới (AGP 8.2+):** Có thể thêm `org.gradle.configuration-cache=true` vào file `gradle.properties` của riêng project đó để tăng tốc Gradle Sync.
- **Chiếu màn hình điện thoại qua USB:** Nên bật **Stay awake** trong *Developer options* trên điện thoại để tránh màn hình tự khóa giữa lúc debug.
- **Nền video bị che hoặc không hiện trên máy laptop 2 GPU:** Bộ cài đã tự gán `HydroVideoOverlay.exe` chạy trên GPU tiết kiệm điện; nếu máy đã từng đổi thiết lập cũ trước đó, chỉ cần tắt và bật lại mục tùy chỉnh trong **Tools -> Hydro Theme Studio...**.
