import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tartibi ekrandagi varaqlar tartibi bilan bir xil.
enum NegotiationsTab { offers, bookings }

/// Kelishuv ekranida ochiq turgan varaq. Uni bildirishnoma ham almashtiradi.
class NegotiationsTabController extends Notifier<NegotiationsTab> {
  @override
  NegotiationsTab build() => NegotiationsTab.offers;

  void show(NegotiationsTab tab) => state = tab;
}

final negotiationsTabProvider =
    NotifierProvider<NegotiationsTabController, NegotiationsTab>(
      NegotiationsTabController.new,
    );
