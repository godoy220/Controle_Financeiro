import 'package:floor/floor.dart' as floor;

import '../entities/categoria.dart';

@floor.dao
abstract class CategoriaDao {
  @floor.Query('SELECT * FROM Categoria ORDER BY nome')
  Future<List<Categoria>> findAll();

  @floor.Query('SELECT * FROM Categoria ORDER BY nome')
  Stream<List<Categoria>> watchAll();

  @floor.insert
  Future<int> insert(Categoria categoria);

  @floor.update
  Future<int> update(Categoria categoria);

  @floor.delete
  Future<int> delete(Categoria categoria);
}
