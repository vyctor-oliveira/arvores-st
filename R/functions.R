normalizar_chave <- function(x) {
  tolower(trimws(x))
}

eh_identificada <- function(especie) {
  x <- as.character(especie)
  !is.na(x) & !grepl("^Não identificada", x)
}

limpar_nomes_populares <- function(x) {
  vapply(
    x,
    function(val) {
      if (is.na(val) || !nzchar(trimws(val))) {
        return(NA_character_)
      }
      partes <- trimws(unlist(strsplit(val, "\\|")))
      nomes <- trimws(sub("/.*$", "", partes))
      nomes <- unique(nomes[nzchar(nomes)])
      if (!length(nomes)) NA_character_ else paste(nomes, collapse = ", ")
    },
    character(1),
    USE.NAMES = FALSE
  )
}

calcular_shannon <- function(especie) {
  especies_validas <- as.character(especie)[eh_identificada(especie)]
  if (length(especies_validas) == 0L) {
    return(NA_real_)
  }
  p <- as.numeric(table(especies_validas)) / length(especies_validas)
  -sum(p * log(p))
}

calcular_dist_vizinho_m <- function(x, y) {
  n <- length(x)
  if (n < 2L) {
    return(rep(NA_real_, n))
  }
  ord <- order(x)
  xs <- x[ord]
  ys <- y[ord]
  d2_min <- rep(Inf, n)

  for (i in seq_len(n)) {
    xi <- xs[i]
    yi <- ys[i]
    best <- d2_min[i]
    j <- i + 1L
    while (j <= n) {
      dx <- xs[j] - xi
      if (dx * dx >= best) {
        break
      }
      dy <- ys[j] - yi
      d2 <- dx * dx + dy * dy
      if (d2 < best) {
        best <- d2
      }
      if (d2 < d2_min[j]) {
        d2_min[j] <- d2
      }
      j <- j + 1L
    }
    d2_min[i] <- best
  }

  dist_nn <- numeric(n)
  dist_nn[ord] <- sqrt(d2_min)
  dist_nn
}

calcular_metricas_grupo <- function(sub, area_liquida) {
  area_bruta <- sum(sub$area_copa_m2, na.rm = TRUE)
  especies_validas <- as.character(sub$especie)[eh_identificada(sub$especie)]

  list(
    n_arvores = nrow(sub),
    riqueza_especies = length(unique(especies_validas)),
    indice_shannon = round(calcular_shannon(sub$especie), 3),
    pct_exoticas = round(
      100 * mean(sub$origem == "Exótica", na.rm = TRUE),
      2
    ),
    pct_nativas_caatinga = round(
      100 * mean(sub$origem == "Nativa da Caatinga", na.rm = TRUE),
      2
    ),
    pct_nativas_brasil = round(
      100 * mean(sub$origem == "Nativa do Brasil", na.rm = TRUE),
      2
    ),
    pct_poda_drastica = round(100 * mean(sub$poda_drastica), 2),
    altura_media_m = round(mean(sub$altura_m, na.rm = TRUE), 2),
    altura_mediana_m = round(stats::median(sub$altura_m, na.rm = TRUE), 2),
    copa_diametro_medio_m = round(mean(sub$copa_diametro_m, na.rm = TRUE), 2),
    area_copa_media_m2 = round(mean(sub$area_copa_m2, na.rm = TRUE), 2),
    area_copa_mediana_m2 = round(stats::median(sub$area_copa_m2, na.rm = TRUE), 2),
    area_copa_bruta_m2 = round(area_bruta, 2),
    area_copa_liquida_m2 = round(area_liquida, 2),
    sobreposicao_copa_pct = round(100 * (1 - area_liquida / area_bruta), 2)
  )
}

construir_bairros_dim <- function(bairros_ref = obter_bairros_ref()) {
  bairros_ref |>
    dplyr::distinct(bairro_censo, bairro_oficial, classe_social) |>
    dplyr::arrange(classe_social, bairro_censo) |>
    dplyr::mutate(
      bairro_id = seq_len(dplyr::n()),
      label = dplyr::if_else(
        bairro_censo == bairro_oficial,
        bairro_censo,
        paste0(bairro_censo, " (", bairro_oficial, ")")
      )
    ) |>
    dplyr::select(bairro_id, bairro_censo, bairro_oficial, label, classe_social)
}

