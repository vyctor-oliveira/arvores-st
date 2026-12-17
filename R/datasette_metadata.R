exportar_datasette_metadata <- function(banco_sqlite, caminho = "metadata.json") {
  con <- DBI::dbConnect(RSQLite::SQLite(), banco_sqlite)
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  dic <- DBI::dbGetQuery(con, "SELECT * FROM dicionario_dados ORDER BY tabela, rowid;")
  bairros_espaciais <- DBI::dbGetQuery(
    con,
    "SELECT bairro_id, indice_shannon, area_copa_liquida_m2, sobreposicao_copa_pct, dist_vizinho_mediana_m FROM bairros_resumo ORDER BY bairro_id;"
  )
  classes_espaciais <- DBI::dbGetQuery(
    con,
    "SELECT c.classe_social, c.calcadas_km, r.indice_shannon, r.area_copa_liquida_m2, r.sobreposicao_copa_pct FROM classes_sociais c JOIN classes_sociais_resumo r ON c.classe_social = r.classe_social ORDER BY c.classe_social;"
  )

  cte_bairros_esp <- paste(
    sprintf(
      "  SELECT %d AS bairro_id, %.3f AS indice_shannon, %.2f AS area_copa_liquida_m2, %.2f AS sobreposicao_copa_pct, %.2f AS dist_vizinho_mediana_m",
      bairros_espaciais$bairro_id,
      bairros_espaciais$indice_shannon,
      bairros_espaciais$area_copa_liquida_m2,
      bairros_espaciais$sobreposicao_copa_pct,
      bairros_espaciais$dist_vizinho_mediana_m
    ),
    collapse = " UNION ALL\n"
  )

  cte_classes_esp <- paste(
    sprintf(
      "  SELECT '%s' AS classe_social, %.2f AS calcadas_km, %.3f AS indice_shannon, %.2f AS area_copa_liquida_m2, %.2f AS sobreposicao_copa_pct",
      classes_espaciais$classe_social,
      classes_espaciais$calcadas_km,
      classes_espaciais$indice_shannon,
      classes_espaciais$area_copa_liquida_m2,
      classes_espaciais$sobreposicao_copa_pct
    ),
    collapse = " UNION ALL\n"
  )

  # Mapeamento completo de descrições para todas as 42 colunas de output/arvores.parquet
  colunas_parquet <- list(
    arv_id = "Número identificador individual da árvore no censo (chave primária).",
    utm_x = "Coordenada Leste (Easting) em SIRGAS 2000 / UTM zona 24S (EPSG:31984).",
    utm_y = "Coordenada Norte (Northing) em SIRGAS 2000 / UTM zona 24S (EPSG:31984).",
    longitude = "Longitude geográfica em WGS84 (EPSG:4326).",
    latitude = "Latitude geográfica em WGS84 (EPSG:4326).",
    bairro_id = "Identificador numérico único do bairro.",
    bairro = "Denominação oficial municipal do bairro em Serra Talhada – PE.",
    bairro_censo = "Nome do bairro usado no censo arborístico e na Figura 3 do Artigo 2 (mantém CAGEPE e Mutirão separados).",
    bairro_label = "Rótulo legível combinando bairro do censo e bairro oficial quando diferem.",
    classe_social = "Classificação socioespacial do bairro conforme área média de terreno (A, B, C, D; Lundgren & Silva, 2013).",
    classe_social_label = "Rótulo da classe social com a respectiva faixa de área média de terreno.",
    cor_classe = "Cor hexadecimal associada à classe social (paleta da Figura 3 do Artigo 2).",
    especie_id = "Identificador numérico único da espécie padronizada.",
    especie = "Nome popular padronizado da espécie arbórea.",
    especie_label = "Rótulo legível combinando nome popular e nome científico aceito.",
    nome_cientifico = "Nome científico aceito segundo a Flora e Funga do Brasil ({flora}) ou artigos originais.",
    flora_id = "Identificador taxonômico oficial na base Flora e Funga do Brasil ({flora}).",
    familia = "Família botânica padronizada (APG IV / Flora do Brasil).",
    genero = "Gênero botânico obtido via {flora} ou extraído do binômio científico.",
    origem = "Classificação biogeográfica dos artigos originais (Exótica, Nativa da Caatinga, Nativa do Brasil).",
    estabelecimento_flora = "Status de estabelecimento na Flora do Brasil (Nativa, Naturalizada, Cultivada).",
    endemismo_brasil = "Indica se a espécie é endêmica do Brasil segundo a Flora do Brasil.",
    dominios_fitogeograficos = "Biomas/domínios de ocorrência na Flora do Brasil separados por '|'.",
    ocorrencia_estados = "Estados brasileiros (UF) com ocorrência registrada na Flora do Brasil.",
    ocorre_pe = "Indica ocorrência registrada em Pernambuco (BR-PE) na Flora do Brasil (1 = Sim, 0 = Não).",
    forma_vida = "Forma de vida botânica segundo a Flora do Brasil (Árvore, Arbusto, Palmeira, Suculenta).",
    habitat = "Habitat/substrato segundo a Flora do Brasil (Terrícola, Rupícola).",
    tipo_vegetacao = "Fitofisionomias de ocorrência registradas na Flora do Brasil.",
    status_ameaca_cnc = "Categoria de ameaça de extinção segundo o CNCFlora (ex.: EN, LC).",
    status_ameaca_mma = "Categoria de ameaça segundo a Lista Oficial do MMA 2022 (ex.: EN — Pau-Brasil).",
    nomes_populares_flora = "Nomes vernaculares adicionais catalogados na Flora do Brasil.",
    copa_diametro_m = "Diâmetro horizontal da copa medido com trena (valor 577 m da arv_id 4352 corrigido para 5,77 m).",
    area_copa_m2 = "Área circular estimada de projeção da copa: pi * (copa_diametro_m / 2)^2.",
    altura_m = "Altura estimada da árvore por sobreposição visual (valores 0 convertidos para NULL; mín. medido = 0,30 m).",
    porte = "Classificação de porte por altura: Pequeno (< 3 m), Médio (3 a 6 m), Grande (> 6 m).",
    poda_drastica = "Indica árvore com poda drástica/tronco sem copa (copa_diametro_m <= 0,07 m ou anotação de campo).",
    distancia_entre_arvores_m = "Espaçamento medido em campo até a árvore adjacente na mesma calçada.",
    dist_vizinho_m = "Distância euclidiana real (EPSG:31984) até a árvore georreferenciada mais próxima.",
    icone_tipo = "Categoria morfológica para ícone no mapa (arvore, podada, palmeira, cacto, conifera, arbusto, indefinida).",
    escala_icone = "Fator de escala (0,55 a 1,80) proporcional ao porte para dimensionar ícones no mapa.",
    cor_origem = "Cor hexadecimal associada à origem biogeográfica da espécie.",
    geometry = "Geometria pontual em WKB (GeoParquet, EPSG:4326); use latitude e longitude no mapa."
  )

  # Canned queries emulando todas as tabelas e views de output/arvores_st.sqlite sobre data.arvores
  queries_data <- list(
    classes_sociais = list(
      title = "Tabela: classes_sociais — Classificação socioespacial (Artigo 2)",
      description_html = "Emula a tabela <code>classes_sociais</code> de <code>arvores_st.sqlite</code> com faixa de área de terreno, extensão de calçadas (Tabela 2 do Artigo 2) e paleta de cores.",
      sql = paste(
        "SELECT",
        "  classe_social,",
        "  classe_social_label AS label,",
        "  CASE classe_social",
        "    WHEN 'A' THEN '>= 200 m²'",
        "    WHEN 'B' THEN '150 a 200 m²'",
        "    WHEN 'C' THEN '100 a 150 m²'",
        "    WHEN 'D' THEN '< 100 m²'",
        "  END AS area_terreno_classe,",
        "  CASE classe_social",
        "    WHEN 'A' THEN 46.80",
        "    WHEN 'B' THEN 95.24",
        "    WHEN 'C' THEN 57.42",
        "    WHEN 'D' THEN 7.08",
        "  END AS calcadas_km,",
        "  cor_classe AS cor_hex",
        "FROM arvores",
        "GROUP BY classe_social, classe_social_label, cor_classe",
        "ORDER BY classe_social;"
      )
    ),
    bairros = list(
      title = "Tabela: bairros — Bairros do censo e oficiais",
      description_html = "Emula a tabela <code>bairros</code> de <code>arvores_st.sqlite</code>, preservando <strong>CAGEPE</strong> (Classe C) separado de <strong>Mutirão</strong> (Classe D).",
      sql = paste(
        "SELECT DISTINCT",
        "  bairro_id,",
        "  bairro_censo,",
        "  bairro AS bairro_oficial,",
        "  bairro_label AS label,",
        "  classe_social",
        "FROM arvores",
        "ORDER BY classe_social, bairro_censo;"
      )
    ),
    especies = list(
      title = "Tabela: especies — Catálogo taxonômico enriquecido ({flora})",
      description_html = "Emula a tabela <code>especies</code> de <code>arvores_st.sqlite</code> com taxonomia aceita da Flora e Funga do Brasil, endemismo, domínios, forma de vida, ameaça e nomes populares.",
      sql = paste(
        "SELECT DISTINCT",
        "  especie_id,",
        "  especie,",
        "  especie_label AS label,",
        "  nome_cientifico,",
        "  flora_id,",
        "  familia,",
        "  genero,",
        "  origem,",
        "  estabelecimento_flora,",
        "  endemismo_brasil,",
        "  dominios_fitogeograficos,",
        "  ocorrencia_estados,",
        "  ocorre_pe,",
        "  forma_vida,",
        "  habitat,",
        "  tipo_vegetacao,",
        "  status_ameaca_cnc,",
        "  status_ameaca_mma,",
        "  nomes_populares_flora,",
        "  cor_origem",
        "FROM arvores",
        "ORDER BY especie;"
      )
    ),
    vw_arvores_completa = list(
      title = "View: vw_arvores_completa — Árvores com labels e mapa",
      description_html = "Emula a view <code>vw_arvores_completa</code> sem a coluna binária <code>geometry</code>, mantendo <code>latitude</code> e <code>longitude</code> para visualização no <code>datasette-cluster-map</code>.",
      sql = paste(
        "SELECT",
        "  arv_id,",
        "  bairro_censo,",
        "  bairro AS bairro_oficial,",
        "  bairro_label,",
        "  classe_social,",
        "  classe_social_label,",
        "  especie,",
        "  especie_label,",
        "  nome_cientifico,",
        "  familia,",
        "  genero,",
        "  origem,",
        "  estabelecimento_flora,",
        "  endemismo_brasil,",
        "  dominios_fitogeograficos,",
        "  ocorre_pe,",
        "  forma_vida,",
        "  status_ameaca_cnc,",
        "  status_ameaca_mma,",
        "  longitude,",
        "  latitude,",
        "  ROUND(copa_diametro_m, 2) AS copa_diametro_m,",
        "  ROUND(area_copa_m2, 2) AS area_copa_m2,",
        "  ROUND(altura_m, 2) AS altura_m,",
        "  porte,",
        "  poda_drastica,",
        "  distancia_entre_arvores_m,",
        "  dist_vizinho_m,",
        "  icone_tipo,",
        "  escala_icone,",
        "  cor_origem,",
        "  cor_classe",
        "FROM arvores",
        "ORDER BY arv_id;"
      )
    ),
    vw_bairros_completa = list(
      title = "View: vw_bairros_completa — Resumo ecológico e dendrométrico por bairro",
      description_html = "Emula <code>bairros_resumo</code> / <code>vw_bairros_completa</code> com contagem de árvores, riqueza, índice de Shannon (H'), cobertura bruta e líquida (sem sobreposição de copas), percentuais de origem/poda e centroide do bairro (plotável no mapa).",
      sql = paste(
        "WITH esp AS (",
        cte_bairros_esp,
        ")",
        "SELECT",
        "  a.bairro_id,",
        "  a.bairro_censo,",
        "  a.bairro AS bairro_oficial,",
        "  a.bairro_label,",
        "  a.classe_social,",
        "  a.classe_social_label,",
        "  COUNT(*) AS n_arvores,",
        "  COUNT(DISTINCT CASE WHEN a.especie NOT LIKE 'Não identificada%' THEN a.especie END) AS riqueza_especies,",
        "  e.indice_shannon,",
        "  ROUND(100.0 * SUM(CASE WHEN a.origem = 'Exótica' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN a.origem IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_exoticas,",
        "  ROUND(100.0 * SUM(CASE WHEN a.origem = 'Nativa da Caatinga' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN a.origem IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_nativas_caatinga,",
        "  ROUND(100.0 * SUM(CASE WHEN a.origem = 'Nativa do Brasil' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN a.origem IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_nativas_brasil,",
        "  ROUND(100.0 * AVG(a.poda_drastica), 2) AS pct_poda_drastica,",
        "  ROUND(AVG(a.altura_m), 2) AS altura_media_m,",
        "  ROUND(AVG(a.copa_diametro_m), 2) AS copa_diametro_medio_m,",
        "  ROUND(AVG(a.area_copa_m2), 2) AS area_copa_media_m2,",
        "  ROUND(SUM(a.area_copa_m2), 2) AS area_copa_bruta_m2,",
        "  e.area_copa_liquida_m2,",
        "  e.sobreposicao_copa_pct,",
        "  e.dist_vizinho_mediana_m,",
        "  ROUND(AVG(a.latitude), 6) AS latitude,",
        "  ROUND(AVG(a.longitude), 6) AS longitude",
        "FROM arvores a",
        "LEFT JOIN esp e ON a.bairro_id = e.bairro_id",
        "GROUP BY a.bairro_id, a.bairro_censo, a.bairro, a.bairro_label, a.classe_social, a.classe_social_label, e.indice_shannon, e.area_copa_liquida_m2, e.sobreposicao_copa_pct, e.dist_vizinho_mediana_m",
        "ORDER BY a.classe_social, n_arvores DESC;"
      )
    ),
    classes_sociais_resumo = list(
      title = "Tabela: classes_sociais_resumo — Indicadores por classe social (Artigo 2)",
      description_html = "Emula <code>classes_sociais_resumo</code> com adensamento (árvores/km de calçada), riqueza, Shannon (H'), alturas e cobertura arbórea bruta e líquida por classe social (A, B, C e D).",
      sql = paste(
        "WITH esp AS (",
        cte_classes_esp,
        ")",
        "SELECT",
        "  a.classe_social,",
        "  a.classe_social_label,",
        "  e.calcadas_km,",
        "  COUNT(*) AS n_arvores,",
        "  ROUND(1.0 * COUNT(*) / e.calcadas_km, 2) AS adensamento_arv_km,",
        "  COUNT(DISTINCT CASE WHEN a.especie NOT LIKE 'Não identificada%' THEN a.especie END) AS riqueza_especies,",
        "  e.indice_shannon,",
        "  ROUND(100.0 * SUM(CASE WHEN a.origem = 'Exótica' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN a.origem IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_exoticas,",
        "  ROUND(100.0 * SUM(CASE WHEN a.origem = 'Nativa da Caatinga' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN a.origem IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_nativas_caatinga,",
        "  ROUND(100.0 * SUM(CASE WHEN a.origem = 'Nativa do Brasil' THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN a.origem IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_nativas_brasil,",
        "  ROUND(100.0 * AVG(a.poda_drastica), 2) AS pct_poda_drastica,",
        "  ROUND(AVG(a.altura_m), 2) AS altura_media_m,",
        "  ROUND(AVG(a.area_copa_m2), 2) AS area_copa_media_m2,",
        "  ROUND(SUM(a.area_copa_m2), 2) AS area_copa_bruta_m2,",
        "  e.area_copa_liquida_m2,",
        "  e.sobreposicao_copa_pct",
        "FROM arvores a",
        "JOIN esp e ON a.classe_social = e.classe_social",
        "GROUP BY a.classe_social, a.classe_social_label, e.calcadas_km, e.indice_shannon, e.area_copa_liquida_m2, e.sobreposicao_copa_pct",
        "ORDER BY a.classe_social;"
      )
    ),
    vw_variedade_especies = list(
      title = "View: vw_variedade_especies — Artigo 1, Tabela 1",
      description_html = "Emula a view <code>vw_variedade_especies</code> (Tabela 1 de Lundgren, Silva & Almeida, 2013): variedade de espécies encontradas em Serra Talhada com nomenclatura científica atualizada via <code>{flora}</code>.",
      sql = paste(
        "SELECT",
        "  COALESCE(nome_cientifico, '—') AS nome_cientifico,",
        "  especie,",
        "  COALESCE(familia, '—') AS familia,",
        "  COUNT(*) AS quantidade,",
        "  ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM arvores), 2) AS participacao_pct,",
        "  COALESCE(origem, 'Não identificada') AS origem",
        "FROM arvores",
        "GROUP BY especie_id, nome_cientifico, especie, familia, origem",
        "ORDER BY",
        "  CASE COALESCE(origem, 'Não identificada')",
        "    WHEN 'Exótica' THEN 1",
        "    WHEN 'Nativa do Brasil' THEN 2",
        "    WHEN 'Nativa da Caatinga' THEN 3",
        "    ELSE 4",
        "  END,",
        "  quantidade DESC,",
        "  especie;"
      )
    ),
    vw_estatisticas_origem = list(
      title = "View: vw_estatisticas_origem — Artigo 1, Tabela 2",
      description_html = "Emula a view <code>vw_estatisticas_origem</code> (Tabela 2 de Lundgren, Silva & Almeida, 2013): estatísticas descritivas da área de cobertura (m²) para árvores nativas e exóticas.",
      sql = paste(
        "WITH base AS (",
        "  SELECT",
        "    CASE",
        "      WHEN origem IN ('Nativa da Caatinga', 'Nativa do Brasil') THEN 'Nativas (Total)'",
        "      WHEN origem = 'Exótica' THEN 'Exóticas'",
        "      ELSE NULL",
        "    END AS grupo,",
        "    area_copa_m2 AS valor",
        "  FROM arvores",
        "  WHERE origem IS NOT NULL",
        "  UNION ALL",
        "  SELECT origem AS grupo, area_copa_m2 AS valor",
        "  FROM arvores",
        "  WHERE origem IN ('Nativa da Caatinga', 'Nativa do Brasil')",
        "),",
        "ordenado AS (",
        "  SELECT grupo, valor,",
        "    ROW_NUMBER() OVER (PARTITION BY grupo ORDER BY valor) AS rn,",
        "    COUNT(*) OVER (PARTITION BY grupo) AS n",
        "  FROM base",
        "),",
        "momentos AS (",
        "  SELECT grupo, COUNT(*) AS n_arvores, AVG(valor) AS media, MIN(valor) AS minimo, MAX(valor) AS maximo",
        "  FROM base GROUP BY grupo",
        "),",
        "dispersao AS (",
        "  SELECT b.grupo,",
        "    CASE WHEN m.n_arvores > 1 THEN SUM((b.valor - m.media) * (b.valor - m.media)) / (m.n_arvores - 1.0) ELSE 0.0 END AS variancia",
        "  FROM base b JOIN momentos m ON b.grupo = m.grupo GROUP BY b.grupo",
        "),",
        "quantis AS (",
        "  SELECT grupo,",
        "    AVG(CASE WHEN rn IN ((n + 3) / 4, (n + 4) / 4) THEN valor END) AS q1,",
        "    AVG(CASE WHEN rn IN ((n + 1) / 2, (n + 2) / 2) THEN valor END) AS mediana,",
        "    AVG(CASE WHEN rn IN ((3 * n + 1) / 4, (3 * n + 2) / 4) THEN valor END) AS q3",
        "  FROM ordenado GROUP BY grupo",
        "),",
        "freq AS (",
        "  SELECT grupo, ROUND(valor, 2) AS valor_arr,",
        "    ROW_NUMBER() OVER (PARTITION BY grupo ORDER BY COUNT(*) DESC, ROUND(valor, 2) ASC) AS r_moda",
        "  FROM base GROUP BY grupo, ROUND(valor, 2)",
        ")",
        "SELECT",
        "  m.grupo, m.n_arvores,",
        "  ROUND(m.media, 2) AS media,",
        "  ROUND(q.mediana, 2) AS mediana,",
        "  f.valor_arr AS moda,",
        "  ROUND(d.variancia, 2) AS variancia,",
        "  ROUND(SQRT(d.variancia), 2) AS desvio_padrao,",
        "  ROUND(m.maximo, 2) AS maximo,",
        "  ROUND(m.minimo, 2) AS minimo,",
        "  ROUND(q.q1, 2) AS q1,",
        "  ROUND(q.q3, 2) AS q3",
        "FROM momentos m",
        "JOIN dispersao d ON m.grupo = d.grupo",
        "JOIN quantis q ON m.grupo = q.grupo",
        "JOIN freq f ON m.grupo = f.grupo AND f.r_moda = 1",
        "ORDER BY CASE m.grupo WHEN 'Nativas (Total)' THEN 1 WHEN 'Nativa da Caatinga' THEN 2 WHEN 'Nativa do Brasil' THEN 3 ELSE 4 END;"
      )
    ),
    vw_especies_por_classe = list(
      title = "View: vw_especies_por_classe — Artigo 2, Tabela 5",
      description_html = "Emula a view <code>vw_especies_por_classe</code> (Tabela 5 de Lundgren & Silva, 2013): quantidade de indivíduos de cada espécie por classe social (A, B, C e D).",
      sql = paste(
        "SELECT",
        "  especie,",
        "  COALESCE(nome_cientifico, '—') AS nome_cientifico,",
        "  COALESCE(familia, '—') AS familia,",
        "  COALESCE(origem, 'Não identificada') AS origem,",
        "  SUM(CASE WHEN classe_social = 'A' THEN 1 ELSE 0 END) AS classe_a,",
        "  SUM(CASE WHEN classe_social = 'B' THEN 1 ELSE 0 END) AS classe_b,",
        "  SUM(CASE WHEN classe_social = 'C' THEN 1 ELSE 0 END) AS classe_c,",
        "  SUM(CASE WHEN classe_social = 'D' THEN 1 ELSE 0 END) AS classe_d,",
        "  COUNT(*) AS total",
        "FROM arvores",
        "GROUP BY especie_id, especie, nome_cientifico, familia, origem",
        "ORDER BY CASE WHEN especie LIKE 'Não identificada%' THEN 2 ELSE 1 END, especie;"
      )
    ),
    vw_estatisticas_classe_social = list(
      title = "View: vw_estatisticas_classe_social — Artigo 2, Tabela 7",
      description_html = "Emula a view <code>vw_estatisticas_classe_social</code> (Tabela 7 de Lundgren & Silva, 2013) com as três colunas principais (Classe social, Índices e Estatísticas descritivas) mais os valores numéricos individuais.",
      sql = paste(
        "WITH base AS (",
        "  SELECT classe_social, 'Altura (m)' AS indice, altura_m AS valor FROM arvores WHERE altura_m IS NOT NULL",
        "  UNION ALL",
        "  SELECT classe_social, 'Cobertura (m²)' AS indice, area_copa_m2 AS valor FROM arvores WHERE area_copa_m2 IS NOT NULL",
        "),",
        "ordenado AS (",
        "  SELECT classe_social, indice, valor,",
        "    ROW_NUMBER() OVER (PARTITION BY classe_social, indice ORDER BY valor) AS rn,",
        "    COUNT(*) OVER (PARTITION BY classe_social, indice) AS n",
        "  FROM base",
        "),",
        "momentos AS (",
        "  SELECT classe_social, indice, COUNT(*) AS n, AVG(valor) AS media, MIN(valor) AS minimo, MAX(valor) AS maximo",
        "  FROM base GROUP BY classe_social, indice",
        "),",
        "dispersao AS (",
        "  SELECT b.classe_social, b.indice,",
        "    CASE WHEN m.n > 1 THEN SUM((b.valor - m.media) * (b.valor - m.media)) / (m.n - 1.0) ELSE 0.0 END AS variancia",
        "  FROM base b JOIN momentos m ON b.classe_social = m.classe_social AND b.indice = m.indice",
        "  GROUP BY b.classe_social, b.indice",
        "),",
        "medianas AS (",
        "  SELECT classe_social, indice,",
        "    AVG(CASE WHEN rn IN ((n + 1) / 2, (n + 2) / 2) THEN valor END) AS mediana",
        "  FROM ordenado GROUP BY classe_social, indice",
        "),",
        "freq AS (",
        "  SELECT classe_social, indice, ROUND(valor, 2) AS valor_arr,",
        "    ROW_NUMBER() OVER (PARTITION BY classe_social, indice ORDER BY COUNT(*) DESC, ROUND(valor, 2) ASC) AS r_moda",
        "  FROM base GROUP BY classe_social, indice, ROUND(valor, 2)",
        ")",
        "SELECT",
        "  m.classe_social,",
        "  m.indice,",
        "  printf('Média: %.2f · Moda: %.2f · Mediana: %.2f · Var: %.2f · DP: %.2f · Máx: %.2f · Mín: %.2f',",
        "    m.media, f.valor_arr, med.mediana, d.variancia, SQRT(d.variancia), m.maximo, m.minimo) AS estatisticas_descritivas,",
        "  m.n,",
        "  ROUND(m.media, 2) AS media,",
        "  f.valor_arr AS moda,",
        "  ROUND(med.mediana, 2) AS mediana,",
        "  ROUND(d.variancia, 2) AS variancia,",
        "  ROUND(SQRT(d.variancia), 2) AS desvio_padrao,",
        "  ROUND(m.maximo, 2) AS maximo,",
        "  ROUND(m.minimo, 2) AS minimo",
        "FROM momentos m",
        "JOIN dispersao d ON m.classe_social = d.classe_social AND m.indice = d.indice",
        "JOIN medianas med ON m.classe_social = med.classe_social AND m.indice = med.indice",
        "JOIN freq f ON m.classe_social = f.classe_social AND m.indice = f.indice AND f.r_moda = 1",
        "ORDER BY m.classe_social, CASE m.indice WHEN 'Altura (m)' THEN 1 ELSE 2 END;"
      )
    ),
    mapa_endemicas_e_ameacadas = list(
      title = "Mapa: Espécies endêmicas do Brasil e ameaçadas (MMA 2022)",
      description_html = "Lista e localiza no <code>datasette-cluster-map</code> todas as árvores endêmicas do Brasil (7 espécies, 63 indivíduos) e ameaçadas segundo a Lista Oficial do MMA 2022 (30 indivíduos de Pau-Brasil <strong>EN</strong>).",
      sql = paste(
        "SELECT",
        "  arv_id, especie, nome_cientifico, familia, origem, endemismo_brasil,",
        "  status_ameaca_cnc, status_ameaca_mma, bairro_label, classe_social,",
        "  ROUND(altura_m, 2) AS altura_m, ROUND(copa_diametro_m, 2) AS copa_diametro_m,",
        "  ROUND(area_copa_m2, 2) AS area_copa_m2, latitude, longitude",
        "FROM arvores",
        "WHERE endemismo_brasil = 'Endêmica' OR status_ameaca_mma IS NOT NULL",
        "ORDER BY status_ameaca_mma DESC, especie, arv_id;"
      )
    ),
    mapa_podas_drasticas = list(
      title = "Mapa: Árvores submetidas a poda drástica (319 indivíduos)",
      description_html = "Localiza no mapa interativo todas as árvores marcadas com <code>poda_drastica = 1</code> (copa <= 0,07 m ou anotação de campo).",
      sql = paste(
        "SELECT",
        "  arv_id, especie, nome_cientifico, origem, bairro_label, classe_social,",
        "  ROUND(altura_m, 2) AS altura_m, ROUND(copa_diametro_m, 2) AS copa_diametro_m,",
        "  latitude, longitude",
        "FROM arvores",
        "WHERE poda_drastica = 1",
        "ORDER BY classe_social, bairro_censo, arv_id;"
      )
    ),
    buscar_arvores_no_mapa = list(
      title = "Consulta interativa: Filtrar árvores por espécie, bairro ou classe social",
      description_html = "Preencha qualquer combinação de parâmetros (deixe em branco para não filtrar) e visualize os resultados diretamente no mapa interativo.",
      sql = paste(
        "SELECT",
        "  arv_id, especie_label, familia, origem, endemismo_brasil, status_ameaca_mma,",
        "  bairro_label, classe_social, ROUND(altura_m, 2) AS altura_m,",
        "  ROUND(copa_diametro_m, 2) AS copa_diametro_m, ROUND(area_copa_m2, 2) AS area_copa_m2,",
        "  poda_drastica, latitude, longitude",
        "FROM arvores",
        "WHERE (:especie = '' OR LOWER(especie) LIKE '%' || LOWER(:especie) || '%' OR LOWER(COALESCE(nome_cientifico, '')) LIKE '%' || LOWER(:especie) || '%')",
        "  AND (:bairro = '' OR LOWER(bairro_label) LIKE '%' || LOWER(:bairro) || '%')",
        "  AND (:classe_social = '' OR UPPER(classe_social) = UPPER(:classe_social))",
        "  AND (:origem = '' OR LOWER(COALESCE(origem, '')) LIKE '%' || LOWER(:origem) || '%')",
        "ORDER BY arv_id;"
      )
    )
  )

  # Metadados automáticos de todas as tabelas e views do SQLite (para uso com ?url=.../arvores_st.sqlite)
  tabelas_sqlite <- list()
  for (tb in unique(dic$tabela)) {
    sub <- dic[dic$tabela == tb, ]
    cols_list <- stats::setNames(
      as.list(paste0(sub$label, " — ", sub$descricao)),
      sub$coluna
    )
    entry <- list(
      columns = cols_list
    )
    if (tb == "arvores") {
      entry$title <- "Árvores Urbanas (Tabela Fato — 8.275 indivíduos)"
      entry$sort <- "arv_id"
      entry$facets <- list("bairro_id", "especie_id", "porte", "poda_drastica")
      entry$units <- list(
        utm_x = "m",
        utm_y = "m",
        copa_diametro_m = "m",
        area_copa_m2 = "m^2",
        altura_m = "m",
        distancia_entre_arvores_m = "m",
        dist_vizinho_m = "m"
      )
    } else if (tb == "especies") {
      entry$title <- "Catálogo de Espécies ({flora})"
      entry$label_column <- "label"
      entry$facets <- list("origem", "familia", "estabelecimento_flora", "endemismo_brasil", "status_ameaca_mma")
    } else if (tb == "bairros") {
      entry$title <- "Bairros de Serra Talhada"
      entry$label_column <- "label"
      entry$facets <- list("classe_social")
    } else if (tb == "classes_sociais") {
      entry$title <- "Classes Sociais (Artigo 2)"
      entry$label_column <- "label"
      entry$units <- list(calcadas_km = "km")
    } else if (tb == "bairros_resumo") {
      entry$title <- "Indicadores por Bairro"
    } else if (tb == "classes_sociais_resumo") {
      entry$title <- "Indicadores por Classe Social"
    } else if (tb == "dicionario_dados") {
      entry$title <- "Dicionário de Dados (Labels e Metadados)"
      entry$facets <- list("tabela", "tipo")
    }
    tabelas_sqlite[[tb]] <- entry
  }

  # Adiciona metadados das 6 views do SQLite em databases.arvores_st.tables
  tabelas_sqlite[["vw_arvores_completa"]] <- list(
    title = "View: Árvores Completa (com labels e coordenadas)",
    facets = list("origem", "classe_social", "bairro_censo", "familia", "endemismo_brasil", "poda_drastica")
  )
  tabelas_sqlite[["vw_bairros_completa"]] <- list(
    title = "View: Resumo Completo dos Bairros"
  )
  tabelas_sqlite[["vw_variedade_especies"]] <- list(
    title = "View: Variedade de Espécies (Artigo 1, Tabela 1)"
  )
  tabelas_sqlite[["vw_estatisticas_origem"]] <- list(
    title = "View: Estatística Descritiva por Origem (Artigo 1, Tabela 2)"
  )
  tabelas_sqlite[["vw_especies_por_classe"]] <- list(
    title = "View: Espécies por Classe Social (Artigo 2, Tabela 5)"
  )
  tabelas_sqlite[["vw_estatisticas_classe_social"]] <- list(
    title = "View: Estatísticas Descritivas por Classe Social (Artigo 2, Tabela 7)"
  )

  meta <- list(
    title = "Árvores Urbanas de Serra Talhada – PE (Censo 2011–2012)",
    description_html = paste0(
      "<p>Dados abertos, anonimizados e enriquecidos do <strong>Censo Arborístico de Serra Talhada – PE (2011–2012)</strong>, ",
      "realizado pela <strong>UFRPE/UAST</strong> em parceria com a <strong>Prefeitura Municipal de Serra Talhada</strong> ",
      "(Lundgren, Silva &amp; Almeida, 2013; Lundgren &amp; Silva, 2013).</p>",
      "<p>Contém <strong>8.275 árvores</strong> georreferenciadas em calçadas, <strong>49 espécies identificadas</strong> ",
      "(47 resolvidas na <em>Flora e Funga do Brasil</em> via <code>{flora}</code>, incluindo 7 espécies endêmicas do Brasil e 30 indivíduos de Pau-Brasil <strong>EN</strong>), ",
      "10 bairros do censo e 4 classes sociais (A–D). Utilize as consultas prontas abaixo para reproduzir todas as tabelas e views do banco SQLite ",
      "e explore os pontos no mapa interativo com <code>datasette-cluster-map</code>.</p>",
      "<p>Documentação completa na <a href=\"https://github.com/vyctor-oliveira/arvores-st/wiki\">Wiki do projeto</a>.</p>"
    ),
    source = "Censo Arborístico de Serra Talhada – PE (UFRPE/UAST & PMST, 2011–2012)",
    source_url = "https://github.com/vyctor-oliveira/arvores-st",
    about = "Wiki e documentação do projeto arvores-st",
    about_url = "https://github.com/vyctor-oliveira/arvores-st/wiki",
    plugins = list(
      `datasette-cluster-map` = list(
        latitude_column = "latitude",
        longitude_column = "longitude"
      )
    ),
    databases = list(
      data = list(
        title = "Árvores de Serra Talhada – PE (Parquet + Views Emuladas)",
        description_html = paste0(
          "<p>Base carregada a partir de <code>output/arvores.parquet</code>. ",
          "A tabela <code>arvores</code> reúne todos os 8.275 indivíduos com coordenadas WGS84 para o mapa de clusters, ",
          "e as <strong>13 consultas prontas (canned queries)</strong> emulam todas as tabelas normalizadas e views analíticas de <code>output/arvores_st.sqlite</code>.</p>"
        ),
        source = "UFRPE/UAST & Prefeitura Municipal de Serra Talhada (2011–2012) · Flora e Funga do Brasil",
        source_url = "https://github.com/vyctor-oliveira/arvores-st",
        tables = list(
          arvores = list(
            title = "Árvores Urbanas de Serra Talhada (8.275 indivíduos)",
            description_html = paste0(
              "<p>Censo das árvores de calçada de Serra Talhada – PE (2011–2012), anonimizado (sem rua e número predial), ",
              "reprojetado de <code>EPSG:31984</code> para <code>EPSG:4326</code> e enriquecido com a Flora e Funga do Brasil (<code>{flora}</code>). ",
              "Correções validadas pelos artigos: <code>arv_id = 4352</code> (copa 577 m → 5,77 m), <code>altura_m = 0</code> → <code>NULL</code> e sinalização de 319 podas drásticas.</p>"
            ),
            label_column = "especie_label",
            sort = "arv_id",
            facets = list(
              "origem",
              "classe_social",
              "bairro_censo",
              "familia",
              "estabelecimento_flora",
              "endemismo_brasil",
              "porte",
              "poda_drastica"
            ),
            units = list(
              utm_x = "m",
              utm_y = "m",
              copa_diametro_m = "m",
              area_copa_m2 = "m^2",
              altura_m = "m",
              distancia_entre_arvores_m = "m",
              dist_vizinho_m = "m"
            ),
            columns = colunas_parquet
          )
        ),
        queries = queries_data
      ),
      arvores_st = list(
        title = "Banco Relacional SQLite — Árvores de Serra Talhada – PE",
        description_html = "<p>Metadados das 9 tabelas normalizadas (com chaves estrangeiras e dicionário de dados) e 6 views SQL de <code>output/arvores_st.sqlite</code>.</p>",
        source = "UFRPE/UAST & Prefeitura Municipal de Serra Talhada (2011–2012) · Flora e Funga do Brasil",
        source_url = "https://github.com/vyctor-oliveira/arvores-st",
        tables = tabelas_sqlite
      )
    )
  )

  jsonlite::write_json(
    meta,
    path = caminho,
    pretty = TRUE,
    auto_unbox = TRUE,
    null = "null"
  )

  caminho
}
