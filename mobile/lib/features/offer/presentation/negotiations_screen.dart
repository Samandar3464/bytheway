import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../booking/presentation/booking_list.dart';
import 'offer_list.dart';

/// Ikkala roldagi takliflar va kelishuvlar.
class NegotiationsScreen extends StatelessWidget {
  const NegotiationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.negotiations,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.offers),
              Tab(text: l10n.bookings),
            ],
          ),
        ),
        body: const TabBarView(children: [OfferList(), BookingList()]),
      ),
    );
  }
}
