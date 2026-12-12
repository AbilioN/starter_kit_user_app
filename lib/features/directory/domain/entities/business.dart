import 'package:equatable/equatable.dart';

/// A business as the directory lists it (root docs/29 §4.2 `GET /v1/directory`).
///
/// The tenant's subdomain is its key everywhere: in the directory, in a link,
/// and in the `?tenant=` of a local CRM call.
class Business extends Equatable {
  final String tenant;
  final String name;

  /// Free text from suggestions (`weddings`, `corporate_events`, `concerts`,
  /// `venues`, `other`); never a hard-coded vertical.
  final String? kind;
  final String? description;
  final String? city;
  final String? logoUrl;

  /// `#RRGGBB`, or null when the business has not branded itself.
  final String? primaryColor;

  const Business({
    required this.tenant,
    required this.name,
    this.kind,
    this.description,
    this.city,
    this.logoUrl,
    this.primaryColor,
  });

  @override
  List<Object?> get props => [tenant, name, kind, description, city, logoUrl, primaryColor];
}

/// One page of the directory: 20 per page.
class DirectoryPage extends Equatable {
  final List<Business> items;
  final int page;
  final int perPage;
  final int total;

  const DirectoryPage({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => page * perPage < total;

  @override
  List<Object?> get props => [items, page, perPage, total];
}
