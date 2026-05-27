import 'package:flutter/material.dart';

import '../data/entities/categoria.dart';
import '../data/entities/lancamento.dart';
import '../data/repositories/categoria_repository.dart';
import '../data/repositories/lancamento_repository.dart';
import 'lancamento_form_page.dart';

class HomePage extends StatefulWidget {
  final CategoriaRepositoryContract categoriaRepository;
  final LancamentoRepositoryContract lancamentoRepository;

  const HomePage({
    super.key,
    required this.categoriaRepository,
    required this.lancamentoRepository,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _todos = 'todos';
  static const _receita = 'receita';
  static const _despesa = 'despesa';

  late Future<List<Categoria>> _categoriasFuture;
  late Future<Saldo> _saldoFuture;
  String _tipoFiltro = _todos;

  @override
  void initState() {
    super.initState();
    _categoriasFuture = widget.categoriaRepository.getAll();
    _saldoFuture = widget.lancamentoRepository.getSaldo();
  }

  Stream<List<Lancamento>> get _lancamentosStream {
    if (_tipoFiltro == _todos) {
      return widget.lancamentoRepository.watchAll();
    }

    return widget.lancamentoRepository.watchByTipo(_tipoFiltro);
  }

  void _refreshResumo() {
    setState(() {
      _saldoFuture = widget.lancamentoRepository.getSaldo();
      _categoriasFuture = widget.categoriaRepository.getAll();
    });
  }

  Future<void> _openForm({Lancamento? lancamento}) async {
    final categorias = await _categoriasFuture;
    if (!mounted) {
      return;
    }

    final result = await Navigator.of(context).push<Lancamento>(
      MaterialPageRoute(
        builder: (context) =>
            LancamentoFormPage(categorias: categorias, lancamento: lancamento),
      ),
    );

    if (result == null) {
      return;
    }

    await widget.lancamentoRepository.save(result);
    if (mounted) {
      _refreshResumo();
    }
  }

  Future<void> _confirmDelete(Lancamento lancamento) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir lançamento'),
        content: Text('Deseja excluir "${lancamento.descricao}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    await widget.lancamentoRepository.remove(lancamento);
    if (mounted) {
      _refreshResumo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Controle Financeiro')),
      body: FutureBuilder<List<Categoria>>(
        future: _categoriasFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final categorias = snapshot.data!;
          final categoriasPorId = {
            for (final categoria in categorias)
              if (categoria.id != null) categoria.id!: categoria,
          };

          return Column(
            children: [
              _SaldoResumo(future: _saldoFuture),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    selected: {_tipoFiltro},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _tipoFiltro = selection.first;
                      });
                    },
                    segments: const [
                      ButtonSegment(
                        value: _todos,
                        label: Text('Todos'),
                        icon: Icon(Icons.list_alt),
                      ),
                      ButtonSegment(
                        value: _receita,
                        label: Text('Receitas'),
                        icon: Icon(Icons.trending_up),
                      ),
                      ButtonSegment(
                        value: _despesa,
                        label: Text('Despesas'),
                        icon: Icon(Icons.trending_down),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Lancamento>>(
                  stream: _lancamentosStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final lancamentos = snapshot.data ?? [];
                    if (lancamentos.isEmpty) {
                      return const Center(
                        child: Text('Nenhum lançamento cadastrado'),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                      itemCount: lancamentos.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final lancamento = lancamentos[index];
                        return _LancamentoTile(
                          lancamento: lancamento,
                          categoria: categoriasPorId[lancamento.categoriaId],
                          onTap: () => _openForm(lancamento: lancamento),
                          onDelete: () => _confirmDelete(lancamento),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
    );
  }
}

class _SaldoResumo extends StatelessWidget {
  final Future<Saldo> future;

  const _SaldoResumo({required this.future});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FutureBuilder<Saldo>(
      future: future,
      builder: (context, snapshot) {
        final saldo =
            snapshot.data ?? const Saldo(totalReceitas: 0, totalDespesas: 0);

        return Card(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saldo atual', style: textTheme.labelLarge),
                const SizedBox(height: 8),
                Text(
                  _formatMoney(saldo.total),
                  style: textTheme.headlineMedium?.copyWith(
                    color: saldo.total >= 0
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ResumoValor(
                        label: 'Receitas',
                        value: saldo.totalReceitas,
                        color: Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ResumoValor(
                        label: 'Despesas',
                        value: saldo.totalDespesas,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ResumoValor extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _ResumoValor({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.08),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(
              _formatMoney(value),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LancamentoTile extends StatelessWidget {
  final Lancamento lancamento;
  final Categoria? categoria;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _LancamentoTile({
    required this.lancamento,
    required this.categoria,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isReceita = lancamento.tipo == 'receita';
    final color = isReceita ? Colors.green.shade700 : Colors.red.shade700;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _colorFromHex(categoria?.cor),
          child: Icon(
            isReceita ? Icons.arrow_upward : Icons.arrow_downward,
            color: Colors.white,
          ),
        ),
        title: Text(lancamento.descricao),
        subtitle: Text(
          '${categoria?.nome ?? 'Sem categoria'} - ${_formatDate(lancamento.data)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatMoney(lancamento.valor),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            IconButton(
              tooltip: 'Excluir',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatMoney(double value) {
  final sign = value < 0 ? '-' : '';
  final normalized = value.abs().toStringAsFixed(2).replaceAll('.', ',');
  return '${sign}R\$ $normalized';
}

String _formatDate(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) {
    return value;
  }

  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

Color _colorFromHex(String? value) {
  final fallback = Colors.blueGrey.shade700;
  if (value == null || value.length != 7 || !value.startsWith('#')) {
    return fallback;
  }

  final hex = value.substring(1);
  final colorValue = int.tryParse('FF$hex', radix: 16);
  if (colorValue == null) {
    return fallback;
  }

  return Color(colorValue);
}
