import '../../../../core/config/platform_config.dart';
import '../../../../core/utils/json_read.dart';
import '../../domain/entities/business.dart';

/// `{ tenant, name, kind, description, city, logo_url, primary_color }`.
class BusinessModel extends Business {
  const BusinessModel({
    required super.tenant,
    required super.name,
    super.kind,
    super.description,
    super.city,
    super.logoUrl,
    super.primaryColor,
  });

  /// [fallbackTenant] fills `tenant` for shapes that leave it out (the
  /// `business` inside a link sits beside its own `tenant`).
  factory BusinessModel.fromJson(dynamic raw, {String? fallbackTenant}) {
    final json = asMap(raw, 'business');
    final logo = readStringOrNull(json, 'logo_url');
    return BusinessModel(
      tenant: readStringOrNull(json, 'tenant') ?? fallbackTenant ?? '',
      name: readString(json, 'name'),
      kind: readStringOrNull(json, 'kind'),
      description: readStringOrNull(json, 'description'),
      city: readStringOrNull(json, 'city'),
      logoUrl: logo == null ? null : PlatformConfig.rewriteLoopback(logo),
      primaryColor: readStringOrNull(json, 'primary_color'),
    );
  }
}

/// `{ data: [...], meta: { page, per_page, total } }`.
class DirectoryPageModel extends DirectoryPage {
  const DirectoryPageModel({
    required super.items,
    required super.page,
    required super.perPage,
    required super.total,
  });

  factory DirectoryPageModel.fromJson(dynamic raw) {
    final json = asMap(raw, 'directory page');
    final meta = asMapOrNull(json['meta']) ?? const {};
    final items = [for (final item in asList(json['data'])) BusinessModel.fromJson(item)];
    return DirectoryPageModel(
      items: items,
      page: readInt(meta, 'page', 1),
      perPage: readInt(meta, 'per_page', 20),
      total: readInt(meta, 'total', items.length),
    );
  }
}
