import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/repository/people_repository.dart';
import 'package:app_conectados/repository/places_repository.dart';
import 'package:app_conectados/repository/urgency_levels_repository.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setup() {
  getIt.registerSingleton<ChamadoRepository>(ChamadoRepository());
  getIt.registerSingleton<UrgencyLevelsRepository>(UrgencyLevelsRepository());
  getIt.registerSingleton<PlacesRepository>(PlacesRepository());
  getIt.registerSingleton<PeopleRepository>(PeopleRepository());
}

class DefaultSettings {
  static String defaultUser = "davionofre1@gmail.com";
  static String defaultPassword = "teste123";
}
