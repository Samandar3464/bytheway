import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../booking/presentation/booking_list.dart';
import 'negotiations_tab.dart';
import 'offer_list.dart';

/// Ikkala roldagi takliflar va kelishuvlar.
class NegotiationsScreen extends ConsumerStatefulWidget {
  const NegotiationsScreen({super.key});

  @override
  ConsumerState<NegotiationsScreen> createState() => _NegotiationsScreenState();
}

class _NegotiationsScreenState extends ConsumerState<NegotiationsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: NegotiationsTab.values.length,
    initialIndex: ref.read(negotiationsTabProvider).index,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _tabs.addListener(_rememberTab);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _rememberTab() => ref
      .read(negotiationsTabProvider.notifier)
      .show(NegotiationsTab.values[_tabs.index]);

  @override
  Widget build(BuildContext context) {
    ref.listen(negotiationsTabProvider, (_, tab) => _tabs.animateTo(tab.index));
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.negotiations,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.offers),
            Tab(text: l10n.bookings),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [OfferList(), BookingList()],
      ),
    );
  }
}
