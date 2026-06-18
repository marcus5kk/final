import 'package:flutter/foundation.dart';
import '../models/produto.dart';
import '../services/api_service.dart';

class FavoritosController {
  FavoritosController._();
  static final FavoritosController instance = FavoritosController._();

  final ValueNotifier<List<Produto>> items = ValueNotifier([]);

  bool isFavorito(int produtoId) =>
      items.value.any((e) => e.id == produtoId);

  Future<void> carregarDoServidor() async {
    try {
      final logado = await ApiService.estaLogado();
      if (!logado) return;
      final favs = await ApiService.getFavoritos();
      items.value = favs;
    } catch (_) {}
  }

  Future<void> toggle(Produto produto) async {
    final lista = List<Produto>.from(items.value);
    final idx = lista.indexWhere((e) => e.id == produto.id);
    if (idx >= 0) {
      lista.removeAt(idx);
      items.value = lista;
      ApiService.removerFavorito(produto.id);
    } else {
      lista.add(produto);
      items.value = lista;
      ApiService.adicionarFavorito(produto.id);
    }
  }

  void remover(int produtoId) {
    items.value = items.value.where((e) => e.id != produtoId).toList();
    ApiService.removerFavorito(produtoId);
  }

  void limpar() {
    items.value = [];
  }
}
