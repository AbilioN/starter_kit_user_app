import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/widgets/brand.dart';
import '../../domain/entities/business.dart';

/// The suggested kinds (root docs/29 §5.6). A business may write any other;
/// it is then shown as written.
const businessKinds = ['weddings', 'corporate_events', 'concerts', 'venues', 'other'];

String kindLabel(AppLocalizations l10n, String? kind) => switch (kind) {
      'weddings' => l10n.kindWeddings,
      'corporate_events' => l10n.kindCorporateEvents,
      'concerts' => l10n.kindConcerts,
      'venues' => l10n.kindVenues,
      'other' => l10n.kindOther,
      null => '',
      _ => kind,
    };

class BusinessTile extends StatelessWidget {
  final Business business;
  final Widget? trailing;
  final VoidCallback? onTap;

  const BusinessTile({super.key, required this.business, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtitle = [kindLabel(l10n, business.kind), business.city ?? '']
        .where((s) => s.isNotEmpty)
        .join(' · ');
    return BrandTheme(
      primaryColor: business.primaryColor,
      child: Builder(
        builder: (context) => ListTile(
          leading: BrandLogo(url: business.logoUrl, name: business.name, size: 44),
          title: Text(business.name),
          subtitle: subtitle.isEmpty ? null : Text(subtitle),
          trailing: trailing,
          onTap: onTap,
        ),
      ),
    );
  }
}
