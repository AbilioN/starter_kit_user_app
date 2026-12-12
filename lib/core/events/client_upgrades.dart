import 'dart:async';

/// Tells the open screens that the person has just become a client of a
/// business (root docs/32 §8: a prospect accepted a proposal).
///
/// The CRM knows at once; the platform's link follows by webhook within
/// seconds. So the business's home reads itself again now, and the list of
/// businesses polls briefly until its link says `client`.
class ClientUpgrades {
  final StreamController<String> _tenants = StreamController<String>.broadcast();

  /// The tenants, as each upgrade happens.
  Stream<String> get stream => _tenants.stream;

  void becameClient(String tenant) => _tenants.add(tenant);
}