construir_especies_dim <- function(especies_ref = obter_especies_ref()) {
  base_esp <- especies_ref |>
    dplyr::distinct(especie, nome_cientifico_artigo, familia_artigo, origem) |>
    dplyr::arrange(especie)

  com_nome <- !is.na(base_esp$nome_cientifico_artigo)
  nomes_consulta <- vapply(
    base_esp$nome_cientifico_artigo[com_nome],
    flora::remove.authors,
    character(1)
  )

  flora_res <- flora::get.taxa(
    nomes_consulta,
    replace.synonyms = TRUE,
    suggest.names = FALSE,
    life.form = TRUE,
    habitat = TRUE,
    vegetation.type = TRUE,
    vernacular = TRUE,
    states = TRUE,
    establishment = TRUE,
    domain = TRUE,
    endemism = TRUE,
    drop = NULL
  )

  flora_df <- data.frame(
    especie = base_esp$especie[com_nome],
    flora_id = suppressWarnings(as.integer(flora_res$id)),
    nome_cientifico_flora = flora_res$scientific.name,
    familia_flora = flora_res$family,
    genero_flora = flora_res$genus,
    estabelecimento_flora = dplyr::case_when(
      flora_res$establishment == "native" ~ "Nativa",
      flora_res$establishment == "naturalized" ~ "Naturalizada",
      flora_res$establishment == "cultivated" ~ "Cultivada",
      .default = NA_character_
    ),
    endemismo_brasil = dplyr::case_when(
      flora_res$endemism == "Endemica" ~ "Endêmica",
      flora_res$endemism == "Não endemica" ~ "Não endêmica",
      .default = NA_character_
    ),
    dominios_fitogeograficos = flora_res$domain,
    ocorrencia_estados = flora_res$occurrence,
    ocorre_pe = dplyr::if_else(
      is.na(flora_res$occurrence),
      NA_integer_,
      as.integer(grepl("(^|\\|)BR-PE(\\||$)", flora_res$occurrence))
    ),
    forma_vida = flora_res$life.form,
    habitat = flora_res$habitat,
    tipo_vegetacao = flora_res$vegetation.type,
    status_ameaca_cnc = flora_res$threat.status.cnc,
    status_ameaca_mma = flora_res$threat.status.mma2022,
    nomes_populares_flora = limpar_nomes_populares(flora_res$vernacular.name),
    stringsAsFactors = FALSE
  )

  base_esp |>
    dplyr::left_join(flora_df, by = "especie", relationship = "one-to-one") |>
    dplyr::mutate(
      especie_id = seq_len(dplyr::n()),
      nome_cientifico = dplyr::coalesce(
        nome_cientifico_flora,
        nome_cientifico_artigo
      ),
      familia = dplyr::coalesce(familia_flora, familia_artigo),
      genero = dplyr::coalesce(
        genero_flora,
        dplyr::if_else(
          is.na(nome_cientifico),
          NA_character_,
          sub(" .*$", "", nome_cientifico)
        )
      ),
      label = dplyr::if_else(
        is.na(nome_cientifico),
        especie,
        paste0(especie, " (", nome_cientifico, ")")
      ),
      icone_tipo = dplyr::case_when(
        !eh_identificada(especie) ~ "indefinida",
        familia == "Arecaceae" | grepl("Palmeira", forma_vida) ~ "palmeira",
        familia == "Cactaceae" ~ "cacto",
        familia %in% c("Pinaceae", "Casuarinaceae") ~ "conifera",
        !is.na(forma_vida) & forma_vida == "Arbusto" ~ "arbusto",
        .default = "arvore"
      ),
      cor_origem = dplyr::case_when(
        origem == "Nativa da Caatinga" ~ "#1b9e77",
        origem == "Nativa do Brasil" ~ "#66a61e",
        origem == "Exótica" ~ "#d95f02",
        .default = "#7570b3"
      )
    ) |>
    dplyr::select(
      especie_id,
      especie,
      label,
      nome_cientifico,
      nome_cientifico_artigo,
      flora_id,
      familia,
      genero,
      origem,
      estabelecimento_flora,
      endemismo_brasil,
      dominios_fitogeograficos,
      ocorrencia_estados,
      ocorre_pe,
      forma_vida,
      habitat,
      tipo_vegetacao,
      status_ameaca_cnc,
      status_ameaca_mma,
      nomes_populares_flora,
      icone_tipo,
      cor_origem
    )
}

