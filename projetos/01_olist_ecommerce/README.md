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

## Análise de receita, frete e SLA (`02_receita_frete_sla.sql`)

Escopo: **96.470 pedidos** com status `delivered` e `order_delivered_customer_date` preenchida (descontados os 8 pedidos sem data de entrega).

### 1. Visão geral
- **Receita de produtos:** R$ 13.220.248,93
- **Total de frete:** R$ 2.198.145,90
- **Receita bruta total (produtos + frete):** R$ 15.418.394,83
- **Ticket médio:** R$ 159,83
- **Peso do frete no total:** 14,26%

### 2. Top 10 estados por receita de produtos

| Estado | Pedidos | Receita produtos | Frete médio / item | % Frete |
| :--- | ---: | ---: | ---: | ---: |
| SP | 40.494 | 5.066.562,98 | 15,11 | 12,17% |
| RJ | 12.350 | 1.759.651,13 | 20,91 | 14,39% |
| MG | 11.354 | 1.552.481,83 | 20,63 | 14,65% |
| RS | 5.344 | 728.718,47 | 21,61 | 15,39% |
| PR | 4.923 | 666.063,51 | 20,47 | 14,79% |
| SC | 3.546 | 507.012,13 | 21,51 | 14,81% |
| BA | 3.256 | 493.584,14 | 26,49 | 16,50% |
| DF | 2.080 | 296.498,41 | 21,07 | 14,34% |
| GO | 1.957 | 282.836,70 | 22,56 | 15,37% |
| ES | 1.995 | 268.643,45 | 22,03 | 15,43% |

- **Insight logístico:** SP concentra o maior volume e o menor peso relativo de frete (12,17%), enquanto estados mais distantes — como a BA (16,50% e frete médio de R$ 26,49) — sofrem maior fricção logística.

### 3. SLA de entrega vs. avaliação (`review_score`)

| Status de entrega | Pedidos | % Pedidos | Média de dias | Nota média (`review_score`) |
| :--- | ---: | ---: | ---: | ---: |
| No prazo | 88.644 | 91,89% | 10,4 | 4,29 |
| Atrasado | 7.826 | 8,11% | 31,1 | 2,57 |

- **Impacto do atraso:** os atrasos afetam 8,11% das entregas, quase triplicam o tempo médio até o cliente (10,4 → 31,1 dias) e derrubam a avaliação média em **1,72 ponto** (4,29 → 2,57).
- **Nota técnica:** na consulta de SLA, o `LEFT JOIN` com `order_reviews` pode gerar linhas duplicadas caso um pedido tenha mais de uma avaliação; a checagem de unicidade de `order_id` em `order_reviews` fica mapeada como validação complementar.

## Próximos passos
- [x] Executar e documentar `queries/01_exploracao_inicial.sql`.
- [x] Criar e documentar `queries/02_receita_frete_sla.sql` (receita, frete e SLA vs. `review_score`).
- [ ] Criar `queries/03_categorias_e_clientes.sql` (top categorias com `COALESCE`, taxa de recompra por `customer_unique_id` e sazonalidade mensal).

