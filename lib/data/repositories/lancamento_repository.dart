import '../database/app_database.dart';
import '../entities/lancamento.dart';

class Saldo {
  final double totalReceitas;
  final double totalDespesas;

  const Saldo({required this.totalReceitas, required this.totalDespesas});

  double get total => totalReceitas - totalDespesas;
}

abstract class LancamentoRepositoryContract {
  Future<List<Lancamento>> getAll();

  Stream<List<Lancamento>> watchAll();

  Stream<List<Lancamento>> watchByTipo(String tipo);

  Future<List<Lancamento>> findByTipo(String tipo);

  Future<void> save(Lancamento lancamento);

  Future<void> remove(Lancamento lancamento);

  Future<Saldo> getSaldo();
}

class LancamentoRepository implements LancamentoRepositoryContract {
  final AppDatabase _database;

  LancamentoRepository(this._database);

  @override
  Future<List<Lancamento>> getAll() {
    return _database.lancamentoDao.findAll();
  }

  @override
  Stream<List<Lancamento>> watchAll() {
    return _database.lancamentoDao.watchAll();
  }

  @override
  Stream<List<Lancamento>> watchByTipo(String tipo) {
    return _database.lancamentoDao.watchByTipo(tipo);
  }

  @override
  Future<List<Lancamento>> findByTipo(String tipo) {
    return _database.lancamentoDao.findByTipo(tipo);
  }

  @override
  Future<void> save(Lancamento lancamento) async {
    if (lancamento.id == null) {
      await _database.lancamentoDao.insert(lancamento);
      return;
    }

    await _database.lancamentoDao.update(lancamento);
  }

  @override
  Future<void> remove(Lancamento lancamento) async {
    await _database.lancamentoDao.delete(lancamento);
  }

  @override
  Future<Saldo> getSaldo() async {
    final db = _database.database;
    final result = await db.rawQuery('''
      SELECT
        SUM(CASE WHEN tipo = 'receita' THEN valor ELSE 0 END) AS total_receitas,
        SUM(CASE WHEN tipo = 'despesa' THEN valor ELSE 0 END) AS total_despesas
      FROM Lancamento
    ''');

    final row = result.first;
    final receitas = row['total_receitas'] as num?;
    final despesas = row['total_despesas'] as num?;

    return Saldo(
      totalReceitas: receitas?.toDouble() ?? 0,
      totalDespesas: despesas?.toDouble() ?? 0,
    );
  }
}