limpar_arvores <- function(
  arvores_brutas,
  bairros_dim,
  especies_dim,
  bairros_ref = obter_bairros_ref(),
  especies_ref = obter_especies_ref(),
  classes_ref = obter_classes_ref()
) {
  bairros_map <- bairros_ref |>
    dplyr::mutate(bairro_chave = normalizar_chave(bairro_original)) |>
    dplyr::left_join(
      bairros_dim,
      by = c("bairro_censo", "bairro_oficial", "classe_social"),
      relationship = "many-to-one"
    ) |>
    dplyr::left_join(
      classes_ref |> dplyr::select(classe_social, classe_social_label = label, cor_classe = cor_hex),
      by = "classe_social",
      relationship = "many-to-one"
    ) |>
    dplyr::select(
      bairro_chave,
      bairro_id,
      bairro = bairro_oficial,
      bairro_censo,
      bairro_label = label,
      classe_social,
      classe_social_label,
      cor_classe
    )

  especies_map <- especies_ref |>
    dplyr::mutate(especie_chave = normalizar_chave(especie_original)) |>
    dplyr::select(especie_chave, especie) |>
    dplyr::left_join(
      especies_dim,
      by = "especie",
      relationship = "many-to-one"
    )

  id_nao_identificada <- especies_dim$especie_id[
    especies_dim$especie == "Não identificada"
  ]

  arvores_brutas |>
    janitor::clean_names() |>
    dplyr::select(-rua, -no_da_casa) |>
    dplyr::rename(arv_id = arv, utm_x = latitude, utm_y = longitude) |>
    dplyr::mutate(
      # Correções validadas pelos artigos originais (Lundgren & Silva, 2013):
      # - arv 4352 possui erro de vírgula (577 m -> 5,77 m; máx. Classe A = 120,18 m²)
      # - altura_m == 0 em árvores com copa > 2 m representa valor ausente (mín. medido = 0,30 m)
      copa_diametro_m = dplyr::if_else(
        arv_id == 4352 & copa_diametro_m == 577,
        5.77,
        copa_diametro_m
      ),
      altura_m = dplyr::na_if(altura_m, 0),
      bairro_chave = normalizar_chave(bairro),
      especie_chave = normalizar_chave(especie),
      poda_drastica = copa_diametro_m <= 0.07 |
        (!is.na(especie_chave) & grepl("poda drastica", especie_chave)),
      area_copa_m2 = pi * (copa_diametro_m / 2)^2
    ) |>
    dplyr::select(-bairro, -especie) |>
    dplyr::left_join(
      bairros_map,
      by = "bairro_chave",
      relationship = "many-to-one",
      na_matches = "never"
    ) |>
    dplyr::left_join(
      especies_map,
      by = "especie_chave",
      relationship = "many-to-one",
      na_matches = "never"
    ) |>
    dplyr::mutate(
      arv_id = as.integer(arv_id),
      especie_id = as.integer(dplyr::coalesce(especie_id, id_nao_identificada)),
      especie = dplyr::coalesce(especie, "Não identificada"),
      especie_label = dplyr::coalesce(label, "Não identificada"),
      cor_origem = dplyr::coalesce(cor_origem, "#7570b3"),
      icone_tipo = dplyr::if_else(
        poda_drastica,
        "podada",
        dplyr::coalesce(icone_tipo, "indefinida")
      ),
      porte = dplyr::case_when(
        is.na(altura_m) ~ "Indefinido",
        altura_m < 3 ~ "Pequeno",
        altura_m <= 6 ~ "Médio",
        .default = "Grande"
      ),
      escala_icone = dplyr::if_else(
        poda_drastica,
        0.55,
        pmin(
          1.80,
          pmax(
            0.60,
            round(
              0.65 + 0.10 * dplyr::coalesce(altura_m, 3.7) + 0.05 * copa_diametro_m,
              2
            )
          )
        )
      ),
      classe_social = factor(
        classe_social,
        levels = c("A", "B", "C", "D"),
        ordered = TRUE
      )
    ) |>
    dplyr::select(
      arv_id,
      utm_x,
      utm_y,
      bairro_id,
      bairro,
      bairro_censo,
      bairro_label,
      classe_social,
      classe_social_label,
      cor_classe,
      especie_id,
      especie,
      especie_label,
      nome_cientifico,
      flora_id,
      familia,
      genero,
      origem,
      estabelecimento_flora,
      endemismo_brasil,
      dominios_fitogeograficos,
      ocorrencia_estados,
      ocorre_pe,
      forma_vida,
      habitat,
      tipo_vegetacao,
      status_ameaca_cnc,
      status_ameaca_mma,
      nomes_populares_flora,
      copa_diametro_m,
      area_copa_m2,
      altura_m,
      porte,
      poda_drastica,
      distancia_entre_arvores_m,
      icone_tipo,
      escala_icone,
      cor_origem
    )
}

