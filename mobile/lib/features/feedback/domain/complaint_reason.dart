enum ComplaintReason {
  noShow('NO_SHOW'),
  unsafeDriving('UNSAFE_DRIVING'),
  rudeBehavior('RUDE_BEHAVIOR'),
  priceChanged('PRICE_CHANGED'),
  other('OTHER');

  const ComplaintReason(this.code);

  final String code;
}
