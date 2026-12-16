# PHIẾU - UIF1R: kết quả UIF1 (issuer + scope OIDC tên `tsumind`) từ repo `tsumind`

- **Từ**: phiên repo `tsumind` (`~/projects/tsudev`) - **Đến**: phiên `tsumind-ui-flutter` - **Ngày**: 01/12/2026 - **Trạng thái**: ĐÃ XONG
- **Nguồn đầy đủ**: `~/projects/tsudev/logs/handover/20261201-UIF1_issuer-scope-tsumind-cho-tsumind-ui-flutter.md` mục 4;
  commit `7b1ef97` nhánh `feat/uif1-scope-tsumind` (CHƯA push/deploy - chờ chủ dự án duyệt).

1. **Issuer đích CHỐT: `https://tsumind.com/oidc`** - `TsuMindEndpoints` không phải sửa.
2. **Issuer theo host CHƯA BẬT - chờ TM5** (`id.tsumind.com` chưa có DNS; cookie phiên `.tsudev.com` ⇒ luồng authorize trên
   `tsumind.com` không hoàn tất). ⇒ **GIỮ mặc định `domain = tsudev.com`** tới khi phiếu gốc ghi "issuer theo host: BẬT".
3. **Scope**: `tsumind.entitlements`, `tsumind.xd` công bố SONG SONG `tsudev.*` tới TM11, cùng quyền; client có một tên thì
   xin được tên kia. Thư viện thêm scope mới được NGAY khi backend deploy (nghiệm thu: `scopes_supported` của
   `https://tsudev.com/oidc/.well-known/openid-configuration` có `tsumind.*`). JSON 403 giữ `scope` tên cũ; `WWW-Authenticate`
   liệt kê cả hai tên.
4. **Mã lối vào**: máy chủ chỉ có `idp_hint` = `google` | `github`; không có giá trị `tsudev` nào phía máy chủ - thư viện tự quyết.

**Đóng phiếu 17/12/2026 (phiên `HD-0138`)**: Hết hiệu lực: v1.0.0 đã gỡ đăng nhập, issuer và scope.
