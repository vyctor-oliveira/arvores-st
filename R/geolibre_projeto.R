preparar_pontos_geolibre <- function(arvores_sf) {
  invisible(loadNamespace("sf"))
  fmt_num <- function(x, sufixo = "") {
    dplyr::if_else(
      is.na(x),
      "não informada",
      paste0(format(round(x, 2), nsmall = 2, trim = TRUE), sufixo)
    )
  }

  arvores_sf |>
    dplyr::mutate(
      altura_m = round(altura_m, 2),
      copa_diametro_m = round(copa_diametro_m, 2),
      area_copa_m2 = round(area_copa_m2, 2),
      distancia_entre_arvores_m = round(distancia_entre_arvores_m, 2),
      longitude = round(longitude, 6),
      latitude = round(latitude, 6),
      classe_social_chr = as.character(classe_social),
      poda_drastica_lbl = dplyr::if_else(poda_drastica, "Sim", "Não"),
      ocorre_pe_lbl = dplyr::case_when(
        is.na(ocorre_pe) ~ NA_character_,
        ocorre_pe == 1L ~ "Sim",
        .default = "Não"
      ),
      descricao = paste0(
        especie,
        dplyr::if_else(
          is.na(nome_cientifico),
          "",
          paste0(" (", nome_cientifico, ")")
        ),
        dplyr::if_else(is.na(familia), "", paste0(", família ", familia)),
        ". Origem: ", dplyr::coalesce(origem, "Não identificada"),
        dplyr::if_else(
          !is.na(endemismo_brasil) & endemismo_brasil == "Endêmica",
          " (endêmica do Brasil)",
          ""
        ),
        dplyr::if_else(
          !is.na(status_ameaca_mma),
          paste0(". Ameaça MMA 2022: ", status_ameaca_mma),
          ""
        ),
        ". Localizada em ", bairro_label,
        " (Classe ", classe_social_chr, ").",
        " Altura: ", fmt_num(altura_m, " m"),
        "; copa: ", fmt_num(copa_diametro_m, " m"),
        " (", fmt_num(area_copa_m2, " m²"), "); porte: ", porte,
        dplyr::if_else(poda_drastica, "; submetida a poda drástica.", ".")
      )
    ) |>
    dplyr::select(
      id = arv_id,
      descricao,
      especie,
      nome_cientifico,
      familia,
      genero,
      flora_id,
      origem,
      estabelecimento_flora,
      endemismo_brasil,
      dominios_fitogeograficos,
      ocorrencia_estados,
      ocorre_pe = ocorre_pe_lbl,
      forma_vida,
      habitat,
      tipo_vegetacao,
      status_ameaca_cnc,
      status_ameaca_mma,
      nomes_populares_flora,
      bairro = bairro_label,
      bairro_oficial = bairro,
      bairro_censo,
      classe_social = classe_social_chr,
      altura_m,
      copa_diametro_m,
      area_copa_m2,
      porte,
      poda_drastica = poda_drastica_lbl,
      distancia_calcada_m = distancia_entre_arvores_m,
      dist_vizinho_m,
      icone_tipo,
      escala_icone,
      cor_origem,
      longitude,
      latitude
    )
}

