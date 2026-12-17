construir_dicionario_dados <- function() {
  linhas <- list(
    # classes_sociais
    c(
      "classes_sociais",
      "classe_social",
      "Classe social",
      "TEXT",
      NA,
      "Classificação socioespacial do bairro conforme área média de terreno (A, B, C, D; Lundgren & Silva, 2013)"
    ),
    c(
      "classes_sociais",
      "label",
      "Rótulo da classe social",
      "TEXT",
      NA,
      "Rótulo legível da classe social com a faixa de área média de terreno"
    ),
    c(
      "classes_sociais",
      "area_terreno_classe",
      "Faixa de área de terreno",
      "TEXT",
      "m²",
      "Critério de área média de terreno residencial usado na classificação (Tabela 1 do Artigo 2)"
    ),
    c(
      "classes_sociais",
      "calcadas_km",
      "Extensão de calçadas",
      "REAL",
      "km",
      "Comprimento total de calçadas na classe social (Tabela 2 do Artigo 2)"
    ),
    c(
      "classes_sociais",
      "cor_hex",
      "Cor da classe social",
      "TEXT",
      "hex",
      "Código hexadecimal de cor para mapas temáticos por classe social"
    ),
    # bairros
    c(
      "bairros",
      "bairro_id",
      "ID do bairro",
      "INTEGER",
      NA,
      "Identificador único do bairro (chave primária)"
    ),
    c(
      "bairros",
      "bairro_censo",
      "Bairro (censo/artigo)",
      "TEXT",
      NA,
      "Nome do bairro utilizado no censo arborístico e na Figura 3 do Artigo 2 (mantém CAGEPE e Mutirão separados)"
    ),
    c(
      "bairros",
      "bairro_oficial",
      "Bairro oficial",
      "TEXT",
      NA,
      "Denominação oficial municipal do bairro em Serra Talhada - PE"
    ),
    c(
      "bairros",
      "label",
      "Rótulo do bairro",
      "TEXT",
      NA,
      "Rótulo legível combinando nome do censo e nome oficial quando diferem"
    ),
    c(
      "bairros",
      "classe_social",
      "Classe social",
      "TEXT",
      NA,
      "Chave estrangeira para classes_sociais(classe_social)"
    ),
    # especies
    c(
      "especies",
      "especie_id",
      "ID da espécie",
      "INTEGER",
      NA,
      "Identificador único da espécie (chave primária)"
    ),
    c(
      "especies",
      "especie",
      "Nome popular",
      "TEXT",
      NA,
      "Nome comum padronizado da espécie arbórea"
    ),
    c(
      "especies",
      "label",
      "Rótulo da espécie",
      "TEXT",
      NA,
      "Rótulo legível combinando nome popular e nome científico aceito"
    ),
    c(
      "especies",
      "nome_cientifico",
      "Nome científico aceito",
      "TEXT",
      NA,
      "Nome científico aceito segundo a Flora e Funga do Brasil ({flora}) ou artigos originais"
    ),
    c(
      "especies",
      "nome_cientifico_artigo",
      "Nome científico nos artigos",
      "TEXT",
      NA,
      "Nome científico consolidado das tabelas dos artigos originais antes da atualização taxonômica"
    ),
    c(
      "especies",
      "flora_id",
      "ID Flora do Brasil",
      "INTEGER",
      NA,
      "Identificador taxonômico oficial na base Flora e Funga do Brasil ({flora})"
    ),
    c(
      "especies",
      "familia",
      "Família botânica",
      "TEXT",
      NA,
      "Família botânica padronizada (APG IV / Flora do Brasil)"
    ),
    c(
      "especies",
      "genero",
      "Gênero botânico",
      "TEXT",
      NA,
      "Gênero botânico obtido via {flora} ou extraído do binômio"
    ),
    c(
      "especies",
      "origem",
      "Origem (artigos)",
      "TEXT",
      NA,
      "Classificação biogeográfica dos artigos originais (Exótica, Nativa da Caatinga, Nativa do Brasil)"
    ),
    c(
      "especies",
      "estabelecimento_flora",
      "Estabelecimento (Flora do Brasil)",
      "TEXT",
      NA,
      "Status de estabelecimento na Flora do Brasil (Nativa, Naturalizada, Cultivada)"
    ),
    c(
      "especies",
      "endemismo_brasil",
      "Endemismo no Brasil",
      "TEXT",
      NA,
      "Indica se a espécie é endêmica do Brasil segundo a Flora do Brasil"
    ),
    c(
      "especies",
      "dominios_fitogeograficos",
      "Domínios fitogeográficos",
      "TEXT",
      NA,
      "Biomas/domínios de ocorrência segundo a Flora do Brasil separados por '|'"
    ),
    c(
      "especies",
      "ocorrencia_estados",
      "Ocorrência por UF",
      "TEXT",
      NA,
      "Estados brasileiros com ocorrência registrada na Flora do Brasil"
    ),
    c(
      "especies",
      "ocorre_pe",
      "Ocorre em Pernambuco",
      "INTEGER",
      "bool (0/1)",
      "Indica ocorrência registrada em Pernambuco (BR-PE) na Flora do Brasil"
    ),
    c(
      "especies",
      "forma_vida",
      "Forma de vida",
      "TEXT",
      NA,
      "Forma de vida botânica segundo a Flora do Brasil (Árvore, Arbusto, Palmeira, Suculenta)"
    ),
    c(
      "especies",
      "habitat",
      "Habitat",
      "TEXT",
      NA,
      "Substrato/habitat segundo a Flora do Brasil (Terrícola, Rupícola)"
    ),
    c(
      "especies",
      "tipo_vegetacao",
      "Tipos de vegetação",
      "TEXT",
      NA,
      "Fitofisionomias registradas na Flora do Brasil"
    ),
    c(
      "especies",
      "status_ameaca_cnc",
      "Ameaça CNCFlora",
      "TEXT",
      NA,
      "Categoria de ameaça de extinção segundo o CNCFlora (ex.: EN, LC)"
    ),
    c(
      "especies",
      "status_ameaca_mma",
      "Ameaça MMA 2022",
      "TEXT",
      NA,
      "Categoria de ameaça segundo a Lista Oficial do MMA 2022 (ex.: EN)"
    ),
    c(
      "especies",
      "nomes_populares_flora",
      "Nomes vernaculares (Flora)",
      "TEXT",
      NA,
      "Nomes populares adicionais catalogados na Flora do Brasil"
    ),
    c(
      "especies",
      "icone_tipo",
      "Tipo de ícone padrão",
      "TEXT",
      NA,
      "Categoria morfológica para seleção de ícone no mapa (arvore, palmeira, cacto, conifera, arbusto, indefinida)"
    ),
    c(
      "especies",
      "cor_origem",
      "Cor por origem",
      "TEXT",
      "hex",
      "Código hexadecimal de cor associado à origem biogeográfica da espécie"
    ),
    # sinonimos_especies
    c(
      "sinonimos_especies",
      "termo_original",
      "Termo bruto (planilha)",
      "TEXT",
      NA,
      "Grafia normalizada (minúscula) encontrada na planilha original do censo"
    ),
    c(
      "sinonimos_especies",
      "especie_id",
      "ID da espécie",
      "INTEGER",
      NA,
      "Chave estrangeira para especies(especie_id)"
    ),
    # sinonimos_bairros
    c(
      "sinonimos_bairros",
      "termo_original",
      "Bairro bruto (planilha)",
      "TEXT",
      NA,
      "Grafia normalizada (minúscula) encontrada na planilha original do censo"
    ),
    c(
      "sinonimos_bairros",
      "bairro_id",
      "ID do bairro",
      "INTEGER",
      NA,
      "Chave estrangeira para bairros(bairro_id)"
    ),
    # arvores
    c(
      "arvores",
      "arv_id",
      "ID da árvore",
      "INTEGER",
      NA,
      "Número identificador individual da árvore no censo (chave primária)"
    ),
    c(
      "arvores",
      "bairro_id",
      "ID do bairro",
      "INTEGER",
      NA,
      "Chave estrangeira para bairros(bairro_id)"
    ),
    c(
      "arvores",
      "especie_id",
      "ID da espécie",
      "INTEGER",
      NA,
      "Chave estrangeira para especies(especie_id)"
    ),
    c(
      "arvores",
      "utm_x",
      "Coordenada UTM X (Easting)",
      "REAL",
      "m",
      "Coordenada Leste em SIRGAS 2000 / UTM zona 24S (EPSG:31984)"
    ),
    c(
      "arvores",
      "utm_y",
      "Coordenada UTM Y (Northing)",
      "REAL",
      "m",
      "Coordenada Norte em SIRGAS 2000 / UTM zona 24S (EPSG:31984)"
    ),
    c(
      "arvores",
      "longitude",
      "Longitude (WGS84)",
      "REAL",
      "graus",
      "Longitude geográfica em EPSG:4326"
    ),
    c(
      "arvores",
      "latitude",
      "Latitude (WGS84)",
      "REAL",
      "graus",
      "Latitude geográfica em EPSG:4326"
    ),
    c(
      "arvores",
      "copa_diametro_m",
      "Diâmetro da copa",
      "REAL",
      "m",
      "Diâmetro horizontal da copa medido com trena (valor 577 m da arv 4352 corrigido para 5,77 m)"
    ),
    c(
      "arvores",
      "area_copa_m2",
      "Área de projeção da copa",
      "REAL",
      "m²",
      "Área circular estimada da copa: pi * (copa_diametro_m / 2)^2"
    ),
    c(
      "arvores",
      "altura_m",
      "Altura estimada",
      "REAL",
      "m",
      "Altura estimada da árvore pelo método de sobreposição visual (valores 0 convertidos para NULL)"
    ),
    c(
      "arvores",
      "porte",
      "Porte da árvore",
      "TEXT",
      NA,
      "Classificação de porte por altura: Pequeno (< 3 m), Médio (3 a 6 m), Grande (> 6 m)"
    ),
    c(
      "arvores",
      "poda_drastica",
      "Poda drástica",
      "INTEGER",
      "bool (0/1)",
      "Indica árvore com poda drástica/tronco sem copa (copa_diametro_m <= 0,07 m ou anotação de campo)"
    ),
    c(
      "arvores",
      "distancia_entre_arvores_m",
      "Espaçamento na calçada",
      "REAL",
      "m",
      "Distância medida em campo até a árvore adjacente na mesma calçada"
    ),
    c(
      "arvores",
      "dist_vizinho_m",
      "Distância ao vizinho mais próximo",
      "REAL",
      "m",
      "Distância euclidiana calculada em UTM (EPSG:31984) até a árvore georreferenciada mais próxima"
    ),
    c(
      "arvores",
      "icone_tipo",
      "Tipo de ícone (indivíduo)",
      "TEXT",
      NA,
      "Tipo de ícone no mapa (sobrescrito para 'podada' quando poda_drastica = 1)"
    ),
    c(
      "arvores",
      "escala_icone",
      "Escala do ícone",
      "REAL",
      "fator",
      "Fator multiplicador (0,55 a 1,80) proporcional ao porte da árvore para escalar ícones no mapa"
    ),
    # bairros_resumo
    c(
      "bairros_resumo",
      "bairro_id",
      "ID do bairro",
      "INTEGER",
      NA,
      "Chave primária e estrangeira para bairros(bairro_id)"
    ),
    c(
      "bairros_resumo",
      "n_arvores",
      "Total de árvores",
      "INTEGER",
      "indivíduos",
      "Número de indivíduos arbóreos censitados no bairro"
    ),
    c(
      "bairros_resumo",
      "riqueza_especies",
      "Riqueza de espécies",
      "INTEGER",
      "espécies",
      "Número de espécies identificadas distintas no bairro"
    ),
    c(
      "bairros_resumo",
      "indice_shannon",
      "Índice de Shannon (H')",
      "REAL",
      "nats",
      "Índice de diversidade de Shannon-Wiener em log natural (excluindo não identificadas)"
    ),
    c(
      "bairros_resumo",
      "pct_exoticas",
      "Percentual de exóticas",
      "REAL",
      "%",
      "Percentual de árvores de espécies exóticas entre as identificadas"
    ),
    c(
      "bairros_resumo",
      "pct_nativas_caatinga",
      "Percentual nativas da Caatinga",
      "REAL",
      "%",
      "Percentual de árvores nativas da Caatinga entre as identificadas"
    ),
    c(
      "bairros_resumo",
      "pct_nativas_brasil",
      "Percentual nativas do Brasil",
      "REAL",
      "%",
      "Percentual de árvores nativas do Brasil (fora Caatinga) entre as identificadas"
    ),
    c(
      "bairros_resumo",
      "pct_poda_drastica",
      "Percentual com poda drástica",
      "REAL",
      "%",
      "Percentual de árvores submetidas a poda drástica"
    ),
    c(
      "bairros_resumo",
      "altura_media_m",
      "Altura média",
      "REAL",
      "m",
      "Média aritmética da altura das árvores"
    ),
    c(
      "bairros_resumo",
      "altura_mediana_m",
      "Altura mediana",
      "REAL",
      "m",
      "Mediana da altura das árvores"
    ),
    c(
      "bairros_resumo",
      "copa_diametro_medio_m",
      "Diâmetro médio da copa",
      "REAL",
      "m",
      "Média aritmética do diâmetro da copa"
    ),
    c(
      "bairros_resumo",
      "area_copa_media_m2",
      "Área média da copa",
      "REAL",
      "m²",
      "Média aritmética da área individual de copa"
    ),
    c(
      "bairros_resumo",
      "area_copa_bruta_m2",
      "Cobertura arbórea bruta",
      "REAL",
      "m²",
      "Soma das áreas individuais de copa sem descontar sobreposição"
    ),
    c(
      "bairros_resumo",
      "area_copa_liquida_m2",
      "Cobertura arbórea líquida",
      "REAL",
      "m²",
      "Área da união espacial das copas em UTM (descontando sobreposição)"
    ),
    c(
      "bairros_resumo",
      "sobreposicao_copa_pct",
      "Sobreposição de copas",
      "REAL",
      "%",
      "Percentual de redução entre cobertura bruta e líquida devido a copas sobrepostas"
    ),
    c(
      "bairros_resumo",
      "dist_vizinho_mediana_m",
      "Mediana da distância ao vizinho",
      "REAL",
      "m",
      "Mediana da distância euclidiana até a árvore mais próxima"
    ),
    # classes_sociais_resumo
    c(
      "classes_sociais_resumo",
      "classe_social",
      "Classe social",
      "TEXT",
      NA,
      "Chave primária e estrangeira para classes_sociais(classe_social)"
    ),
    c(
      "classes_sociais_resumo",
      "n_arvores",
      "Total de árvores",
      "INTEGER",
      "indivíduos",
      "Número de árvores censitadas na classe social"
    ),
    c(
      "classes_sociais_resumo",
      "adensamento_arv_km",
      "Índice de adensamento (AD)",
      "REAL",
      "árvores/km",
      "Número de árvores por quilômetro de calçada (Tabela 2 do Artigo 2)"
    ),
    c(
      "classes_sociais_resumo",
      "riqueza_especies",
      "Riqueza de espécies",
      "INTEGER",
      "espécies",
      "Número de espécies identificadas distintas na classe social"
    ),
    c(
      "classes_sociais_resumo",
      "indice_shannon",
      "Índice de Shannon (H')",
      "REAL",
      "nats",
      "Índice de diversidade de Shannon-Wiener (Tabela 6 do Artigo 2)"
    ),
    c(
      "classes_sociais_resumo",
      "pct_exoticas",
      "Percentual de exóticas",
      "REAL",
      "%",
      "Percentual de árvores exóticas entre as identificadas"
    ),
    c(
      "classes_sociais_resumo",
      "pct_nativas_caatinga",
      "Percentual nativas da Caatinga",
      "REAL",
      "%",
      "Percentual de árvores nativas da Caatinga"
    ),
    c(
      "classes_sociais_resumo",
      "pct_nativas_brasil",
      "Percentual nativas do Brasil",
      "REAL",
      "%",
      "Percentual de árvores nativas do Brasil"
    ),
    c(
      "classes_sociais_resumo",
      "pct_poda_drastica",
      "Percentual com poda drástica",
      "REAL",
      "%",
      "Percentual de árvores submetidas a poda drástica"
    ),
    c(
      "classes_sociais_resumo",
      "altura_media_m",
      "Altura média",
      "REAL",
      "m",
      "Média aritmética da altura das árvores"
    ),
    c(
      "classes_sociais_resumo",
      "altura_mediana_m",
      "Altura mediana",
      "REAL",
      "m",
      "Mediana da altura das árvores"
    ),
    c(
      "classes_sociais_resumo",
      "area_copa_media_m2",
      "Área média da copa",
      "REAL",
      "m²",
      "Média aritmética da área individual de copa"
    ),
    c(
      "classes_sociais_resumo",
      "area_copa_mediana_m2",
      "Área mediana da copa",
      "REAL",
      "m²",
      "Mediana da área individual de copa"
    ),
    c(
      "classes_sociais_resumo",
      "area_copa_bruta_m2",
      "Cobertura arbórea bruta",
      "REAL",
      "m²",
      "Soma das áreas individuais de copa"
    ),
    c(
      "classes_sociais_resumo",
      "area_copa_liquida_m2",
      "Cobertura arbórea líquida",
      "REAL",
      "m²",
      "Área da união espacial das copas descontando sobreposição"
    ),
    c(
      "classes_sociais_resumo",
      "sobreposicao_copa_pct",
      "Sobreposição de copas",
      "REAL",
      "%",
      "Percentual de sobreposição entre copas na classe social"
    )
  )

  mat <- do.call(rbind, linhas)
  data.frame(
    tabela = mat[, 1],
    coluna = mat[, 2],
    label = mat[, 3],
    tipo = mat[, 4],
    unidade = mat[, 5],
    descricao = mat[, 6],
    stringsAsFactors = FALSE
  )
}