converter_para_utm <- function(arvores_limpas) {
  arvores_utm <- sf::st_as_sf(
    arvores_limpas,
    coords = c("utm_x", "utm_y"),
    crs = 31984,
    remove = FALSE
  )

  coords_utm <- sf::st_coordinates(arvores_utm)
  dist_vizinho <- calcular_dist_vizinho_m(coords_utm[, "X"], coords_utm[, "Y"])

  arvores_utm |>
    dplyr::mutate(dist_vizinho_m = round(dist_vizinho, 2)) |>
    dplyr::relocate(dist_vizinho_m, .after = distancia_entre_arvores_m)
}

converter_para_sf <- function(arvores_utm) {
  arvores_wgs84 <- sf::st_transform(arvores_utm, crs = 4326)
  coords_wgs84 <- sf::st_coordinates(arvores_wgs84)

  arvores_wgs84 |>
    dplyr::mutate(
      longitude = coords_wgs84[, "X"],
      latitude = coords_wgs84[, "Y"]
    ) |>
    dplyr::relocate(longitude, latitude, .after = utm_y)
}

preparar_arvores_mapa_sf <- function(arvores_sf) {
  invisible(loadNamespace("sf"))
  fmt_num <- function(x, sufixo = "") {
    dplyr::if_else(
      is.na(x),
      "—",
      paste0(format(round(x, 2), nsmall = 2, trim = TRUE), sufixo)
    )
  }

  arvores_sf |>
    dplyr::mutate(
      altura_m = round(altura_m, 2),
      copa_diametro_m = round(copa_diametro_m, 2),
      area_copa_m2 = round(area_copa_m2, 2),
      classe_social = as.character(classe_social),
      ocorre_pe = dplyr::if_else(is.na(ocorre_pe), NA, as.logical(ocorre_pe)),
      popup_html = paste0(
        "<strong>", especie, "</strong>",
        dplyr::if_else(
          is.na(nome_cientifico),
          "",
          paste0("<br/><em>", nome_cientifico, "</em>")
        ),
        dplyr::if_else(is.na(familia), "", paste0(" · ", familia)),
        "<br/>Origem: ", dplyr::coalesce(origem, "Não identificada"),
        dplyr::if_else(
          !is.na(endemismo_brasil) & endemismo_brasil == "Endêmica",
          " (Endêmica do Brasil)",
          ""
        ),
        dplyr::if_else(
          !is.na(status_ameaca_mma),
          paste0("<br/>Ameaça MMA: <strong>", status_ameaca_mma, "</strong>"),
          ""
        ),
        "<br/>Bairro: ", bairro_label, " · Classe ", classe_social,
        "<br/>Altura: ", fmt_num(altura_m, " m"),
        " · Copa: ", fmt_num(copa_diametro_m, " m"),
        " (", fmt_num(area_copa_m2, " m²"), ")",
        dplyr::if_else(poda_drastica, "<br/><em>Poda drástica</em>", "")
      )
    ) |>
    dplyr::select(
      id = arv_id,
      label = especie_label,
      especie,
      nome_cientifico,
      familia,
      origem,
      estabelecimento_flora,
      endemismo_brasil,
      dominios_fitogeograficos,
      ocorre_pe,
      forma_vida,
      status_ameaca_mma,
      bairro,
      bairro_censo,
      classe_social,
      altura_m,
      copa_diametro_m,
      area_copa_m2,
      porte,
      poda_drastica,
      dist_vizinho_m,
      icone_tipo,
      escala_icone,
      cor_origem,
      cor_classe,
      popup_html
    )
}

