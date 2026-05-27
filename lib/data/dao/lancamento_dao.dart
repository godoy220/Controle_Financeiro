import 'package:floor/floor.dart' as floor;

import '../entities/lancamento.dart';

@floor.dao
abstract class LancamentoDao {
  @floor.Query('SELECT * FROM Lancamento ORDER BY data DESC, id DESC')
  Future<List<Lancamento>> findAll();

  @floor.Query('SELECT * FROM Lancamento ORDER BY data DESC, id DESC')
  Stream<List<Lancamento>> watchAll();

  @floor.Query(
    'SELECT * FROM Lancamento WHERE tipo = :tipo ORDER BY data DESC, id DESC',
  )
  Future<List<Lancamento>> findByTipo(String tipo);

  @floor.Query(
    'SELECT * FROM Lancamento WHERE tipo = :tipo ORDER BY data DESC, id DESC',
  )
  Stream<List<Lancamento>> watchByTipo(String tipo);

  @floor.insert
  Future<int> insert(Lancamento lancamento);

  @floor.update
  Future<int> update(Lancamento lancamento);

  @floor.delete
  Future<int> delete(Lancamento lancamento);
}
