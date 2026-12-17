

# Árvores Urbanas de Serra Talhada – PE

Pipeline reproduzível em R (`{targets}` + `{tarchetypes}` + `uvr`) para limpeza, anonimização, enriquecimento taxonômico (via `{flora}` / Flora e Funga do Brasil), análise geoespacial, estruturação em banco relacional **SQLite**, exportação de camadas **GeoJSON** otimizadas para mapas interativos com ícones, geração do projeto interativo **GeoLibre** ([`output/arvores_st.geolibre.json`](output/arvores_st.geolibre.json)) e reprodução dos gráficos e tabelas dos artigos originais do **Censo Arborístico de Serra Talhada – PE (2011–2012)**.

------------------------------------------------------------------------

## O Censo Arborístico de Serra Talhada – PE (2011–2012)

Os dados deste repositório têm origem no censo completo da arborização das calçadas da área urbana de **Serra Talhada – PE** (`07°59'31" S`, `38°17'54" W`, altitude de 429 m, Sertão do Pajeú, clima semiárido com temperatura média anual em torno de 32 °C), conduzido pela **Universidade Federal Rural de Pernambuco — Unidade Acadêmica de Serra Talhada (UFRPE/UAST)** com apoio financeiro da **Prefeitura Municipal de Serra Talhada (PMST / Secretaria de Obras)**.

### Como o censo foi realizado

Segundo a metodologia descrita nos dois artigos científicos originais (Lundgren, Silva & Almeida, 2013; Lundgren & Silva, 2013):

1.  **Coleta em campo (2011–2012)**: duas equipes compostas por três estagiários da UFRPE/UAST percorreram todas as ruas da zona urbana registrando exclusivamente **árvores localizadas em calçadas** com altura mínima de **0,30 m**.
2.  **Protocolo de numeração por rua**: em cada via, escolhia-se inicialmente um dos lados, medindo-se a distância do início da rua até a primeira árvore (numerada como 1) e, em seguida, o espaçamento até a árvore seguinte do mesmo lado; ao final da via, a equipe atravessava para o lado oposto mantendo a numeração contínua.
3.  **Variáveis registradas**: bairro, rua, número do imóvel, número identificador da árvore, nome comum da espécie, coordenadas geográficas (GPS), altura estimada, diâmetro da copa e espaçamento entre árvores adjacentes.
4.  **Medições dendrométricas**:
    - **Diâmetro da copa**: medido diretamente com trena simples; para o cálculo da área de cobertura vegetal, assumiu-se projeção circular da copa (`A = pi * (D / 2)^2`).
    - **Altura**: estimada pelo método visual de sobreposição de intervalos (um observador enquadra a altura conhecida de um segundo estagiário posicionado junto ao tronco entre os dedos polegar e indicador, contando quantos intervalos cobrem a altura total da árvore — técnica validada por Silva et al., 2012).
    - **Podas drásticas**: árvores com remoção completa de folhas e galhos finos (restando apenas tronco/galhos grossos) foram registradas com cobertura nula/mínima.
5.  **Identificação botânica**: quando a espécie não era reconhecida em campo, registrava-se como *Não identificada* e coletavam-se folhas, frutos e flores (quando disponíveis) para posterior identificação no laboratório da UFRPE.
6.  **Georreferenciamento e correção posicional**: os pontos coletados em GPS portátil (margem de erro aproximada de 30 m) foram transferidos via **GPS TrackMaker**, tabulados em **Excel** e importados no **ArcGIS 9.2** sobre a base urbana de imóveis georreferenciados. Cada ponto foi editado manualmente e posicionado em frente ao respectivo imóvel com auxílio do número predial e da distância entre árvores.
7.  **Delimitação dos bairros e classes sociais (Artigo 2)**: os limites dos bairros foram demarcados sobre imagens aéreas do Google Earth seguindo as leis municipais de 1989 a 1995 (catalogadas por Lima Filho, 2000). A divisão em **quatro classes sociais (A, B, C e D)** combinou critérios de infraestrutura urbana (Bezerra & Lima, 2011) e a **área média dos terrenos** estimada em três quarteirões sorteados aleatoriamente por bairro:
    - **Classe A** (`>= 200 m²`): AABB (incluindo Várzea).
    - **Classe B** (`150 a 200 m²`): Nossa Senhora da Penha (Centro), São Cristóvão (incluindo Bomba) e Nossa Senhora da Conceição (IPSEP).
    - **Classe C** (`100 a 150 m²`): Bom Jesus (incluindo Alto Bom Jesus), São Sebastião, CAGEPE, Tancredo Neves e Caxixola.
    - **Classe D** (`< 100 m²`): Mutirão (e Cachoeira no mapa do Artigo 2).

