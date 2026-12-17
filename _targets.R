library(targets)
library(tarchetypes)

list(
  tar_target(
    carregar_dataset_original,
    readODS::read_ods("data/Arvores de Serra Talhada1.ods", sheet = 1) |>
      janitor::clean_names(),
  ),
  tar_target(
    anonimização,
    dplyr::select(-rua, -no_da_casa)
  ),
  tar_target(
    corrigindo_bairros,
    dplyr::left_join(bairros, by = c("bairro" = "bairro_original")) # TODO
  )
)
