import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/user.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/image_upload.dart';
import '../../core/providers.dart';
import 'login_device.dart';

class AuthResult {
  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
    accessToken: j['accessToken']?.toString() ?? '',
    refreshToken: j['refreshToken']?.toString() ?? '',
    user: j['user'] is Map
        ? AppUser.fromJson(Map<String, dynamic>.from(j['user']))
        : null,
  );
  AuthResult({
    required this.accessToken,
    required this.refreshToken,
    this.user,
  });
  final String accessToken;
  final String refreshToken;
  final AppUser? user;
}

class PendingDeletionException implements Exception {
  PendingDeletionException(this.userId);
  final int? userId;
}

AuthResult _authResult(dynamic res) {
  final m = expectMap(res);
  if (m['pendingDeletion'] == true) {
    throw PendingDeletionException(int.tryParse('${m['userId'] ?? ''}'));
  }
  return AuthResult.fromJson(m);
}

enum OtpPurpose { register, login, resetPassword }

extension on OtpPurpose {
  String get api => switch (this) {
    OtpPurpose.register => 'REGISTER',
    OtpPurpose.login => 'LOGIN',
    OtpPurpose.resetPassword => 'RESET_PASSWORD',
  };
}

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<void> sendOtp(String phone, OtpPurpose purpose) async {
    await _api.post(
      '/auth/send-otp',
      auth: false,
      body: {'phone': phone, 'purpose': purpose.api},
    );
  }

  Future<AuthResult> loginOtp(String phone, String otp) async {
    final res = await _api.post(
      '/auth/login/otp',
      auth: false,
      body: {'phone': phone, 'otp': otp, ...await loginDeviceFields()},
    );
    return _authResult(res);
  }

  Future<AuthResult> loginPassword(String phone, String password) async {
    final res = await _api.post(
      '/auth/login/password',
      auth: false,
      body: {
        'phone': phone,
        'password': password,
        ...await loginDeviceFields(),
      },
    );
    return _authResult(res);
  }

  /// `POST /auth/google` — returns the session and whether the account was
  /// just created. Throws [ApiException] with code
  /// `GOOGLE_LINK_PASSWORD_REQUIRED` when the email belongs to an existing
  /// account: retry with [accountPassword].
  Future<(AuthResult, bool)> loginGoogle(
    String credential, {
    String? accountPassword,
  }) async {
    final res = await _api.post(
      '/auth/google',
      auth: false,
      body: {
        'credential': credential,
        if (accountPassword != null && accountPassword.isNotEmpty)
          'accountPassword': accountPassword,
      },
    );
    final m = expectMap(res);
    return (_authResult(m), m['isNewAccount'] == true);
  }

  /// `POST /auth/apple` — Sign in with Apple. Javob `/auth/google` bilan bir
  /// xil shaklda kutiladi: tokenlar + `isNewAccount`.
  Future<(AuthResult, bool)> loginApple(Map<String, dynamic> body) async {
    final res = await _api.post('/auth/apple', auth: false, body: body);
    final m = expectMap(res);
    return (_authResult(m), m['isNewAccount'] == true);
  }

  /// Parol o'rnatish yoki o'zgartirish (SMS/Telegram/Google — hamma uchun).
  /// Paroli bor foydalanuvchi [current] ni yuboradi.
  Future<void> setupPassword(
    String password,
    String confirm, {
    String? current,
  }) async {
    await _api.post(
      '/auth/password/setup',
      body: {
        'password': password,
        'confirmPassword': confirm,
        if (current != null && current.isNotEmpty) 'currentPassword': current,
      },
    );
  }

  Future<void> sendGooglePhoneOtp(String phone) async {
    await _api.post('/auth/google/phone/send', body: {'phone': phone});
  }

  Future<void> verifyGooglePhoneOtp(String phone, String otp) async {
    await _api.post(
      '/auth/google/phone/verify',
      body: {'phone': phone, 'otp': otp},
    );
  }

  Future<AuthResult> verifyTelegramOtp(String otp) async {
    final res = await _api.post(
      '/auth/telegram/verify',
      auth: false,
      body: {'otp': otp.trim()},
    );
    return _authResult(res);
  }

  Future<AuthResult> restoreAccount(String phone, String otp) async {
    final res = await _api.post(
      '/auth/restore-account',
      auth: false,
      body: {'phone': phone, 'otp': otp, ...await loginDeviceFields()},
    );
    return AuthResult.fromJson(expectMap(res));
  }

  Future<void> finalizeDelete(String phone, String otp) => _api.post(
    '/auth/finalize-delete',
    auth: false,
    body: {'phone': phone, 'otp': otp},
  );

  /// `POST /auth/verify` — ro'yxatdan o'tish kodini tekshiradi va 10 daqiqalik
  /// bir martalik `verificationToken` qaytaradi. Kod noto'g'ri bo'lsa
  /// [ApiException] (`code: OTP_INVALID`).
  Future<String> verifyRegisterOtp(String phone, String otp) async {
    final verified = await _api.post(
      '/auth/verify',
      auth: false,
      body: {'phone': phone, 'otp': otp},
    );
    final m = verified is Map ? verified : const {};
    final data = m['data'] is Map ? m['data'] as Map : m;
    final token = data['verificationToken']?.toString() ?? '';
    if (token.isEmpty) {
      throw ApiException(
        'Tasdiqlash kodi noto\'g\'ri yoki muddati o\'tgan',
        statusCode: 400,
        code: 'OTP_INVALID',
      );
    }
    return token;
  }

  Future<AuthResult> register({
    required String phone,
    required String verificationToken,
    String? firstName,
    String? lastName,
    String? password,
    int? locationId,
    String? referralCode,
  }) async {
    final res = await _api.post(
      '/auth/register',
      auth: false,
      body: {
        'phone': phone,
        'verificationToken': verificationToken,
        if (firstName != null && firstName.isNotEmpty) 'firstName': firstName,
        if (lastName != null && lastName.isNotEmpty) 'lastName': lastName,
        if (password != null && password.isNotEmpty) 'password': password,
        'locationId': ?locationId,
        if (referralCode != null && referralCode.isNotEmpty)
          'referralCode': referralCode,
        ...await loginDeviceFields(),
      },
    );
    return AuthResult.fromJson(expectMap(res));
  }

  /// `POST /auth/master/register` — multipart: tasdiqlangan telefon
  /// (`verificationToken`), usta ma'lumotlari va majburiy profil rasmi.
  /// Massivlar veb-klientdagidek JSON satr (`skillIds="[1,2]"`).
  Future<AuthResult> registerMaster({
    required String phone,
    required String verificationToken,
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
    final fields = <String, Object?>{
      'phone': phone,
      'verificationToken': verificationToken,
      'firstName': firstName,
      'lastName': lastName,
      'experience': experience,
      'skillTypeId': skillTypeId,
      'skillIds': skillIds,
      'salary': salary,
      if (bio != null && bio.isNotEmpty) 'bio': bio,
      if (referralCode != null && referralCode.isNotEmpty)
        'referralCode': referralCode,
      ...await loginDeviceFields(),
    };
    final form = FormData.fromMap({
      for (final e in fields.entries)
        if (e.value != null)
          e.key: e.value is List ? jsonEncode(e.value) : '${e.value}',
      'file': imageMultipart(photoBytes, photoName),
    });
    final res = await _api.multipart('/auth/master/register', form: form);
    return _authResult(res);
  }

  Future<void> resetPassword({
    required String phone,
    required String otp,
    required String password,
  }) async {
    await _api.post(
      '/auth/reset-password',
      auth: false,
      body: {'phone': phone, 'otp': otp, 'password': password},
    );
  }

  Future<AppUser> me() async {
    final res = await _api.get('/users/me');
    return AppUser.fromJson(expectMap(res));
  }

  Future<AppUser> updateMe(Map<String, dynamic> patch) async {
    final res = await _api.patch('/users/me', body: patch);
    return AppUser.fromJson(expectMap(res));
  }

  Future<void> uploadAvatar(List<int> bytes, String filename) async {
    await _api.multipart(
      '/users/me/avatar',
      form: FormData.fromMap({'file': imageMultipart(bytes, filename)}),
    );
  }

  Future<void> deleteAccount() async {
    await _api.delete('/users/me');
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);

String normalizePhone(String value) {
  var digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return '';
  while (digits.startsWith('998') && digits.length > 12) {
    digits = digits.substring(3);
  }
  if (digits.startsWith('998')) {
    return '+${digits.substring(0, digits.length.clamp(0, 12))}';
  }
  if (digits.startsWith('0') && digits.length <= 10) {
    return '+998${digits.substring(1)}';
  }
  if (digits.startsWith('8') && digits.length == 10) {
    return '+998${digits.substring(1)}';
  }
  if (digits.length <= 9) return '+998$digits';
  return '+${digits.substring(0, digits.length.clamp(0, 15))}';
}

bool isValidPhone(String value) =>
    value.replaceAll(RegExp(r'\D'), '').length >= 12;

String prettyPhone(String value) {
  final n = normalizePhone(value);
  final d = n.replaceAll(RegExp(r'\D'), '');
  if (!d.startsWith('998') || d.length < 12) return n;
  final l = d.substring(3);
  return '+998 ${l.substring(0, 2)} ${l.substring(2, 5)} ${l.substring(5, 7)} ${l.substring(7, 9)}';
}
