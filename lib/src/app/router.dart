import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/account/account_pages.dart';
import '../features/auth/auth_controller.dart';
import '../app/settings_controller.dart';
import '../app/theme.dart';
import '../features/auth/view/become_master_page.dart';
import '../features/auth/view/login_page.dart';
import '../features/auth/view/otp_page.dart';
import '../features/auth/view/register_flow_page.dart';
import '../features/auth/view/register_page.dart';
import '../features/auth/view/reset_password_page.dart';
import '../features/chat/view/chat_thread_page.dart';
import '../features/chat/view/chats_page.dart';
import '../features/support/view/support_page.dart';
import '../features/companies/view/company_detail_page.dart';
import '../features/companies/view/companies_page.dart';
import '../features/favorites/view/favorites_page.dart';
import '../features/home/view/home_page.dart';
import '../features/jobs/view/job_detail_page.dart';
import '../features/jobs/view/jobs_page.dart';
import '../features/map/map_page.dart';
import '../features/map/region_detail_page.dart';
import '../features/newbuilds/view/newbuilds_page.dart';
import '../features/newbuilds/view/room_detail_page.dart';
import '../features/news/view/news_detail_page.dart';
import '../features/news/view/news_page.dart';
import '../features/notifications/view/notifications_page.dart';
import '../features/masters/view/master_detail_page.dart';
import '../features/masters/view/masters_page.dart';
import '../features/profile/view/edit_profile_page.dart';
import '../features/profile/view/profile_page.dart';
import '../features/realestate/real_estate_repository.dart';
import '../features/realestate/view/add_listing_page.dart';
import '../features/realestate/view/real_estate_detail_page.dart';
import '../features/realestate/view/real_estate_list_page.dart';
import '../features/search/view/search_page.dart';
import '../features/shell/app_shell.dart';
import '../features/wallet/view/wallet_page.dart';
import '../features/catalog/catalog_page.dart';

class Routes {
  static const home = '/';
  static const catalog = '/catalog';
  static const map = '/map';
  static const favorites = '/favorites';
  static const chats = '/chats';
  static const support = '/support';
  static const profile = '/profile';
  static const search = '/search';

  static const estates = '/estates';
  static const estateDetail = '/estates/:id';
  static const addListing = '/estates/new';
  static const newbuilds = '/newbuilds';
  static const roomDetail = '/newbuilds/:id';
  static const masters = '/masters';
  static const masterDetail = '/masters/:id';
  static const jobs = '/jobs';
  static const jobDetail = '/jobs/:id';
  static const companies = '/companies';
  static const companyDetail = '/companies/:id';
  static const news = '/news';
  static const newsDetail = '/news/:id';
  static const notifications = '/notifications';
  static const editProfile = '/profile/edit';
  static const wallet = '/wallet';
  static const walletHistory = '/wallet/history';
  static const blockedUsers = '/profile/blocked';
  static const devices = '/profile/devices';
  static const myBoosts = '/profile/boosts';
  static const myReviews = '/profile/reviews';

  static const login = '/login';
  static const otp = '/login/otp';
  static const register = '/login/register';
  static const resetPasswordNew = '/login/reset-password';

  /// Yangi, 4 bosqichli (telefon → kod → ma'lumot → xavfsizlik) ro'yxatdan
  /// o'tish sahifasi — [RegisterFlowPage].
  static const registerFlow = '/register';
  static const becomeMaster = '/become-master';

  static String chat(int id) => '/chats/$id';
  static String estate(int id) => '/estates/$id';
  static String room(int id) => '/newbuilds/$id';
  static String master(int id) => '/masters/$id';
  static String job(int id) => '/jobs/$id';
  static String company(int id) => '/companies/$id';
  static String newsItem(int id) => '/news/$id';
}

