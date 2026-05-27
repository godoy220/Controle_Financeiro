import '../database/app_database.dart';
import '../entities/categoria.dart';

abstract class CategoriaRepositoryContract {
  Future<List<Categoria>> getAll();

  Stream<List<Categoria>> watchAll();

  Future<void> save(Categoria categoria);

  Future<void> remove(Categoria categoria);

  Future<void> ensureDefaultCategorias();
}

class CategoriaRepository implements CategoriaRepositoryContract {
  final AppDatabase _database;

  CategoriaRepository(this._database);

  @override
  Future<List<Categoria>> getAll() {
    return _database.categoriaDao.findAll();
  }

  @override
  Stream<List<Categoria>> watchAll() {
    return _database.categoriaDao.watchAll();
  }

  @override
  Future<void> save(Categoria categoria) async {
    if (categoria.id == null) {
      await _database.categoriaDao.insert(categoria);
      return;
    }

    await _database.categoriaDao.update(categoria);
  }

  @override
  Future<void> remove(Categoria categoria) async {
    await _database.categoriaDao.delete(categoria);
  }

  @override
  Future<void> ensureDefaultCategorias() async {
    final categorias = await getAll();
    if (categorias.isNotEmpty) {
      return;
    }

    const seeds = [
      Categoria(nome: 'Salario', cor: '#2E7D32'),
      Categoria(nome: 'Freelance', cor: '#1565C0'),
      Categoria(nome: 'Alimentacao', cor: '#EF6C00'),
      Categoria(nome: 'Moradia', cor: '#6A1B9A'),
      Categoria(nome: 'Transporte', cor: '#00838F'),
      Categoria(nome: 'Lazer', cor: '#C62828'),
    ];

    for (final categoria in seeds) {
      await _database.categoriaDao.insert(categoria);
    }
  }
}
