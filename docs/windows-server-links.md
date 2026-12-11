# Windows Server ISO — nguồn tải (dự phòng khi auto-find lỗi)

`reinstall.sh` mặc định tự tìm ISO qua ntriver.org. Nếu lỗi, dùng `--iso` với link dưới đây.
Luôn kèm `--image-name` để chọn edition.

## 1) Cách chuẩn: để script tự tìm (không cần link)

```bash
bash reinstall.sh windows --image-name "Windows Server 2012 R2 ServerStandard" --lang en-us
bash reinstall.sh windows --image-name "Windows Server 2016 ServerStandard"     --lang en-us
bash reinstall.sh windows --image-name "Windows Server 2019 ServerStandard"     --lang en-us
bash reinstall.sh windows --image-name "Windows Server 2022 ServerStandard"     --lang en-us
bash reinstall.sh windows --image-name "Windows Server 2025 ServerStandard"     --lang en-us
# đổi ServerStandard -> ServerDatacenter nếu cần bản Datacenter
# 512MB RAM: 2012 R2 | 1GB RAM: 2016+ | đĩa >= 25GB
```

## 2) Link ISO Evaluation chính thức của Microsoft (đã test HTTP 200, 12/2026)

Bản Eval dùng 180 ngày, sau đó `DISM /Set-Edition` hoặc MAS để chuyển full.

| Bản | Dung lượng | Link |
|---|---|---|
| Server 2012 R2 Eval | 4.54 GB | https://download.microsoft.com/download/6/2/A/62A76ABB-9990-4EFC-A4FE-C7D698DAEB96/9600.17050.WINBLUE_REFRESH.140317-1640_X64FRE_SERVER_EVAL_EN-US-IR3_SSS_X64FREE_EN-US_DV9.ISO |
| Server 2016 Eval | 5.32 GB | https://download.microsoft.com/download/1/6/F/16FA20E6-4662-482A-920B-1A45CF5AAE3C/14393.0.160715-1616.RS1_RELEASE_SERVER_EVAL_X64FRE_EN-US.ISO |
| Server 2019 Eval | 5.30 GB | https://software-download.microsoft.com/download/pr/17763.737.190906-2324.rs5_release_svc_refresh_SERVER_EVAL_x64FRE_en-us_1.iso |
| Server 2022 Eval | 5.04 GB | https://go.microsoft.com/fwlink/?linkid=2195280 |
| Server 2025 Eval | 6.01 GB | https://go.microsoft.com/fwlink/?linkid=2293312 |

Ví dụ:

```bash
bash reinstall.sh windows \
  --image-name "Windows Server 2016 ServerStandard" --lang en-us \
  --iso "https://download.microsoft.com/download/1/6/F/16FA20E6-4662-482A-920B-1A45CF5AAE3C/14393.0.160715-1616.RS1_RELEASE_SERVER_EVAL_X64FRE_EN-US.ISO"
```

## 3) ISO VL/RTM bản đầy đủ (không giới hạn 180 ngày)

- Trang tổng hợp: https://massgrave.dev/windows-server-links (file genuine, kèm SHA-256)
- Server 2012 R2: `en_windows_server_2012_r2_vl_with_update_x64_dvd_6052766.iso`
- Server 2016: `en_windows_server_2016_vl_x64_dvd_11636701.iso`
- Server 2019 / 2022 / 2025: xem trang trên (link zerofs/buzzheavier)
- Server 2012 (không R2): https://ntriver.org/download-windows-server-2012 — `en_windows_server_2012_vl_x64_dvd_...`
- Đối chiếu hash: https://files.rg-adguard.net hoặc https://sha1.rg-adguard.net

Lưu ý: link zerofs/buzzheavier là trang trung gian — script sẽ hỏi
`Direct Link:`, phải mở bằng browser rồi dán link `.iso` trực tiếp vào.

## 4) Cảnh báo EOL

| Bản | Hết hỗ trợ |
|---|---|
| Server 2012 / 2012 R2 | 10/2023 (ESU trả phí tới 10/2026) |
| Server 2016 | 12/01/2027 |
| Server 2019 | 01/2029 |
| Server 2022 | 10/2031 |

Chỉ dùng 2012/2016 cho lab, legacy app, hoặc test nội bộ — không mở RDP ra internet.
