import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings_controller.dart';
import '../../common/models/user.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../favorites/favorites_controller.dart';
import '../home/recently_viewed_controller.dart';
import '../masters/master_repository.dart';
import '../notifications/push_notifications_controller.dart';
import 'auth_repository.dart';

enum AuthStatus { unknown, authenticated, guest }

class AuthState {
  const AuthState({this.status = AuthStatus.unknown, this.user});

  final AuthStatus status;
  final AppUser? user;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
  bool get isReady => status != AuthStatus.unknown;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool clearUser = false,
  }) => AuthState(
    status: status ?? this.status,
    user: clearUser ? null : (user ?? this.user),
  );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._ref) : super(const AuthState()) {
    _bootstrap();
  }

  final Ref _ref;
  static const _kUser = 'ph_user';

  SharedPreferences get _prefs => _ref.read(sharedPrefsProvider);
  AuthRepository get _repo => _ref.read(authRepositoryProvider);

  Future<void> _bootstrap() async {
    final cachedRaw = _prefs.getString(_kUser);
    String? access;
    try {
      access = await _ref.read(tokenStorageProvider).readAccess();
    } catch (_) {
      access = null;
    }

    if (access == null || access.isEmpty) {
      state = const AuthState(status: AuthStatus.guest);
      return;
    }

    if (cachedRaw != null) {
      try {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: AppUser.fromJson(
            Map<String, dynamic>.from(jsonDecode(cachedRaw) as Map),
          ),
        );
      } catch (_) {}
    }

    // Fon rejimida yangilaymiz. Tarmoq uzilganda (token bor, internet yo'q)
    // foydalanuvchini darhol mehmon qilmaymiz — bir necha marta qayta urinamiz.
    for (var attempt = 0; attempt < 4; attempt++) {
      try {
        final fresh = await _repo.me();
        await _cacheUser(fresh);
        state = AuthState(status: AuthStatus.authenticated, user: fresh);
        // Ilova qayta ochilganda ham (masalan token yangilangan bo'lsa)
        // qurilma push uchun ro'yxatdan o'tganligiga ishonch hosil qilamiz.
        unawaited(
          _ref.read(pushNotificationsControllerProvider).registerToken(),
        );
        return;
      } on ApiException catch (e) {
        final transient = e.isNetwork || e.isTimeout;
        if (!transient || attempt == 3) break;
        await Future<void>.delayed(Duration(seconds: 2 << attempt));
      } catch (_) {
        break;
      }
    }
    if (state.user == null) {
      state = const AuthState(status: AuthStatus.guest);
    }
  }

  Future<void> _cacheUser(AppUser user) async {
    await _prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<void> _applyAuth(AuthResult result) async {
    await _ref
        .read(tokenStorageProvider)
        .save(access: result.accessToken, refresh: result.refreshToken);
    AppUser? user = result.user;
    if (user == null) {
      try {
        user = await _repo.me();
      } catch (_) {
        // Profilsiz sessiya qolmasligi kerak (id yo'q placeholder bo'lib
        // qoladi). Login atomar: tokenlarni tozalab, xatoni yuqoriga beramiz.
        await _ref.read(tokenStorageProvider).clear();
        rethrow;
      }
    }
    await _cacheUser(user);
    state = AuthState(status: AuthStatus.authenticated, user: user);
    // Login oldidan mehmon sifatida saqlangan e'lonlar serverga o'tadi.
    unawaited(_ref.read(favoritesProvider.notifier).syncLocalEstatesToServer());
    // Push: shu qurilmani endi shu foydalanuvchiga bog'lab qo'yamiz.
    unawaited(_ref.read(pushNotificationsControllerProvider).registerToken());
  }

  // ── Public API ────────────────────────────────────────────────────────────

  Future<void> sendOtp(String phone, OtpPurpose purpose) =>
      _repo.sendOtp(phone, purpose);

  Future<void> loginWithOtp(String phone, String otp) async {
    final r = await _repo.loginOtp(phone, otp);
    await _applyAuth(r);
  }

  Future<void> loginWithPassword(String phone, String password) async {
    final r = await _repo.loginPassword(phone, password);
    await _applyAuth(r);
  }

  Future<void> restoreAccount(String phone, String otp) async {
    final r = await _repo.restoreAccount(phone, otp);
    await _applyAuth(r);
  }

  Future<void> finalizeDelete(String phone, String otp) =>
      _repo.finalizeDelete(phone, otp);

  /// Telegram bot orqali tezkor kirish
  Future<void> loginWithTelegram(String otp) async {
    final r = await _repo.verifyTelegramOtp(otp);
    await _applyAuth(r);
  }

  /// Parolni tiklaydi (OTP bilan) va yangi parol bilan avtomatik login qiladi.
  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
  }) async {
    await _repo.resetPassword(phone: phone, otp: otp, password: password);
    await loginWithPassword(phone, password);
  }

  Future<void> register({
    required String phone,
    required String otp,
    String? firstName,
    String? lastName,
    String? password,
    int? locationId,
    String? referralCode,
  }) async {
    final r = await _repo.register(
      phone: phone,
      otp: otp,
      firstName: firstName,
      lastName: lastName,
      password: password,
      locationId: locationId,
      referralCode: referralCode,
    );
    await _applyAuth(r);
  }

  Future<void> registerAsMaster({
    required String phone,
    required String otp,
    required String firstName,
    required String lastName,
    required int experience,
    required int skillTypeId,
    required List<int> skillIds,
    num? salary,
    String? bio,
    String? referralCode,
  }) async {
    final r = await _repo.registerMaster(
      phone: phone,
      otp: otp,
      firstName: firstName,
      lastName: lastName,
      experience: experience,
      skillTypeId: skillTypeId,
      skillIds: skillIds,
      bio: bio,
      referralCode: referralCode,
    );
    await _applyAuth(r);
    // Narx (salary) shu endpointda qabul qilinmaydi — alohida, best-effort.
    if (salary != null) {
      await _ref.read(masterRepositoryProvider).patchMe(salary: salary);
    }
  }

  /// Login qilgan foydalanuvchi o'zini usta qilib qo'shadi (`POST /masters/me/register`),
  /// so'ng profil (`role`, `masterId`) yangilanadi.
  Future<void> becomeMasterFromAccount({
    required int experience,
    required List<int> skillIds,
    num? salary,
    String? bio,
  }) async {
    await _ref
        .read(masterRepositoryProvider)
        .registerMe(
          experience: experience,
          skillIds: skillIds,
          salary: salary,
          bio: bio,
        );
    await refreshMe();
  }

  Future<void> refreshMe() async {
    if (!state.isAuthenticated) return;
    try {
      final fresh = await _repo.me();
      await _cacheUser(fresh);
      state = state.copyWith(user: fresh);
    } catch (_) {}
  }

  Future<void> updateProfile(Map<String, dynamic> patch) async {
    final updated = await _repo.updateMe(patch);
    await _cacheUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    await logout();
  }

  Future<void> logout() async {
    // Token hali login bo'lgan holatda o'chirilishi kerak — endpoint
    // auth talab qiladi, shuning uchun tokenStorage tozalanishidan OLDIN.
    final access = await _ref.read(tokenStorageProvider).readAccess();
    if (access != null && access.isNotEmpty) {
      await _ref.read(pushNotificationsControllerProvider).unregisterToken();
    }
    await _ref.read(tokenStorageProvider).clear();
    await _prefs.remove(_kUser);
    await _prefs.remove('ph_favorites');
    await _prefs.remove('recent_searches_list');
    await _prefs.remove('recent_viewed_estates');
    await _prefs.remove('recent_viewed_masters');
    // Prefs tozalangani bilan xotiradagi provider holati o'zi tozalanmaydi —
    // keyingi foydalanuvchi oldingisining sevimli/ko'rilganlarini ko'rib
    // qolmasligi uchun shu seansda yangidan yuklanishini majburlaymiz.
    _ref.invalidate(favoritesProvider);
    _ref.invalidate(recentlyViewedProvider);
    state = const AuthState(status: AuthStatus.guest);
  }

  bool _expiring = false;

  /// Bir vaqtda bir nechta 401 kelsa ham logout bir marta bajariladi.
  Future<void> handleSessionExpired() async {
    if (_expiring || state.status != AuthStatus.authenticated) return;
    _expiring = true;
    try {
      await logout();
    } finally {
      _expiring = false;
    }
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);

final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authControllerProvider).user,
);

final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authControllerProvider).isAuthenticated,
);
