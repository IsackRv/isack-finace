import 'movimentacao.dart';

class GerenciadorFinanceiro {
  final List<Movimentacao> movimentacoes = [];
  int _proximoId = 1;

  void cadastrar(
    String descricao,
    double valor,
    String tipo,
    String categoria,
  ) {
    if (descricao.trim().isEmpty || categoria.trim().isEmpty) {
      throw Exception('Descrição e categoria são obrigatórias.');
    }

    if (!valor.isFinite || valor <= 0) {
      throw Exception('Digite um valor positivo e válido.');
    }

    if (tipo != 'receita' && tipo != 'despesa') {
      throw Exception('Tipo inválido.');
    }

    movimentacoes.add(
      Movimentacao(
        id: _proximoId++,
        descricao: descricao.trim(),
        valor: valor,
        tipo: tipo,
        categoria: categoria.trim(),
      ),
    );
  }

  List<Movimentacao> filtrarTipo(String tipo) {
    return movimentacoes
        .where((m) => m.tipo == tipo.toLowerCase().trim())
        .toList();
  }

  List<Movimentacao> filtrarCategoria(String categoria) {
    return movimentacoes
        .where(
          (m) => m.categoria.toLowerCase() == categoria.toLowerCase().trim(),
        )
        .toList();
  }

  bool remover(int id) {
    final quantidade = movimentacoes.length;
    movimentacoes.removeWhere((m) => m.id == id);
    return movimentacoes.length < quantidade;
  }

  double get totalReceitas {
    return filtrarTipo('receita').fold(0.0, (total, m) => total + m.valor);
  }

  double get totalDespesas {
    return filtrarTipo('despesa').fold(0.0, (total, m) => total + m.valor);
  }

  double get saldo => totalReceitas - totalDespesas;

  Map<String, double> gastosPorCategoria() {
    final Map<String, double> gastos = {};

    for (final m in filtrarTipo('despesa')) {
      final categoria = m.categoria.toLowerCase();

      gastos[categoria] = (gastos[categoria] ?? 0.0) + m.valor;
    }

    return gastos;
  }
}
