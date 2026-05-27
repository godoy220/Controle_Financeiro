import 'dart:async';

import '../entities/categoria.dart';
import '../entities/lancamento.dart';
import 'categoria_repository.dart';
import 'lancamento_repository.dart';

class MemoryCategoriaRepository implements CategoriaRepositoryContract {
  final List<Categoria> _categorias = [];
  final StreamController<List<Categoria>> _controller =
      StreamController<List<Categoria>>.broadcast();
  int _nextId = 1;

  @override
  Future<List<Categoria>> getAll() async {
    return [..._categorias]..sort((a, b) => a.nome.compareTo(b.nome));
  }

  @override
  Stream<List<Categoria>> watchAll() async* {
    yield await getAll();
    yield* _controller.stream;
  }

  @override
  Future<void> save(Categoria categoria) async {
    if (categoria.id == null) {
      _categorias.add(
        Categoria(id: _nextId++, nome: categoria.nome, cor: categoria.cor),
      );
    } else {
      final index = _categorias.indexWhere((item) => item.id == categoria.id);
      if (index >= 0) {
        _categorias[index] = categoria;
      }
    }
    await _emit();
  }

  @override
  Future<void> remove(Categoria categoria) async {
    _categorias.removeWhere((item) => item.id == categoria.id);
    await _emit();
  }

  @override
  Future<void> ensureDefaultCategorias() async {
    if (_categorias.isNotEmpty) {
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
      await save(categoria);
    }
  }

  Future<void> _emit() async {
    _controller.add(await getAll());
  }
}

class MemoryLancamentoRepository implements LancamentoRepositoryContract {
  final List<Lancamento> _lancamentos = [];
  final StreamController<List<Lancamento>> _controller =
      StreamController<List<Lancamento>>.broadcast();
  int _nextId = 1;

  @override
  Future<List<Lancamento>> getAll() async {
    return _ordered(_lancamentos);
  }

  @override
  Stream<List<Lancamento>> watchAll() async* {
    yield await getAll();
    yield* _controller.stream;
  }

  @override
  Future<List<Lancamento>> findByTipo(String tipo) async {
    return _ordered(
      _lancamentos.where((lancamento) => lancamento.tipo == tipo),
    );
  }

  @override
  Stream<List<Lancamento>> watchByTipo(String tipo) async* {
    yield await findByTipo(tipo);
    yield* _controller.stream.map(
      (items) => _ordered(items.where((item) => item.tipo == tipo)),
    );
  }

  @override
  Future<void> save(Lancamento lancamento) async {
    if (lancamento.id == null) {
      _lancamentos.add(
        Lancamento(
          id: _nextId++,
          descricao: lancamento.descricao,
          valor: lancamento.valor,
          tipo: lancamento.tipo,
          data: lancamento.data,
          categoriaId: lancamento.categoriaId,
        ),
      );
    } else {
      final index = _lancamentos.indexWhere((item) => item.id == lancamento.id);
      if (index >= 0) {
        _lancamentos[index] = lancamento;
      }
    }
    await _emit();
  }

  @override
  Future<void> remove(Lancamento lancamento) async {
    _lancamentos.removeWhere((item) => item.id == lancamento.id);
    await _emit();
  }

  @override
  Future<Saldo> getSaldo() async {
    double receitas = 0;
    double despesas = 0;

    for (final lancamento in _lancamentos) {
      if (lancamento.tipo == 'receita') {
        receitas += lancamento.valor;
      } else if (lancamento.tipo == 'despesa') {
        despesas += lancamento.valor;
      }
    }

    return Saldo(totalReceitas: receitas, totalDespesas: despesas);
  }

  Future<void> _emit() async {
    _controller.add(await getAll());
  }

  List<Lancamento> _ordered(Iterable<Lancamento> items) {
    return [...items]..sort((a, b) {
      final dateComparison = b.data.compareTo(a.data);
      if (dateComparison != 0) {
        return dateComparison;
      }

      return (b.id ?? 0).compareTo(a.id ?? 0);
    });
  }
}
