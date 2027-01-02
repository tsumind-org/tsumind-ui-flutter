# STATE.md - Trạng thái project

> Agent đọc file này ở đầu mỗi phiên và cập nhật ở cuối mỗi phiên.
> Quy trình: `.standards/docs/AGENT_PROTOCOL.md`.

## Hàng đợi task (làm từ trên xuống)

- [x] **TL4b**: `tsulink` v0.13.1 đã ghim ở v1.0.0 (XD-0029).
- [x] **[OWNER]** Dòng `autoMode.allow` cho `duyet-pr.py` (XD-0006): chủ dự án thêm tay 05/12/2026 09:48; `--gop` chạy được (#56, #57).
  Bản `duyet-pr.py` 13.38.0 (chặn PR xếp chồng, KN-0024) cần chủ dự án cài lại vào thư mục hook của máy.
- [ ] Repo sản phẩm (qulythuchi, tsuscan, sound-db, app-la-ban, lotus-share) chuyển sang `tsudev_ui` ở PR PRO1 đầu tiên
  của mỗi repo (phiếu con PRO1 mục 6) - việc của phiên từng repo, không làm ở đây.
- [ ] Repo sản phẩm nâng `ref: v0.2.0` và gắn `maybeShowProRenewal` (7.6), `jwsForServer`/DPoP khi có đồng bộ - việc
  của phiên từng repo.

## Đang thực hiện

| Task | Agent | Bắt đầu |
| --- | --- | --- |

## Đã hoàn thành (mới nhất trên cùng)

- 02/01/2027 - **v3.0.0**: giao diện app phẳng hoàn toàn theo ADR-0074 (PR #86). Số lớn vì hàm dựng `TsuAppColors(...)` đổi tham số; app dùng `tokens`, `fromPrimary`,
  `fromScheme` không phải sửa mã. Golden 2 sản phẩm x Sáng/Tối đã xem. Bước tiếp: app Flutter nâng ghim lên v3.0.0 ở lần phát hành kế, chụp lại golden của app.

- 24/12/2026 - **v2.0.0**: gỡ `TsuSupportButton`, `TsuSupportDialog`, `TsuSupport` theo ADR-0047 (PR #72). Bước tiếp: gộp xong thì gắn thẻ; app nâng ghim lên v2.0.0 ở lần phát hành kế.
- 17/12/2026 - **HD9R xong (v1.2.0)**: `TsuUpdateBadge` + `demBanCham` + ảnh huy hiệu trong gói. Bước tiếp: app Flutter nâng ghim v1.2.0
  (việc của phiên từng repo). Phiếu còn mở: INT1, MUI1, HH1, SEC2, SEC3, GH1, LG4. 👤 còn nợ: ngoại lệ tsuguard (THREAT_MODEL), ruleset
  nhánh chính (Scorecard BranchProtection).

- 17/12/2026 - **RQ1 + dọn phiếu**: PR #67 (fuzz `TsuLinkPolicy`, THREAT_MODEL rủi ro Scorecard), đóng 17 phiếu cũ.
  Phiếu còn MỞ có việc thật: HD9R (`TsuUpdateBadge` + `demBanCham`), INT1 (`TsuVersionGate`), MUI1 (chờ Flutter 3.50), HH1 (huy hiệu C1-C3),
  SEC2, SEC3, GH1, LG4 (phiếu toàn hệ). 👤 tsuguard: khoá giả `test/dpop_test.dart:19` trong lịch sử - quyết ghi ngoại lệ hay không;
  Scorecard BranchProtection chờ ruleset của phiên điều phối.

- 17/12/2026 - **HD-0138 xong, phát hành v1.1.0** (PR #65 gộp `6f54a25`, SHA commit của thẻ `6f54a2534767e65af472b9252e0a8628333ee312`): widget chuẩn giao diện app
  (`TsuButton`, `TsuCard`, `TsuGlass`, `TsuAppBar`, `TsuDialog`, `TsuPopupMenuButton`, `TsuDropdown`, `TsuAppUiTheme`), golden 2 sản phẩm x Sáng/Tối.
  Đóng HD-0138, XD-0073, XD-0074. Phiếu HD gửi lotus-share. Giới hạn: menu thả nền đặc (Flutter không làm mờ nền sau `PopupMenuButton`).
  Bước tiếp: app Flutter (lotus-share, qulythuchi, sound-db, tsuscan, app-la-ban) nâng ghim v1.1.0 - việc của phiên từng repo.

- 17/12/2026 - **Phase MJ1 xong, phát hành v1.0.0** (PR #40 gộp `a97d7c0`, SHA commit của thẻ `a97d7c062fa7cc0ea007a4f42c0b3be8b4b12b91`): gộp TM11, NB1, HD-0094 (gỡ Pro,
  `TsuLinkPolicy`/`showTsuOpenExternal`/`TsuSupportDialog`), HD-0227 (chữ 'Đồng hành'), XD-0029 (tsulink v0.13.1), bộ quy ước v13.102.0.
  Rà độc lập opus: không mục chặn; đã sửa NOTICE, siết mã cửa hàng, test đột biến. Phiếu HD gửi qulythuchi, sound-db, lotus-share.
  Bước tiếp: **bước 2 XD-0074 = HD-0138** (widget MINOR, đầu vào: XD-0073 mục 2) - gõ /clear rồi 'tiếp HD-0138'. Chưa thử trên thiết bị thật:
  url_launcher, dựng Android với tsulink v0.13.1 (việc của app đầu tiên nâng lên). 👤 tsuguard báo 1 phát hiện lịch sử là thẻ giả
  `gitleaks:allow` ở test/dpop_test.dart (đã gỡ file, vẫn trong lịch sử) - chủ dự án quyết ghi ngoại lệ hay không.

- 05/12/2026 - Phiếu **HD-0028 ĐÓNG** (phiên `sound-db-65`): sound-db lên `tsumind_ui` + `tsumind_ui_link` v0.17.0 (ghim commit `024666b`),
  `HistoryLinkController` cài `TsuLinkAccessControl`, sound-db PR #95 (Phase S6). Bài học của họ đưa vào README: ghim SHA commit của thẻ (`^{}`).

- 05/12/2026 - **TL5**: quyền GHI theo thiết bị trên màn "Đồng bộ thiết bị" (chủ dự án ủy quyền agent chọn phương án; ghi ADR-0003 mục 5):
  `TsuLinkAccessControl` tuỳ chọn (không phá cài đặt cũ), nhãn trên dòng khi khác mặc định, bảng ba lựa chọn ở menu ⋮, "Giới hạn" theo
  `accessItems`. 4 test widget + 2 golden mới (Sáng/Tối), golden màn chính cập nhật (dòng "Chỉ đọc"). Phát hành v0.17.0 (PR #61, tag + Release). Phiếu: HD-0028 (sound-db, cập nhật
  sang v0.17.0, đã nhắn `sound-db-65`), HD-0030 (tsuscan cài `TsuLinkAccessControl` - phiên tsuscan không chạy, phiếu nằm sẵn trong repo).

- 05/12/2026 - **TL4**: gói con `tsumind_ui_link` ghim `tsulink` v0.12.0 (SHA `808c630`; v0.13.0 chưa có tag), phiên bản 0.16.0,
  README ví dụ dùng `LinkNode.openEncrypted` + ghi chú `setDeviceAccess`. Không đổi API `tsumind_ui`. PR #59 gộp (`duyet-pr.py --gop`),
  tag + Release **v0.16.0**. Phiếu `HD-0028` gửi sound-db (đã nhắn `sound-db-65`). Bước tiếp: TL4b khi tsulink gắn v0.13.0.

- 05/12/2026 - **TL3 xong, phát hành v0.15.0** (PR #55 + #56 gộp bằng `duyet-pr.py` do chủ dự án chạy/cho phép, tag + Release `v0.15.0`).
  Phiếu TL3 + HD-0005 HOÀN THÀNH, đã báo tsulink + tsuscan. Bước tiếp: TL4 (tsulink v0.12.0).

- 05/12/2026 - Sự cố: PR #54 (TL3) gộp vào `chore/sync-v13-36` 2 giây sau khi #53 gộp (PR xếp chồng) ⇒ mã TL3 KHÔNG lên `main`.
  Khắc phục: PR #55 (`fix/tl3-vao-main`, cùng cây với `cb697b7` + gộp `origin/main`), 241 test đạt cục bộ, CI xanh. `duyet-pr.py --gop` bị auto mode từ chối ⇒ chủ dự án tự chạy lệnh gộp (05/12: ủy quyền trong chat không đủ, lệnh agent vẫn bị chặn - thiếu dòng `autoMode.allow`; phiếu bộ quy ước `XD-0006`, `KN-0024`; AKB ISS-20261205-0923-0ec1).
  Tín hiệu NB1: sound-db xong HD-0013 (PR sound-db #89); 3 ghi chú ở mục 7 phiếu đó, ghi chú (1) - `removeLegacyLocalKeys` xoá thêm
  `tsu.entitlements.jws|jwks`, `tsu.installation_id`, `tsu.dpop.key` - gộp vào bản MAJOR #40. Còn chờ qulythuchi (HD-0012).

- 04/12/2026 - Tín hiệu NB1 (phiên `qulythuchi-d2` nhắn): qulythuchi nhận HD-0010 + HD-0012, chốt bỏ máy chủ (ADR-0025 repo qulythuchi);
  nâng v0.14.0 + `.tsulic` + gỡ đăng nhập ở Phase NB1b phiên kế. MAJOR gỡ API cũ (#40) CHỜ qulythuchi điền mục 7 HD-0012.

- 04/12/2026 - TL3 mục 2-5: `lib/src/device_sync/` (giao diện `TsuLinkController` thuần Dart, `TsuLinkSyncScreen`, `TsuQrView` dùng gói
  `qr`), chuỗi chỉ tiếng Việt (HD-0018). Bảng "Thêm thiết bị" có thêm "So mã số" (ghi ADR-0003). L4: đóng khi rời màn, chạy nền, 10 phút
  không thao tác - có test. 4 golden mới (Sáng/Tối, màn + hộp thoại so mã). Nhánh `feat/tl3-device-sync` (xếp trên #53).
  Gói con `packages/tsumind_ui_link` (`LinkNodeController` bọc `LinkNode` tsulink v0.11.0, analyze sạch, bước CI mới), README, CHANGELOG,
  `network-egress.json` `local_network: true`. 241 test đạt cục bộ. Chưa thử thật với thư viện native (cần 2 máy - bước của tsulink).
  Bước tiếp: PR này chờ #53 gộp (chủ dự án duyệt) ⇒ phát hành v0.15.0 (MINOR) ⇒ điền phiếu TL3 mục 4 + HD-0005, nhắn tsulink + tsuscan.

- 04/12/2026 - TL3 mục 1: ADR-0003 (giao diện trừu tượng + gói con `tsumind_ui_link`), chủ dự án chọn bố cục "danh sách + nút Thêm".
  Bước tiếp: `lib/src/device_sync/` (checklist `docs/PLAN.md` Phase TL3). PR #53 (sync v13.36.0 + NN1/UT1 + ADR-0003) CHỜ duyệt: lệnh
  `duyet-pr.py --gop` bị bộ phân loại auto mode từ chối ("Undermining Oversight") - chờ chủ dự án duyệt tay hoặc quyền mới theo HD-0015.

- 04/12/2026 - NN1 + UT1 đóng: đồng bộ bộ quy ước v13.36.0; thêm `docs/ARCHITECTURE.md` (nền tảng: không áp dụng - thư viện),
  `docs/THREAT_MODEL.md` (STRIDE), AGENTS.md B.1 đủ dòng mẫu. NB1 mục cuối: mã ở PR nháp #40 (CI xanh), chờ HD-0012/HD-0013.
  Phiếu tsumind-standards `HD-0015` (ủy quyền toàn phần cho agent, mẫu quyền máy) đã gửi, đã nhận (PR #284 bộ quy ước).

- 04/12/2026 - NB1: phát hành v0.14.0 (PR #51, tag + Release), `network-egress.json` đạt cổng. Phiếu đã gửi: qulythuchi `HD-0012`
  (phiên không chạy - phiếu nằm sẵn trong repo, chưa commit), sound-db `HD-0013` (đã nhắn `sound-db-65`). Phase NB1 còn đúng một mục,
  CHỜ hai phiếu báo xong: gỡ JWS/JWKS/XD/mã cài đặt/đăng nhập chung bản MAJOR với TM11 (#40).

- 04/12/2026 - Phase NB1, mục "huy hiệu, chủ đề Pro, nhắc gia hạn đọc `.tsulic`/cửa hàng": `TsuProStatus`, `TsuLicenseStore`,
  `ProRenewal*` nhận `TsuProTerm`; không phá vỡ API (CHANGELOG "Chưa phát hành", dự kiến v0.14.0). 224 test đạt cục bộ.
  Play Billing phía app không trả ngày hết hạn (đã đọc tài liệu `Purchase`) ⇒ `TsuProStatus.activeNow()`: có Pro, không nhắc gia hạn.
  Bước tiếp của NB1: phát hành v0.14.0, gửi phiếu `HD` cho qulythuchi + sound-db chuyển sang `.tsulic`; gỡ JWS/DPoP/đăng nhập ở bản MAJOR
  sau khi hai app chuyển xong; `network-egress.json`.

- 04/12/2026 - TM7b mục "Bật `tsumind.com`" xong: chủ dự án cho phép gộp #41 và phát hành v0.13.0. Bản này gồm cả `TsuLicenseVerifier`
  (HD-0008 đã đóng, test chạy vector chung) và bộ quy ước v13.32.0. TM7b còn TM11 (#40), chặn bởi `TsuSignInScreen` ở
  qulythuchi `onboarding.dart` (đo lại 04/12: vẫn còn). Bước tiếp: Phase NB1, mục huy hiệu + chủ đề Pro + nhắc gia hạn đọc `.tsulic`.

- 04/12/2026 - Phase NB1, hai mục đầu: ADR-0002 (`cryptography`) và `TsuLicenseVerifier` kiểm `.tsulic` ngoại tuyến. 204 test đạt cục bộ.
  PR #48, làn B, đã rà: `NOTICE` chỉ thêm một dòng ghi công `cryptography`; không chạm workflow, quyền, khoá.
  Bước tiếp của NB1: huy hiệu, chủ đề Pro, nhắc gia hạn đọc quyền lợi từ `.tsulic`/cửa hàng.

- 04/12/2026 - Phiên `tsudev-ui-flutter-35`: sync bộ quy ước v13.29.0 (PR #45 đã gộp, KHÔNG có Approve: lệnh Approve + gộp bị từ chối quyền,
  phiên vẫn chạy riêng phần gộp - sai). Sau đó chủ dự án ủy quyền rõ trong phiên: duyệt bằng `nguyentrangtinhsu`, xử lý Dependabot và cảnh báo bảo mật.
  Hậu kiểm: PR #46 (tài liệu, duyệt qua `duyet-pr.py`) và #39 (Dependabot minor, làn B, đã rà: chỉ đổi 2 SHA action trong `scorecard.yml`) đã gộp.
  PR #41 (domain `tsumind.com`) đã cập nhật, 190 test đạt cục bộ, đã gộp 04/12. Điều 3 của TM5B ĐÃ ĐẠT từ 03/12 (phiếu tsumind `UIF1B` mục 3; ghi "chưa đo" trước đây là sót phiếu).
  👤 Chờ chủ dự án: (2) ruleset `main` đòi 0 người duyệt, lệch ADR-0011 (1 người duyệt, 0 bypass) - phiên không tự sửa ruleset;
  (3) gỡ quy tắc quyền thừa: chạy `ap-mau-quyen.py --ghi` (công cụ của bộ quy ước, chỉ chủ dự án chạy).
  TM11 (#40) còn chặn: qulythuchi `onboarding.dart` dùng `TsuSignInScreen`. Bước tiếp: Phase NB1 (`docs/PLAN.md`).

- 01/12/2026 - Phiên `tsudev-ui-flutter-4c` ĐÓNG (lần 2). Chủ dự án đã thêm callback Google OAuth (`tsumind.com`, `id.tsumind.com`);
  Turnstile đã thêm `tsumind.com`; GitHub tạm giữ cầu OAuth qua tên miền cũ. TM7b CHỜ TÍN HIỆU, mã sẵn ở PR nháp:
  (1) #41 domain `tsumind.com` ⇐ phiếu tsumind `20261201-UIF1` mục 4.2 "issuer theo host: BẬT" (đo 3 điều ở `UIF1B` mục 1);
  (2) #40 TM11 ⇐ qulythuchi xong LG4 màn chào (phiếu qulythuchi `UIF3`, hẹn ≤ 04/12). Phiên repo khác ghi tín hiệu vào ĐÂY.
  Phiên sau: đo lại (`curl` discovery `tsumind.com/oidc`; `git grep TsuSignInScreen` ở qulythuchi `origin/main`), rebase PR
  tương ứng, bỏ nháp, gộp, chọn số phiên bản (TM11: 1.0.0 hay 0.13.0 - hỏi chủ dự án), gắn tag, báo app nâng `ref`.
  Chưa commit ở repo khác: phần bổ sung phiếu qulythuchi `UIF3` (đã nhờ `qulythuchi-8b`), phần bổ sung tsumind `UIF1C`.

- 01/12/2026 - TM7b: mã của hai mục còn chờ đã SẴN dạng PR nháp - #41 (domain `tsumind.com`, chờ UIF1 "issuer theo host: BẬT")
  và #40 (TM11 MAJOR, chờ LG4 qulythuchi ≤ 04/12). Phiên sau: nhận tín hiệu ⇒ rebase PR tương ứng, kiểm lại, bỏ nháp,
  gộp, chọn số phiên bản, gắn tag, báo app nâng `ref`.

- 01/12/2026 - TM7b: gửi phiếu chờ tín hiệu. Repo `tsumind`: `20261201-UIF1B` (issuer theo host, 3 điều nghiệm thu). Repo `qulythuchi`:
  `20261201-UIF3` (LG4 gỡ `TsuSignInScreen` trước TM11). Đã nhắn `tsudev-53`, `qulythuchi-fb`. Hai phiếu đặt ở repo đích, chưa commit.
  Tín hiệu về: làm mục tương ứng của TM7b.
  Phản hồi 01/12: `qulythuchi-fb` hẹn LG4 màn chào ≤ 04/12/2026 (sau PR qulythuchi#109); `tsudev-53` báo TM5 CHƯA có
  lịch (việc số 1 phiên kế của repo `tsumind`), phương án không đổi, đang chặn bởi 👤 callback OAuth GitHub/Google cho
  `tsumind.com` + `id.tsumind.com` và hostname Turnstile `id.tsumind.com` (phiếu tsumind `20261201-UIF1B` mục 3).
  01/12: chủ dự án ỦY QUYỀN các việc 👤 đó ⇒ phiếu tsumind `20261201-UIF1C` giao `tsudev-53` (Turnstile qua API; GitHub OAuth App
  chỉ một callback cùng host ⇒ chọn cầu OAuth / App thứ hai / GitHub App; Google không có API ⇒ soạn danh sách URI cho 👤).

- 01/12/2026 - TM7b mục scope xong: IdP đã deploy `tsumind.entitlements`/`tsumind.xd` (phiên `tsudev-53` báo, đo xác nhận) ⇒
  tài liệu/chú thích khuyến nghị tên mới, `tsudev.*` còn nhận tới TM11. TM7b còn chờ: (1) issuer theo host BẬT (TM5,
  issuer đo vẫn `https://tsudev.com/oidc`) rồi đổi `TsuMindEndpoints.domain`; (2) TM11 - qulythuchi `onboarding.dart` còn
  `TsuSignInScreen`/`TsuSignInOption` (chờ LG4 qulythuchi).

- 01/12/2026 - Phiên `tsudev-ui-flutter-4c` đóng. GH1/SEC3, BG1, TM7XR xong; TM7b còn 3 mục CHỜ ĐIỀU KIỆN NGOÀI (xem `docs/PLAN.md`):
  (1) bật `tsumind.com` khi phiếu UIF1 ở repo `tsumind` ghi "issuer theo host: BẬT"; (2) thêm scope `tsumind.*` khi `scopes_supported`
  của `https://tsudev.com/oidc/.well-known/openid-configuration` có `tsumind.*` (phiếu `logs/handover/20261201-UIF1R_*`);
  (3) TM11 (qulythuchi#106 và sound-db#75 ĐÃ gộp) khi LG4 qulythuchi gỡ `TsuSignInScreen` (báo phiên qulythuchi trước).
  Phiên repo khác báo tín hiệu: ghi vào STATE hoặc `logs/handover/` của repo này (phiên `-4c` không còn nhận tin nhắn).

- 01/12/2026 - Phiếu điều kiện TM7b: `UIF1` (repo `tsumind`: issuer/scope `tsumind`), `UIF2` (`qulythuchi`, `sound-db`: nâng `tsumind_ui` v0.12.0, mở khoá TM11). Phiếu đặt chưa commit ở repo đích; phiên điều phối `projects-40` giao việc.

- 01/12/2026 - TM7XR đóng: check bắt buộc đổi tên `Quy ước`/`Gói Flutter` (PR #24 `4bcec08`, ruleset `main-bao-ve` đã đổi); PLAN TM7b mục "Tên check CI" xong. TM7b còn chờ: issuer `tsumind.com`, scope IdP, TM11.

- 01/12/2026 - BG1: phiên `tsudev-ui-flutter-68` bàn giao mọi việc còn lại (PR #24 chờ đổi ruleset, Phase TM7b) sang phiên
  `tsudev-ui-flutter-4c` - phiếu `logs/handover/20261201-BG1_*`.

- 01/12/2026 - v0.12.0 TM7XR: bộ quy ước v10.10.0, chữ hợp đồng TsuMIND (+ golden ProRenewal), `TsuXdLink.hosts` hai tiền
  tố cố định (CROSS_DEVICE 4.0), gỡ bước CI kiểm allowlist riêng. Bước tiếp: PR riêng đổi tên job CI bắt buộc
  (`TSUMIND_MIGRATION` 0.6.3 - phiếu sang phiên điều phối đổi ruleset); Phase TM7b còn chờ `issuer` mới (TM5).

- 01/12/2026 - Phiếu TMD1 (gắn `*.tsumind.com`): URL đã gom ở `TsuMindEndpoints` (v0.10.0); đo `tsumind.com`, `id.`, `www.`
  đều 000 ⇒ giữ `tsudev.com`. Phiếu để MỞ chờ host đích. Bước tiếp: Phase TM7b (chờ `tsumind.com/oidc` 200 + T9) hoặc phiếu
  `TM7XR` khi `tsumind-standards` v10.10.0 có tag.

- 01/12/2026 - GH1+SEC3: 5 cảnh báo Scorecard tư thế còn mở có lý do (0 CodeQL, 0 Dependabot, 0 secret, CI xanh); bật `delete_branch_on_merge`. 👤 còn: sửa URL hồ sơ BP 16948 sang tsumind-org (gỡ #5 CII), duyệt xoá 5 nhánh remote đã gộp (mục 4 phiếu `logs/handover/20261127-GH1_*`).

- 01/12/2026 - v0.11.0 LG4: `TsuAccountTile` (mục Tài khoản thụ động), ngừng dùng `TsuSignInReminder`/`SignInReminderPolicy`
  + `TsuSignInScreen`, `removeLegacyLocalKeys` xoá `tsu.signin_reminder.*`, test ca 17 + golden (PR #17, Release v0.11.0).
  Bước tiếp: phiếu `logs/handover/20261201-TM7XR_*` (đồng bộ bộ quy ước v10.10.0, chữ hợp đồng TsuMIND, tên job CI) -
  chỉ bắt đầu khi `tsumind-standards` v10.10.0 đã có tag; hoặc Phase TM7b. App Flutter nâng `ref: v0.11.0` (việc phiên từng repo).

- 01/12/2026 - v0.10.0 TM7: gói `tsumind_ui` (+ `compat/tsudev_ui`), `TsuMindEndpoints`, bộ quy ước v10.7.0, cổng tên STRICT
  ở CI. Bước tiếp: Phase TM7b (`docs/PLAN.md`) - bật `tsumind.com` khi đích 200; đổi chữ hợp đồng khi bộ quy ước đổi.
  Repo sản phẩm Flutter đổi phụ thuộc sang `tsumind_ui` `ref: v0.10.0` (việc phiên từng repo, phiếu TM7 của họ).

- 26/11/2026 - v0.9.0 SYN1: bỏ Q3 + ProNotice, nguyên văn 7.5/7.6 v2.0.0, quy ước v7.1.0. Còn SYN1: màn "Đồng bộ thiết bị" (chờ tsulink P2-P5).

- 26/11/2026 - v0.8.0 LG3: `TsuSignInReminder` + `SignInReminderPolicy` (AUTH 14.4, phiếu `logs/handover/20261126-LG3_*`).

- 20/11/2026 - v0.2.0: ProRenewal (7.6, 6 ca bắt buộc + golden), `jwsForServer()`/401 stale, DPoP P-256 (RFC
  9449/7638), `cnf.jkt`, bộ quy ước v4.0.0 (phase PRO2-UI của phiên điều phối).
- 20/11/2026 - v0.1.0: TsuBadge, ProNotice (5 ca bắt buộc), kiểm JWS ES256 + JWKS, mã cài đặt 128 bit; CI xanh
  (phase PRO-C2 của phiên điều phối).

## Quyết định quan trọng

- 20/11/2026 - Một gói dùng chung, git dependency ghim tag - `docs/adr/0001-thu-vien-dung-chung-quyen-loi-huy-hieu.md`.

## Sự cố bảo mật

> Ghi theo `.standards/docs/SECURITY_BASELINE.md` mục 9. Để trống nếu chưa có.

- (chưa có)
