import 'package:flutter/material.dart';

import '../endpoints/tsu_mind_endpoints.dart';

/// Mục Tài khoản THỤ ĐỘNG trong Cài đặt - tsumind-standards v10.7.0 `AUTH_AND_ACCOUNT.md` mục 2.1 + 14.4
/// (phiếu `20261126-LG4`, thay lời nhắc tự hiện của LG3).
///
/// - Chỉ hiện khi người dùng tự mở Cài đặt; gói không có hàm nào tự bật bề mặt mời đăng nhập (N1-N6, 14.4.1).
/// - Chưa đăng nhập: trạng thái trung tính "Chưa đăng nhập", cùng kiểu chữ/màu với mục cài đặt khác - không chấm đỏ,
///   không viền nhấn, không nút tô màu, không tự lấy tiêu điểm (N4).
/// - Đúng hai loại nút của mục 2.1: **Đăng nhập trên trình duyệt** (app mở `/authorize` bằng trình duyệt hệ thống,
///   PKCE `S256` + `state` + `nonce`, KHÔNG WebView) và **Mở trang tài khoản**. Không màn chọn lối vào, không nút
///   Google/Apple/GitHub, không ô nhập: người dùng chọn lối vào trên trang của cổng (14.4.3).
/// - Chức năng tự bản chất cần tài khoản (Pro, Ủng hộ, hồ sơ, báo cáo gắn tài khoản) gọi CÙNG hàm [onSignIn] như phản
///   hồi trực tiếp của cú bấm (14.4.2 điểm 2) - không cần hộp chọn trung gian.
/// - Phiên ngoại tuyến quá 7 ngày: app truyền [TsuAccountState.sessionExpired] - lặng lẽ, không hộp thoại (14.4.2/5).
/// - `restricted`/`suspended` do MÁY CHỦ trả (mục 9.2): hiện nhãn + icon + lý do + đường khiếu nại ngay trong mục
///   này (14.4.3); app `MUST NOT` tự suy luận.
/// - Widget không gửi gói mạng nào; mọi hành động là callback của app (14.4.3 - không gói nào trước khi bấm).
enum TsuAccountState {
  /// Chưa đăng nhập.
  signedOut,

  /// Phiên ngoại tuyến quá 7 ngày (mục 14.2) - app đã lặng lẽ về trạng thái chưa đăng nhập.
  sessionExpired,

  /// Đã đăng nhập.
  signedIn,
}

/// Trạng thái tài khoản do IdP trả (`status`, mục 9.2). Trạng thái khác ánh xạ về [active] ở phía app.
enum TsuAccountStatus { active, restricted, suspended }

/// Chữ của mục Tài khoản (vi/en).
class TsuAccountStrings {
  const TsuAccountStrings._({
    required this.title,
    required this.signedOut,
    required this.sessionExpired,
    required this.signInWithBrowser,
    required this.openAccountPage,
    required this.why,
    required this.identityPrefix,
    required this.restricted,
    required this.suspended,
    required this.appeal,
    required this.signOut,
    required this.deleteAccount,
  });

  static const vi = TsuAccountStrings._(
    title: 'Tài khoản',
    signedOut: 'Chưa đăng nhập',
    sessionExpired: 'Phiên đã hết hạn - Đăng nhập lại',
    signInWithBrowser: 'Đăng nhập trên trình duyệt',
    openAccountPage: 'Mở trang tài khoản',
    why: 'Vì sao nên đăng nhập?',
    identityPrefix: 'Bạn sẽ đăng nhập tại ',
    restricted: 'Bị hạn chế',
    suspended: 'Tạm khóa',
    appeal: 'Khiếu nại',
    signOut: 'Đăng xuất',
    deleteAccount: 'Xoá tài khoản',
  );

  static const en = TsuAccountStrings._(
    title: 'Account',
    signedOut: 'Not signed in',
    sessionExpired: 'Session expired - Sign in again',
    signInWithBrowser: 'Sign in with browser',
    openAccountPage: 'Open account page',
    why: 'Why sign in?',
    identityPrefix: 'You will sign in at ',
    restricted: 'Restricted',
    suspended: 'Suspended',
    appeal: 'Appeal',
    signOut: 'Sign out',
    deleteAccount: 'Delete account',
  );

  /// Tên miền nhận diện của cổng (chống trang giả mạo).
  static const domain = TsuMindEndpoints.domain;

  /// "Vì sao nên đăng nhập?" - app mở bằng trình duyệt hệ thống.
  static final whyUrl = Uri.parse(TsuMindEndpoints.privacySignIn);

  final String title;
  final String signedOut;
  final String sessionExpired;
  final String signInWithBrowser;
  final String openAccountPage;
  final String why;
  final String identityPrefix;
  final String restricted;
  final String suspended;
  final String appeal;
  final String signOut;
  final String deleteAccount;

