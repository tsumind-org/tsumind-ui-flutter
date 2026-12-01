# PHIẾU - BG1: bàn giao toàn bộ việc còn lại của repo sang phiên `tsudev-ui-flutter-4c`

- **Mã phiếu**: 20261201-BG1 - **Từ**: phiên `tsudev-ui-flutter-68` (01/12/2026, đóng sau phiếu này theo yêu cầu chủ dự án,
  tránh hai phiên cùng sửa một repo) - **Đến**: phiên `tsudev-ui-flutter-4c`
- **Trạng thái**: ĐÃ NHẬN (01/12/2026, phiên `-4c`) - việc dở ở mục 2-3 do phiên `-4c` theo.

## 1. Hiện trạng lúc bàn giao

- `main` = `5b7a686` (PR #23 merge). Tag + Release **v0.12.0** (bộ quy ước v10.10.0, chữ hợp đồng TsuMIND,
  `TsuXdLink.hosts` hai tiền tố QR). Cây làm việc sạch, không thay đổi chưa commit.
- Thư mục `~/projects/tsudev-ui-flutter` để ở nhánh `main`.
- Phiên `-68` KHÔNG còn giữ khoá file nào.

## 2. Việc đang dở - làm NGAY khi có tín hiệu

| Việc | Trạng thái | Làm gì |
| --- | --- | --- |
| **PR #24** `ci/doi-ten-check-trung-tinh`: check bắt buộc `Quy ước tsudev`→`Quy ước`, `Gói Flutter (tsudev_ui)`→`Gói Flutter` (TM7XR mục 1.3, `TSUMIND_MIGRATION` 0.6.3) | Treo chờ check tên cũ. Phiên điều phối `projects-40` đã chạy thử `ruleset-check-rename.sh` đúng (ruleset `main-bao-ve` #27699270), lệnh `--ap` đang chờ **chủ dự án duyệt** | Chờ `projects-40` nhắn "đã đổi ruleset" (nó nhắn phiên `-68`; phiên `-68` đã đóng ⇒ hỏi lại `projects-40` hoặc kiểm `gh api repos/tsumind-org/tsumind-ui-flutter/rulesets/27699270 --jq '.rules[]\|select(.type=="required_status_checks").parameters.required_status_checks[].context'`). Đã đổi ⇒ merge #24 ngay, tick PLAN TM7b mục "Tên check CI", ghi kết quả + ĐÓNG phiếu `20261201-TM7XR`. **KHÔNG tự sửa ruleset.** |
| Phiếu `tsumind-standards/logs/handover/20261201-TM7XR-CK_*` | Chưa commit, nằm ở repo điều phối | Không đụng - của phiên điều phối |

## 3. Phase TM7b còn lại (`docs/PLAN.md`) - đều CHỜ điều kiện ngoài

1. **Bật `tsumind.com`** (đổi mặc định `TsuMindEndpoints.domain` sang `nextDomain`): đo 01/12/2026 10:00 -
   `https://tsumind.com/oidc/.well-known/openid-configuration` 200 nhưng `issuer` vẫn `https://tsudev.com/oidc` ⇒ chờ TM5
   của repo `tsumind`. Phần bộ quét QR hai tiền tố ĐÃ xong (v0.12.0).
2. **Tên check CI bắt buộc**: mục 2 trên.
3. **Tên scope OIDC** `tsudev.entitlements`, `tsudev.xd`, mã lối vào `tsudev`: chờ IdP công bố tên mới (đo 01/12:
   `scopes_supported` vẫn tên cũ), giữ đọc cả hai tới TM11.
4. **TM11**: bỏ `compat/tsudev_ui`, `typedef TsudevEntitlementsApi`, getter `notTsudev`, `TsuXdLink.host` (bản MAJOR) khi
   mọi app Flutter đã chuyển `tsumind_ui`.

Kiểm điều kiện nhanh:

```bash
curl -s https://tsumind.com/oidc/.well-known/openid-configuration | python3 -c 'import sys,json;d=json.load(sys.stdin);print(d["issuer"],d["scopes_supported"])'
```

## 4. Việc khác

- Phiếu MỞ: `20261201-TMD1` (gắn `*.tsumind.com`, chờ host đích), `20261201-TM7XR` (đóng sau #24), `20261127-GH1`
  (còn việc 👤 của chủ dự án), `20261201-AM1`.
- Hàng đợi `logs/STATE.md`: repo sản phẩm Flutter nâng `ref` lên **v0.12.0** - việc của phiên từng repo, không làm ở đây.
- AKB: SES `SES-20261201-0958-62e2` đã chốt; bài học `LES-20261201-1017-e3dd` (cảnh báo ngoặc trong allowlist BRE).
- Lệnh kiểm: `dart format --output=none --set-exit-if-changed lib test && flutter analyze --fatal-infos && flutter test`,
  `NAMING_LEGACY=full NAMING_STRICT=1 .standards/scripts/check-naming.sh`, `./scripts/check-standards.sh`.

## 5. Phiên nhận ghi

- 01/12/2026 - phiên `tsudev-ui-flutter-4c`: **Đã nhận.** Kiểm lúc nhận: ruleset `main-bao-ve` vẫn đòi `Quy ước tsudev`/`Gói Flutter (tsudev_ui)` ⇒ PR #24 tiếp tục chờ `projects-40` đổi ruleset (không tự sửa ruleset); OIDC `issuer` vẫn `https://tsudev.com/oidc`, `scopes_supported` vẫn `tsudev.*` ⇒ TM7b mục 1, 3 tiếp tục chờ.
- 01/12/2026 - UIF2 `sound-db` XONG: sound-db#75 đã gộp (`a66d556`), dùng `tsumind_ui` v0.12.0, hết `tsudev_ui`. qulythuchi#106 cũng đã gộp (`0aaef14`) ⇒ không app nào còn `tsudev_ui`; TM11 chỉ còn chờ LG4 `qulythuchi` gỡ `TsuSignInScreen`.