### Principais conclusões dos artigos originais

- **Forte dominância de exóticas**: cerca de 91% de toda a arborização urbana concentra-se em apenas três espécies exóticas — *Ficus benjamina* (ficus), *Azadirachta indica* (nim indiano) e *Acacia podalyriifolia* (acácia) — o que favorece pragas (como a mosca-branca no ficus) e reduz a oferta de recursos para a fauna local.
- **Impacto da poda/topiaria no sombreamento**: o hábito disseminado de podas constantes e topiarias mantém a maioria das árvores abaixo de 4 m de altura e com copas reduzidas; espécies nativas tendem a sofrer menos podas sistemáticas e apresentam copas médias maiores.
- **Desigualdade socioespacial**: os indicadores de arborização (altura, área de cobertura, adensamento por quilômetro de calçada e índice de diversidade de Shannon `H'`) acompanham diretamente as classes sociais, com os maiores valores na Classe A e os menores na Classe D.

------------------------------------------------------------------------

## Resumo do Conjunto Processado

| Indicador | Valor |
|----|---:|
| Total de árvores georreferenciadas | 8.275 |
| Espécies identificadas (resolvidas no `{flora}`) | 49 (47) |
| Espécies endêmicas do Brasil (`{flora}`) | 7 (63 indivíduos) |
| Espécies ameaçadas MMA 2022 (`EN`) | 1 (*Paubrasilia echinata* — 30 indivíduos) |
| Árvores com poda drástica (`copa <= 0,07 m` ou anotação) | 319 (3,85%) |
| Altura média / diâmetro médio de copa | 3,91 m / 3,78 m |
| Cobertura arbórea bruta (soma das copas) | 116.843,8 m² |
| Cobertura arbórea líquida (união espacial sem sobreposição) | 111.784,5 m² (sobreposição de 4,33%) |

------------------------------------------------------------------------

## Reprodução dos Gráficos e Tabelas dos Artigos

Os gráficos e tabelas abaixo são reproduzidos diretamente pela etapa literária [`reproducao_artigos.qmd`](reproducao_artigos.qmd) (`tarchetypes::tar_tangle()`) e pelas `VIEW`s SQL criadas em [`output/arvores_st.sqlite`](output/arvores_st.sqlite), com este `README.md` gerado automaticamente via Quarto (`format: gfm`).

### Parte I — Cobertura Arbórea e Composição de Espécies (Artigo 1)

<details>
<summary><strong>Figura 1 (Artigo 1, Fig. 2) — Recorte do bairro São Cristóvão com área circular real das copas</strong></summary>

![Recorte do bairro São Cristóvão com copas em escala métrica real](output/figuras/mapa_sao_cristovao_copas.png)

</details>

<details>
<summary><strong>Tabela 1 (Artigo 1, Tab. 1) — Variedade de espécies encontradas em Serra Talhada (SQLite: <code>vw_variedade_especies</code>)</strong></summary>

