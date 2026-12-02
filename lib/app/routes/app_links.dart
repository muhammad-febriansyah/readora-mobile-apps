import 'app_pages.dart';

/// Paths for pages that need a parameter, for example
/// `Get.toNamed(AppLinks.bookDetail(book.slug))`. Kept apart from
/// `app_routes.dart` because get_cli rewrites that file.
abstract final class AppLinks {
  static String bookDetail(String slug) => _fill(Routes.BOOK_DETAIL, {'slug': slug});

  static String author(String slug) => _fill(Routes.AUTHOR, {'slug': slug});

  static String deepDive(String slug) => _fill(Routes.DEEP_DIVE, {'slug': slug});

  static String blogDetail(String slug) => _fill(Routes.BLOG_DETAIL, {'slug': slug});

  static String staticPage(String slug) => _fill(Routes.STATIC_PAGE, {'slug': slug});

  static String reader({required String slug, required int summaryId}) =>
      _fill(Routes.READER, {'slug': slug, 'summaryId': summaryId});

  static String audioPlayer({required String slug, required int summaryId}) =>
      _fill(Routes.AUDIO_PLAYER, {'slug': slug, 'summaryId': summaryId});

  static String paymentStatus(int id) => _fill(Routes.PAYMENT_STATUS, {'id': id});

  static String checkout(String plan) => _fill(Routes.CHECKOUT, {'plan': plan});

  static String playlistDetail(int id) => _fill(Routes.PLAYLIST_DETAIL, {'id': id});

  static String readingPlanDetail(int id) => _fill(Routes.READING_PLAN_DETAIL, {'id': id});

  static String _fill(String route, Map<String, Object> parameters) {
    var path = route;

    for (final MapEntry(:key, :value) in parameters.entries) {
      path = path.replaceFirst(':$key', Uri.encodeComponent('$value'));
    }

    return path;
  }
}