  static TsuAccountStrings of(BuildContext context, [Locale? locale]) {
    final l =
        locale ??
        Localizations.maybeLocaleOf(context) ??
        WidgetsBinding.instance.platformDispatcher.locale;
    return l.languageCode == 'vi' ? vi : en;
  }
}

/// Mục Tài khoản trong Cài đặt (xem mô tả ở [TsuAccountState]).
class TsuAccountTile extends StatelessWidget {
  const TsuAccountTile({
    super.key,
    required this.state,
    required this.onSignIn,
    required this.onOpenAccountPage,
    required this.onOpenWhy,
    this.displayName,
    this.email,
    this.status = TsuAccountStatus.active,
    this.statusReason,
    this.onAppeal,
    this.onSignOut,
    this.onDeleteAccount,
    this.leading,
    this.locale,
  });

  final TsuAccountState state;

  /// "Đăng nhập trên trình duyệt": app chạy luồng mục 4 (trình duyệt hệ thống + PKCE + `state`/`nonce`).
  final VoidCallback onSignIn;

  /// "Mở trang tài khoản" (trang sản phẩm hoặc cổng) bằng trình duyệt hệ thống.
  final VoidCallback onOpenAccountPage;

  /// "Vì sao nên đăng nhập?": mở [TsuAccountStrings.whyUrl].
  final VoidCallback onOpenWhy;

  /// Tên hiển thị / email khi đã đăng nhập.
  final String? displayName;
  final String? email;

  /// `status` do IdP trả - chỉ có nghĩa khi [state] là [TsuAccountState.signedIn].
  final TsuAccountStatus status;

  /// Lý do do máy chủ trả (hiện nguyên văn).
  final String? statusReason;

  /// Đường khiếu nại (mục 8.4) khi `restricted`/`suspended` - null ⇒ ẩn.
  final VoidCallback? onAppeal;

  /// Đăng xuất - null ⇒ ẩn.
  final VoidCallback? onSignOut;

  /// "Xoá tài khoản" (mục 2.1, bắt buộc với app có đăng nhập) - null ⇒ ẩn.
  final VoidCallback? onDeleteAccount;

  /// Icon/ảnh đại diện; mặc định icon người dùng trung tính.
  final Widget? leading;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final s = TsuAccountStrings.of(context, locale);
    final theme = Theme.of(context);
    final signedIn = state == TsuAccountState.signedIn;
    final subtitle = switch (state) {
      TsuAccountState.signedOut => s.signedOut,
      TsuAccountState.sessionExpired => s.sessionExpired,
      TsuAccountState.signedIn => email,
    };
    final title = signedIn && (displayName?.isNotEmpty ?? false)
        ? displayName!
        : s.title;

    return Semantics(
      container: true,
      label: s.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: leading ?? const Icon(Icons.account_circle_outlined),
            title: Text(title),
            subtitle: subtitle == null ? null : Text(subtitle),
          ),
          if (signedIn && status != TsuAccountStatus.active)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _StatusNotice(
                strings: s,
                status: status,
                reason: statusReason,
                onAppeal: onAppeal,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!signedIn)
                  OutlinedButton.icon(
                    onPressed: onSignIn,
                    icon: const Icon(Icons.open_in_browser),
                    label: Text(s.signInWithBrowser),
                  ),
                TextButton(
                  onPressed: onOpenAccountPage,
                  child: Text(s.openAccountPage),
                ),
                if (signedIn && onSignOut != null)
                  TextButton(onPressed: onSignOut, child: Text(s.signOut)),
                if (signedIn && onDeleteAccount != null)
                  TextButton(
                    onPressed: onDeleteAccount,
                    child: Text(s.deleteAccount),
                  ),
              ],
            ),
          ),
          if (!signedIn)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      text: s.identityPrefix,
                      children: [
                        TextSpan(
                          text: TsuAccountStrings.domain,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                  TextButton(onPressed: onOpenWhy, child: Text(s.why)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusNotice extends StatelessWidget {
  const _StatusNotice({
    required this.strings,
    required this.status,
    required this.reason,
    required this.onAppeal,
  });

  final TsuAccountStrings strings;
  final TsuAccountStatus status;
  final String? reason;
  final VoidCallback? onAppeal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final suspended = status == TsuAccountStatus.suspended;
    // Không chỉ dùng màu (ACCESSIBILITY): luôn kèm icon + chữ.
    final color = suspended ? scheme.error : scheme.tertiary;
    final label = suspended ? strings.suspended : strings.restricted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  suspended ? Icons.block : Icons.error_outline,
                  size: 16,
                  color: color,
                ),
                const SizedBox(width: 4),
                Text(label, style: TextStyle(color: color)),
              ],
            ),
          ),
        ),
        if (reason != null && reason!.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 4), child: Text(reason!)),
        if (onAppeal != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(onPressed: onAppeal, child: Text(strings.appeal)),
          ),
      ],
    );
  }
}
