class PedidoItem {
  final int idProduto;
  final String nome;
  final int quantidade;
  final double precoUnit;
  final String imagem;

  PedidoItem({
    required this.idProduto,
    required this.nome,
    required this.quantidade,
    required this.precoUnit,
    this.imagem = '',
  });

  factory PedidoItem.fromJson(Map<String, dynamic> j) => PedidoItem(
        idProduto: int.tryParse(j['id_produto'].toString()) ?? 0,
        nome: j['nome']?.toString() ?? '',
        quantidade: int.tryParse(j['quantidade'].toString()) ?? 1,
        precoUnit: double.tryParse(j['preco_unit'].toString()) ?? 0.0,
        imagem: j['imagem']?.toString() ?? '',
      );
}

class Pedido {
  final int id;
  final String token;
  final double total;
  final String status;
  final String tipoEntrega;
  final String endereco;
  final String? observacao;
  final DateTime createdAt;
  final List<PedidoItem> itens;
  final String? formaPagamento;
  final double? trocoPara;
  final double taxaEntrega;

  Pedido({
    required this.id,
    required this.token,
    required this.total,
    required this.status,
    required this.tipoEntrega,
    required this.endereco,
    this.observacao,
    required this.createdAt,
    this.itens = const [],
    this.formaPagamento,
    this.trocoPara,
    this.taxaEntrega = 0.0,
  });

  factory Pedido.fromJson(Map<String, dynamic> j) => Pedido(
        id: int.tryParse(j['id'].toString()) ?? 0,
        token: j['token']?.toString() ?? '',
        total: double.tryParse(j['total'].toString()) ?? 0.0,
        status: j['status']?.toString() ?? 'pendente',
        tipoEntrega: j['tipo_entrega']?.toString() ?? 'retirada',
        endereco: j['endereco']?.toString() ?? '',
        observacao: j['observacao']?.toString(),
        createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ??
            DateTime.now(),
        itens: j['itens'] != null
            ? (j['itens'] as List)
                .map((e) => PedidoItem.fromJson(e as Map<String, dynamic>))
                .toList()
            : [],
        formaPagamento: j['forma_pagamento']?.toString(),
        trocoPara: j['troco_para'] != null
            ? double.tryParse(j['troco_para'].toString())
            : null,
        taxaEntrega:
            double.tryParse(j['taxa_entrega']?.toString() ?? '0') ?? 0.0,
      );

  String get statusLabel {
    switch (status) {
      case 'pendente':
        return 'Pendente';
      case 'confirmado':
        return 'Confirmado';
      case 'em_preparo':
        return 'Em Preparo';
      case 'saiu_entrega':
        return 'Saiu p/ Entrega';
      case 'entregue':
        return 'Entregue';
      case 'cancelado':
        return 'Cancelado';
      default:
        return status;
    }
  }

  String get formaPagamentoLabel {
    switch (formaPagamento) {
      case 'dinheiro':
        return 'Dinheiro';
      case 'cartao_credito':
        return 'Cartão de Crédito';
      case 'cartao_debito':
        return 'Cartão de Débito';
      case 'pix':
        return 'Pix';
      default:
        return formaPagamento ?? '—';
    }
  }
}
