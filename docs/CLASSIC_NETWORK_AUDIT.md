# VKey Classic offline: kiểm tra mã liên quan đến mạng

Tài liệu này liệt kê các đoạn mã có thể kết nối mạng hoặc mở địa chỉ web trong VKey, và cho biết chúng có nằm trong bản **Classic offline** (`-DVKEY_OFFLINE_CLASSIC=ON`) hay không. Bạn có thể dùng nó để tự đối chiếu mã nguồn.

Số dòng tính theo mã nguồn của fork tại thời điểm viết và có thể lệch khi mã thay đổi. Hãy tìm theo tên hàm hoặc chuỗi khi cần.

## Giới hạn của bằng chứng

Tài liệu có hai phần bằng chứng riêng:

- **Bảng đối chiếu source** bên dưới cho thấy mã mạng nằm ngoài danh sách biên dịch hoặc trong khối `#if` bị loại khi bật offline.
- **Audit artifact sau build** là bài test `ClassicOfflineBinaryAudit`, chạy trên `VKeyClassic.exe` và `VKeyTSF.dll` do chính lần build đó tạo ra. Bài test này chỉ có kết quả khi bạn (hoặc CI) build rồi chạy `ctest`. Tài liệu này không khẳng định artifact của bản phát hành nào đã được kiểm.

Cả hai đều là kiểm tra tĩnh. Chúng không thay thế việc bắt gói tin khi chạy (packet capture) hay việc bạn tự cài và gõ thử trên máy của mình. Nếu cần chắc chắn với môi trường của bạn, hãy tự chặn mạng cho ứng dụng và quan sát.

Bảng dưới liệt kê những file có mã mạng hoặc mở địa chỉ web trong `src/`.

## Cách bản offline loại mã mạng

- `CMakeLists.txt:853-874`: các file updater, companion downloader, watchdog và browser host chỉ được đưa vào `VKeyLite` khi **không** bật offline. Khi bật offline, chúng không có trong danh sách biên dịch (bị loại khỏi build, không chỉ bị ẩn).
- `CMakeLists.txt:875-887`: các file tải Rust engine chỉ vào khi `VKEY_USE_RUST_ENGINE=ON`. Bản offline cấm mọi tuỳ chọn Rust (`CMakeLists.txt:225-228`) và CI đặt Rust OFF.
- `CMakeLists.txt:890-893`: `urlmon` và `winhttp` chỉ được link khi không bật offline.
- Macro `VKEY_CLASSIC_OFFLINE` loại các đoạn gọi mạng còn lại trong file dùng chung (bảng dưới).
- Bài test `ClassicOfflineBinaryAudit` (`tests/classic/OfflineBinaryAudit.cmake`, chạy trong `ctest` sau khi build) kiểm tra **cả `VKeyClassic.exe` và `VKeyTSF.dll`** của lần build đó: không chứa tên `urlmon`, `winhttp`, `wininet`, `ws2_32`, các hàm tải file và `WinVerifyTrust`; không chứa các chuỗi URL release/issues của upstream, tên signer SignPath hay khoá cập nhật upstream; không import CRT động (`MSVCP140`, `VCRUNTIME140`), phù hợp với việc ZIP không kèm VC++ Redistributable. Bài test cũng kiểm tra các hash tin cậy chỉ trỏ tới `VKeyTSF.dll` của chính lần build đó và không ghim companion nào.

## Bảng đối chiếu

"Có trong bản offline?" nghĩa là đoạn mã có được biên dịch vào `VKeyClassic.exe` khi `VKEY_OFFLINE_CLASSIC=ON` và `VKEY_USE_RUST_ENGINE=OFF` hay không.

### Cập nhật, tải thành phần, kiểm tra thu hồi chứng chỉ