| Nome científico | Nome comum | Família | Qt. | % | Origem |
|:---|:---|:---|---:|---:|:---|
| *Ficus benjamina L.* | Ficus Benjamim | Moraceae | 5.629 | 68,02% | Exótica |
| *Azadirachta indica A.Juss.* | Nim indiano | Meliaceae | 1.236 | 14,94% | Exótica |
| *Acacia podalyriifolia A.Cunn. ex G.Don* | Acácia | Fabaceae | 663 | 8,01% | Exótica |
| *Erythrina variegata L.* | Brasileirinho | Fabaceae | 164 | 1,98% | Exótica |
| *Terminalia catappa L.* | Castanhola | Combretaceae | 96 | 1,16% | Exótica |
| *Prosopis juliflora (Sw.) DC.* | Algaroba | Fabaceae | 63 | 0,76% | Exótica |
| *Cola acuminata (P.Beauv.) Schott & Endl.* | Cola | Malvaceae | 37 | 0,45% | Exótica |
| *Adenanthera pavonina L.* | Olho-de-pombo | Fabaceae | 36 | 0,44% | Exótica |
| *Albizia julibrissin Durazz.* | Albizia | Fabaceae | 26 | 0,31% | Exótica |
| *Talipariti pernambucense (Arruda) Bovini* | Algodão-da-praia | Malvaceae | 21 | 0,25% | Exótica |
| *Delonix regia (Bojer ex Hook.) Raf.* | Flamboyant | Fabaceae | 18 | 0,22% | Exótica |
| *Tamarindus indica L.* | Tamarindo | Fabaceae | 18 | 0,22% | Exótica |
| *Mangifera indica L.* | Mangueira | Anacardiaceae | 13 | 0,16% | Exótica |
| *Roystonea oleracea (Jacq.) O.F.Cook* | Palmeira imperial | Arecaceae | 13 | 0,16% | Exótica |
| *Carica papaya L.* | Mamoeiro | Caricaceae | 10 | 0,12% | Exótica |
| *Syzygium cumini (L.) Skeels* | Azeitona | Myrtaceae | 3 | 0,04% | Exótica |
| *Corymbia citriodora (Hook.) K.D.Hill & L.A.S.Johnson* | Eucalipto | Myrtaceae | 3 | 0,04% | Exótica |
| *Citrus sinensis (L.) Osbeck* | Laranjeira | Rutaceae | 3 | 0,04% | Exótica |
| *Persea americana Mill.* | Abacateiro | Lauraceae | 2 | 0,02% | Exótica |
| *Citrus limon (L.) Osbeck* | Limoeiro | Rutaceae | 2 | 0,02% | Exótica |
| *Pinus elliottii Engelm.* | Pinus | Pinaceae | 2 | 0,02% | Exótica |
| *Berberis aristata DC.* | Açafrão | Berberidaceae | 1 | 0,01% | Exótica |
| *Spondias dulcis Parkinson* | Cajarana | Anacardiaceae | 1 | 0,01% | Exótica |
| *Casuarina equisetifolia L.* | Casuarina | Casuarinaceae | 1 | 0,01% | Exótica |
| *Cassia fistula L.* | Chuva-de-ouro | Fabaceae | 1 | 0,01% | Exótica |
| *Plumeria rubra L.* | Jasmim-manga | Apocynaceae | 1 | 0,01% | Exótica |
| *Leucaena leucocephala (Lam.) de Wit* | Leucena | Fabaceae | 1 | 0,01% | Exótica |
| *Annona squamosa L.* | Pinha | Annonaceae | 1 | 0,01% | Exótica |
| *Manilkara zapota (L.) P.Royen* | Sapoti | Sapotaceae | 1 | 0,01% | Exótica |
| *Paubrasilia echinata (Lam.) Gagnon, H.C.Lima & G.P.Lewis* | Pau-Brasil | Fabaceae | 30 | 0,36% | Nativa do Brasil |
| *Duranta erecta L.* | Pingo de ouro | Verbenaceae | 18 | 0,22% | Nativa do Brasil |
| *Psidium guajava L.* | Goiabeira | Myrtaceae | 11 | 0,13% | Nativa do Brasil |
| *Clitoria fairchildiana R.A.Howard* | Sombreiro | Fabaceae | 9 | 0,11% | Nativa do Brasil |
| *Pachira aquatica Aubl.* | Pachira | Malvaceae | 7 | 0,08% | Nativa do Brasil |
| *Cocos nucifera L.* | Coqueiro | Arecaceae | 2 | 0,02% | Nativa do Brasil |
| *Schinus terebinthifolia Raddi* | Aroeira | Anacardiaceae | 1 | 0,01% | Nativa do Brasil |
| *Anacardium occidentale L.* | Cajueiro | Anacardiaceae | 1 | 0,01% | Nativa do Brasil |
| *Sterculia apetala (Jacq.) H.Karst.* | Chicha | Malvaceae | 1 | 0,01% | Nativa do Brasil |
| *Genipa americana L.* | Genipapo | Rubiaceae | 1 | 0,01% | Nativa do Brasil |
| *Bauhinia forficata Link* | Mororó | Fabaceae | 17 | 0,21% | Nativa da Caatinga |
| *Moquilea tomentosa Benth.* | Oiti | Chrysobalanaceae | 13 | 0,16% | Nativa da Caatinga |
| *Tabebuia aurea (Silva Manso) Benth. & Hook.f. ex S.Moore* | Craibeira | Bignoniaceae | 12 | 0,15% | Nativa da Caatinga |
| *Mimosa caesalpiniifolia Benth.* | Sabiá | Fabaceae | 6 | 0,07% | Nativa da Caatinga |
| *Spondias purpurea L.* | Siriguela | Anacardiaceae | 5 | 0,06% | Nativa da Caatinga |
| *Spondias tuberosa Arruda* | Umbuzeiro | Anacardiaceae | 3 | 0,04% | Nativa da Caatinga |
| *Cenostigma pyramidale (Tul.) Gagnon & G.P.Lewis* | Catingueira | Fabaceae | 1 | 0,01% | Nativa da Caatinga |
| *Calliandra brevipes Benth.* | Esponja | Fabaceae | 1 | 0,01% | Nativa da Caatinga |
| *Cereus jamacaru DC.* | Mandacaru | Cactaceae | 1 | 0,01% | Nativa da Caatinga |
| *Aspidosperma pyrifolium Mart. & Zucc.* | Pereiro | Apocynaceae | 1 | 0,01% | Nativa da Caatinga |
| — | Não identificada | — | 64 | 0,77% | Não identificada |
| — | Não identificada (Fabaceae) | Fabaceae | 4 | 0,05% | Não identificada |

