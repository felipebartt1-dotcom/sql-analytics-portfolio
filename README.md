# SQL & Data Analytics Portfolio

Repositório dedicado a projetos práticos de modelagem relacional, qualidade de dados e análise de negócio utilizando **SQL (PostgreSQL)** e **Python**.

O foco aqui vai além de consultas isoladas: cada projeto documenta o ciclo real de trabalho com dados — do perfilamento inicial e ingestão até a validação de sanidade e consultas analíticas voltadas para tomada de decisão.

## Stack principal
- **Banco de dados:** PostgreSQL 18 (via pgAdmin 4)
- **Apoio / Data Profiling:** Python (Pandas)
- **Versionamento:** Git / GitHub (arquivos `.csv` brutos e credenciais ficam fora do repositório via `.gitignore`)

## Projetos

| Projeto | Domínio | Ferramentas | Status |
| :--- | :--- | :--- | :--- |
| [01 — E-Commerce Brasileiro (Olist)](./projetos/01_olist_ecommerce/) | E-commerce / Logística | PostgreSQL 18, pgAdmin 4, Python (Pandas) | Em andamento (estrutura e carga concluídas) |

## Estrutura do repositório
```text
sql-analytics-portfolio/
├── projetos/
│   └── 01_olist_ecommerce/
│       ├── schema.sql                      # DDL das tabelas com PKs e FKs
│       ├── queries/
│       │   └── 01_exploracao_inicial.sql   # Validações de sanidade e perfilamento
│       └── README.md                       # Documentação e notas do projeto
├── .gitignore
└── README.md
