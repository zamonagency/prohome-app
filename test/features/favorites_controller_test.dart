import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prohome_b2c/src/app/settings_controller.dart';
import 'package:prohome_b2c/src/features/favorites/favorites_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
  });

  tearDown(() => container.dispose());

  test('mehmon: toggle lokal qo‘shadi va olib tashlaydi', () async {
    final notifier = container.read(favoritesProvider.notifier);

    expect(await notifier.toggle(FavKind.estate, 42), isTrue);
    expect(notifier.contains(FavKind.estate, 42), isTrue);

    expect(await notifier.toggle(FavKind.estate, 42), isFalse);
    expect(notifier.contains(FavKind.estate, 42), isFalse);
  });

  test('tur aralashmaydi (estate:5 != job:5)', () async {
    final notifier = container.read(favoritesProvider.notifier);
    await notifier.toggle(FavKind.estate, 5);

    expect(notifier.contains(FavKind.estate, 5), isTrue);
    expect(notifier.contains(FavKind.job, 5), isFalse);
    expect(notifier.contains(FavKind.master, 5), isFalse);
  });

  test('holat qayta yuklanganda (restart) tiklanadi', () async {
    await container.read(favoritesProvider.notifier).toggle(FavKind.master, 7);

    final prefs = await SharedPreferences.getInstance();
    final reloaded = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(reloaded.dispose);

    expect(
      reloaded.read(favoritesProvider.notifier).contains(FavKind.master, 7),
      isTrue,
    );
  });

  test('FavKind.likePath har tur uchun to‘g‘ri endpoint', () {
    expect(FavKind.estate.likePath, '/real-estates');
    expect(FavKind.master.likePath, '/masters');
    expect(FavKind.job.likePath, '/jobs');
  });

  test('serverdagi /favorites javobi kalitlarga aylanadi', () {
    final keys = parseServerFavorites({
      'realEstates': [
        {'id': 1397},
        {'id': 32},
      ],
      'masters': [
        {'id': 21},
      ],
      'jobs': [
        {'id': 3},
      ],
    });
    expect(keys, {'estate:1397', 'estate:32', 'master:21', 'job:3'});
    expect(parseServerFavorites(null), isEmpty);
    expect(parseServerFavorites({'realEstates': 'x'}), isEmpty);
  });
}
