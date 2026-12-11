import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings_controller.dart';
import '../../common/models/user.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import '../../core/utils/error_reporter.dart';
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
      } catch (e, st) {
        reportError(e, st, 'auth.restoreCachedUser');
      }
    }

    var offline = false;
    for (var attempt = 0; attempt < 4; attempt++) {
      try {
        final fresh = await _repo.me();
        await _cacheUser(fresh);
        state = AuthState(status: AuthStatus.authenticated, user: fresh);
        unawaited(
          _ref.read(pushNotificationsControllerProvider).registerToken(),
        );
        return;
      } on ApiException catch (e) {
        final transient = e.isNetwork || e.isTimeout;
        offline = transient;
        if (!transient || attempt == 3) break;
        await Future<void>.delayed(Duration(seconds: 2 << attempt));
      } catch (_) {
        break;
      }
    }
    if (state.user == null) {
      state = const AuthState(status: AuthStatus.guest);
      // Token bor, faqat tarmoq yo'q edi — fonda qayta urinamiz, aks holda
      // foydalanuvchi ilova qayta ochilguncha "Mehmon" bo'lib qolardi.
      if (offline) _scheduleOfflineRestore(access);
    }
  }

  Timer? _restoreTimer;

  void _scheduleOfflineRestore(String token, [int attempt = 0]) {
    _restoreTimer?.cancel();
    if (attempt >= 20) return;
    _restoreTimer = Timer(const Duration(seconds: 20), () async {
      // Bu orada foydalanuvchi kirgan/chiqqan bo'lsa — to'xtaymiz.
      if (state.status != AuthStatus.guest) return;
      final current = await _ref.read(tokenStorageProvider).readAccess();
      if (current != token) return;
      try {
        final fresh = await _repo.me();
        if (state.status != AuthStatus.guest) return;
        await _cacheUser(fresh);
        state = AuthState(status: AuthStatus.authenticated, user: fresh);
        unawaited(
          _ref.read(pushNotificationsControllerProvider).registerToken(),
        );
      } on ApiException catch (e) {
        if (e.isNetwork || e.isTimeout) {
          _scheduleOfflineRestore(token, attempt + 1);
        }
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _restoreTimer?.cancel();
    super.dispose();
  }

  Future<void> _cacheUser(AppUser user) async {
    await _prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  Future<void> _applyAuth(AuthResult result) async {
    _restoreTimer?.cancel();
    await _ref
        .read(tokenStorageProvider)
        .save(access: result.accessToken, refresh: result.refreshToken);
    // Login javobidagi `user` da `master` yo'q — masterId bo'sh qolib, o'z
    // usta profiliga "Yozish" chiqardi, chatlarda o'z ismi ko'rinardi.
    // Shuning uchun to'liq profil har doim /users/me dan olinadi.
    AppUser? user;
    try {
      user = await _repo.me();
    } catch (_) {
      user = result.user;
      if (user == null) {
        await _ref.read(tokenStorageProvider).clear();
        rethrow;
      }
    }
    await _cacheUser(user);
    state = AuthState(status: AuthStatus.authenticated, user: user);
    final favs = _ref.read(favoritesProvider.notifier);
    unawaited(favs.syncLocalToServer().then((_) => favs.pullFromServer()));
    unawaited(_ref.read(recentlyViewedProvider.notifier).pullFromServer());
    unawaited(_ref.read(pushNotificationsControllerProvider).registerToken());
  }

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

  /// Returns `true` when Google created a brand-new account.
  Future<bool> loginWithGoogle(
    String credential, {
    String? accountPassword,
  }) async {
    final (r, isNew) = await _repo.loginGoogle(
      credential,
      accountPassword: accountPassword,
    );
    await _applyAuth(r);
    return isNew;
  }

  /// Returns `true` when Apple created a brand-new account.
  Future<bool> loginWithApple(Map<String, dynamic> credential) async {
    final (r, isNew) = await _repo.loginApple(credential);
    await _applyAuth(r);
    return isNew;
  }

  Future<void> setupPassword(
    String password,
    String confirm, {
    String? current,
  }) async {
    await _repo.setupPassword(password, confirm, current: current);
    await refreshMe();
  }

  Future<void> verifyGooglePhone(String phone, String otp) async {
    await _repo.verifyGooglePhoneOtp(phone, otp);
    await refreshMe();
  }

  Future<void> loginWithTelegram(String otp) async {
    final r = await _repo.verifyTelegramOtp(otp);
    await _applyAuth(r);
  }

  /// Parolni tiklaydi va yangi parol bilan kirishga urinadi. Tiklash
  /// muvaffaqiyatli, lekin kirish o'xshamasa `false` (parol baribir
  /// o'zgargan — foydalanuvchi qo'lda kiradi).
  Future<bool> resetPassword({
    required String phone,
    required String otp,
    required String password,
  }) async {
    await _repo.resetPassword(phone: phone, otp: otp, password: password);
    try {
      await loginWithPassword(phone, password);
      return true;
    } catch (e, st) {
      reportError(e, st, 'auth.loginAfterReset');
      return false;
    }
  }

  /// Ro'yxatdan o'tish kodini tekshiradi → `verificationToken` (10 daqiqa).
  Future<String> verifyRegisterOtp(String phone, String otp) =>
      _repo.verifyRegisterOtp(phone, otp);

  Future<void> register({
    required String phone,
    required String verificationToken,
    String? firstName,
    String? lastName,
    String? password,
    int? locationId,
    String? referralCode,
  }) async {
    final r = await _repo.register(
      phone: phone,
      verificationToken: verificationToken,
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
    required List<int> photoBytes,
    required String photoName,
    num? salary,
    String? bio,
    String? referralCode,
  }) async {
    final token = await _repo.verifyRegisterOtp(phone, otp);
    final r = await _repo.registerMaster(
      phone: phone,
      verificationToken: token,
      firstName: firstName,
      lastName: lastName,
      experience: experience,
      skillTypeId: skillTypeId,
      skillIds: skillIds,
      photoBytes: photoBytes,
      photoName: photoName,
      salary: salary,
      bio: bio,
      referralCode: referralCode,
    );
    await _applyAuth(r);
  }

  Future<void> becomeMasterFromAccount({
    required int experience,
    required List<int> skillIds,
    required List<int> photoBytes,
    required String photoName,
    num? salary,
    String? bio,
  }) async {
    await _ref
        .read(masterRepositoryProvider)
        .registerMe(
          photoBytes: photoBytes,
          photoName: photoName,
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
    } catch (e, st) {
      reportError(e, st, 'auth.refreshMe');
    }
  }

  Future<void> updateProfile(Map<String, dynamic> patch) async {
    final updated = await _repo.updateMe(patch);
    await _cacheUser(updated);
    state = state.copyWith(user: updated);
  }

  Future<void> uploadAvatar(List<int> bytes, String filename) async {
    await _repo.uploadAvatar(bytes, filename);
    await refreshMe();
  }

  Future<void> deleteAccount() async {
    await _repo.deleteAccount();
    await logout();
  }

  Future<void> logout() async {
    _restoreTimer?.cancel();
    final access = await _ref.read(tokenStorageProvider).readAccess();
    if (access != null && access.isNotEmpty) {
      await _ref.read(pushNotificationsControllerProvider).unregisterToken();
    }
    await _ref.read(tokenStorageProvider).clear();
    await _prefs.remove(_kUser);
    await _prefs.remove('ph_favorites');
    await _prefs.remove('recent_searches_list');
    // Ko'rish tarixi hisobga tegishli — keyingi foydalanuvchiga qolmasin.
    await _prefs.remove(RecentlyViewedController.storageKey);
    _ref.invalidate(favoritesProvider);
    _ref.invalidate(recentlyViewedProvider);
    state = const AuthState(status: AuthStatus.guest);
  }

  bool _expiring = false;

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
  AuthController.new,
);

final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authControllerProvider).user,
);

final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authControllerProvider).isAuthenticated,
);