</details>

<details>
<summary><strong>Figura 2 (Artigo 1, Fig. 3) — Histogramas das áreas de cobertura (m²): árvores nativas e exóticas</strong></summary>

![Histogramas das áreas de cobertura das árvores nativas e exóticas](output/figuras/histogramas_cobertura_nativas_exoticas.png)

</details>

<details>
<summary><strong>Tabela 2 (Artigo 1, Tab. 2) — Estatística descritiva da área de cobertura (m²) das árvores nativas e exóticas (SQLite: <code>vw_estatisticas_origem</code>)</strong></summary>

| Grupo | Nº árvores | Média (m²) | Mediana (m²) | Moda (m²) | Variância | Desvio padrão | Máximo | Mínimo | 1º Quartil | 3º Quartil |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Nativas (Total) | 141 | 16,24 | 11,95 | 10,46 | 294,66 | 17,17 | 87,09 | 0,00 | 5,31 | 20,27 |
| Nativa da Caatinga | 60 | 20,70 | 13,86 | 25,52 | 534,41 | 23,12 | 87,09 | 0,00 | 4,62 | 25,52 |
| Nativa do Brasil | 81 | 12,94 | 10,46 | 10,46 | 95,58 | 9,78 | 43,01 | 0,00 | 5,31 | 18,10 |
| Exóticas | 8.066 | 14,10 | 10,46 | 10,46 | 205,10 | 14,32 | 363,73 | 0,00 | 5,31 | 18,70 |

</details>

### Parte II — Distribuição por Classes Sociais (Artigo 2)

<details>
<summary><strong>Tabela 3 (Artigo 2, Tab. 5) — Quantidade de indivíduos das espécies arbóreas por classe social (SQLite: <code>vw_especies_por_classe</code>)</strong></summary>