gerar_copas_mapa_sf <- function(arvores_utm) {
  invisible(loadNamespace("sf"))
  arvores_com_copa <- arvores_utm |>
    dplyr::filter(!poda_drastica, copa_diametro_m > 0.07)

  sf::st_buffer(
    arvores_com_copa,
    dist = arvores_com_copa$copa_diametro_m / 2,
    nQuadSegs = 4
  ) |>
    sf::st_transform(crs = 4326) |>
    dplyr::transmute(
      id = arv_id,
      especie,
      nome_cientifico,
      origem = dplyr::coalesce(origem, "Não identificada"),
      classe_social = as.character(classe_social),
      altura_m = round(dplyr::coalesce(altura_m, 0), 2),
      area_copa_m2 = round(area_copa_m2, 2),
      cor_origem
    )
}

calcular_copas_bairros_utm <- function(arvores_utm, n_quad_segs = 8L) {
  copas_geom <- sf::st_buffer(
    sf::st_geometry(arvores_utm),
    dist = arvores_utm$copa_diametro_m / 2,
    nQuadSegs = n_quad_segs
  )
  grupos <- split(seq_len(nrow(arvores_utm)), arvores_utm$bairro_id)

  linhas <- lapply(grupos, function(idx) {
    uniao <- sf::st_union(copas_geom[idx])
    sf::st_sf(
      bairro_id = as.integer(arvores_utm$bairro_id[idx[1]]),
      classe_social = as.character(arvores_utm$classe_social[idx[1]]),
      area_copa_liquida_m2 = as.numeric(sf::st_area(uniao)),
      geometry = uniao
    )
  })

  do.call(rbind, linhas)
}

resumir_bairros_sf <- function(arvores_utm, copas_bairros_utm) {
  invisible(loadNamespace("sf"))
  areas_liq <- stats::setNames(
    copas_bairros_utm$area_copa_liquida_m2,
    as.character(copas_bairros_utm$bairro_id)
  )
  grupos <- split(seq_len(nrow(arvores_utm)), arvores_utm$bairro_id)

  linhas <- lapply(grupos, function(idx) {
    sub <- arvores_utm[idx, ]
    b_id <- as.integer(sub$bairro_id[1])
    area_liquida <- areas_liq[[as.character(b_id)]]
    met <- calcular_metricas_grupo(sub, area_liquida)

    multiponto <- sf::st_union(sf::st_geometry(sub))
    envoltoria <- sf::st_concave_hull(multiponto, ratio = 0.25) |>
      sf::st_buffer(dist = 15)

    sf::st_sf(
      bairro_id = b_id,
      bairro_censo = as.character(sub$bairro_censo[1]),
      bairro_oficial = as.character(sub$bairro[1]),
      label = as.character(sub$bairro_label[1]),
      classe_social = as.character(sub$classe_social[1]),
      cor_classe = as.character(sub$cor_classe[1]),
      n_arvores = met$n_arvores,
      riqueza_especies = met$riqueza_especies,
      indice_shannon = met$indice_shannon,
      pct_exoticas = met$pct_exoticas,
      pct_nativas_caatinga = met$pct_nativas_caatinga,
      pct_nativas_brasil = met$pct_nativas_brasil,
      pct_poda_drastica = met$pct_poda_drastica,
      altura_media_m = met$altura_media_m,
      altura_mediana_m = met$altura_mediana_m,
      copa_diametro_medio_m = met$copa_diametro_medio_m,
      area_copa_media_m2 = met$area_copa_media_m2,
      area_copa_bruta_m2 = met$area_copa_bruta_m2,
      area_copa_liquida_m2 = met$area_copa_liquida_m2,
      sobreposicao_copa_pct = met$sobreposicao_copa_pct,
      dist_vizinho_mediana_m = round(
        stats::median(sub$dist_vizinho_m, na.rm = TRUE),
        2
      ),
      geometry = envoltoria
    )
  })

  do.call(rbind, linhas) |>
    dplyr::arrange(classe_social, dplyr::desc(n_arvores)) |>
    sf::st_transform(crs = 4326)
}

