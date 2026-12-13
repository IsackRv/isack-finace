import 'dart:io';

import 'package:isack_finance/gerenciador.dart';
import 'package:isack_finance/movimentacao.dart';

final gerenciador = GerenciadorFinanceiro();

const verde = '\x1B[32m';
const vermelho = '\x1B[31m';
const amarelo = '\x1B[33m';
const azul = '\x1B[36m';
const reset = '\x1B[0m';

String moeda(double valor) {
  return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
}

String ler(String mensagem) {
  stdout.write(mensagem);
  return stdin.readLineSync()?.trim() ?? '';
}

Future<void> main() async {
  print('${verde}Bem-vindo ao Isack Finance!$reset');

  while (true) {
    print('''
${azul}========================================
             ISACK FINANCE
       Seu gerenciador financeiro
========================================$reset

${verde}[1] Cadastrar receita$reset
${vermelho}[2] Cadastrar despesa$reset
[3] Listar movimentações
[4] Filtrar por tipo
[5] Filtrar por categoria
[6] Remover movimentação
[7] Resumo financeiro
[0] Sair

========================================
''');

    final opcao = ler('Escolha uma opção: ');

    try {
      switch (opcao) {
        case '1':
          cadastrar('receita');
          break;

        case '2':
          cadastrar('despesa');
          break;

        case '3':
          listar(gerenciador.movimentacoes);
          break;

        case '4':
          final tipo = ler('Receita ou despesa: ').toLowerCase();

          if (tipo != 'receita' && tipo != 'despesa') {
            throw Exception('Tipo inválido.');
          }

          listar(gerenciador.filtrarTipo(tipo));
          break;

        case '5':
          final categoria = ler('Digite a categoria: ');
          listar(gerenciador.filtrarCategoria(categoria));
          break;

        case '6':
          final id = int.parse(ler('Digite o ID: '));

          if (gerenciador.remover(id)) {
            print('${verde}Movimentação removida!$reset');
          } else {
            print('${vermelho}ID não encontrado!$reset');
          }
          break;

        case '7':
          await resumo();
          break;

        case '0':
          print('${verde}Obrigado por usar o Isack Finance!$reset');
          return;

        default:
          print('${vermelho}Opção inválida!$reset');
      }
    } catch (erro) {
      print('${vermelho}Erro: $erro$reset');
    }

    ler('\nPressione Enter para continuar...');
  }
}

void cadastrar(String tipo) {
  print('\nCADASTRAR ${tipo.toUpperCase()}');

  final descricao = ler('Descrição: ');
  final valor = double.parse(ler('Valor: R\$ ').replaceAll(',', '.'));
  final categoria = ler('Categoria: ');

  gerenciador.cadastrar(descricao, valor, tipo, categoria);

  print('${verde}Cadastro realizado com sucesso!$reset');
}

void listar(List<Movimentacao> lista) {
  print('\n===== MOVIMENTAÇÕES =====');

  if (lista.isEmpty) {
    print('Nenhuma movimentação encontrada.');
    return;
  }

  for (final m in lista) {
    final cor = m.tipo == 'receita' ? verde : vermelho;

    print('''
----------------------------------------
ID: ${m.id}
Descrição: ${m.descricao}
Valor: $cor${moeda(m.valor)}$reset
Tipo: ${m.tipo}
Categoria: ${m.categoria}
----------------------------------------
''');
  }
}

Future<void> resumo() async {
  print('${amarelo}Carregando resumo financeiro...$reset');

  await Future.delayed(Duration(seconds: 2));

  print('''
${azul}========================================
          RESUMO FINANCEIRO
========================================$reset

${verde}Receitas: ${moeda(gerenciador.totalReceitas)}$reset
${vermelho}Despesas: ${moeda(gerenciador.totalDespesas)}$reset
Saldo: ${moeda(gerenciador.saldo)}

===== GASTOS POR CATEGORIA =====
''');

  final gastos = gerenciador.gastosPorCategoria();

  if (gastos.isEmpty) {
    print('Nenhuma despesa cadastrada.');
  }

  gastos.forEach((categoria, valor) {
    print('$categoria: ${moeda(valor)}');
  });

  print('========================================');
}
