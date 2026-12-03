/// The site identity an admin sets in the web panel (`GET /settings`).
///
/// Every field has a safe default, so an older API or a broken cache never
/// stops the app from opening.
class SiteSettings {
  const SiteSettings({
    this.name = 'Readora',
    this.tagline,
    this.logoUrl,
    this.languages = const ['id'],
    this.defaultLocale = 'id',
    this.contactEmail,
    this.contactPhone,
    this.contactAddress,
    this.whatsapp,
    this.social = const {},
    this.android,
    this.ios,
  });

  factory SiteSettings.fromJson(Map<String, dynamic> json) {
    final contact = json['contact'] is Map ? json['contact'] as Map : const {};
    final social = json['social'] is Map ? json['social'] as Map : const {};
    final app = json['app'] is Map ? json['app'] as Map : const {};
    final languages = json['languages'] is List ? (json['languages'] as List).whereType<String>().toList() : <String>[];

    return SiteSettings(
      name: _text(json['name']) ?? 'Readora',
      tagline: _text(json['tagline']),
      logoUrl: _text(json['logo_url']),
      languages: languages.isEmpty ? const ['id'] : languages,
      defaultLocale: _text(json['default_locale']) ?? 'id',
      contactEmail: _text(contact['email']),
      contactPhone: _text(contact['phone']),
      contactAddress: _text(contact['address']),
      whatsapp: _text(contact['whatsapp']),
      social: {
        for (final MapEntry(:key, :value) in social.entries)
          if (key is String && _text(value) != null) key: _text(value)!,
      },
      android: AppRelease.tryParse(app['android']),
      ios: AppRelease.tryParse(app['ios']),
    );
  }

  final String name;
  final String? tagline;
  final String? logoUrl;
  final List<String> languages;
  final String defaultLocale;
  final String? contactEmail;
  final String? contactPhone;
  final String? contactAddress;
  final String? whatsapp;

  /// Only the networks that have a link, for example `instagram`.
  final Map<String, String> social;

  /// Which versions of the app may still be used, per platform.
  final AppRelease? android;
  final AppRelease? ios;

  static String? _text(Object? value) => value is String && value.trim().isNotEmpty ? value.trim() : null;
}

/// The versions of the app for one platform.
class AppRelease {
  const AppRelease({required this.minimumVersion, this.latestVersion, this.storeUrl});

  static AppRelease? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }

    final minimum = SiteSettings._text(json['minimum_version']);
    final latest = SiteSettings._text(json['latest_version']);

    return minimum == null && latest == null
        ? null
        : AppRelease(
            minimumVersion: minimum ?? '0',
            latestVersion: latest,
            storeUrl: SiteSettings._text(json['store_url']),
          );
  }

  /// Older versions cannot be used any more.
  final String minimumVersion;

  /// Only iOS gets one; Android asks Google Play.
  final String? latestVersion;
  final String? storeUrl;
}
