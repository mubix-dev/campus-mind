import 'package:get_it/get_it.dart';

import 'services/api_service.dart';
import 'services/daily_check_service.dart';
import 'services/phone_data_service.dart';
import 'services/reminder_service.dart';
import 'viewmodels/admin_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/checkin_viewmodel.dart';
import 'viewmodels/daily_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';

final locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton(() => ApiService());
  locator.registerLazySingleton(() => ReminderService());
  locator.registerLazySingleton(() => PhoneDataService());
  locator.registerLazySingleton(() => DailyCheckService(locator<ApiService>(), locator<PhoneDataService>()));

  locator.registerLazySingleton(() => AuthViewModel(locator<ApiService>()));
  locator.registerLazySingleton(() => DailyViewModel(locator<ApiService>(), locator<PhoneDataService>()));
  locator.registerLazySingleton(() => CheckInViewModel(locator<DailyCheckService>()));
  locator.registerLazySingleton(() => SettingsViewModel(locator<ReminderService>()));
  locator.registerLazySingleton(() => AdminViewModel(locator<ApiService>()));
}