gerar_projeto_geolibre <- function(
  arvores_sf,
  bairros_resumo_sf,
  caminho,
  base_url = "https://raw.githubusercontent.com/vyctor-oliveira/arvores-st/main/output",
  arquivo_geojson = NULL,
  arquivo_copas_geojson = NULL
) {
  invisible(loadNamespace("sf"))
  invisible(c(arquivo_geojson, arquivo_copas_geojson))

  arvores_destaque <- arvores_sf |>
    dplyr::filter(is.na(origem) | origem != "Exótica" | poda_drastica)
  pontos <- preparar_pontos_geolibre(arvores_destaque)
  bbox <- as.numeric(sf::st_bbox(arvores_sf))

  nao_ident <- pontos |> dplyr::filter(is.na(origem))
  nativas_brasil <- pontos |> dplyr::filter(origem == "Nativa do Brasil")
  nativas_caatinga <- pontos |> dplyr::filter(origem == "Nativa da Caatinga")
  pau_brasil <- pontos |> dplyr::filter(especie == "Pau-Brasil")
  podadas <- pontos |> dplyr::filter(poda_drastica == "Sim")

  coords_calor <- sf::st_coordinates(arvores_sf) |>
    as.data.frame() |>
    dplyr::transmute(
      longitude = round(X, 6),
      latitude = round(Y, 6)
    )

  url_copas <- paste0(base_url, "/arvores_copas.geojson")
  url_arvores <- paste0(base_url, "/arvores.geojson")

  mapa <- geolibre::geolibre(
    name = "Árvores Urbanas de Serra Talhada - PE",
    basemap = "positron",
    layout = "full",
    theme = "light"
  ) |>
    geolibre::add_choropleth(
      bairros_resumo_sf,
      column = "indice_shannon",
      name = "Bairros — Diversidade (Shannon)",
      class_count = 5,
      colormap = "greens",
      scheme = "quantile",
      strokeColor = "#1f2937",
      strokeWidth = 2,
      fillOpacity = 0.35,
      visible = TRUE,
      opacity = 0.85
    ) |>
    geolibre::add_vector(
      url_copas,
      name = "Copas das Árvores (Área Real)",
      render_mode = "geojson",
      data_format = "geojson",
      picker = TRUE,
      fillColor = "#22c55e",
      strokeColor = "#15803d",
      strokeWidth = 0.5,
      fillOpacity = 0.45,
      extrusionEnabled = FALSE,
      extrusionHeightProperty = "altura_m",
      extrusionColor = "#16a34a",
      extrusionOpacity = 0.75,
      minZoom = 14,
      visible = FALSE,
      opacity = 0.85
    ) |>
    geolibre::add_heatmap(
      coords_calor,
      name = "Mapa de Calor — Densidade Arbórea",
      radius = 25,
      intensity = 1,
      visible = FALSE,
      opacity = 0.75
    ) |>
    geolibre::add_vector(
      url_arvores,
      name = "Árvores — Todas (GeoJSON)",
      render_mode = "geojson",
      data_format = "geojson",
      picker = TRUE,
      fillColor = "#d95f02",
      strokeColor = "#ffffff",
      strokeWidth = 0.8,
      fillOpacity = 0.85,
      circleRadius = 4,
      visible = TRUE
    ) |>
    geolibre::add_geojson(
      nao_ident,
      name = "Árvores — Não identificadas",
      fillColor = "#7570b3",
      strokeColor = "#ffffff",
      strokeWidth = 1,
      fillOpacity = 0.9,
      circleRadius = 4.5,
      visible = TRUE
    ) |>
    geolibre::add_geojson(
      nativas_brasil,
      name = "Árvores — Nativas do Brasil",
      fillColor = "#66a61e",
      strokeColor = "#ffffff",
      strokeWidth = 1.2,
      fillOpacity = 0.95,
      circleRadius = 6,
      visible = TRUE
    ) |>
    geolibre::add_geojson(
      nativas_caatinga,
      name = "Árvores — Nativas da Caatinga",
      fillColor = "#1b9e77",
      strokeColor = "#ffffff",
      strokeWidth = 1.4,
      fillOpacity = 0.95,
      circleRadius = 6.5,
      visible = TRUE
    ) |>
    geolibre::add_geojson(
      pau_brasil,
      name = "Destaque — Pau-Brasil (Ameaçada EN)",
      fillColor = "#dc2626",
      strokeColor = "#fde047",
      strokeWidth = 2,
      fillOpacity = 1,
      circleRadius = 7.5,
      visible = TRUE
    ) |>
    geolibre::add_geojson(
      podadas,
      name = "Destaque — Podas Drásticas",
      fillColor = "#4b5563",
      strokeColor = "#f9fafb",
      strokeWidth = 1,
      fillOpacity = 0.9,
      circleRadius = 4.5,
      visible = FALSE
    ) |>
    geolibre::add_legend(
      title = "Arborização Urbana — Serra Talhada (PE)",
      legend = c(
        "Nativa da Caatinga" = "#1b9e77",
        "Nativa do Brasil" = "#66a61e",
        "Exótica / Todas" = "#d95f02",
        "Pau-Brasil (Ameaçada EN)" = "#dc2626",
        "Não identificada" = "#7570b3",
        "Poda drástica" = "#4b5563"
      ),
      position = "bottom-left",
      shape = "circle"
    ) |>
    geolibre::fit_bounds(bbox, padding = 40)

  dir.create(dirname(caminho), recursive = TRUE, showWarnings = FALSE)
  geolibre::save_project(mapa, caminho)
  caminho
}
