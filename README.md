# Controle Financeiro

Aplicativo Flutter de controle financeiro pessoal com persistencia local usando SQLite, Floor e repository pattern.

## O que foi implementado

- Entidades `Categoria` e `Lancamento` com PK, FK e `@ColumnInfo(name: 'categoria_id')`.
- DAOs com `findAll`, `watchAll`, `findByTipo`, `insert`, `update` e `delete`.
- `AppDatabase` com `@Database(version: 1, entities: [Categoria, Lancamento])`.
- `PRAGMA foreign_keys = ON` no callback `onConfigure`.
- `LancamentoRepository` com `getAll`, `watchAll`, `save`, `remove` e saldo via `rawQuery`.
- Tela principal com `StreamBuilder`, filtro por tipo, saldo total e exclusao com confirmacao.
- Formulario de cadastro e edicao de lancamentos.
- Diagrama ER em [docs/diagrama_er.md](docs/diagrama_er.md) e [docs/diagrama_er.svg](docs/diagrama_er.svg).

## Rodar o projeto

Este app foi pedido como app mobile com SQLite local. O alvo ideal para entrega e Android/iOS. Para facilitar o teste neste computador, o Chrome usa uma versao em memoria da mesma interface; o codigo Floor/SQLite continua configurado para Android.

### Rodar no Chrome

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run -d chrome
```

### Rodar em Android

Abra um emulador pelo Android Studio ou conecte um celular com depuracao USB. Depois rode:

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter devices
flutter run -d <id-do-dispositivo>
```

Se aparecer apenas `chrome` ou `edge`, use `flutter run -d chrome` para testar a interface e o CRUD.

### Rodar no Windows desktop

O Windows desktop tambem funciona com SQLite FFI, mas precisa da toolchain do Visual Studio instalada. Se o Flutter reclamar de `Unable to find suitable Visual Studio toolchain`, use Chrome ou Android.

```bash
flutter run -d windows
```