| Nome comum | Nome científico | Origem | Classe A | Classe B | Classe C | Classe D | Total |
|:---|:---|:---|---:|---:|---:|---:|---:|
| Abacateiro | *Persea americana Mill.* | Exótica | 0 | 2 | 0 | 0 | 2 |
| Acácia | *Acacia podalyriifolia A.Cunn. ex G.Don* | Exótica | 136 | 298 | 225 | 4 | 663 |
| Albizia | *Albizia julibrissin Durazz.* | Exótica | 6 | 10 | 10 | 0 | 26 |
| Algaroba | *Prosopis juliflora (Sw.) DC.* | Exótica | 7 | 46 | 8 | 2 | 63 |
| Algodão-da-praia | *Talipariti pernambucense (Arruda) Bovini* | Exótica | 9 | 9 | 3 | 0 | 21 |
| Aroeira | *Schinus terebinthifolia Raddi* | Nativa do Brasil | 0 | 1 | 0 | 0 | 1 |
| Azeitona | *Syzygium cumini (L.) Skeels* | Exótica | 0 | 2 | 0 | 1 | 3 |
| Açafrão | *Berberis aristata DC.* | Exótica | 0 | 1 | 0 | 0 | 1 |
| Brasileirinho | *Erythrina variegata L.* | Exótica | 30 | 44 | 84 | 6 | 164 |
| Cajarana | *Spondias dulcis Parkinson* | Exótica | 0 | 0 | 0 | 1 | 1 |
| Cajueiro | *Anacardium occidentale L.* | Nativa do Brasil | 0 | 1 | 0 | 0 | 1 |
| Castanhola | *Terminalia catappa L.* | Exótica | 6 | 68 | 21 | 1 | 96 |
| Casuarina | *Casuarina equisetifolia L.* | Exótica | 1 | 0 | 0 | 0 | 1 |
| Catingueira | *Cenostigma pyramidale (Tul.) Gagnon & G.P.Lewis* | Nativa da Caatinga | 1 | 0 | 0 | 0 | 1 |
| Chicha | *Sterculia apetala (Jacq.) H.Karst.* | Nativa do Brasil | 0 | 0 | 1 | 0 | 1 |
| Chuva-de-ouro | *Cassia fistula L.* | Exótica | 0 | 1 | 0 | 0 | 1 |
| Cola | *Cola acuminata (P.Beauv.) Schott & Endl.* | Exótica | 13 | 5 | 19 | 0 | 37 |
| Coqueiro | *Cocos nucifera L.* | Nativa do Brasil | 2 | 0 | 0 | 0 | 2 |
| Craibeira | *Tabebuia aurea (Silva Manso) Benth. & Hook.f. ex S.Moore* | Nativa da Caatinga | 8 | 3 | 1 | 0 | 12 |
| Esponja | *Calliandra brevipes Benth.* | Nativa da Caatinga | 0 | 1 | 0 | 0 | 1 |
| Eucalipto | *Corymbia citriodora (Hook.) K.D.Hill & L.A.S.Johnson* | Exótica | 2 | 1 | 0 | 0 | 3 |
| Ficus Benjamim | *Ficus benjamina L.* | Exótica | 1.268 | 2.581 | 1.643 | 137 | 5.629 |
| Flamboyant | *Delonix regia (Bojer ex Hook.) Raf.* | Exótica | 8 | 9 | 1 | 0 | 18 |
| Genipapo | *Genipa americana L.* | Nativa do Brasil | 0 | 1 | 0 | 0 | 1 |
| Goiabeira | *Psidium guajava L.* | Nativa do Brasil | 1 | 7 | 3 | 0 | 11 |
| Jasmim-manga | *Plumeria rubra L.* | Exótica | 0 | 1 | 0 | 0 | 1 |
| Laranjeira | *Citrus sinensis (L.) Osbeck* | Exótica | 0 | 3 | 0 | 0 | 3 |
| Leucena | *Leucaena leucocephala (Lam.) de Wit* | Exótica | 1 | 0 | 0 | 0 | 1 |
| Limoeiro | *Citrus limon (L.) Osbeck* | Exótica | 0 | 1 | 1 | 0 | 2 |
| Mamoeiro | *Carica papaya L.* | Exótica | 2 | 5 | 3 | 0 | 10 |
| Mandacaru | *Cereus jamacaru DC.* | Nativa da Caatinga | 0 | 1 | 0 | 0 | 1 |
| Mangueira | *Mangifera indica L.* | Exótica | 2 | 5 | 6 | 0 | 13 |
| Mororó | *Bauhinia forficata Link* | Nativa da Caatinga | 16 | 0 | 1 | 0 | 17 |
| Nim indiano | *Azadirachta indica A.Juss.* | Exótica | 325 | 536 | 337 | 38 | 1.236 |
| Oiti | *Moquilea tomentosa Benth.* | Nativa da Caatinga | 5 | 8 | 0 | 0 | 13 |
| Olho-de-pombo | *Adenanthera pavonina L.* | Exótica | 6 | 18 | 12 | 0 | 36 |
| Pachira | *Pachira aquatica Aubl.* | Nativa do Brasil | 5 | 2 | 0 | 0 | 7 |
| Palmeira imperial | *Roystonea oleracea (Jacq.) O.F.Cook* | Exótica | 2 | 9 | 2 | 0 | 13 |
| Pau-Brasil | *Paubrasilia echinata (Lam.) Gagnon, H.C.Lima & G.P.Lewis* | Nativa do Brasil | 12 | 14 | 4 | 0 | 30 |
| Pereiro | *Aspidosperma pyrifolium Mart. & Zucc.* | Nativa da Caatinga | 0 | 1 | 0 | 0 | 1 |
| Pingo de ouro | *Duranta erecta L.* | Nativa do Brasil | 17 | 1 | 0 | 0 | 18 |
| Pinha | *Annona squamosa L.* | Exótica | 0 | 1 | 0 | 0 | 1 |
| Pinus | *Pinus elliottii Engelm.* | Exótica | 1 | 1 | 0 | 0 | 2 |
| Sabiá | *Mimosa caesalpiniifolia Benth.* | Nativa da Caatinga | 4 | 2 | 0 | 0 | 6 |
| Sapoti | *Manilkara zapota (L.) P.Royen* | Exótica | 1 | 0 | 0 | 0 | 1 |
| Siriguela | *Spondias purpurea L.* | Nativa da Caatinga | 0 | 4 | 1 | 0 | 5 |
| Sombreiro | *Clitoria fairchildiana R.A.Howard* | Nativa do Brasil | 5 | 3 | 1 | 0 | 9 |
| Tamarindo | *Tamarindus indica L.* | Exótica | 5 | 12 | 1 | 0 | 18 |
| Umbuzeiro | *Spondias tuberosa Arruda* | Nativa da Caatinga | 1 | 1 | 0 | 1 | 3 |
| Não identificada | — | Não identificada | 32 | 18 | 13 | 1 | 64 |
| Não identificada (Fabaceae) | — | Não identificada | 0 | 4 | 0 | 0 | 4 |

