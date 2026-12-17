library(targets)
library(tarchetypes)

Sys.setenv(
  OMP_NUM_THREADS = "1",
  OPENBLAS_NUM_THREADS = "1",
  R_DATATABLE_NUM_THREADS = "1"
)

tar_source()

nproc <- suppressWarnings(as.integer(Sys.getenv("NPROC", "4")))
if (is.na(nproc) || nproc < 1L) {
  nproc <- 1L
}

controller <- if (nproc > 1L) {
  crew::crew_controller_local(
    name = "local_workers",
    workers = nproc,
    seconds_idle = 60
  )
}

tar_option_set(
  packages = character(0),
  format = "qs",
  controller = controller,
  memory = "transient",
  garbage_collection = TRUE
)

list(
  tar_file_read(
    arvores_brutas,
    "data/Arvores de Serra Talhada1.ods",
    read = readODS::read_ods(!!.x, sheet = 1, progress = FALSE)
  ),
  tar_target(
    bairros_dim,
    construir_bairros_dim(),
    deployment = "main"
  ),
  tar_target(
    especies_dim,
    construir_especies_dim()
  ),
  tar_target(
    arvores_limpas,
    limpar_arvores(
      arvores_brutas = arvores_brutas,
      bairros_dim = bairros_dim,
      especies_dim = especies_dim
    )
  ),
  tar_target(
    arvores_utm,
    converter_para_utm(arvores_limpas)
  ),
  tar_target(
    arvores_sf,
    converter_para_sf(arvores_utm)
  ),
  tar_target(
    arvores_mapa_sf,
    preparar_arvores_mapa_sf(arvores_sf)
  ),
  tar_target(
    arvores_copas_mapa_sf,
    gerar_copas_mapa_sf(arvores_utm)
  ),
  tar_target(
    copas_bairros_utm,
    calcular_copas_bairros_utm(arvores_utm)
  ),
  tar_target(
    bairros_resumo_sf,
    resumir_bairros_sf(arvores_utm, copas_bairros_utm)
  ),
  tar_target(
    bairros_resumo_df,
    sf::st_drop_geometry(bairros_resumo_sf)
  ),
  tar_target(
    classes_sociais_resumo,
    resumir_classes_sociais(arvores_limpas, copas_bairros_utm)
  ),
  tar_file(
    banco_sqlite,
    exportar_sqlite(
      bairros_dim = bairros_dim,
      especies_dim = especies_dim,
      arvores_sf = arvores_sf,
      bairros_resumo_df = bairros_resumo_df,
      classes_sociais_resumo = classes_sociais_resumo,
      caminho = "output/arvores_st.sqlite"
    )
  ),
  tar_file(
    arquivo_geojson,
    exportar_geojson(arvores_mapa_sf, "output/arvores.geojson", id_field = "id")
  ),
  tar_file(
    arquivo_copas_geojson,
    exportar_geojson(
      arvores_copas_mapa_sf,
      "output/arvores_copas.geojson",
      id_field = "id"
    )
  ),
  tar_file(
    arquivo_bairros_geojson,
    exportar_geojson(
      bairros_resumo_sf,
      "output/bairros_resumo.geojson",
      id_field = "bairro_id"
    )
  ),
  tar_file(
    arquivo_parquet,
    exportar_parquet(arvores_sf, "output/arvores.parquet")
  ),
  tar_file(
    projeto_geolibre,
    gerar_projeto_geolibre(
      arvores_sf = arvores_sf,
      bairros_resumo_sf = bairros_resumo_sf,
      caminho = "output/arvores_st.geolibre.json",
      arquivo_geojson = arquivo_geojson,
      arquivo_copas_geojson = arquivo_copas_geojson
    )
  ),
  tar_file(
    datasette_metadata,
    exportar_datasette_metadata(banco_sqlite, "metadata.json"),
    deployment = "main"
  ),
  tar_tangle("README.qmd"),
  tar_file(
    wiki_figuras,
    publicar_assets_wiki(
      figura_sao_cristovao,
      figura_histogramas_cobertura,
      dir_wiki = "wiki"
    ),
    deployment = "main"
  ),
  tar_file(qmd_home, "wiki-src/Home.qmd", deployment = "main"),
  tar_file(qmd_censo, "wiki-src/Censo-Arboristico.qmd", deployment = "main"),
  tar_file(qmd_cobertura, "wiki-src/Cobertura-e-Especies.qmd", deployment = "main"),
  tar_file(qmd_classes, "wiki-src/Classes-Sociais-e-Bairros.qmd", deployment = "main"),
  tar_file(qmd_enriquecimento, "wiki-src/Enriquecimento-Flora.qmd", deployment = "main"),
  tar_file(qmd_sqlite, "wiki-src/Banco-de-Dados-SQLite.qmd", deployment = "main"),
  tar_file(qmd_mapa, "wiki-src/Mapa-Interativo-e-GeoJSON.qmd", deployment = "main"),
  tar_file(qmd_pipeline, "wiki-src/Pipeline-e-Reproducao.qmd", deployment = "main"),
  tar_file(
    wiki_home,
    renderizar_pagina_wiki(
      qmd_home,
      "wiki/Home.md",
      deps = list(arvores_limpas, tab_variedade_especies, bairros_resumo_df)
    )
  ),
  tar_file(
    wiki_censo,
    renderizar_pagina_wiki(qmd_censo, "wiki/Censo-Arboristico.md")
  ),
  tar_file(
    wiki_cobertura,
    renderizar_pagina_wiki(
      qmd_cobertura,
      "wiki/Cobertura-e-Especies.md",
      deps = list(wiki_figuras, tab_variedade_especies, tab_estatisticas_origem)
    )
  ),
  tar_file(
    wiki_classes,
    renderizar_pagina_wiki(
      qmd_classes,
      "wiki/Classes-Sociais-e-Bairros.md",
      deps = list(
        classes_sociais_resumo,
        bairros_resumo_df,
        tab_especies_por_classe,
        tab_estatisticas_classe
      )
    )
  ),
  tar_file(
    wiki_enriquecimento,
    renderizar_pagina_wiki(
      qmd_enriquecimento,
      "wiki/Enriquecimento-Flora.md",
      deps = list(especies_dim, arvores_limpas)
    )
  ),
  tar_file(
    wiki_sqlite,
    renderizar_pagina_wiki(
      qmd_sqlite,
      "wiki/Banco-de-Dados-SQLite.md",
      deps = list(banco_sqlite)
    )
  ),
  tar_file(
    wiki_mapa,
    renderizar_pagina_wiki(
      qmd_mapa,
      "wiki/Mapa-Interativo-e-GeoJSON.md",
      deps = list(arvores_limpas)
    )
  ),
  tar_file(
    wiki_pipeline,
    renderizar_pagina_wiki(qmd_pipeline, "wiki/Pipeline-e-Reproducao.md")
  ),
  tar_quarto(
    readme,
    "README.qmd"
  )
)
