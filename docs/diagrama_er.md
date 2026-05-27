# Diagrama ER

```mermaid
erDiagram
    CATEGORIA ||--o{ LANCAMENTO : possui

    CATEGORIA {
        int id PK
        string nome
        string cor
    }

    LANCAMENTO {
        int id PK
        string descricao
        real valor
        string tipo
        text data
        int categoria_id FK
    }
```

Relacionamento: `Categoria (1)` para `Lancamento (N)`.

Chave estrangeira: `Lancamento.categoria_id` referencia `Categoria.id`.
