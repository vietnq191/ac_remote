import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ac_remote/services/language_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LanguageService Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Default language is Vietnamese (vi)', () async {
      final service = LanguageService();
      await service.init();
      expect(service.currentLanguage, 'vi');
      expect(service.translate('app_title'), 'AC Remote');
      expect(service.translate('my_devices'), 'Thiết bị của tôi');
    });

    test('Switch language to English (en)', () async {
      final service = LanguageService();
      await service.init();
      
      await service.setLanguage('en');
      expect(service.currentLanguage, 'en');
      expect(service.translate('my_devices'), 'My Devices');
    });

    test('Switch language to invalid code does nothing', () async {
      final service = LanguageService();
      await service.init();
      
      await service.setLanguage('jp'); // Invalid language code
      expect(service.currentLanguage, 'vi'); // Remains vi
    });
  });
}
