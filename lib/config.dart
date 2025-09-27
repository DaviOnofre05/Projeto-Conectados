import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/repository/urgency_levels_repository.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setup() {
  getIt.registerSingleton<ChamadoRepository>(ChamadoRepository());
  getIt.registerSingleton<UrgencyLevelsRepository>(UrgencyLevelsRepository());
}