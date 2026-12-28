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
projetos/01_olist_ecommerce/
├── schema.sql                      # DDL das 9 tabelas com PKs e FKs
├── queries/
│   └── 01_exploracao_inicial.sql   # Validações de sanidade e exploração inicial
└── README.md                       # Documentação do projeto

## Volume de dados carregado
Validação realizada no banco `olist_portfolio` após a ingestão completa:

| Tabela | Linhas |
| :--- | ---: |
| `geolocation` | 1.000.163 |
| `order_items` | 112.650 |
| `order_payments` | 103.886 |
| `customers` | 99.441 |
| `orders` | 99.441 |
| `order_reviews` | 99.224 |
| `products` | 32.951 |
| `sellers` | 3.095 |
| `product_category_name_translation` | 72 |

## Principais achados da exploração inicial (`01_exploracao_inicial.sql`)
- **Período coberto:** 99.441 pedidos entre **04/09/2016** (`21:15:19`) e **17/10/2018** (`17:30:18`). *Nota: setembro/2016 e outubro/2018 são meses parciais e devem ser sinalizados em análises mensais.*
- **Status dos pedidos (`order_status`):**
  - `delivered`: **96.478** (**97,02%**)
  - `shipped`: 1.107 (1,11%)
  - `canceled`: 625 (0,63%)
  - `unavailable`: 609 (0,61%)
  - `invoiced`: 314 (0,32%)
  - `processing`: 301 (0,30%)
  - `created`: 5 (0,01%)
  - `approved`: 2 (0,00%)
- **Clientes únicos vs. pedidos:** existem **99.441** `customer_id` distintos para **96.096** `customer_unique_id` distintos — ou seja, **3.345 pedidos** vieram de clientes recorrentes. Para análises de retenção e recompra, a chave correta é `customer_unique_id`.
- **Nulos em pedidos entregues:** foram identificados **8 pedidos** com status `delivered` sem `order_delivered_customer_date` preenchida (exige filtro `IS NOT NULL` em cálculos de SLA).
- **Categorias sem tradução:** **2 categorias** preenchidas em `products` não possuem correspondência em `product_category_name_translation`, exigindo `LEFT JOIN` com `COALESCE` para não perder registros.

## Notas de modelagem e qualidade de dados
- **Inferência de tipos em amostras pequenas:** ao inspecionar apenas as 5 primeiras linhas com `nrows=5`, `review_comment_title` veio como `float64` e `product_weight_g`/dimensões vieram como `int64`. No `schema.sql`, os campos foram definidos como `TEXT` e `NUMERIC(10,2)`.
- **Prefixos de CEP como texto:** colunas `*_zip_code_prefix` foram tipadas como `TEXT` para preservar zeros à esquerda.
- **Grafia original das colunas:** `product_name_lenght` e `product_description_lenght` foram mantidos exatamente como nos CSVs originais.
- **Tabela `geolocation` sem chave primária:** possui múltiplas coordenadas para o mesmo prefixo de CEP, sendo mantida sem constraint de unicidade.

## Troubleshooting durante a ingestão (pgAdmin 4)
- **Erro `valor muito longo para tipo character(2)` em `sellers`:** ocorreu porque a opção **Header** não foi ativada no *Import/Export Data*, fazendo o `psql` tentar gravar o cabeçalho `"seller_state"` na primeira linha. A correção foi habilitar **Header: Yes** no formato `csv`, encoding `UTF8` e delimitador `,`.

## Próximos passos
- [x] Executar e documentar `queries/01_exploracao_inicial.sql`.
- [ ] Criar `queries/02_receita_frete_sla.sql` (receita, ticket médio e impacto do frete por estado/categoria).
- [ ] Analisar SLA de entrega (prazo estimado vs. data real) e relação com `review_score`.
