library(targets)
library(tarchetypes)

tar_source()

tar_option_set(
  packages = c(
    "DBI",
    "dplyr",
    "flora",
    "geolibre",
    "ggplot2",
    "janitor",
    "patchwork",
    "readODS",
    "RSQLite",
    "sf"
  ),
  format = "qs"
)

list(
  tar_file_read(
    arvores_brutas,
    "data/Arvores de Serra Talhada1.ods",
    read = readODS::read_ods(!!.x, sheet = 1, progress = FALSE)
  ),
  tar_target(classes_ref, obter_classes_ref()),
  tar_target(bairros_ref, obter_bairros_ref()),
  tar_target(especies_ref, obter_especies_ref()),
  tar_target(bairros_dim, construir_bairros_dim(bairros_ref)),
  tar_target(especies_dim, construir_especies_dim(especies_ref)),
  tar_target(
    arvores_limpas,
    limpar_arvores(
      arvores_brutas,
      bairros_ref,
      bairros_dim,
      especies_ref,
      especies_dim,
      classes_ref
    )
  ),
  tar_target(
    arvores_sf,
    converter_para_sf(arvores_limpas)
  ),
  tar_target(
    arvores_mapa_sf,
    preparar_arvores_mapa_sf(arvores_sf)
  ),
  tar_target(
    arvores_copas_mapa_sf,
    gerar_copas_mapa_sf(arvores_sf)
  ),
  tar_target(
    bairros_resumo_sf,
    resumir_bairros_sf(arvores_sf)
  ),
  tar_target(
    classes_sociais_resumo,
    resumir_classes_sociais(arvores_sf, classes_ref)
  ),
  tar_target(
    mapa_geolibre,
    construir_projeto_geolibre(
      arvores_sf = arvores_sf,
      arvores_copas_mapa_sf = arvores_copas_mapa_sf,
      bairros_resumo_sf = bairros_resumo_sf
    )
  ),
  tar_file(
    projeto_geolibre,
    exportar_projeto_geolibre(mapa_geolibre, "output/arvores_st.geolibre.json")
  ),
  tar_file(
    banco_sqlite,
    exportar_sqlite(
      classes_ref = classes_ref,
      bairros_dim = bairros_dim,
      bairros_ref = bairros_ref,
      especies_dim = especies_dim,
      especies_ref = especies_ref,
      arvores_sf = arvores_sf,
      bairros_resumo_sf = bairros_resumo_sf,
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
  tar_tangle("reproducao_artigos.qmd"),
  tar_quarto(
    readme,
    "README.qmd"
  )
)
