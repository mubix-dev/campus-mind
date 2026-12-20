import 'package:get_it/get_it.dart';

import 'services/api_service.dart';
import 'services/phone_data_service.dart';
import 'services/reminder_service.dart';
import 'viewmodels/assessment_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/checkin_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';

final locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton(() => ApiService());
  locator.registerLazySingleton(() => ReminderService());
  locator.registerLazySingleton(() => PhoneDataService());

  locator.registerLazySingleton(() => AuthViewModel(locator<ApiService>()));
  locator.registerLazySingleton(() => AssessmentViewModel(locator<ApiService>()));
  locator.registerLazySingleton(() => CheckInViewModel(locator<ApiService>()));
  locator.registerLazySingleton(() => SettingsViewModel(locator<ReminderService>()));
}
