import 'package:get/get.dart';

import '../modules/affiliate/bindings/affiliate_binding.dart';
import '../modules/affiliate/views/affiliate_view.dart';
import '../modules/ai_tokens/bindings/ai_tokens_binding.dart';
import '../modules/ai_tokens/views/ai_tokens_view.dart';
import '../modules/assistant/bindings/assistant_binding.dart';
import '../modules/assistant/views/assistant_view.dart';
import '../modules/assistant_chat/bindings/assistant_chat_binding.dart';
import '../modules/assistant_chat/views/assistant_chat_view.dart';
import '../modules/audio_player/bindings/audio_player_binding.dart';
import '../modules/audio_player/views/audio_player_view.dart';
import '../modules/author/bindings/author_binding.dart';
import '../modules/author/views/author_view.dart';
import '../modules/blocked_users/bindings/blocked_users_binding.dart';
import '../modules/blocked_users/views/blocked_users_view.dart';
import '../modules/blog/bindings/blog_binding.dart';
import '../modules/blog/views/blog_view.dart';
import '../modules/blog_detail/bindings/blog_detail_binding.dart';
import '../modules/blog_detail/views/blog_detail_view.dart';
import '../modules/book_detail/bindings/book_detail_binding.dart';
import '../modules/book_detail/views/book_detail_view.dart';
import '../modules/book_list/bindings/book_list_binding.dart';
import '../modules/book_list/views/book_list_view.dart';
import '../modules/change_password/bindings/change_password_binding.dart';
import '../modules/change_password/views/change_password_view.dart';
import '../modules/checkout/bindings/checkout_binding.dart';
import '../modules/checkout/views/checkout_view.dart';
import '../modules/deep_dive/bindings/deep_dive_binding.dart';
import '../modules/deep_dive/views/deep_dive_view.dart';
import '../modules/delete_account/bindings/delete_account_binding.dart';
import '../modules/delete_account/views/delete_account_view.dart';
import '../modules/edit_profile/bindings/edit_profile_binding.dart';
import '../modules/edit_profile/views/edit_profile_view.dart';
import '../modules/explore/bindings/explore_binding.dart';
import '../modules/explore/views/explore_view.dart';
import '../modules/faq/bindings/faq_binding.dart';
import '../modules/faq/views/faq_view.dart';
import '../modules/flashcard_review/bindings/flashcard_review_binding.dart';
import '../modules/flashcard_review/views/flashcard_review_view.dart';
import '../modules/force_update/bindings/force_update_binding.dart';
import '../modules/force_update/views/force_update_view.dart';
import '../modules/forgot_password/bindings/forgot_password_binding.dart';
import '../modules/forgot_password/views/forgot_password_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/interests/bindings/interests_binding.dart';
import '../modules/interests/views/interests_view.dart';
import '../modules/leaderboard/bindings/leaderboard_binding.dart';
import '../modules/leaderboard/views/leaderboard_view.dart';
import '../modules/library/bindings/library_binding.dart';
import '../modules/library/views/library_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/main/bindings/main_binding.dart';
import '../modules/main/views/main_view.dart';
import '../modules/notifications/bindings/notifications_binding.dart';
import '../modules/notifications/views/notifications_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/orders/bindings/orders_binding.dart';
import '../modules/orders/views/orders_view.dart';
import '../modules/payment_status/bindings/payment_status_binding.dart';
import '../modules/payment_status/views/payment_status_view.dart';
import '../modules/plans/bindings/plans_binding.dart';
import '../modules/plans/views/plans_view.dart';
import '../modules/playlist_detail/bindings/playlist_detail_binding.dart';
import '../modules/playlist_detail/views/playlist_detail_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/reader/bindings/reader_binding.dart';
import '../modules/reader/views/reader_view.dart';
import '../modules/reading_plan_detail/bindings/reading_plan_detail_binding.dart';
import '../modules/reading_plan_detail/views/reading_plan_detail_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/search/bindings/search_binding.dart';
import '../modules/search/views/search_view.dart';
import '../modules/seats/bindings/seats_binding.dart';
import '../modules/seats/views/seats_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/static_page/bindings/static_page_binding.dart';
import '../modules/static_page/views/static_page_view.dart';
import '../modules/streak/bindings/streak_binding.dart';
import '../modules/streak/views/streak_view.dart';
import '../modules/two_factor/bindings/two_factor_binding.dart';
import '../modules/two_factor/views/two_factor_view.dart';
import '../modules/verify_email/bindings/verify_email_binding.dart';
import '../modules/verify_email/views/verify_email_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.MAIN;

  static final routes = [
    GetPage(name: _Paths.HOME, page: () => const HomeView(), binding: HomeBinding()),
    GetPage(name: _Paths.SPLASH, page: () => const SplashView(), binding: SplashBinding()),
    GetPage(name: _Paths.ONBOARDING, page: () => const OnboardingView(), binding: OnboardingBinding()),
    GetPage(name: _Paths.FORCE_UPDATE, page: () => const ForceUpdateView(), binding: ForceUpdateBinding()),
    GetPage(name: _Paths.LOGIN, page: () => const LoginView(), binding: LoginBinding()),
    GetPage(name: _Paths.REGISTER, page: () => const RegisterView(), binding: RegisterBinding()),
    GetPage(name: _Paths.TWO_FACTOR, page: () => const TwoFactorView(), binding: TwoFactorBinding()),
    GetPage(name: _Paths.FORGOT_PASSWORD, page: () => const ForgotPasswordView(), binding: ForgotPasswordBinding()),
    GetPage(name: _Paths.VERIFY_EMAIL, page: () => const VerifyEmailView(), binding: VerifyEmailBinding()),
    GetPage(name: _Paths.MAIN, page: () => const MainView(), binding: MainBinding()),
    GetPage(name: _Paths.EXPLORE, page: () => const ExploreView(), binding: ExploreBinding()),
    GetPage(name: _Paths.LIBRARY, page: () => const LibraryView(), binding: LibraryBinding()),
    GetPage(name: _Paths.PROFILE, page: () => const ProfileView(), binding: ProfileBinding()),
    GetPage(name: _Paths.SEARCH, page: () => const SearchView(), binding: SearchBinding()),
    GetPage(name: _Paths.BOOK_LIST, page: () => const BookListView(), binding: BookListBinding()),
    GetPage(name: _Paths.BOOK_DETAIL, page: () => const BookDetailView(), binding: BookDetailBinding()),
    GetPage(name: _Paths.AUTHOR, page: () => const AuthorView(), binding: AuthorBinding()),
    GetPage(name: _Paths.READER, page: () => const ReaderView(), binding: ReaderBinding()),
    GetPage(name: _Paths.AUDIO_PLAYER, page: () => const AudioPlayerView(), binding: AudioPlayerBinding()),
    GetPage(name: _Paths.EDIT_PROFILE, page: () => const EditProfileView(), binding: EditProfileBinding()),
    GetPage(name: _Paths.CHANGE_PASSWORD, page: () => const ChangePasswordView(), binding: ChangePasswordBinding()),
    GetPage(name: _Paths.DELETE_ACCOUNT, page: () => const DeleteAccountView(), binding: DeleteAccountBinding()),
    GetPage(name: _Paths.NOTIFICATIONS, page: () => const NotificationsView(), binding: NotificationsBinding()),
    GetPage(name: _Paths.FAQ, page: () => const FaqView(), binding: FaqBinding()),
    GetPage(name: _Paths.STATIC_PAGE, page: () => const StaticPageView(), binding: StaticPageBinding()),
    GetPage(name: _Paths.ASSISTANT, page: () => const AssistantView(), binding: AssistantBinding()),
    GetPage(name: _Paths.ASSISTANT_CHAT, page: () => const AssistantChatView(), binding: AssistantChatBinding()),
    GetPage(name: _Paths.PLAYLIST_DETAIL, page: () => const PlaylistDetailView(), binding: PlaylistDetailBinding()),
    GetPage(
      name: _Paths.READING_PLAN_DETAIL,
      page: () => const ReadingPlanDetailView(),
      binding: ReadingPlanDetailBinding(),
    ),
    GetPage(name: _Paths.FLASHCARD_REVIEW, page: () => const FlashcardReviewView(), binding: FlashcardReviewBinding()),
    GetPage(name: _Paths.STREAK, page: () => const StreakView(), binding: StreakBinding()),
    GetPage(name: _Paths.LEADERBOARD, page: () => const LeaderboardView(), binding: LeaderboardBinding()),
    GetPage(name: _Paths.DEEP_DIVE, page: () => const DeepDiveView(), binding: DeepDiveBinding()),
    GetPage(name: _Paths.BLOCKED_USERS, page: () => const BlockedUsersView(), binding: BlockedUsersBinding()),
    GetPage(name: _Paths.BLOG, page: () => const BlogView(), binding: BlogBinding()),
    GetPage(name: _Paths.BLOG_DETAIL, page: () => const BlogDetailView(), binding: BlogDetailBinding()),
    GetPage(name: _Paths.PLANS, page: () => const PlansView(), binding: PlansBinding()),
    GetPage(name: _Paths.CHECKOUT, page: () => const CheckoutView(), binding: CheckoutBinding()),
    GetPage(name: _Paths.PAYMENT_STATUS, page: () => const PaymentStatusView(), binding: PaymentStatusBinding()),
    GetPage(name: _Paths.ORDERS, page: () => const OrdersView(), binding: OrdersBinding()),
    GetPage(name: _Paths.SEATS, page: () => const SeatsView(), binding: SeatsBinding()),
    GetPage(name: _Paths.AFFILIATE, page: () => const AffiliateView(), binding: AffiliateBinding()),
    GetPage(name: _Paths.INTERESTS, page: () => const InterestsView(), binding: InterestsBinding()),
    GetPage(name: _Paths.AI_TOKENS, page: () => const AiTokensView(), binding: AiTokensBinding()),
  ];
}
