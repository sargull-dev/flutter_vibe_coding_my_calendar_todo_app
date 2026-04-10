import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String _localeKey = 'app_locale';
  static const String _useDeviceLocaleKey = 'use_device_locale';

  late final Locale _deviceLocale;

  LocaleCubit() : super(const Locale('en')) {
    _deviceLocale = PlatformDispatcher.instance.locale;
  }

  Locale get deviceLocale => _deviceLocale;

  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final useDeviceLocale = prefs.getBool(_useDeviceLocaleKey) ?? false;
    final savedLocale = prefs.getString(_localeKey);

    if (useDeviceLocale || savedLocale == null) {
      emit(_deviceLocale);
    } else {
      final parts = savedLocale.split('_');
      emit(Locale(parts[0], parts.length > 1 ? parts[1] : null));
    }
  }

  Future<void> setLocale(Locale? locale) async {
    final prefs = await SharedPreferences.getInstance();

    if (locale == null) {
      await prefs.setBool(_useDeviceLocaleKey, true);
      await prefs.remove(_localeKey);
      emit(_deviceLocale);
    } else {
      await prefs.setBool(_useDeviceLocaleKey, false);
      final localeString = locale.countryCode != null
          ? '${locale.languageCode}_${locale.countryCode}'
          : locale.languageCode;
      await prefs.setString(_localeKey, localeString);
      emit(locale);
    }
  }

  Future<void> setLocaleByLanguageCode(String languageCode) async {
    await setLocale(Locale(languageCode));
  }

  bool get isUsingDeviceLocale {
    final currentLocale = state;
    return currentLocale.languageCode == _deviceLocale.languageCode;
  }
}