</details>

<details>
<summary><strong>Tabela 4 (Artigo 2, Tab. 7) — Estatísticas descritivas para altura e cobertura por classe social (SQLite: <code>vw_estatisticas_classe_social</code>)</strong></summary>

| Classe social | Índices | Estatísticas descritivas |
|:--:|:---|:---|
| A | Altura (m) | Média: 4.20 · Moda: 5.19 · Mediana: 3.83 · Var: 2.84 · DP: 1.69 · Máx: 23.76 · Mín: 0.30 |
| A | Cobertura (m²) | Média: 16.34 · Moda: 0.00 · Mediana: 12.60 · Var: 230.73 · DP: 15.19 · Máx: 120.18 · Mín: 0.00 |
| B | Altura (m) | Média: 3.74 · Moda: 3.71 · Mediana: 3.70 · Var: 1.46 · DP: 1.21 · Máx: 23.00 · Mín: 0.20 |
| B | Cobertura (m²) | Média: 13.49 · Moda: 10.46 · Mediana: 10.46 · Var: 186.90 · DP: 13.67 · Máx: 201.06 · Mín: 0.00 |
| C | Altura (m) | Média: 3.98 · Moda: 5.19 · Mediana: 3.74 · Var: 2.02 · DP: 1.42 · Máx: 10.44 · Mín: 0.21 |
| C | Cobertura (m²) | Média: 13.41 · Moda: 0.00 · Mediana: 10.46 · Var: 215.76 · DP: 14.69 · Máx: 363.73 · Mín: 0.00 |
| D | Altura (m) | Média: 3.42 · Moda: 3.20 · Mediana: 3.28 · Var: 1.35 · DP: 1.16 · Máx: 6.57 · Mín: 0.30 |
| D | Cobertura (m²) | Média: 12.90 · Moda: 0.00 · Mediana: 10.21 · Var: 158.41 · DP: 12.59 · Máx: 96.94 · Mín: 0.00 |

</details>

------------------------------------------------------------------------

## Tratamento, Anonimização e Enriquecimento Aplicados

- **Anonimização**: remoção das colunas `rua` e `no_da_casa` para evitar identificação direta de residências.
- **Correção de inconsistências validadas pelos artigos**:
  - `arv_id == 4352` (AABB, Acácia): erro de vírgula decimal em `copa_diametro_m` (`577` m → `5,77` m), validado pelo máximo da Classe A na Tabela 7 do Artigo 2 (`120,18 m²`).
  - `altura_m == 0` em 2 registros com copa \> 2 m convertido para `NA` (altura mínima medida no censo foi `0,30 m`).
  - Valor sentinela `copa_diametro_m == 0,07` m (319 árvores) sinalizado explicitamente na coluna `poda_drastica`.
  - Coordenadas brutas renomeadas para `utm_x`/`utm_y` (`EPSG:31984`, SIRGAS 2000 / UTM 24S) e reprojetadas para `longitude`/`latitude` em WGS84 (`EPSG:4326`).
