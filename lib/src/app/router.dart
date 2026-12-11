import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app/settings_controller.dart';
import '../app/theme.dart';
import '../features/account/account_pages.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/view/become_master_page.dart';
import '../features/auth/view/google_phone_page.dart';
import '../features/auth/view/language_page.dart';
import '../features/auth/view/login_page.dart';
import '../features/auth/view/otp_page.dart';
import '../features/auth/view/password_setup_page.dart';
import '../features/auth/view/register_flow_page.dart';
import '../features/auth/view/reset_password_page.dart';
import '../features/catalog/catalog_page.dart';
import '../features/chat/view/chat_thread_page.dart';
import '../features/chat/view/chats_page.dart';
import '../features/companies/view/companies_page.dart';
import '../features/companies/view/company_detail_page.dart';
import '../features/favorites/view/favorites_page.dart';
import '../features/home/view/home_page.dart';
import '../features/jobs/view/add_job_page.dart';
import '../features/jobs/view/job_detail_page.dart';
import '../features/jobs/view/jobs_page.dart';
import '../features/map/map_page.dart';
import '../features/map/region_detail_page.dart';
import '../features/masters/master_model.dart';
import '../features/masters/view/edit_master_page.dart';
import '../features/masters/view/master_detail_page.dart';
import '../features/masters/view/masters_page.dart';
import '../features/mortgage/view/mortgage_page.dart';
import '../features/newbuilds/view/newbuilds_page.dart';
import '../features/newbuilds/view/room_detail_page.dart';
import '../features/news/view/news_detail_page.dart';
import '../features/news/view/news_page.dart';
import '../features/notifications/view/notifications_page.dart';
import '../features/profile/view/edit_profile_page.dart';
import '../features/profile/view/profile_page.dart';
import '../features/realestate/real_estate_model.dart';
import '../features/realestate/real_estate_repository.dart';
import '../features/realestate/view/add_listing_page.dart';
import '../features/realestate/view/real_estate_detail_page.dart';
import '../features/realestate/view/real_estate_list_page.dart';
import '../features/search/view/search_page.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/tab_reselect.dart';
import '../features/support/view/support_page.dart';
import '../features/wallet/view/referrals_page.dart';
import '../features/wallet/view/wallet_page.dart';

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
  static const masterEdit = '/master-edit';
  static const jobs = '/jobs';
  static const addJob = '/jobs/new';
  static const jobDetail = '/jobs/:id';
  static const companies = '/companies';
  static const companyDetail = '/companies/:id';
  static const news = '/news';
  static const newsDetail = '/news/:id';
  static const notifications = '/notifications';
  static const editProfile = '/profile/edit';
  static const passwordSetup = '/profile/password/setup';
  static const verifyPhone = '/profile/phone/verify';
  static const wallet = '/wallet';
  static const walletHistory = '/wallet/history';
  static const walletReferrals = '/wallet/referrals';
  static const mortgage = '/mortgage';
  static const blockedUsers = '/profile/blocked';
  static const devices = '/profile/devices';
  static const myBoosts = '/profile/boosts';
  static const myReviews = '/profile/reviews';

  static const language = '/language';
  static const login = '/login';
  static const otp = '/login/otp';
  static const resetPasswordNew = '/login/reset-password';

  static const registerFlow = '/register';
  static const becomeMaster = '/become-master';

  static String chat(int id) => '/chats/$id';
  static String estate(int id) => '/estates/$id';
  static String room(int id) => '/newbuilds/$id';
  static String project(int id) => '$newbuilds?project=$id';

  /// [price] — so'mda.
  static String mortgageFor({int? listingId, int? price}) => Uri(
    path: mortgage,
    queryParameters: {
      'listing': ?listingId?.toString(),
      if (price != null && price > 0) 'price': '$price',
    },
  ).toString();
  static String master(int id) => '/masters/$id';
  static String job(int id) => '/jobs/$id';

  /// [name] — B2B xonadonidagi kompaniya id'si B2C ro'yxatidagi id bilan
  /// mos kelmaydi (128 ↔ 4), shuning uchun nom bo'yicha ham qidiriladi.
  static String company(int id, {String? name}) =>
      (name == null || name.isEmpty)
      ? '/companies/$id'
      : '/companies/$id?name=${Uri.encodeQueryComponent(name)}';
  static String newsItem(int id) => '/news/$id';
}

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
              style: const TextStyle(
                fontSize: AppFontSize.callout,
                fontWeight: FontWeight.w600,
              ),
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

