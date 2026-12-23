# Análise de E-Commerce Brasileiro (Olist) — PostgreSQL

Projeto de portfólio focado em modelagem relacional, qualidade de dados e análise exploratória/analítica em SQL utilizando o **Brazilian E-Commerce Public Dataset by Olist**.

## Objetivos
- Modelar e carregar um banco relacional realista no **PostgreSQL 18**.
- Documentar decisões de modelagem, tipagem e problemas reais encontrados na ingestão dos dados.
- Construir consultas SQL organizadas (`queries/`) para responder perguntas de negócio (receita, frete, SLA de entrega, comportamento de clientes e avaliações).

## Stack utilizada
- **Banco de dados:** PostgreSQL 18
- **Interface SQL:** pgAdmin 4
- **Inspeção inicial (Data Profiling):** Python 3.14 + Pandas
- **Versionamento:** Git / GitHub (os arquivos `.csv` brutos ficam fora do repositório via `.gitignore`)

## Estrutura do projeto
```text
projetos/01_olist_ecommerce/
├── schema.sql                      # DDL das 9 tabelas com PKs e FKs
├── queries/
│   └── 01_exploracao_inicial.sql   # Validações de sanidade e exploração inicial
└── README.md                       # Documentação do projeto