resumir_classes_sociais <- function(
  arvores_limpas,
  copas_bairros_utm,
  classes_ref = obter_classes_ref()
) {
  invisible(loadNamespace("sf"))
  grupos <- split(seq_len(nrow(arvores_limpas)), arvores_limpas$classe_social)

  resumo <- do.call(
    rbind,
    lapply(names(grupos), function(cl) {
      sub <- arvores_limpas[grupos[[cl]], ]
      sub_copas <- copas_bairros_utm[copas_bairros_utm$classe_social == cl, ]
      area_liquida <- if (nrow(sub_copas) == 1L) {
        sub_copas$area_copa_liquida_m2
      } else {
        as.numeric(sf::st_area(sf::st_union(sf::st_geometry(sub_copas))))
      }
      met <- calcular_metricas_grupo(sub, area_liquida)

      data.frame(
        classe_social = cl,
        n_arvores = met$n_arvores,
        riqueza_especies = met$riqueza_especies,
        indice_shannon = met$indice_shannon,
        pct_exoticas = met$pct_exoticas,
        pct_nativas_caatinga = met$pct_nativas_caatinga,
        pct_nativas_brasil = met$pct_nativas_brasil,
        pct_poda_drastica = met$pct_poda_drastica,
        altura_media_m = met$altura_media_m,
        altura_mediana_m = met$altura_mediana_m,
        area_copa_media_m2 = met$area_copa_media_m2,
        area_copa_mediana_m2 = met$area_copa_mediana_m2,
        area_copa_bruta_m2 = met$area_copa_bruta_m2,
        area_copa_liquida_m2 = met$area_copa_liquida_m2,
        sobreposicao_copa_pct = met$sobreposicao_copa_pct,
        stringsAsFactors = FALSE
      )
    })
  )

  classes_ref |>
    dplyr::left_join(resumo, by = "classe_social") |>
    dplyr::mutate(
      adensamento_arv_km = round(n_arvores / calcadas_km, 2)
    ) |>
    dplyr::relocate(adensamento_arv_km, .after = n_arvores)
}

exportar_geojson <- function(dados_sf, caminho, id_field = NULL) {
  dir.create(dirname(caminho), recursive = TRUE, showWarnings = FALSE)
  if (file.exists(caminho)) {
    unlink(caminho)
  }
  opcoes <- c("RFC7946=YES", "COORDINATE_PRECISION=6")
  if (!is.null(id_field)) {
    opcoes <- c(opcoes, paste0("ID_FIELD=", id_field), "ID_TYPE=Integer")
  }
  sf::write_sf(
    dados_sf,
    caminho,
    driver = "GeoJSON",
    append = FALSE,
    layer_options = opcoes
  )
  caminho
}

exportar_parquet <- function(dados_sf, caminho) {
  dir.create(dirname(caminho), recursive = TRUE, showWarnings = FALSE)
  if (file.exists(caminho)) {
    unlink(caminho)
  }
  sf::write_sf(dados_sf, caminho, append = FALSE)
  caminho
}