/// Ilovaning asosiy navigatori: sahifalar ustidan dialog ochish uchun
/// (masalan, MaterialApp.builder ichidagi UpdateGate).
final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    redirect: (context, state) {
      final link = webLinkToAppPath(state.uri);
      if (state.uri.path == Routes.language ||
          !ref.read(settingsProvider.notifier).needsLanguage) {
        return link;
      }
      final next = link ?? state.uri.toString();
      return next == Routes.home
          ? Routes.language
          : '${Routes.language}?next=${Uri.encodeQueryComponent(next)}';
    },
    // Noma'lum havola (masalan prohome.uz/... dan kelgan eski link) —
    // go_router'ning xom "GoException" ekrani o'rniga.
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) =>
            AppShell(state: state, child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            pageBuilder: (c, s) => const NoTransitionPage(
              child: ScrollToTopOnReselect(tab: 0, child: HomePage()),
            ),
          ),
          GoRoute(
            path: Routes.catalog,
            pageBuilder: (c, s) => const NoTransitionPage(
              child: ScrollToTopOnReselect(tab: 1, child: CatalogPage()),
            ),
          ),
          GoRoute(
            path: Routes.map,
            pageBuilder: (c, s) => const NoTransitionPage(
              child: ScrollToTopOnReselect(tab: 2, child: MapPage()),
            ),
          ),
          GoRoute(
            path: Routes.favorites,
            pageBuilder: (c, s) => const NoTransitionPage(
              child: ScrollToTopOnReselect(tab: 3, child: FavoritesPage()),
            ),
          ),
          GoRoute(
            path: Routes.profile,
            pageBuilder: (c, s) => const NoTransitionPage(
              child: ScrollToTopOnReselect(tab: 4, child: ProfilePage()),
            ),
          ),
        ],
      ),

      GoRoute(
        path: Routes.chats,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const ChatsPage(),
      ),
      GoRoute(
        path: Routes.search,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => SearchPage(initialQuery: s.uri.queryParameters['q']),
      ),
      GoRoute(
        path: Routes.estates,
        parentNavigatorKey: rootNavigatorKey,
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
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => AddListingPage(editing: s.extra as RealEstate?),
      ),
      GoRoute(
        path: Routes.estateDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return RealEstateDetailPage(id: id);
        },
      ),
      GoRoute(
        path: '/real-estates/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return RealEstateDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.newbuilds,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => NewBuildsPage(
          initialProjectId: int.tryParse(
            s.uri.queryParameters['project'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: Routes.roomDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return RoomDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.masters,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const MastersPage(),
      ),
      GoRoute(
        path: Routes.masterDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return MasterDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.masterEdit,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => s.extra is Master
            ? EditMasterPage(master: s.extra! as Master)
            : const NotFoundPage(),
      ),
      GoRoute(
        path: Routes.jobs,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final extra = s.extra;
          return JobsPage(
            initialBbox: extra is GeoBounds ? extra : null,
            onlyMine: s.uri.queryParameters['mine'] == '1',
          );
        },
      ),
      GoRoute(
        path: Routes.addJob,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const AddJobPage(),
      ),
      GoRoute(
        path: Routes.jobDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return JobDetailPage(id: id);
        },
      ),
      GoRoute(
        path: Routes.companies,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const CompaniesPage(),
      ),
      GoRoute(
        path: Routes.companyDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return CompanyDetailPage(id: id, name: s.uri.queryParameters['name']);
        },
      ),
      GoRoute(
        path: Routes.news,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const NewsPage(),
      ),
      GoRoute(
        path: Routes.newsDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return NewsDetailPage(id: id);
        },
      ),
      GoRoute(
        path: '/map/:slug',
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) =>
            RegionDetailPage(slug: s.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: Routes.notifications,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const NotificationsPage(),
      ),
      GoRoute(
        path: Routes.blockedUsers,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const BlockedUsersPage(),
      ),
      GoRoute(
        path: Routes.devices,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const DevicesPage(),
      ),
      GoRoute(
        path: Routes.myBoosts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const MyBoostsPage(),
      ),
      GoRoute(
        path: Routes.myReviews,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const MyReviewsPage(),
      ),
      GoRoute(
        path: Routes.wallet,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const WalletPage(),
      ),
      GoRoute(
        path: Routes.walletHistory,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const WalletHistoryPage(),
      ),
      GoRoute(
        path: Routes.walletReferrals,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const ReferralsPage(),
      ),
      GoRoute(
        path: Routes.mortgage,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => MortgagePage(
          listingId: int.tryParse(s.uri.queryParameters['listing'] ?? ''),
          price: int.tryParse(s.uri.queryParameters['price'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.verifyPhone,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const GooglePhonePage(),
      ),
      GoRoute(
        path: Routes.passwordSetup,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const PasswordSetupPage(),
      ),
      GoRoute(
        path: Routes.editProfile,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const EditProfilePage(),
      ),
      GoRoute(
        path: Routes.support,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => SupportPage(initialText: s.extra as String?),
      ),
      GoRoute(
        path: '/chats/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) {
          final id = int.tryParse(s.pathParameters['id'] ?? '');
          if (id == null) return const NotFoundPage();
          return ChatThreadPage(
            chatId: id,
            title: s.uri.queryParameters['title'],
          );
        },
      ),

      GoRoute(
        path: Routes.language,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (c, s) => NoTransitionPage(
          child: LanguagePage(next: s.uri.queryParameters['next']),
        ),
      ),
      GoRoute(
        path: Routes.login,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.otp,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => OtpPage(
          phone: s.uri.queryParameters['phone'] ?? '',
          mode: s.uri.queryParameters['mode'] ?? 'login',
        ),
      ),
      GoRoute(
        path: Routes.resetPasswordNew,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => ResetPasswordPage(
          phone: s.uri.queryParameters['phone'] ?? '',
          otp: s.uri.queryParameters['otp'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.registerFlow,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => RegisterFlowPage(
          referralCode: s.uri.queryParameters['ref'],
          initialPhone: s.uri.queryParameters['phone'],
          fromLogin: s.uri.queryParameters['from'] == 'login',
        ),
      ),
      GoRoute(
        path: Routes.becomeMaster,
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const BecomeMasterPage(),
      ),
    ],
  );
});

Future<bool> ensureAuth(BuildContext context, WidgetRef ref) async {
  if (ref.read(isAuthenticatedProvider)) return true;
  final ok = await context.push<bool>(Routes.login);
  return (ok ?? false) && ref.read(isAuthenticatedProvider);
}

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
