

# Árvores Urbanas de Serra Talhada – PE

[![Datasette Lite](https://img.shields.io/badge/abrir_tabela_no-Datasette_Lite-blue?style=flat)](https://lite.datasette.io/?install=datasette-cluster-map&parquet=https://github.com/vyctor-oliveira/arvores-st/blob/main/output/arvores.parquet&metadata=https://github.com/vyctor-oliveira/arvores-st/blob/main/metadata.json#/data/arvores) [![GeoLibre](https://img.shields.io/badge/editar_mapa_no-GeoLibre-blue?style=flat)](https://web.geolibre.app/?data=https://raw.githubusercontent.com/vyctor-oliveira/arvores-st/main/output/arvores.geojson)

Pipeline reproduzível em R (`{targets}` + `{tarchetypes}` + `uvr`) para limpeza, anonimização, enriquecimento taxonômico (`{flora}` / Flora e Funga do Brasil), estruturação em banco relacional **SQLite**, exportação de camadas **GeoJSON** prontas para ícones, geração do projeto interativo **GeoLibre** ([`output/arvores_st.geolibre.json`](output/arvores_st.geolibre.json)) e reprodução dos gráficos e tabelas dos artigos originais do **Censo Arborístico de Serra Talhada – PE (2011–2012)**.

## Sobre o Censo Arborístico (2011–2012)

Os dados provêm do censo completo das árvores em calçadas da zona urbana de Serra Talhada – PE, conduzido pela **UFRPE/UAST** com apoio da **Prefeitura Municipal de Serra Talhada** entre 2011 e 2012 (Lundgren, Silva & Almeida, 2013; Lundgren & Silva, 2013). A metodologia completa de campo, georreferenciamento e classificação socioespacial está documentada na [página do Censo Arborístico na Wiki](https://github.com/vyctor-oliveira/arvores-st/wiki/Censo-Arboristico).

## Resumo dos Dados Processados

| Indicador | Valor |
|:---|---:|
| Total de árvores georreferenciadas | 8.275 |
| Bairros do censo (bairros oficiais) | 10 (9) |
| Espécies identificadas (resolvidas no `{flora}`) | 49 (47) |
| Espécies endêmicas do Brasil (`{flora}`) | 7 (63 indivíduos) |
| Espécies ameaçadas MMA 2022 (`EN`) | 1 (*Paubrasilia echinata* — 30 indivíduos) |
| Árvores com poda drástica | 319 (3,85%) |
| Altura média / diâmetro médio de copa | 3,91 m / 3,78 m |
| Cobertura arbórea bruta / líquida | 116.843,8 m² / 111.158,8 m² (sobreposição: 4,87%) |

## Documentação Completa na Wiki

As tabelas completas, gráficos reproduzidos, dicionário de dados do SQLite e guias do mapa interativo foram organizados na **[Wiki do repositório](https://github.com/vyctor-oliveira/arvores-st/wiki)** (gerada a partir do projeto Quarto em [`wiki-src/`](wiki-src/)):

- [Início da Wiki](https://github.com/vyctor-oliveira/arvores-st/wiki/Home) — visão geral e navegação
- [O Censo Arborístico](https://github.com/vyctor-oliveira/arvores-st/wiki/Censo-Arboristico) — metodologia de campo (2011–2012), georreferenciamento e conclusões
- [Cobertura e Espécies (Artigo 1)](https://github.com/vyctor-oliveira/arvores-st/wiki/Cobertura-e-Especies) — mapa de São Cristóvão, histogramas e tabelas `vw_estatisticas_origem` / `vw_variedade_especies`
- [Classes Sociais e Bairros (Artigo 2)](https://github.com/vyctor-oliveira/arvores-st/wiki/Classes-Sociais-e-Bairros) — indicadores por classe A–D, bairros e tabelas `vw_estatisticas_classe_social` / `vw_especies_por_classe`
- [Enriquecimento com `{flora}`](https://github.com/vyctor-oliveira/arvores-st/wiki/Enriquecimento-Flora) — sinonímias aceitas, endemismo, ameaça MMA e correções de qualidade
- [Banco de Dados SQLite](https://github.com/vyctor-oliveira/arvores-st/wiki/Banco-de-Dados-SQLite) — diagrama ER, chaves estrangeiras, 6 views e dicionário de 84 colunas
- [Mapa Interativo e GeoJSON](https://github.com/vyctor-oliveira/arvores-st/wiki/Mapa-Interativo-e-GeoJSON) — projeto GeoLibre (9 camadas) e GeoJSON RFC 7946 para ícones
- [Pipeline e Reprodução](https://github.com/vyctor-oliveira/arvores-st/wiki/Pipeline-e-Reproducao) — arquitetura `{targets}` + `tar_tangle()` + Quarto e publicação da Wiki

## Produtos em `output/`

- `output/arvores_st.sqlite` — banco relacional SQLite (9 tabelas, FKs, labels e 6 views)
- `output/arvores_st.geolibre.json` — projeto interativo GeoLibre (9 camadas + legenda)
- `output/arvores.geojson`, `output/arvores_copas.geojson`, `output/bairros_resumo.geojson` — GeoJSON RFC 7946 prontos para mapa com ícones
- `output/arvores.parquet` — camada espacial em GeoParquet
- `output/figuras/` — figuras reproduzidas dos artigos (`ggplot2` + `patchwork`)
- `metadata.json` — metadados do Datasette Lite com 13 *canned queries* e `datasette-cluster-map`

## Início Rápido

``` bash
uvr sync
source .uvr/activate
Rscript -e "targets::tar_validate(); targets::tar_make()"
```

## Referências

- **LUNDGREN, W. J. C.; SILVA, L. F. da; ALMEIDA, A. Q. de.** *Influência das espécies exóticas arbóreas urbanas na área de cobertura da cidade de Serra Talhada – PE*. REVSBAU, ISSN 1980-7694, 2013.
- **LUNDGREN, W. J. C.; SILVA, L. F. da.** *Correlação entre índices das árvores e classes sociais na cidade de Serra Talhada – PE*. REVSBAU, ISSN 1980-7694, 2013.
