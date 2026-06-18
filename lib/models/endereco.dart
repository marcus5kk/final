class Endereco {
  final int id;
  final String cep;
  final String logradouro;
  final String numero;
  final String complemento;
  final String bairro;
  final String cidade;
  final String estado;
  final String referencia;
  final bool padrao;

  const Endereco({
    required this.id,
    required this.cep,
    required this.logradouro,
    required this.numero,
    this.complemento = '',
    required this.bairro,
    required this.cidade,
    required this.estado,
    this.referencia = '',
    this.padrao = false,
  });

  factory Endereco.fromJson(Map<String, dynamic> json) {
    return Endereco(
      id: int.parse(json['id'].toString()),
      cep: json['cep'] ?? '',
      logradouro: json['logradouro'] ?? '',
      numero: json['numero'] ?? '',
      complemento: json['complemento'] ?? '',
      bairro: json['bairro'] ?? '',
      cidade: json['cidade'] ?? '',
      estado: json['estado'] ?? '',
      referencia: json['referencia'] ?? '',
      padrao: json['padrao'] == '1' || json['padrao'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'cep': cep,
        'logradouro': logradouro,
        'numero': numero,
        'complemento': complemento,
        'bairro': bairro,
        'cidade': cidade,
        'estado': estado,
        'referencia': referencia,
      };
}
