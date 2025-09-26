import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setup() {
  getIt.registerSingleton<ChamadoRepository>(ChamadoRepository());
}