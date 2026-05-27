import 'package:controle_financeiro/data/repositories/lancamento_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Saldo calcula receitas menos despesas', () {
    const saldo = Saldo(totalReceitas: 150, totalDespesas: 45.5);

    expect(saldo.total, 104.5);
  });
}
