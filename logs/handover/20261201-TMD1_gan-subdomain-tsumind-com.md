# PHIẾU BÀN GIAO 20261201-TMD1 - Gắn tên miền `*.tsumind.com` cho repo `tsudev-ui-flutter`

- **Từ:** phiên `tsuswico` (01/12/2026, theo yêu cầu trực tiếp của chủ dự án)
- **Tới:** phiên agent của repo `tsudev-ui-flutter`
- **Trạng thái:** MỞ - chờ host đích (gom URL xong; chưa host `*.tsumind.com` nào trả 200)
- **Phiếu chủ (điều phối):** `~/projects/tsudev-standards/tsudev-standards/logs/handover/20261201-TMD1_hoan-thien-ten-mien-tsumind-com-va-subdomain-toan-he.md` - phiên `tsudev-standards` theo dõi, gắn chuyển hướng 301 và Access.
- **Liên quan:** phiếu `20261130-TM7_doi-ten-tsudev-tsumind.md` của repo này (mục B9), `.standards/docs/TSUMIND_MIGRATION.md`
  mục 3.1 + 4 (Giai đoạn A8: P1-T39, P1-T40) + 5 (Phase 5, 9).

## 0. Vì sao

Chủ dự án yêu cầu (01/12/2026) mỗi dự án **hoàn thiện tên miền `<nhãn>.tsumind.com`** của mình (D-15: cùng nhãn subdomain,
`*.tsudev.com` chỉ còn 301). Zone `tsumind.com` đã active (NS Cloudflare, Email Routing, TLS Full strict, WAF) nhưng **chưa có bản
ghi web nào** - không ai gắn thì mục B9 của phiếu TM7 kẹt mãi ở điều kiện "host mới trả 200".

## 1. Repo này không có subdomain riêng

Thư viện giao diện: link/URL mặc định trỏ `tsudev.com`, `id.tsudev.com` - đổi qua một chỗ cấu hình khi host đích bật (`id.` chờ TM5).

Host đích bật dần theo phiếu chủ (mục 3). Biết host nào đã bật: bảng theo dõi ở `tsudev-standards/logs/TM7_TRACKER.md`
hoặc tự đo `curl -sI https://<host>.tsumind.com`.

## 2. Việc cần làm

- [x] Gom các URL `*.tsudev.com` của repo về MỘT chỗ cấu hình (nếu chưa làm ở B9 phiếu TM7).
- [ ] Mỗi host đích báo `200`: đổi liên kết sang `*.tsumind.com`; host chưa bật thì giữ tên cũ.
- [ ] Điền mục 5, nhắn phiên `tsudev-standards` khi xong hoặc khi cần nhãn subdomain mới.

## 3. KHÔNG được làm

- Không tạo bản ghi DNS, không gắn tên miền, không đổi URL tải/updater/kho gói trong phiếu này.
- Không đổi tên repo/org; tên `tsudev*` cũ vẫn bất khả xâm phạm. Không in/ghi giá trị token.

## 4. Tiêu chí nghiệm thu

- [ ] Không còn link trỏ host `*.tsudev.com` mà host `*.tsumind.com` tương ứng đã trả 200 (ngoại lệ có `TMNC-EXCEPTION`).
- [x] Cổng kiểm của repo xanh.

## 5. Kết quả xử lý (agent repo `tsudev-ui-flutter` điền)

- 01/12/2026 (phiên `tsudev-ui-flutter`):
  - **Gom URL**: đã xong từ v0.10.0 (TM7 mục B9) - mọi URL máy chủ (OIDC issuer, API quyền lợi, `/x/` đăng nhập chéo
    thiết bị, trang chính sách/điều khoản) dựng từ `TsuMindEndpoints.domain` ở `lib/src/endpoints/tsu_mind_endpoints.dart`.
    `grep` `lib/` + `compat/`: không còn host `tsudev.com` viết cứng nào khác (duy nhất `legacyDomain`, có `TMNC-EXCEPTION`).
  - **Đo host** (`curl -s -o /dev/null -w %{http_code}`, 01/12/2026): `tsumind.com` 000, `id.tsumind.com` 000,
    `www.tsumind.com` 000, `tsumind.com/oidc/.well-known/openid-configuration` 000 (chưa phân giải); `tsudev.com` 200,
    `id.tsudev.com` 307 ⇒ GIỮ `legacyDomain`. Tiêu chí 4.1 đạt (không host đích nào 200).
  - **Còn lại** (theo dõi ở Phase TM7b `docs/PLAN.md`): đổi `defaultValue` sang `nextDomain` khi `tsumind.com/oidc` trả
    200 với `issuer` mới VÀ bộ quy ước đổi tiền tố QR `CROSS_DEVICE_LOGIN.md` mục 3 T9 (bộ quét so khớp tuyệt đối một tên
    miền - không tự nới). Repo này không cần nhãn subdomain riêng.
  - **Đo lại 09:20**: `tsumind.com` 200, `tsumind.com/oidc/.well-known/openid-configuration` 200 nhưng `issuer` =
    `https://tsudev.com/oidc` (IdP chưa đổi, TM5) ⇒ chưa đổi `domain` mặc định (đổi sớm làm lệch `iss` khi kiểm JWS).
    `id.tsumind.com` vẫn 000.

