import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/utils/link_utils.dart';

/// The paywall's whole footer: restore, Terms of Use and Privacy Policy, as
/// one wrapping row of compact links.
///
/// **One row rather than a button stacked over a row.** These are the three
/// things a seller taps least, and the footer they used to occupy — a
/// full-width Restore button above two Material text buttons — cost a fifth of
/// the sheet. Nothing here scrolls away: App Store review needs both legal
/// destinations and a restore path reachable from the surface that sells.
class PaywallFooterLinks extends StatelessWidget {
  const PaywallFooterLinks({
    required this.termsUrl,
    required this.privacyUrl,
    required this.onRestore,
    this.isRestoring = false,
    super.key,
  });

  final String termsUrl;
  final String privacyUrl;
  final VoidCallback onRestore;

  /// Shows the restore link's spinner and blocks every link while the store
  /// is being asked — restoring navigates on success, so a second tap
  /// mid-flight has nowhere to land.
  final bool isRestoring;

  Future<void> _open(BuildContext context, String url) async {
    final bool opened = await LinkUtils.open(url);

    if (context.mounted && !opened) {
      SDNotice(
        message: context.l10n.legalCouldNotOpen,
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> links = <Widget>[
      PaywallFooterLink(
        label: context.l10n.subscriptionRestorePurchases,
        busy: isRestoring,
        onPressed: onRestore,
      ),
      if (termsUrl.isNotEmpty)
        PaywallFooterLink(
          label: context.l10n.legalTermsOfUse,
          onPressed: () => _open(context, termsUrl),
        ),
      if (privacyUrl.isNotEmpty)
        PaywallFooterLink(
          label: context.l10n.legalPrivacyPolicy,
          onPressed: () => _open(context, privacyUrl),
        ),
    ];

    // Wrap, not Row: three labels at a large text scale do not fit one line on
    // a narrow phone, and a second line is better than three ellipses.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (int index = 0; index < links.length; index++) ...<Widget>[
          if (index > 0) const PaywallFooterDot(),
          links[index],
        ],
      ],
    );
  }
}

/// One underlined link in the paywall's footer row: type with a rule under it,
/// not a button, so three of them do not read as an action bar.
class PaywallFooterLink extends StatelessWidget {
  const PaywallFooterLink({
    required this.label,
    required this.onPressed,
    this.busy = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !busy,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: busy ? null : onPressed,
        child: Container(
          constraints: BoxConstraints(minHeight: SDDimension.touchTarget),
          padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w8),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: context.textTheme.bodySmall!.copyWith(
                color: busy ? context.palette.faint : context.palette.muted,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The separator between two footer links. Decorative, so it says nothing to
/// a screen reader walking the row.
class PaywallFooterDot extends StatelessWidget {
  const PaywallFooterDot({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        '•',
        style: context.textTheme.bodySmall!.copyWith(
          color: context.palette.faint,
        ),
      ),
    );
  }
}