| File:dòng | Việc làm | Địa chỉ | Có trong bản offline? |
|---|---|---|---|
| `src/app/system/UpdateChecker.h:31` | Hằng địa chỉ kiểm tra bản mới | `api.github.com/repos/phatMT97/VKey/releases/latest` | Không. File không nằm trong danh sách build |
| `src/app/system/UpdateChecker.cpp:80` | `URLDownloadToFileW` tải thông tin bản phát hành | địa chỉ trên | Không |
| `src/app/system/UpdateChecker.cpp:239` | `URLDownloadToFileW` tải gói cập nhật | asset của release upstream | Không |
| `src/app/system/UpdateChecker.cpp:449` | Tải chữ ký `.sig` của gói | asset `.sig` của release upstream | Không |
| `src/app/system/UpdateChecker.cpp:287` | Mở trang changelog bằng trình duyệt | trang release upstream | Không |
| `src/app/system/UpdateInstaller.cpp` | Cài gói cập nhật đã tải | cục bộ sau khi tải | Không. File không nằm trong danh sách build |
| `src/app/system/ExtensionInstaller.cpp:56`, `:61` | Địa chỉ tải companion và trang release | `github.com/phatMT97/VKey/releases/...` | Không |
| `src/app/system/ExtensionInstaller.cpp:118` | `URLDownloadToFileW` tải companion | địa chỉ trên | Không |
| `src/app/system/ExtensionInstaller.cpp:128` | Mở trang release bằng trình duyệt | trang release upstream | Không |
| `src/app/system/UpdateSecurity.cpp:330` | Tải file checksum | địa chỉ release upstream | Không. Nằm trong `#if !defined(VKEY_CLASSIC_OFFLINE)` (`:309-465`) |
| `src/app/system/UpdateSecurity.cpp:444`, `:448`, `:450`, `:454` | Xác minh Authenticode bằng `WinVerifyTrust` với kiểm tra thu hồi chứng chỉ (`:444`, `:448`; có thể truy vấn CRL/OCSP) | máy chủ thu hồi của chứng chỉ | Không. Cùng khối `:309-465` |
| `src/app/system/UpdateSecurity.cpp:84-98` | Danh sách tên miền được phép khi kiểm tra URL | `github.com`, `objects.githubusercontent.com`, `codeload.github.com` | Là hàm kiểm tra chuỗi nằm trong source dùng chung, không gọi mạng. Có thể còn trong binary hoặc bị linker loại; điều này không được khẳng định ở đây |
| `src/core/security/ExtensionTrust.cpp:79`, `:80`, `:151`, `:155`, `:157`, `:160` | Tên signer SignPath (`:79`, `:80`) và `WinVerifyTrust` với kiểm tra thu hồi (`:151`, `:155` là cờ, `:157`, `:160` là lời gọi) | máy chủ thu hồi của chứng chỉ | Không. Nằm trong `#if defined(VKEY_LITE_MODE) && !defined(VKEY_CLASSIC_OFFLINE)` (`:28-90` và `:140-166`) |
| `src/app/system/PendingDllApply.cpp:21-27` | Áp dụng `VKeyTSF.dll` tải về chờ thay | cục bộ | Bản offline dùng hàm rỗng, không nhận DLL chờ do bản khác để lại |

### Rust engine (không dùng trong Classic)

| File:dòng | Việc làm | Địa chỉ | Có trong bản offline? |
|---|---|---|---|
| `src/app/system/AdvancedEngineDownloadPolicy.cpp:45`, `:50`, `:55` | Địa chỉ tải engine, trang release và `.sig` | `github.com/phatMT97/VKey/releases/...` | Không. Chỉ build khi `VKEY_USE_RUST_ENGINE=ON` (`CMakeLists.txt:875-887`) |
| `src/app/system/AdvancedEngineInstaller.cpp:202`, `:228`, `:238`, `:239` | Kết nối WinHTTP, gửi yêu cầu và nhận phản hồi | địa chỉ trên | Không. Cùng điều kiện Rust |
| `src/app/system/AdvancedEngineInstaller.cpp:323` | Mở địa chỉ bằng `ShellExecuteW` | trang tải thủ công | Không. Cùng điều kiện Rust |
| `src/app/main_lite.cpp:336-351`, `:675-690` | Gọi trình cài engine | | Không. Nằm trong `#if defined(VKEY_USE_RUST_ENGINE)` |
| `src/app/classic/ClassicSettingsDialog.cpp:966-985` | Gọi trình cài engine từ hộp thoại cài đặt | | Không. Cùng điều kiện Rust |

### Điểm gọi trong giao diện và tiến trình chính