/// `id` noto'g'ri yoki yo'q bo'lganida ko'rsatiladigan 404 sahifasi.
class NotFoundPage extends ConsumerWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s('common.not_found'))),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.exclamationmark_triangle,
              size: 56,
              color: CupertinoColors.systemGrey,
            ),
            const SizedBox(height: 16),
            Text(
              s('common.not_found'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            CupertinoButton(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              onPressed: () => context.go(Routes.home),
              child: Text(
                s('nav.home'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.home,
    debugLogDiagnostics: false,
    // Telegram va boshqa joyda ulashilgan https://prohome.uz/... havola
    // (App Links) ilovada ochilganda — sayt yo'lini ilova yo'liga o'giramiz.
    redirect: (context, state) => webLinkToAppPath(state.uri),
    routes: [
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) =>
            AppShell(state: state, child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            pageBuilder: (c, s) => const NoTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: Routes.catalog,
            pageBuilder: (c, s) => const NoTransitionPage(child: CatalogPage()),
          ),
          GoRoute(
            path: Routes.map,
            pageBuilder: (c, s) => const NoTransitionPage(child: MapPage()),
          ),
          GoRoute(
            path: Routes.favorites,
            pageBuilder: (c, s) =>
                const NoTransitionPage(child: FavoritesPage()),
          ),
          GoRoute(
            path: Routes.chats,
            pageBuilder: (c, s) => const NoTransitionPage(child: ChatsPage()),
          ),
          GoRoute(
            path: Routes.profile,
            pageBuilder: (c, s) => const NoTransitionPage(child: ProfilePage()),
          ),
        ],
      ),

      // Full-screen (shell tashqarisidagi) sahifalar
      GoRoute(
        path: Routes.search,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => SearchPage(initialQuery: s.uri.queryParameters['q']),
      ),
      GoRoute(
        path: Routes.estates,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final extra = s.extra;
          return RealEstateListPage(
            initialSearch: s.uri.queryParameters['q'],
            initialPropertyType: s.uri.queryParameters['propertyType'],
            initialDealType: s.uri.queryParameters['dealType'],
            initialFilter: extra is RealEstateFilter ? extra : null,
            openFilterOnStart: s.uri.queryParameters['openFilter'] == '1',
            onlyMine: s.uri.queryParameters['mine'] == '1',
          );
        },
      ),
      GoRoute(
        path: Routes.addListing,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const AddListingPage(),
      ),
      GoRoute(
        path: Routes.estateDetail,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return RealEstateDetailPage(id: id);
        },
      ),
      // Veb-saytdagi (prohome.uz) yo'l bilan mos — ulashilgan havola orqali
      // (App Links) ilova ochilganda ham ishlashi uchun.
      GoRoute(
        path: '/real-estates/:id',
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return RealEstateDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.newbuilds,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const NewBuildsPage(),
      ),
      GoRoute(
        path: Routes.roomDetail,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return RoomDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.masters,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const MastersPage(),
      ),
      GoRoute(
        path: Routes.masterDetail,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return MasterDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.jobs,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final extra = s.extra;
          return JobsPage(initialBbox: extra is GeoBounds ? extra : null);
        },
      ),
      GoRoute(
        path: Routes.jobDetail,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return JobDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.companies,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const CompaniesPage(),
      ),
      GoRoute(
        path: Routes.companyDetail,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return CompanyDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.news,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const NewsPage(),
      ),
      GoRoute(
        path: Routes.newsDetail,
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return NewsDetailPage(id: id);
        },
      ),
      GoRoute(
        path: '/map/:slug',
        parentNavigatorKey: _rootKey,
        builder: (c, s) =>
            RegionDetailPage(slug: s.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: Routes.notifications,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const NotificationsPage(),
      ),
      GoRoute(
        path: Routes.blockedUsers,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: Routes.devices,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const DevicesPage(),
      ),
      GoRoute(
        path: Routes.myBoosts,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const MyBoostsPage(),
      ),
      GoRoute(
        path: Routes.myReviews,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const MyReviewsPage(),
      ),
      GoRoute(
        path: Routes.wallet,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const WalletPage(),
      ),
      GoRoute(
        path: Routes.walletHistory,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const WalletHistoryPage(),
      ),
      GoRoute(
        path: Routes.editProfile,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const EditProfilePage(),
      ),
      GoRoute(
        path: Routes.support,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const SupportPage(),
      ),
      GoRoute(
        path: '/chats/:id',
        parentNavigatorKey: _rootKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return ChatThreadPage(
            chatId: id,
            title: s.uri.queryParameters['title'],
          );
        },
      ),

      // Auth
      GoRoute(
        path: Routes.login,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.otp,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => OtpPage(
          phone: s.uri.queryParameters['phone'] ?? '',
          mode: s.uri.queryParameters['mode'] ?? 'login',
        ),
      ),
      GoRoute(
        path: Routes.register,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => RegisterPage(
          phone: s.uri.queryParameters['phone'] ?? '',
          otp: s.uri.queryParameters['otp'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.resetPasswordNew,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => ResetPasswordPage(
          phone: s.uri.queryParameters['phone'] ?? '',
          otp: s.uri.queryParameters['otp'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.registerFlow,
        parentNavigatorKey: _rootKey,
        // `?ref=KOD` — do'stining taklif havolasidan kelganda kod tayyor turadi.
        builder: (c, s) =>
            RegisterFlowPage(referralCode: s.uri.queryParameters['ref']),
      ),
      GoRoute(
        path: Routes.becomeMaster,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const BecomeMasterPage(),
      ),
    ],
  );
});

/// Login talab qilinadigan amallarda chaqiriladi.
Future<bool> ensureAuth(BuildContext context, WidgetRef ref) async {
  if (ref.read(isAuthenticatedProvider)) return true;
  // Asosiy sahifa — ro'yxatdan o'tish; u yerdan "Kirish"ga o'tish mumkin.
  final ok = await context.push<bool>(Routes.registerFlow);
  return ok == true && ref.read(isAuthenticatedProvider);
}

/// Sayt (prohome.uz) yo'llari ilovadagidan farq qiladi. Faqat farqlilari
/// o'giriladi; `/masters/:id`, `/jobs/:id`, `/companies/:id`, `/register`
/// ikkalasida bir xil. `null` — o'zgartirish shart emas.
String? webLinkToAppPath(Uri uri) {
  final seg = uri.pathSegments;
  if (seg.isEmpty) return null;
  final id = seg.length > 1 ? int.tryParse(seg[1]) : null;
  switch (seg.first) {
    case 'real-estates':
      return id != null ? Routes.estate(id) : Routes.estates;
    case 'rooms':
      return id != null ? Routes.room(id) : Routes.newbuilds;
    case 'blog':
      return id != null ? Routes.newsItem(id) : Routes.news;
  }
  return null;
}
