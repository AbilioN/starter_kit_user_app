import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/widgets/brand.dart';
import '../../../../core/widgets/locale_reload.dart';
import '../../../account/presentation/widgets/language_menu_button.dart';
import '../../../businesses/domain/entities/business_link.dart';
import '../../domain/entities/portal_entities.dart';
import '../bloc/business_home_cubit.dart';
import '../widgets/event_card.dart';
import '../widgets/proposal_widgets.dart';

/// Inside a business, branded with its colour and logo (root docs/29 §6.4):
/// the sections the server describes, in its order. A prospect (root
/// docs/32 §5.1) gets only theirs: the business's proposals.
class BusinessPortalPage extends StatelessWidget {
  final BusinessLink link;

  const BusinessPortalPage({super.key, required this.link});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BusinessHomeCubit>(param1: link.tenant)..load(),
      // The sections are described by the server in the app's language.
      child: Builder(
        builder: (context) => ReloadOnLocaleChange(
          onChanged: () => context.read<BusinessHomeCubit>().load(),
          child: BusinessPortalView(link: link),
        ),
      ),
    );
  }
}

class BusinessPortalView extends StatelessWidget {
  final BusinessLink link;

  const BusinessPortalView({super.key, required this.link});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BusinessHomeCubit, BusinessHomeState>(
      builder: (context, state) {
        final me = state.home?.me;
        final name = (me?.business.name.isNotEmpty ?? false) ? me!.business.name : link.business.name;
        return BrandTheme(
          primaryColor: me?.business.primaryColor ?? link.business.primaryColor,
          child: Builder(
            builder: (context) => Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: Row(
                  children: [
                    BrandLogo(url: me?.business.logoUrl ?? link.business.logoUrl, name: name, size: 32),
                    const SizedBox(width: 12),
                    Expanded(child: Text(name, overflow: TextOverflow.ellipsis)),
                  ],
                ),
                actions: const [LanguageMenuButton()],
              ),
              body: RefreshIndicator(
                onRefresh: () => context.read<BusinessHomeCubit>().load(),
                child: _body(context, state),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, BusinessHomeState state) {
    final l10n = context.l10n;
    final home = state.home;
    final me = home?.me;
    final businessName = (me?.business.name.isNotEmpty ?? false) ? me!.business.name : link.business.name;
    if (home == null) {
      if (state.loading) return const Center(child: CircularProgressIndicator());
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(state.failure == null ? '' : failureText(l10n, state.failure!), textAlign: TextAlign.center),
          TextButton(onPressed: () => context.read<BusinessHomeCubit>().load(), child: Text(l10n.commonRetry)),
        ],
      );
    }

    // Render the section types this app knows, in the server's order. With
    // no sections at all a client's events are still shown: they are the
    // portal. A prospect (root docs/32 §5.1) sees only what the server
    // lists, and with nothing listed, nothing yet.
    final prospect = home.me.isProspect;
    final sections = home.sections.isEmpty && !prospect
        ? [HomeSection(type: HomeSection.events, title: l10n.eventsTitle, count: home.events.length)]
        : home.sections;
    final primaryColor = me?.business.primaryColor ?? link.business.primaryColor;
    final children = <Widget>[
      if (prospect)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text(l10n.prospectIntro(businessName), key: const Key('home.prospectIntro')),
        ),
    ];
    Widget heading(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        );
    // Whether any section this app knows was shown.
    var shown = false;
    for (final section in sections) {
      if (section.type == HomeSection.proposals) {
        shown = true;
        children.add(heading(section.title.isEmpty ? l10n.proposalsTitle : section.title));
        if (home.proposals.isEmpty) {
          children.add(Padding(padding: const EdgeInsets.all(16), child: Text(l10n.proposalsNone(businessName))));
        }
        for (final proposal in home.proposals) {
          children.add(Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ProposalCard(
              proposal: proposal,
              onTap: () async {
                await AppRouter.openProposal(
                  context,
                  tenant: link.tenant,
                  proposal: proposal,
                  businessName: businessName,
                  primaryColor: primaryColor,
                  prospect: prospect,
                  fallbackName: me?.name,
                );
                if (context.mounted) context.read<BusinessHomeCubit>().load();
              },
            ),
          ));
        }
        continue;
      }
      if (section.type != HomeSection.events) continue;
      shown = true;
      children.add(heading(section.title.isEmpty ? l10n.eventsTitle : section.title));
      if (home.events.isEmpty) {
        children.add(Padding(padding: const EdgeInsets.all(16), child: Text(l10n.portalEventsEmpty)));
      }
      for (final event in home.events) {
        children.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: EventCard(
            event: event,
            onTap: () async {
              await AppRouter.openEvent(
                context,
                tenant: link.tenant,
                event: event,
                businessName: businessName,
                primaryColor: primaryColor,
              );
              if (context.mounted) context.read<BusinessHomeCubit>().load();
            },
          ),
        ));
      }
    }
    if (!shown) {
      children.add(Padding(
        padding: const EdgeInsets.all(32),
        child: Text(l10n.homeNothingYet, key: const Key('home.nothingYet'), textAlign: TextAlign.center),
      ));
    }
    return ListView(physics: const AlwaysScrollableScrollPhysics(), children: children);
  }
}
