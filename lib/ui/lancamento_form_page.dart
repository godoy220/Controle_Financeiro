import 'package:flutter/material.dart';

import '../data/entities/categoria.dart';
import '../data/entities/lancamento.dart';

class LancamentoFormPage extends StatefulWidget {
  final List<Categoria> categorias;
  final Lancamento? lancamento;

  const LancamentoFormPage({
    super.key,
    required this.categorias,
    this.lancamento,
  });

  @override
  State<LancamentoFormPage> createState() => _LancamentoFormPageState();
}

class _LancamentoFormPageState extends State<LancamentoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descricaoController;
  late final TextEditingController _valorController;
  late String _tipo;
  late DateTime _data;
  int? _categoriaId;

  bool get _editing => widget.lancamento != null;

  @override
  void initState() {
    super.initState();
    final lancamento = widget.lancamento;

    _descricaoController = TextEditingController(
      text: lancamento?.descricao ?? '',
    );
    _valorController = TextEditingController(
      text: lancamento == null
          ? ''
          : lancamento.valor.toStringAsFixed(2).replaceAll('.', ','),
    );
    _tipo = lancamento?.tipo ?? 'despesa';
    _data = DateTime.tryParse(lancamento?.data ?? '') ?? DateTime.now();
    _categoriaId =
        lancamento?.categoriaId ??
        (widget.categorias.isEmpty ? null : widget.categorias.first.id);
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _data = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final valor = double.parse(_valorController.text.replaceAll(',', '.'));
    final lancamento = Lancamento(
      id: widget.lancamento?.id,
      descricao: _descricaoController.text.trim(),
      valor: valor,
      tipo: _tipo,
      data: _storageDate(_data),
      categoriaId: _categoriaId!,
    );

    Navigator.of(context).pop(lancamento);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Editar lançamento' : 'Novo lançamento'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: Icon(Icons.description_outlined),
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a descrição';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _valorController,
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  final parsed = double.tryParse(
                    (value ?? '').replaceAll(',', '.'),
                  );
                  if (parsed == null || parsed <= 0) {
                    return 'Informe um valor maior que zero';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _tipo,
                decoration: const InputDecoration(
                  labelText: 'Tipo',
                  prefixIcon: Icon(Icons.swap_vert),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'receita', child: Text('Receita')),
                  DropdownMenuItem(value: 'despesa', child: Text('Despesa')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _tipo = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _categoriaId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final categoria in widget.categorias)
                    if (categoria.id != null)
                      DropdownMenuItem(
                        value: categoria.id,
                        child: Text(categoria.nome),
                      ),
                ],
                onChanged: (value) {
                  setState(() {
                    _categoriaId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecione uma categoria';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(_formattedDate(_data)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Salvar'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _storageDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _formattedDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}