- **Padronização de bairros sem perda socioespacial**: distinção entre `bairro_oficial` e `bairro_censo`, preservando **CAGEPE** (Classe C) separado de **Mutirão** (Classe D), ambos pertencentes ao bairro oficial *José Tomé de Souza*.
- **Enriquecimento taxonômico via `{flora}`**: atualização de sinonímias (*Paubrasilia echinata*, *Cenostigma pyramidale*, *Moquilea tomentosa*, *Talipariti pernambucense*, *Sterculia apetala*), família (APG IV), gênero, ID Flora do Brasil, estabelecimento, endemismo, domínios fitogeográficos, ocorrência por UF e em Pernambuco, forma de vida, habitat, tipo de vegetação, nomes vernaculares limpos e categoria de ameaça (CNCFlora / MMA 2022).
- **Análise espacial das copas e vizinhança**: cálculo em `EPSG:31984` da **cobertura líquida sem sobreposição de copas** (`sf::st_union()` — resolvendo a limitação apontada no Artigo 1) e da distância euclidiana até a árvore mais próxima (`dist_vizinho_m`).

------------------------------------------------------------------------

## Estrutura do Projeto

``` text
arvores-st/
├── _targets.R                  # Definição declarativa do pipeline {targets}
├── reproducao_artigos.qmd      # Etapa de gráficos e tabelas via tarchetypes::tar_tangle()
├── README.qmd                  # Fonte Quarto (format: gfm) que gera README.md via tar_quarto()
├── README.md                   # Documentação renderizada em GitHub Flavored Markdown
├── R/
│   ├── referencias.R           # Tabelas curadas de classes sociais, bairros e espécies
│   ├── functions.R             # Limpeza, enriquecimento {flora}, geometrias sf e resumos
│   ├── database.R              # DDL, dicionário de dados (labels), views SQLite e exportação
│   ├── graficos.R              # Reprodução dos gráficos dos artigos com ggplot2 + patchwork
│   └── geolibre_projeto.R      # Montagem e exportação do mapa interativo GeoLibre
├── data/
│   └── Arvores de Serra Talhada1.ods   # Planilha original (não versionada no Git)
├── reference/                  # Artigos científicos originais (não versionados no Git)
├── output/
│   ├── arvores_st.sqlite       # Banco relacional SQLite (tabelas, FKs, labels e 6 views)
│   ├── arvores_st.geolibre.json# Projeto interativo GeoLibre (9 camadas + legenda)
│   ├── arvores.geojson         # Pontos RFC 7946 prontos para ícones e popups
│   ├── arvores_copas.geojson   # Polígonos circulares das copas em escala real
│   ├── bairros_resumo.geojson  # Contornos dos bairros com indicadores ecológicos
│   ├── arvores.parquet         # Camada geoespacial completa em GeoParquet
│   └── figuras/
│       ├── mapa_sao_cristovao_copas.png
│       └── histogramas_cobertura_nativas_exoticas.png
├── uvr.toml                    # Manifesto de dependências R
└── uvr.lock                    # Lockfile reproduzível
```

------------------------------------------------------------------------

## Produtos Gerados (`output/`)

### 1. Banco de Dados Relacional (`output/arvores_st.sqlite`)

Banco SQLite normalizado com `PRAGMA foreign_keys = ON`, chaves primárias, chaves estrangeiras validadas (`PRAGMA foreign_key_check`), índices, tabela de labels/metadados e **6 views**:

- **Tabelas**: `classes_sociais` (4), `bairros` (10), `especies` (51), `sinonimos_bairros` (16), `sinonimos_especies` (97), `arvores` (8.275), `bairros_resumo` (10), `classes_sociais_resumo` (4) e `dicionario_dados` (84 colunas com `label`, `tipo`, `unidade` e `descricao`).
- **Views analíticas e dos artigos**:
  - `vw_arvores_completa` e `vw_bairros_completa`
  - `vw_variedade_especies` (Artigo 1, Tabela 1)
  - `vw_estatisticas_origem` (Artigo 1, Tabela 2)
  - `vw_especies_por_classe` (Artigo 2, Tabela 5)
  - `vw_estatisticas_classe_social` (Artigo 2, Tabela 7)

