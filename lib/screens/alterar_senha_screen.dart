import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../services/api_service.dart';

class AlterarSenhaScreen extends StatefulWidget {
  const AlterarSenhaScreen({super.key});

  @override
  State<AlterarSenhaScreen> createState() => _AlterarSenhaScreenState();
}

class _AlterarSenhaScreenState extends State<AlterarSenhaScreen> {
  final _senhaAtualCtrl   = TextEditingController();
  final _novaSenhaCtrl    = TextEditingController();
  final _confirmarCtrl    = TextEditingController();
  bool _processando = false;
  String _erro = '';
  bool _senhaAtualVisivel = false;
  bool _novaSenhaVisivel  = false;
  bool _confirmarVisivel  = false;

  @override
  void dispose() {
    _senhaAtualCtrl.dispose();
    _novaSenhaCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  Future<void> _alterar() async {
    final atual   = _senhaAtualCtrl.text;
    final nova    = _novaSenhaCtrl.text;
    final confirm = _confirmarCtrl.text;

    if (atual.isEmpty || nova.isEmpty || confirm.isEmpty) {
      setState(() => _erro = 'Preencha todos os campos.');
      return;
    }
    if (nova.length < 6) {
      setState(() => _erro = 'A nova senha deve ter no mínimo 6 caracteres.');
      return;
    }
    if (nova != confirm) {
      setState(() => _erro = 'As novas senhas não coincidem.');
      return;
    }

    setState(() { _processando = true; _erro = ''; });
    final result = await ApiService.alterarSenha(atual, nova);
    if (!mounted) return;
    setState(() => _processando = false);

    if (result['sucesso'] == true) {
      _senhaAtualCtrl.clear();
      _novaSenhaCtrl.clear();
      _confirmarCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Senha alterada com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      setState(() => _erro = result['erro'] ?? 'Erro ao alterar senha.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final corPrimaria =
        Color(int.parse(AppConfig.corPrimaria.replaceAll('#', '0xFF')));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          Container(
            color: corPrimaria,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Alterar Senha',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: corPrimaria.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: corPrimaria.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: corPrimaria, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'A nova senha deve ter no mínimo 6 caracteres.',
                            style: TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _campo('Senha atual', _senhaAtualCtrl,
                      visivel: _senhaAtualVisivel,
                      onToggle: () => setState(
                          () => _senhaAtualVisivel = !_senhaAtualVisivel)),
                  const SizedBox(height: 16),
                  _campo('Nova senha', _novaSenhaCtrl,
                      visivel: _novaSenhaVisivel,
                      onToggle: () => setState(
                          () => _novaSenhaVisivel = !_novaSenhaVisivel)),
                  const SizedBox(height: 16),
                  _campo('Confirmar nova senha', _confirmarCtrl,
                      visivel: _confirmarVisivel,
                      onToggle: () => setState(
                          () => _confirmarVisivel = !_confirmarVisivel)),
                  if (_erro.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.red, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_erro,
                                style: const TextStyle(
                                    color: Colors.red, fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _processando ? null : _alterar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: corPrimaria,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _processando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Alterar Senha',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _campo(
    String label,
    TextEditingController ctrl, {
    required bool visivel,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: !visivel,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        suffixIcon: IconButton(
          icon: Icon(visivel ? Icons.visibility_off : Icons.visibility,
              size: 20, color: Colors.grey),
          onPressed: onToggle,
        ),
      ),
    );
  }
}
