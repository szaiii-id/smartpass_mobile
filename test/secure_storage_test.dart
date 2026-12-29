import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smartpass_mobile/app/core/storage/secure_storage.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  test(
    'clear menghapus kunci sesi saja, bukan seluruh secure storage',
    () async {
      final storage = MockFlutterSecureStorage();
      when(() => storage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});
      when(() => storage.deleteAll()).thenAnswer((_) async {});

      await SecureStorage(storage: storage).clear();

      // The offline-cache key lives in the same store and must survive logout.
      verifyNever(() => storage.deleteAll());
      for (final key in [
        'access_token',
        'user_id',
        'role',
        'user_name',
        'user_email',
      ]) {
        verify(() => storage.delete(key: key)).called(1);
      }
    },
  );
}