| File:dòng | Việc làm | Địa chỉ | Có trong bản offline? |
|---|---|---|---|
| `src/app/main_lite.cpp:944-1001` | Thông báo cập nhật xong và tự kiểm tra bản mới khi khởi động (`autoCheckUpdate` ở `:971`, `UpdateChecker::CheckForUpdate()` ở `:978`) | địa chỉ API ở trên | Không. Nằm trong `#if !defined(VKEY_CLASSIC_OFFLINE)` |
| `src/app/main_lite.cpp:578-604` | Chế độ dòng lệnh `--install-update` | | Không. Cùng điều kiện |
| `src/app/main_lite.cpp:544-558` | Chế độ native messaging host cho trình duyệt | | Không. Bản offline chỉ bỏ qua cờ watchdog còn sót lại và thoát |
| `src/app/main_lite.cpp:168-171`, `:468-481`, `:490-499`, `:719-726` | Watchdog và tiện ích trình duyệt | | Không |
| `src/app/main_lite.cpp:395` | Địa chỉ repo upstream trong hộp thoại Giới thiệu | `github.com/phatMT97/VKey` | Có, chỉ là **văn bản ghi công** trong hộp thoại, không phải liên kết bấm được và không có lệnh kết nối |
| `src/app/classic/ClassicSettingsDialog.cpp:470-474` | Ẩn công tắc tự cập nhật và nút kiểm tra cập nhật | | Không hiển thị trong bản offline |
| `src/app/classic/ClassicSettingsDialog.cpp:1198-1254` | Xử lý nút kiểm tra cập nhật (`:1213` gọi `CheckForUpdate`) | địa chỉ API ở trên | Không |
| `src/app/classic/ClassicSettingsDialog.cpp:561-573`, `:1512-1518`, `:1723-1729` | Liên kết "Báo cáo lỗi" (`:567`, `:1515-1516`) và xử lý bấm mở trình duyệt (`:1725-1726`) | `github.com/phatMT97/VKey/issues` | Không |
| `src/app/system/TrayIcon.cpp:499-512`, `:606-625` | Menu tiện ích và thông báo có bản cập nhật | | Không |
| `src/app/dialogs/SettingsDialog.cpp:1030-1032` | Nút báo lỗi của giao diện Sciter | `github.com/phatMT97/VKey/issues` | Không thuộc Classic. File chỉ có trong target Sciter `VKeyApp` (`CMakeLists.txt:609`) |

### Còn lại trong bản offline, không dùng mạng

| File:dòng | Việc làm |
|---|---|
| `src/app/classic/ClassicSettingsDialog.cpp:1192` | Mở thư mục log hoặc thư mục chương trình bằng Explorer |
| `src/app/system/StartupHelper.h` | Chạy lại VKey với quyền Administrator (`runas`) và tạo tác vụ khởi động |
| `src/app/system/TsfRegistration.cpp:180`, `:208` | Chạy đăng ký TSF với quyền nâng cao |
| `src/tsf/LanguageBarButton.cpp:233` | Mở lại `VKeyClassic.exe --settings` |

Các lệnh này chỉ chạy chương trình hoặc mở thư mục trên máy. Không có địa chỉ web trong tham số của chúng.

## Mạng ngoài mã chạy của VKey

Những bước sau dùng mạng, nhưng không thuộc mã chạy của `VKeyClassic.exe`:

- **Lúc build trên CI:** checkout mã nguồn, upload artifact và tạo release trên GitHub.
- **Lúc cài bằng winget:** winget tải ZIP từ trang release của fork. Xem [CLASSIC_FORK_BUILD.md](CLASSIC_FORK_BUILD.md).
- Workflow của fork không gọi `tools/fetch_engine.py`, `tools/virustotal_scan.py` hay submodule `internal` riêng tư.

## Tự kiểm tra lại

```powershell
# Danh sách import của cả hai binary: không còn DLL mạng hay CRT động
foreach ($f in "VKeyClassic.exe", "VKeyTSF.dll") {
    dumpbin /imports "build-classic\Release\$f" | Select-String -Pattern "urlmon|winhttp|wininet|ws2_32|msvcp140|vcruntime140"
}

# Chạy bài audit trên binary
ctest --test-dir build-classic --build-config Release -R ClassicOfflineBinaryAudit --output-on-failure
```

Vòng lặp `dumpbin` không in dòng nào nếu không còn import đó. `dumpbin` nằm trong "x64 Native Tools Command Prompt" của Visual Studio.