### 2. Projeto Interativo GeoLibre (`output/arvores_st.geolibre.json`)

Projeto portável compatível com [GeoLibre Web](https://web.geolibre.app/), GeoLibre Desktop e `{geolibre}` em R, com **9 camadas alternáveis**, legenda, enquadramento automático em Serra Talhada e descrição completa + dados taxonômicos (`{flora}`), dendrométricos e socioespaciais ao clicar em cada ponto:

1.  `Bairros — Diversidade (Shannon)` (coroplético por índice de Shannon)
2.  `Copas das Árvores (Área Real)` (polígonos reais das copas, pronto para extrusão 3D por `altura_m`)
3.  `Mapa de Calor — Densidade Arbórea` (heatmap)
4.  `Árvores — Exóticas` (8.066)
5.  `Árvores — Não identificadas` (68)
6.  `Árvores — Nativas do Brasil` (81)
7.  `Árvores — Nativas da Caatinga` (60)
8.  `Destaque — Pau-Brasil (Ameaçada EN)` (30)
9.  `Destaque — Podas Drásticas` (319)

### 3. GeoJSON para Mapas Interativos com Ícones

Todos os GeoJSON seguem **RFC 7946** (`EPSG:4326`, precisão de 6 casas decimais) com `id` inteiro no nível raiz de cada `Feature`:

- `output/arvores.geojson`: inclui `icone_tipo` (`arvore`, `podada`, `palmeira`, `cacto`, `conifera`, `arbusto`, `indefinida`), `escala_icone` (`0.55`–`1.80`), `cor_origem`, `cor_classe`, `label` e `popup_html`.
- `output/arvores_copas.geojson`: polígonos circulares simplificados das copas com `cor_origem`, `altura_m` e `area_copa_m2`.
- `output/bairros_resumo.geojson`: envoltórias côncavas dos bairros com indicadores de diversidade, cobertura e sobreposição.

------------------------------------------------------------------------

## Como Reproduzir

### Pré-requisitos

- [`uvr`](https://github.com/nbafrank/uvr) instalado e [Quarto CLI](https://quarto.org/) disponível no `PATH`.
- Planilha bruta `data/Arvores de Serra Talhada1.ods` presente em `data/` (não versionada por conter endereços residenciais originais antes da anonimização).

### Execução do pipeline

``` bash
# 1. Sincronizar dependências do ambiente R
uvr sync

# 2. Ativar o ambiente do projeto
source .uvr/activate

# 3. Validar e executar o pipeline {targets} (inclui tar_tangle + renderização do README.md)
Rscript -e "targets::tar_validate(); targets::tar_make()"
```

### Visualização e consultas no R

``` r
# Abrir o projeto GeoLibre no visualizador do RStudio/Positron
geolibre::geolibre(geolibre::load_project("output/arvores_st.geolibre.json"))

# Exportar página HTML independente
geolibre::to_html(targets::tar_read(mapa_geolibre), "output/arvores_st.html")

# Consultar qualquer view no SQLite
con <- DBI::dbConnect(RSQLite::SQLite(), "output/arvores_st.sqlite")
DBI::dbGetQuery(con, "SELECT * FROM vw_estatisticas_classe_social")
DBI::dbDisconnect(con)
```

------------------------------------------------------------------------

## Referências

- **LUNDGREN, W. J. C.; SILVA, L. F. da; ALMEIDA, A. Q. de.** *Influência das espécies exóticas arbóreas urbanas na área de cobertura da cidade de Serra Talhada – PE*. Revista da Sociedade Brasileira de Arborização Urbana (REVSBAU), ISSN 1980-7694, aceito em 2013.
- **LUNDGREN, W. J. C.; SILVA, L. F. da.** *Correlação entre índices das árvores e classes sociais na cidade de Serra Talhada – PE*. Revista da Sociedade Brasileira de Arborização Urbana (REVSBAU), ISSN 1980-7694, aceito em 2013.
- **CARVALHO, G.** `{flora}`: Tools for interacting with the Brazilian Flora 2020 database. Disponível em: https://github.com/gustavobio/flora.
- **OPENGEOS.** `{geolibre}`: R interface to GeoLibre GIS. Disponível em: https://github.com/opengeos/geolibre-r.
- **LANDAU, W. M.** `{targets}` e `{tarchetypes}`: Dynamic Function-Oriented Make-Like Declarative Pipelines for R.
