import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'data/database/app_database.dart';
import 'data/repositories/categoria_repository.dart';
import 'data/repositories/lancamento_repository.dart';
import 'data/repositories/memory_repositories.dart';
import 'ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {
      final categoriaRepository = MemoryCategoriaRepository();
      await categoriaRepository.ensureDefaultCategorias();

      runApp(
        FinanceApp(
          categoriaRepository: categoriaRepository,
          lancamentoRepository: MemoryLancamentoRepository(),
        ),
      );
      return;
    }

    final database = await openAppDatabase();
    final categoriaRepository = CategoriaRepository(database);
    await categoriaRepository.ensureDefaultCategorias();

    runApp(
      FinanceApp(
        categoriaRepository: categoriaRepository,
        lancamentoRepository: LancamentoRepository(database),
      ),
    );
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'controle_financeiro',
      ),
    );
    runApp(DatabaseStartupErrorApp(error: error));
  }
}

class FinanceApp extends StatelessWidget {
  final CategoriaRepositoryContract categoriaRepository;
  final LancamentoRepositoryContract lancamentoRepository;

  const FinanceApp({
    super.key,
    required this.categoriaRepository,
    required this.lancamentoRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Controle Financeiro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
      ),
      home: HomePage(
        categoriaRepository: categoriaRepository,
        lancamentoRepository: lancamentoRepository,
      ),
    );
  }
}

class DatabaseStartupErrorApp extends StatelessWidget {
  final Object error;

  const DatabaseStartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return _MessageApp(
      title: 'Nao foi possivel abrir o banco',
      message: error.toString(),
    );
  }
}

class _MessageApp extends StatelessWidget {
  final String title;
  final String message;

  const _MessageApp({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Controle Financeiro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Controle Financeiro')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Text(message),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
