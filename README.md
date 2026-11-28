# VKey Classic (FolkingLabs) - Bộ gõ tiếng Việt offline cho Windows

[![Build](https://github.com/FolkingLabs/VKey/actions/workflows/build.yml/badge.svg)](https://github.com/FolkingLabs/VKey/actions/workflows/build.yml)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/FolkingLabs/VKey)](https://github.com/FolkingLabs/VKey/releases)

## Cài nhanh

```powershell
winget install FolkingLabs.VKeyClassic
```

> Lệnh này chỉ chạy được sau khi yêu cầu nộp gói [microsoft/winget-pkgs#491716](https://github.com/microsoft/winget-pkgs/pull/491716) được merge và danh mục winget cập nhật. Hiện yêu cầu đó đã qua bước CLA, vẫn đang mở và chờ kiểm tra, duyệt merge, nên gói chưa có trong danh mục. Cho tới lúc đó, cài từ manifest cục bộ đính kèm mỗi bản phát hành: xem [docs/CLASSIC_FORK_BUILD.md](docs/CLASSIC_FORK_BUILD.md#cài-bằng-winget). Bản này chưa ký số.

Đây là fork [FolkingLabs/VKey](https://github.com/FolkingLabs/VKey) của [phatMT97/VKey](https://github.com/phatMT97/VKey), chỉ phát hành edition **VKey Classic** (giao diện Win32 native) dưới dạng bản build offline từ mã nguồn.

## Bản fork này có gì

- Hai file chạy: `VKeyClassic.exe` và `VKeyTSF.dll`, build từ mã nguồn công khai bằng [GitHub Actions](https://github.com/FolkingLabs/VKey/actions) và đóng gói trong một file ZIP kèm `LICENSE` và `THIRD_PARTY_NOTICES.txt`.
- Engine C++ duy nhất. Không có Rust engine, không có Sciter.
- Không có tự cập nhật, trình tải thành phần, watchdog hay browser host. Các đoạn mã đó bị loại khỏi bản build, không chỉ ẩn trong giao diện.
- Liên kết CRT tĩnh nên không cần cài Visual C++ Redistributable.
- **Chưa ký số (Authenticode).** Windows SmartScreen hoặc phần mềm diệt virus có thể cảnh báo hoặc chặn file. Xem [docs/ANTIVIRUS.md](docs/ANTIVIRUS.md).

Chức năng chính: gõ Telex và VNI, gõ tắt, chuyển bảng mã, ghi nhớ chế độ Việt/Anh theo ứng dụng, hook bàn phím và TSF.

Các tính năng của edition khác ở upstream (VKey giao diện Sciter, VKey Browser, engine kiểm tra chính tả bằng Rust) **không** có trong bản này.

## Tải và cài đặt

Bản phát hành: [FolkingLabs/VKey Releases](https://github.com/FolkingLabs/VKey/releases). Mỗi bản có ZIP, file SHA-256 và các file manifest winget.

- Cách cài bằng winget từ manifest cục bộ, cách kiểm tra hash và hạn chế của bản chưa ký: [docs/CLASSIC_FORK_BUILD.md](docs/CLASSIC_FORK_BUILD.md).
- Lệnh `winget install FolkingLabs.VKeyClassic` chỉ dùng được sau khi yêu cầu nộp gói được merge vào `microsoft/winget-pkgs` và danh mục winget cập nhật. Trước đó hãy dùng manifest cục bộ.
- Hãy tự thoát bản VKey khác đang chạy (kể cả upstream) trước khi mở bản này, vì chúng dùng chung mutex single-instance và định danh TSF.
- Cài đặt không tự đăng ký TSF, không bật khởi động cùng Windows và không tự chạy VKey. Bạn tự bật các tuỳ chọn đó trong VKey khi cần.

## Kiểm tra mạng

VKey Classic offline loại các đường gọi mạng đã liệt kê trong audit (kiểm tra cập nhật, tải thành phần, mở trang web từ giao diện) khỏi cấu hình build. CI chạy bài kiểm tra binary (`ClassicOfflineBinaryAudit`) trên `VKeyClassic.exe` và `VKeyTSF.dll` sau mỗi lần build. Bảng đối chiếu từng đoạn mã (file, dòng, địa chỉ, có nằm trong bản offline hay không) và giới hạn của cách kiểm tra này nằm ở [docs/CLASSIC_NETWORK_AUDIT.md](docs/CLASSIC_NETWORK_AUDIT.md). Kiểm tra này là kiểm tra tĩnh; nó không đánh giá việc ghi log hay lưu trữ cục bộ và không thay cho việc bắt gói tin khi chạy.

## Build từ mã nguồn

Cần Visual Studio 2022 (workload "Desktop development with C++" và thành phần ATL) và CMake. Lệnh configure, build và chạy test: [docs/CLASSIC_FORK_BUILD.md](docs/CLASSIC_FORK_BUILD.md#tự-build-từ-mã-nguồn).

## Giấy phép

VKey theo **[GPL-3.0](LICENSE)**. Việc dùng VKey (kể cả trong doanh nghiệp) không phát sinh nghĩa vụ nào; GPL chỉ ràng buộc khi bạn phân phối lại. Thư viện bên thứ ba và ghi công: [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt).

Rust engine nâng cao của upstream (`vkey_engine.dll`) không thuộc GPL-3.0 (nhúng dữ liệu CC BY-NC, chỉ dùng phi thương mại). Bản Classic offline này không chứa và không nạp engine đó. Xem `extern/vkey_engine/LICENSE`.

## Credits và ghi công upstream

- Kế thừa từ VKey của [phatMT97](https://github.com/phatMT97/VKey), được viết lại từ [NextKey](https://github.com/phatMT97/VKey/tree/master); lấy cảm hứng từ [OpenKey](https://github.com/tuyenvm/OpenKey) của Mai Vũ Tuyên
- Quy tắc âm vị học tham khảo từ [Unikey](https://www.unikey.org/source.html) của Phạm Kim Long
- Giao diện Sciter của upstream dùng [Sciter.JS](https://sciter.com/) (không có trong bản fork này)
- Đọc config bởi [toml++](https://github.com/marzer/tomlplusplus)
- Testing bởi [Google Test](https://github.com/google/googletest)
- Tham khảo rule -ing cho spell check của [Gonhanh.org](https://github.com/khaphanspace/gonhanh.org?tab=readme-ov-file#-t%C3%A0i-li%E1%BB%87u-k%E1%BB%B9-thu%E1%BA%ADt)
- Tham khảo config TSF từ [VietType](https://github.com/dinhngtu/VietType)
- Tham khảo cách xử lý clipboard input từ [SigmaLib](https://github.com/phamhoangnhat/SigmaLib) của Phạm Hoàng Nhật
- Tham khảo quy tắc tiếng Việt từ [dotnetkey](https://code.google.com/archive/p/dotnetkey/downloads)
- Lịch sử upstream: các bản v4.0–v4.2 của upstream được ký số miễn phí bởi [SignPath.io](https://signpath.io/), chứng chỉ bởi [SignPath Foundation](https://signpath.org/). Điều này **không** áp dụng cho bản build của fork này, vốn chưa ký.

### Top Testers (cộng đồng upstream)

Cảm ơn các thành viên cộng đồng đã thử nghiệm và góp ý cho VKey: [Zenfas](https://github.com/Zenfas), [huntersun](https://github.com/huntersun), [haihv8x](https://github.com/haihv8x), [os-hoanghv](https://github.com/os-hoanghv), [Shzr0](https://github.com/Shzr0), [nghiabros](https://github.com/nghiabros), [huouhuou](https://github.com/huouhuou).

### Quy định về việc tham chiếu và sử dụng AI (AI Reference Policy)

Đây là yêu cầu ghi công của tác giả upstream, không phải điều khoản giấy phép. Nếu bạn dùng công cụ AI hoặc cách thủ công để phân tích, trích xuất logic, sao chép giải pháp thiết kế hoặc chuyển (port) các phương pháp xử lý đặc thù của VKey sang một dự án khác, vui lòng ghi rõ nguồn và dẫn link tới repository [phatMT97/VKey](https://github.com/phatMT97/VKey).

> **AI Reference Policy (upstream request):** If you use AI tools or manual methods to analyze, extract, or port the logic, algorithms, or architectural designs of VKey to another project, please credit and link to [phatMT97/VKey](https://github.com/phatMT97/VKey).

---

## English summary

This repository is the FolkingLabs fork of [phatMT97/VKey](https://github.com/phatMT97/VKey). It publishes only the **VKey Classic** edition (native Win32 UI), built from source in CI as two binaries, `VKeyClassic.exe` and `VKeyTSF.dll`, with the C++ engine only. There is no Rust engine, Sciter UI, self-updater, companion downloader, watchdog or browser host, and the binaries are **unsigned**, so SmartScreen or antivirus software may warn.

- Releases: [FolkingLabs/VKey Releases](https://github.com/FolkingLabs/VKey/releases)
- Install, verify the SHA-256 and winget local manifest: [docs/CLASSIC_FORK_BUILD.md](docs/CLASSIC_FORK_BUILD.md)
- `winget install FolkingLabs.VKeyClassic` works only after the submission [microsoft/winget-pkgs#491716](https://github.com/microsoft/winget-pkgs/pull/491716) is merged and the catalog updates. It has passed the CLA check and is still open, awaiting review and merge, so the package is not in the catalog yet. Until then use the local manifest.
- Network-code audit and its limits: [docs/CLASSIC_NETWORK_AUDIT.md](docs/CLASSIC_NETWORK_AUDIT.md)
- Quit any other running VKey first (they share the single-instance mutex and TSF identity). Installing does not register TSF or autostart; enable them yourself in VKey.
- License: [GPL-3.0](LICENSE). Third-party notices: [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt). Credits to upstream VKey, NextKey, OpenKey and the other projects are listed above.
