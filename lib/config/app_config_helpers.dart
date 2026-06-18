import 'app_config.dart';

String get farmaciaEnderecoCompleto {
  final partes = <String>[];
  if (AppConfig.enderecoFarmacia.isNotEmpty) {
    partes.add(AppConfig.enderecoFarmacia);
    if (AppConfig.numeroFarmacia.isNotEmpty) {
      partes.add('Nº ${AppConfig.numeroFarmacia}');
    }
  }
  if (AppConfig.bairroFarmacia.isNotEmpty) {
    partes.add(AppConfig.bairroFarmacia);
  }
  if (AppConfig.cidadeFarmacia.isNotEmpty) {
    final cidEst = AppConfig.estadoFarmacia.isNotEmpty
        ? '${AppConfig.cidadeFarmacia} - ${AppConfig.estadoFarmacia}'
        : AppConfig.cidadeFarmacia;
    partes.add(cidEst);
  }
  if (AppConfig.cepFarmacia.isNotEmpty) {
    partes.add('CEP: ${AppConfig.cepFarmacia}');
  }
  return partes.join(', ');
}