exportar_sqlite <- function(
  bairros_dim,
  especies_dim,
  arvores_sf,
  bairros_resumo_df,
  classes_sociais_resumo,
  caminho,
  classes_ref = obter_classes_ref(),
  bairros_ref = obter_bairros_ref(),
  especies_ref = obter_especies_ref()
) {
  dir.create(dirname(caminho), recursive = TRUE, showWarnings = FALSE)
  if (file.exists(caminho)) {
    unlink(caminho)
  }

  con <- DBI::dbConnect(RSQLite::SQLite(), caminho)
  on.exit(DBI::dbDisconnect(con), add = TRUE)

  DBI::dbExecute(con, "PRAGMA foreign_keys = ON;")

  # 1. Schema DDL com chaves primárias, estrangeiras e restrições
  ddl <- c(
    "CREATE TABLE classes_sociais (
      classe_social TEXT PRIMARY KEY CHECK (classe_social IN ('A', 'B', 'C', 'D')),
      label TEXT NOT NULL,
      area_terreno_classe TEXT NOT NULL,
      calcadas_km REAL NOT NULL CHECK (calcadas_km > 0),
      cor_hex TEXT NOT NULL
    );",
    "CREATE TABLE bairros (
      bairro_id INTEGER PRIMARY KEY,
      bairro_censo TEXT NOT NULL UNIQUE,
      bairro_oficial TEXT NOT NULL,
      label TEXT NOT NULL,
      classe_social TEXT NOT NULL REFERENCES classes_sociais(classe_social)
    );",
    "CREATE TABLE especies (
      especie_id INTEGER PRIMARY KEY,
      especie TEXT NOT NULL UNIQUE,
      label TEXT NOT NULL,
      nome_cientifico TEXT,
      nome_cientifico_artigo TEXT,
      flora_id INTEGER,
      familia TEXT,
      genero TEXT,
      origem TEXT,
      estabelecimento_flora TEXT,
      endemismo_brasil TEXT,
      dominios_fitogeograficos TEXT,
      ocorrencia_estados TEXT,
      ocorre_pe INTEGER CHECK (ocorre_pe IS NULL OR ocorre_pe IN (0, 1)),
      forma_vida TEXT,
      habitat TEXT,
      tipo_vegetacao TEXT,
      status_ameaca_cnc TEXT,
      status_ameaca_mma TEXT,
      nomes_populares_flora TEXT,
      icone_tipo TEXT NOT NULL,
      cor_origem TEXT NOT NULL
    );",
    "CREATE TABLE sinonimos_bairros (
      termo_original TEXT PRIMARY KEY,
      bairro_id INTEGER NOT NULL REFERENCES bairros(bairro_id)
    );",
    "CREATE TABLE sinonimos_especies (
      termo_original TEXT PRIMARY KEY,
      especie_id INTEGER NOT NULL REFERENCES especies(especie_id)
    );",
    "CREATE TABLE arvores (
      arv_id INTEGER PRIMARY KEY,
      bairro_id INTEGER NOT NULL REFERENCES bairros(bairro_id),
      especie_id INTEGER NOT NULL REFERENCES especies(especie_id),
      utm_x REAL NOT NULL,
      utm_y REAL NOT NULL,
      longitude REAL NOT NULL,
      latitude REAL NOT NULL,
      copa_diametro_m REAL NOT NULL CHECK (copa_diametro_m >= 0),
      area_copa_m2 REAL NOT NULL CHECK (area_copa_m2 >= 0),
      altura_m REAL CHECK (altura_m IS NULL OR altura_m > 0),
      porte TEXT NOT NULL,
      poda_drastica INTEGER NOT NULL CHECK (poda_drastica IN (0, 1)),
      distancia_entre_arvores_m REAL,
      dist_vizinho_m REAL,
      icone_tipo TEXT NOT NULL,
      escala_icone REAL NOT NULL
    );",
    "CREATE TABLE bairros_resumo (
      bairro_id INTEGER PRIMARY KEY REFERENCES bairros(bairro_id),
      n_arvores INTEGER NOT NULL,
      riqueza_especies INTEGER NOT NULL,
      indice_shannon REAL,
      pct_exoticas REAL,
      pct_nativas_caatinga REAL,
      pct_nativas_brasil REAL,
      pct_poda_drastica REAL,
      altura_media_m REAL,
      altura_mediana_m REAL,
      copa_diametro_medio_m REAL,
      area_copa_media_m2 REAL,
      area_copa_bruta_m2 REAL,
      area_copa_liquida_m2 REAL,
      sobreposicao_copa_pct REAL,
      dist_vizinho_mediana_m REAL
    );",
    "CREATE TABLE classes_sociais_resumo (
      classe_social TEXT PRIMARY KEY REFERENCES classes_sociais(classe_social),
      n_arvores INTEGER NOT NULL,
      adensamento_arv_km REAL,
      riqueza_especies INTEGER NOT NULL,
      indice_shannon REAL,
      pct_exoticas REAL,
      pct_nativas_caatinga REAL,
      pct_nativas_brasil REAL,
      pct_poda_drastica REAL,
      altura_media_m REAL,
      altura_mediana_m REAL,
      area_copa_media_m2 REAL,
      area_copa_mediana_m2 REAL,
      area_copa_bruta_m2 REAL,
      area_copa_liquida_m2 REAL,
      sobreposicao_copa_pct REAL
    );",
    "CREATE TABLE dicionario_dados (
      tabela TEXT NOT NULL,
      coluna TEXT NOT NULL,
      label TEXT NOT NULL,
      tipo TEXT NOT NULL,
      unidade TEXT,
      descricao TEXT NOT NULL,
      PRIMARY KEY (tabela, coluna)
    );"
  )

  for (sql in ddl) {
    DBI::dbExecute(con, sql)
  }

  # 2. Inserção em ordem de dependência das chaves estrangeiras
  DBI::dbAppendTable(con, "classes_sociais", classes_ref)
  DBI::dbAppendTable(con, "bairros", bairros_dim)
  DBI::dbAppendTable(con, "especies", especies_dim)

  sin_bairros <- bairros_ref |>
    dplyr::left_join(
      bairros_dim |> dplyr::select(bairro_id, bairro_censo),
      by = "bairro_censo",
      relationship = "many-to-one"
    ) |>
    dplyr::transmute(
      termo_original = bairro_original,
      bairro_id = as.integer(bairro_id)
    )
  DBI::dbAppendTable(con, "sinonimos_bairros", sin_bairros)

  sin_especies <- especies_ref |>
    dplyr::left_join(
      especies_dim |> dplyr::select(especie_id, especie),
      by = "especie",
      relationship = "many-to-one"
    ) |>
    dplyr::transmute(
      termo_original = especie_original,
      especie_id = as.integer(especie_id)
    )
  DBI::dbAppendTable(con, "sinonimos_especies", sin_especies)

  arvores_tbl <- sf::st_drop_geometry(arvores_sf) |>
    dplyr::transmute(
      arv_id = as.integer(arv_id),
      bairro_id = as.integer(bairro_id),
      especie_id = as.integer(especie_id),
      utm_x = as.numeric(utm_x),
      utm_y = as.numeric(utm_y),
      longitude = as.numeric(longitude),
      latitude = as.numeric(latitude),
      copa_diametro_m = as.numeric(copa_diametro_m),
      area_copa_m2 = as.numeric(area_copa_m2),
      altura_m = as.numeric(altura_m),
      porte = as.character(porte),
      poda_drastica = as.integer(poda_drastica),
      distancia_entre_arvores_m = as.numeric(distancia_entre_arvores_m),
      dist_vizinho_m = as.numeric(dist_vizinho_m),
      icone_tipo = as.character(icone_tipo),
      escala_icone = as.numeric(escala_icone)
    )
  DBI::dbAppendTable(con, "arvores", arvores_tbl)

  bairros_res_tbl <- bairros_resumo_df |>
    dplyr::select(
      bairro_id,
      n_arvores,
      riqueza_especies,
      indice_shannon,
      pct_exoticas,
      pct_nativas_caatinga,
      pct_nativas_brasil,
      pct_poda_drastica,
      altura_media_m,
      altura_mediana_m,
      copa_diametro_medio_m,
      area_copa_media_m2,
      area_copa_bruta_m2,
      area_copa_liquida_m2,
      sobreposicao_copa_pct,
      dist_vizinho_mediana_m
    )
  DBI::dbAppendTable(con, "bairros_resumo", bairros_res_tbl)

  classes_res_tbl <- classes_sociais_resumo |>
    dplyr::select(
      classe_social,
      n_arvores,
      adensamento_arv_km,
      riqueza_especies,
      indice_shannon,
      pct_exoticas,
      pct_nativas_caatinga,
      pct_nativas_brasil,
      pct_poda_drastica,
      altura_media_m,
      altura_mediana_m,
      area_copa_media_m2,
      area_copa_mediana_m2,
      area_copa_bruta_m2,
      area_copa_liquida_m2,
      sobreposicao_copa_pct
    )
  DBI::dbAppendTable(con, "classes_sociais_resumo", classes_res_tbl)

  DBI::dbAppendTable(con, "dicionario_dados", construir_dicionario_dados())

  # 3. Índices para consultas rápidas
  indices <- c(
    "CREATE INDEX idx_arvores_bairro ON arvores(bairro_id);",
    "CREATE INDEX idx_arvores_especie ON arvores(especie_id);",
    "CREATE INDEX idx_arvores_poda ON arvores(poda_drastica);",
    "CREATE INDEX idx_bairros_classe ON bairros(classe_social);",
    "CREATE INDEX idx_especies_origem ON especies(origem);",
    "CREATE INDEX idx_especies_familia ON especies(familia);"
  )
  for (idx in indices) {
    DBI::dbExecute(con, idx)
  }

  # 4. Views desnormalizadas com labels prontos para consumo analítico
  DBI::dbExecute(
    con,
    "CREATE VIEW vw_arvores_completa AS
     SELECT
       a.arv_id,
       b.bairro_censo,
       b.bairro_oficial,
       b.label AS bairro_label,
       c.classe_social,
       c.label AS classe_social_label,
       e.especie,
       e.label AS especie_label,
       e.nome_cientifico,
       e.familia,
       e.genero,
       e.origem,
       e.estabelecimento_flora,
       e.endemismo_brasil,
       e.dominios_fitogeograficos,
       e.ocorre_pe,
       e.forma_vida,
       e.status_ameaca_cnc,
       e.status_ameaca_mma,
       a.utm_x,
       a.utm_y,
       a.longitude,
       a.latitude,
       a.copa_diametro_m,
       a.area_copa_m2,
       a.altura_m,
       a.porte,
       a.poda_drastica,
       a.distancia_entre_arvores_m,
       a.dist_vizinho_m,
       a.icone_tipo,
       a.escala_icone,
       e.cor_origem,
       c.cor_hex AS cor_classe
     FROM arvores a
     JOIN bairros b ON a.bairro_id = b.bairro_id
     JOIN classes_sociais c ON b.classe_social = c.classe_social
     JOIN especies e ON a.especie_id = e.especie_id;"
  )

  DBI::dbExecute(
    con,
    "CREATE VIEW vw_bairros_completa AS
     SELECT
       b.bairro_id,
       b.bairro_censo,
       b.bairro_oficial,
       b.label AS bairro_label,
       c.classe_social,
       c.label AS classe_social_label,
       c.cor_hex AS cor_classe,
       r.n_arvores,
       r.riqueza_especies,
       r.indice_shannon,
       r.pct_exoticas,
       r.pct_nativas_caatinga,
       r.pct_nativas_brasil,
       r.pct_poda_drastica,
       r.altura_media_m,
       r.altura_mediana_m,
       r.copa_diametro_medio_m,
       r.area_copa_media_m2,
       r.area_copa_bruta_m2,
       r.area_copa_liquida_m2,
       r.sobreposicao_copa_pct,
       r.dist_vizinho_mediana_m
     FROM bairros_resumo r
     JOIN bairros b ON r.bairro_id = b.bairro_id
     JOIN classes_sociais c ON b.classe_social = c.classe_social;"
  )

  # Views reproduzindo as tabelas dos artigos originais
  DBI::dbExecute(
    con,
    "CREATE VIEW vw_variedade_especies AS
     SELECT
       COALESCE(e.nome_cientifico, '—') AS nome_cientifico,
       e.especie,
       COALESCE(e.familia, '—') AS familia,
       COUNT(a.arv_id) AS quantidade,
       ROUND(100.0 * COUNT(a.arv_id) / (SELECT COUNT(*) FROM arvores), 2) AS participacao_pct,
       COALESCE(e.origem, 'Não identificada') AS origem
     FROM arvores a
     JOIN especies e ON a.especie_id = e.especie_id
     GROUP BY e.especie_id
     ORDER BY
       CASE COALESCE(e.origem, 'Não identificada')
         WHEN 'Exótica' THEN 1
         WHEN 'Nativa do Brasil' THEN 2
         WHEN 'Nativa da Caatinga' THEN 3
         ELSE 4
       END,
       quantidade DESC,
       e.especie;"
  )

  DBI::dbExecute(
    con,
    "CREATE VIEW vw_estatisticas_origem AS
     WITH base AS (
       SELECT
         CASE
           WHEN e.origem IN ('Nativa da Caatinga', 'Nativa do Brasil') THEN 'Nativas (Total)'
           WHEN e.origem = 'Exótica' THEN 'Exóticas'
           ELSE NULL
         END AS grupo,
         a.area_copa_m2 AS valor
       FROM arvores a
       JOIN especies e ON a.especie_id = e.especie_id
       WHERE e.origem IS NOT NULL
       UNION ALL
       SELECT
         e.origem AS grupo,
         a.area_copa_m2 AS valor
       FROM arvores a
       JOIN especies e ON a.especie_id = e.especie_id
       WHERE e.origem IN ('Nativa da Caatinga', 'Nativa do Brasil')
     ),
     ordenado AS (
       SELECT
         grupo,
         valor,
         ROW_NUMBER() OVER (PARTITION BY grupo ORDER BY valor) AS rn,
         COUNT(*) OVER (PARTITION BY grupo) AS n
       FROM base
     ),
     momentos AS (
       SELECT
         grupo,
         COUNT(*) AS n_arvores,
         AVG(valor) AS media,
         MIN(valor) AS minimo,
         MAX(valor) AS maximo
       FROM base
       GROUP BY grupo
     ),
     dispersao AS (
       SELECT
         b.grupo,
         CASE
           WHEN m.n_arvores > 1 THEN SUM((b.valor - m.media) * (b.valor - m.media)) / (m.n_arvores - 1.0)
           ELSE 0.0
         END AS variancia
       FROM base b
       JOIN momentos m ON b.grupo = m.grupo
       GROUP BY b.grupo
     ),
     quantis AS (
       SELECT
         grupo,
         AVG(CASE WHEN rn IN ((n + 3) / 4, (n + 4) / 4) THEN valor END) AS q1,
         AVG(CASE WHEN rn IN ((n + 1) / 2, (n + 2) / 2) THEN valor END) AS mediana,
         AVG(CASE WHEN rn IN ((3 * n + 1) / 4, (3 * n + 2) / 4) THEN valor END) AS q3
       FROM ordenado
       GROUP BY grupo
     ),
     freq AS (
       SELECT
         grupo,
         ROUND(valor, 2) AS valor_arr,
         COUNT(*) AS f,
         ROW_NUMBER() OVER (PARTITION BY grupo ORDER BY COUNT(*) DESC, ROUND(valor, 2) ASC) AS r_moda
       FROM base
       GROUP BY grupo, ROUND(valor, 2)
     )
     SELECT
       m.grupo,
       m.n_arvores,
       ROUND(m.media, 2) AS media,
       ROUND(q.mediana, 2) AS mediana,
       f.valor_arr AS moda,
       ROUND(d.variancia, 2) AS variancia,
       ROUND(SQRT(d.variancia), 2) AS desvio_padrao,
       ROUND(m.maximo, 2) AS maximo,
       ROUND(m.minimo, 2) AS minimo,
       ROUND(q.q1, 2) AS q1,
       ROUND(q.q3, 2) AS q3
     FROM momentos m
     JOIN dispersao d ON m.grupo = d.grupo
     JOIN quantis q ON m.grupo = q.grupo
     JOIN freq f ON m.grupo = f.grupo AND f.r_moda = 1
     ORDER BY
       CASE m.grupo
         WHEN 'Nativas (Total)' THEN 1
         WHEN 'Nativa da Caatinga' THEN 2
         WHEN 'Nativa do Brasil' THEN 3
         ELSE 4
       END;"
  )

  DBI::dbExecute(
    con,
    "CREATE VIEW vw_especies_por_classe AS
     SELECT
       e.especie,
       COALESCE(e.nome_cientifico, '—') AS nome_cientifico,
       COALESCE(e.familia, '—') AS familia,
       COALESCE(e.origem, 'Não identificada') AS origem,
       SUM(CASE WHEN b.classe_social = 'A' THEN 1 ELSE 0 END) AS classe_a,
       SUM(CASE WHEN b.classe_social = 'B' THEN 1 ELSE 0 END) AS classe_b,
       SUM(CASE WHEN b.classe_social = 'C' THEN 1 ELSE 0 END) AS classe_c,
       SUM(CASE WHEN b.classe_social = 'D' THEN 1 ELSE 0 END) AS classe_d,
       COUNT(a.arv_id) AS total
     FROM arvores a
     JOIN especies e ON a.especie_id = e.especie_id
     JOIN bairros b ON a.bairro_id = b.bairro_id
     GROUP BY e.especie_id
     ORDER BY
       CASE WHEN e.especie LIKE 'Não identificada%' THEN 2 ELSE 1 END,
       e.especie;"
  )

  DBI::dbExecute(
    con,
    "CREATE VIEW vw_estatisticas_classe_social AS
     WITH base AS (
       SELECT b.classe_social, 'Altura (m)' AS indice, a.altura_m AS valor
       FROM arvores a
       JOIN bairros b ON a.bairro_id = b.bairro_id
       WHERE a.altura_m IS NOT NULL
       UNION ALL
       SELECT b.classe_social, 'Cobertura (m²)' AS indice, a.area_copa_m2 AS valor
       FROM arvores a
       JOIN bairros b ON a.bairro_id = b.bairro_id
       WHERE a.area_copa_m2 IS NOT NULL
     ),
     ordenado AS (
       SELECT
         classe_social,
         indice,
         valor,
         ROW_NUMBER() OVER (PARTITION BY classe_social, indice ORDER BY valor) AS rn,
         COUNT(*) OVER (PARTITION BY classe_social, indice) AS n
       FROM base
     ),
     momentos AS (
       SELECT
         classe_social,
         indice,
         COUNT(*) AS n,
         AVG(valor) AS media,
         MIN(valor) AS minimo,
         MAX(valor) AS maximo
       FROM base
       GROUP BY classe_social, indice
     ),
     dispersao AS (
       SELECT
         b.classe_social,
         b.indice,
         CASE
           WHEN m.n > 1 THEN SUM((b.valor - m.media) * (b.valor - m.media)) / (m.n - 1.0)
           ELSE 0.0
         END AS variancia
       FROM base b
       JOIN momentos m ON b.classe_social = m.classe_social AND b.indice = m.indice
       GROUP BY b.classe_social, b.indice
     ),
     medianas AS (
       SELECT
         classe_social,
         indice,
         AVG(CASE WHEN rn IN ((n + 1) / 2, (n + 2) / 2) THEN valor END) AS mediana
       FROM ordenado
       GROUP BY classe_social, indice
     ),
     freq AS (
       SELECT
         classe_social,
         indice,
         ROUND(valor, 2) AS valor_arr,
         COUNT(*) AS f,
         ROW_NUMBER() OVER (PARTITION BY classe_social, indice ORDER BY COUNT(*) DESC, ROUND(valor, 2) ASC) AS r_moda
       FROM base
       GROUP BY classe_social, indice, ROUND(valor, 2)
     )
     SELECT
       m.classe_social,
       m.indice,
       printf(
         'Média: %.2f · Moda: %.2f · Mediana: %.2f · Var: %.2f · DP: %.2f · Máx: %.2f · Mín: %.2f',
         m.media, f.valor_arr, med.mediana, d.variancia, SQRT(d.variancia), m.maximo, m.minimo
       ) AS estatisticas_descritivas,
       m.n,
       ROUND(m.media, 2) AS media,
       f.valor_arr AS moda,
       ROUND(med.mediana, 2) AS mediana,
       ROUND(d.variancia, 2) AS variancia,
       ROUND(SQRT(d.variancia), 2) AS desvio_padrao,
       ROUND(m.maximo, 2) AS maximo,
       ROUND(m.minimo, 2) AS minimo
     FROM momentos m
     JOIN dispersao d ON m.classe_social = d.classe_social AND m.indice = d.indice
     JOIN medianas med ON m.classe_social = med.classe_social AND m.indice = med.indice
     JOIN freq f ON m.classe_social = f.classe_social AND m.indice = f.indice AND f.r_moda = 1
     ORDER BY
       m.classe_social,
       CASE m.indice WHEN 'Altura (m)' THEN 1 ELSE 2 END;"
  )

  # 5. Validação estrita de integridade referencial
  fk_errors <- DBI::dbGetQuery(con, "PRAGMA foreign_key_check;")
  if (nrow(fk_errors) > 0L) {
    stop("Violação de chave estrangeira detectada ao gerar SQLite.")
  }

  caminho
}

ler_view_sqlite <- function(caminho_sqlite, nome_view) {
  con <- DBI::dbConnect(RSQLite::SQLite(), caminho_sqlite)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  DBI::dbGetQuery(
    con,
    paste0("SELECT * FROM ", DBI::dbQuoteIdentifier(con, nome_view))
  )
}
