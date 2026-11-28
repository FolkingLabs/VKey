# VKey Classic bản fork: build, cài và kiểm chứng

Tài liệu này mô tả bản VKey Classic do fork [FolkingLabs/VKey](https://github.com/FolkingLabs/VKey) tự build từ mã nguồn bằng GitHub Actions. Bản này khác bản phát hành của upstream ở các điểm sau:

- Chỉ có edition Classic (`VKeyClassic.exe` và `VKeyTSF.dll`), engine C++. Không có Rust engine, Sciter, watchdog hay browser host.
- Build ở chế độ offline Classic (`VKEY_OFFLINE_CLASSIC=ON`).
- **Chưa ký số (Authenticode).** Windows SmartScreen hoặc phần mềm diệt virus có thể cảnh báo. Xem [ANTIVIRUS.md](ANTIVIRUS.md).
- Không gửi lên VirusTotal hay SignPath. Việc đưa gói vào kho winget công khai (`microsoft/winget-pkgs`) được nộp thủ công, không do CI tự làm (xem mục cài bằng winget).

Tài liệu kiểm tra chi tiết các đoạn mã mạng và cách bản offline loại chúng: [CLASSIC_NETWORK_AUDIT.md](CLASSIC_NETWORK_AUDIT.md).

## Các bản phát hành

Tag `vX.Y.Z` tạo bản phát hành chính thức (hiện là 4.4.0), nhưng CI chỉ tạo **bản nháp (draft)** sau khi build và test đạt; bản nháp chỉ được công khai sau khi các file đính kèm đã được kiểm tra. Tag `vX.Y.Z-<hậu tố>` (ví dụ `v4.4.0-rc.1`) tạo **pre-release** để thử nghiệm. Số `X.Y.Z` phải khớp với version trong `CMakeLists.txt`, nếu không CI từ chối. Bản thường chỉ được tạo từ commit nằm trên nhánh `Main`; pre-release có thể tạo từ nhánh khác.

Mỗi bản phát hành gồm:

| File | Nội dung |
|---|---|
| `VKeyClassic-<version>-x64.zip` | `VKeyClassic.exe`, `VKeyTSF.dll`, `LICENSE`, `THIRD_PARTY_NOTICES.txt`, `SOURCE.txt` (repo và commit đã build) |
| `VKeyClassic-<version>-x64.zip.sha256` | SHA-256 của ZIP |
| `FolkingLabs.VKeyClassic.yaml`, `.installer.yaml`, `.locale.en-US.yaml` | winget manifest cục bộ, `InstallerSha256` tính từ chính ZIP đó |

## Kiểm tra file tải về

```powershell
Get-FileHash .\VKeyClassic-4.4.0-x64.zip -Algorithm SHA256
Get-Content .\VKeyClassic-4.4.0-x64.zip.sha256
```

Hai giá trị hash phải trùng nhau (khác nhau chữ hoa/thường là bình thường). Hash này chỉ cho biết file không bị đổi sau khi build; nó không thay cho chữ ký số.

## Cài bằng winget

### Từ kho winget công khai (sau khi được merge)

```powershell
winget install FolkingLabs.VKeyClassic
```

Lệnh này chỉ dùng được sau khi yêu cầu nộp gói [microsoft/winget-pkgs#491716](https://github.com/microsoft/winget-pkgs/pull/491716) được merge và danh mục winget cập nhật. Hiện yêu cầu đó đã qua bước CLA, vẫn đang mở và chờ kiểm tra, duyệt merge, nên gói chưa có trong danh mục và lệnh trên sẽ báo không tìm thấy gói. Hãy dùng manifest cục bộ bên dưới. Bản trong kho công khai vẫn là bản chưa ký, portable, offline như mô tả ở đầu tài liệu; việc kho winget nhận gói không thay cho chữ ký số.

### Từ manifest cục bộ (luôn dùng được)

Cần bật cài từ manifest cục bộ một lần, trong PowerShell chạy bằng quyền Administrator:

```powershell
winget settings --enable LocalManifestFiles
```

Tải cả ba file `FolkingLabs.VKeyClassic*.yaml` của cùng một bản phát hành vào một thư mục, rồi chạy:

```powershell
winget install --manifest C:\đường\dẫn\thư-mục-manifest
```

winget tải ZIP từ trang phát hành của fork, đối chiếu SHA-256 với manifest rồi giải nén dưới dạng gói portable vào thư mục dữ liệu của winget. Manifest đặt `ArchiveBinariesDependOnPath: true`, nên winget thêm thẳng thư mục cài đặt vào PATH thay vì tạo symlink; VKey cần điều này vì nó tìm `VKeyTSF.dll` và cấu hình theo thư mục của exe đang chạy. Lệnh `vkeyclassic` vì vậy chạy `VKeyClassic.exe` nằm trong thư mục cài đặt, nơi có `VKeyTSF.dll` cạnh bên. Cách cài từ kho công khai cũng dùng cùng ZIP và cùng cách giải nén.

Gói **không** tự đăng ký TSF, không bật khởi động cùng Windows và không tự chạy VKey. Bạn mở `VKeyClassic.exe` và tự bật các tuỳ chọn cần dùng.

`VKeyClassic.exe` và `VKeyTSF.dll` phải nằm cùng một thư mục, vì exe kiểm tra hash của DLL cùng bản build. Lệnh `vkeyclassic` chạy `VKeyClassic.exe` trong thư mục cài đặt. Hãy chạy qua lệnh đó hoặc chạy trực tiếp exe đó, không copy riêng `VKeyClassic.exe` sang chỗ khác, và không tách hai file ra hai nơi: hash của DLL được ghim vào exe lúc build.

Bản build liên kết CRT tĩnh nên không cần cài Visual C++ Redistributable.

Gỡ cài đặt:

```powershell
winget uninstall FolkingLabs.VKeyClassic
```

Nếu bạn đã bật đăng ký TSF hoặc khởi động cùng Windows trong VKey, hãy tắt chúng trong VKey trước khi gỡ.

## Trước khi chạy thử bản fork

Hãy tự thoát bản VKey đang chạy (upstream hoặc bản khác) trước khi mở `VKeyClassic.exe` của fork. Các bản này dùng chung mutex single-instance, kênh IPC và định danh TSF, nên chạy cùng lúc có thể không khởi động được hoặc tranh nhau gõ. Nếu trước đó bạn đã bật TSF hoặc khởi động cùng Windows cho bản cũ, hãy tắt chúng trong bản cũ trước.

## Hạn chế

- Bản chưa ký: SmartScreen có thể hiện cảnh báo, và một số phần mềm diệt virus có thể chặn hoặc cách ly file.
- Pre-release là bản thử nghiệm, chưa được kiểm thử rộng.
- Binary offline đã loại bỏ chức năng tự cập nhật; không có kiểm tra hay tải bản mới. Cập nhật bằng cách cài bản phát hành mới của fork.
- Manifest chỉ dùng được cho đúng bản phát hành đi kèm vì URL và hash gắn với ZIP của bản đó.

## Tự build từ mã nguồn

Cần Visual Studio 2022 với workload "Desktop development with C++" và thành phần **C++ ATL for latest v143 build tools (x86 & x64)** (cung cấp `atlbase.h`; thiếu thành phần này build sẽ lỗi), cùng CMake. Trong "x64 Native Tools Command Prompt":

```bat
cmake -B build-classic -G "Visual Studio 17 2022" -A x64 ^
  -DVKEY_LITE_MODE=ON -DVKEY_USE_RUST_ENGINE=OFF ^
  -DVKEY_BUILD_WATCHDOG=OFF -DVKEY_BUILD_BROWSER_HOST=OFF ^
  -DVKEY_OFFLINE_CLASSIC=ON
cmake --build build-classic --config Release --target VKeyLite VKeyTSF
cmake --build build-classic --config Release --target VKeyTests
ctest --test-dir build-classic --build-config Release --output-on-failure
```

Kết quả nằm trong `build-classic\Release\` (`VKeyClassic.exe`, `VKeyTSF.dll`). `VKeyClassic.exe` cần `VKeyTSF.dll` cùng thư mục để đăng ký TSF.

## Giấy phép

VKey theo GPL-3.0 (file `LICENSE`). Ghi công và giấy phép thành phần bên thứ ba nằm trong `THIRD_PARTY_NOTICES.txt`; cả hai file đều có trong ZIP. Bản trong ZIP giữ nguyên nội dung upstream và thêm ghi chú đầu file: ZIP Classic không chứa `sciter.dll` hay Rust engine, các đoạn nhắc tới chúng chỉ là ghi công cho edition Sciter của upstream.
