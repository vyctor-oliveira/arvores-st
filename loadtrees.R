# /// script
# dependencies = [
#    "freshr",
#    "tibble",
#    "readODS",
#    "janitor",
#    "dplyr",
#    "readr",
#    "sf",
# ]
# ///

freshr::freshr()

bairros <- tibble::tribble(
  ~bairro_original , ~bairro_novo                 ,
  "Ipsep"          , "Nossa Senhora da Conceição" ,
  "IPSEP"          , "Nossa Senhora da Conceição" ,
  "Bom Jésus"      , "Bom Jesus"                  ,
  "Alto Bom Jesus" , "Bom Jesus"                  ,
  "Varzéa"         , "AABB"                       ,
  "Cachichola"     , "José Rufino Alves"          ,
  "Cagepe"         , "José Tomé de Souza"         ,
  "Mutirão"        , "José Tomé de Souza"         ,
  "Borborema"      , "São Sebastião"              ,
  "Bomba"          , "São Cristóvão"              ,
  "São Cristovão"  , "São Cristóvão"              ,
)

especies <- tibble::tribble(
  ~especie_original           , ~especie_novo      , ~origem              ,
  "Abacateiro"                , "Abacateiro"       , "Exótica"            ,
  "Acacea"                    , "Acácia"           , "Exótica"            ,
  "Acacia"                    , "Acácia"           , "Exótica"            ,
  "Acácia"                    , "Acácia"           , "Exótica"            ,
  "Acácia Mimosa"             , "Acácia"           , "Exótica"            ,
  "Acácia amarela"            , "Acácia"           , "Exótica"            ,
  "Acácia-mimosa"             , "Acácia"           , "Exótica"            ,
  "Albisia"                   , "Albisia"          , "Exótica"            ,
  "Albizia"                   , "Albisia"          , "Exótica"            ,
  "Algaroba"                  , "Algaroba"         , "Exótica"            ,
  "Algodão da praia"          , "Algodão"          , "Exótica"            ,
  "Algodπo"                   , "Algodão"          , "Exótica"            ,
  "Algodπo-da-praia"          , "Algodão"          , "Exótica"            ,
  "Algoroba"                  , "Algaroba"         , "Exótica"            ,
  "Aroeira-pimenteira"        , "Aroeira"          , "Exótica"            ,
  "Azeitona"                  , "Azeitona"         , "Exótica"            ,
  "Aτafrπo"                   , "Açafrão"          , "Exótica"            ,
  "Brasileirinho"             , "Brasileirinho"    , "Exótica"            ,
  "Cajarana"                  , "Cajarana"         , "Exótica"            ,
  "Cajueiro"                  , "Cajueiro"         , "Nativa do Brasil"   ,
  "Caraibeira"                , "Craibeira"        , "Exótica"            ,
  "Carolina"                  , "Olho-de-pombo"    , "Exótica"            ,
  "Cassia"                    , "Acácia"           , "Exótica"            ,
  "Cassuarina"                , "Cassuariarina"    , "Exótica"            ,
  "Castanha"                  , "Castanhola"       , "Exótica"            ,
  "Castanhola"                , "Castanhola"       , "Exótica"            ,
  "Catingueira"               , "Catingueira"      , "Nativa da Caatinga" ,
  "Chicha"                    , "Chicha"           , "Nativa do Brasil"   ,
  "Chuva-de-ouro"             , "Não identificada" , ""                   ,
  "Clitoria"                  , "Não identificada" , ""                   ,
  "Cola"                      , "Cola"             , "Exótica"            ,
  "Coqueiro"                  , "Coqueiro"         , "Nativa do Brasil"   ,
  "Craibeira"                 , "Craibeira"        , "Exótica"            ,
  "Esponja"                   , "Esponja"          , "Nativa da Caatinga" ,
  "Eucalipto"                 , "Eucalipto"        , "Exótica"            ,
  "Euclipto"                  , "Eucalipto"        , "Exótica"            ,
  "Ficus"                     , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus Bejamin"             , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus Benjamim"            , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus Benjamin"            , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus Indiano"             , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus benjamim"            , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus benjamin"            , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus-benjamim"            , "Ficus Benjamim"   , "Exótica"            ,
  "Ficus-variegata"           , "Ficus Benjamim"   , "Exótica"            ,
  "Flamboyam"                 , "Flamboyam"        , "Exótica"            ,
  "Flamboyan"                 , "Flamboyam"        , "Exótica"            ,
  "Flamboyant"                , "Flamboyam"        , "Exótica"            ,
  "Genipapo"                  , "Genipapo"         , "Nativa do Brasil"   ,
  "Goiaba"                    , "Goiabeira"        , "Nativa do Brasil"   ,
  "Goiabeira"                 , "Goiabeira"        , "Nativa do Brasil"   ,
  "Jasmim-manga"              , "Não identificada" , ""                   ,
  "Laranjeira"                , "Laranjeira"       , "Exótica"            ,
  "Laranjeiro"                , "Laranjeira"       , "Exótica"            ,
  "Leguminosa"                , "Não identificada" , ""                   ,
  "Leucena"                   , "Leucena"          , "Exótica"            ,
  "Limoeiro"                  , "Limoeiro"         , ""                   ,
  "Mamoeiro"                  , "Mamoeiro"         , "Exótica"            ,
  "Mamπo"                     , "Mamoeiro"         , "Exótica"            ,
  "Mangueira"                 , "Mangueira"        , "Exótica"            ,
  "Mororó"                    , "Mororó"           , "Nativa da Caatinga" ,
  "N. I."                     , "Não identificada" , ""                   ,
  "Nim Indiano"               , "Nim indiano"      , "Exótica"            ,
  "Nim indiano"               , "Nim indiano"      , "Exótica"            ,
  "Nim indinao"               , "Nim indiano"      , "Exótica"            ,
  "Ním indiano"               , "Nim indiano"      , "Exótica"            ,
  "Nπo Identificado"          , "Não identificada" , ""                   ,
  "Nφm indiano"               , "Nim indiano"      , "Exótica"            ,
  "Oiti"                      , "Oiti"             , "Nativa da Caatinga" ,
  "Olho de Pombo"             , "Olho-de-pombo"    , "Exótica"            ,
  "Olho de pombo"             , "Olho-de-pombo"    , "Exótica"            ,
  "Olho-de-Pombo"             , "Olho-de-pombo"    , "Exótica"            ,
  "Olho-de-pombo"             , "Olho-de-pombo"    , "Exótica"            ,
  "Pachira"                   , "Pachira"          , "Nativa do Brasil"   ,
  "Palmeira"                  , "Palmeira"         , "Exótica"            ,
  "Palmeira Imperial"         , "Palmeira"         , "Exótica"            ,
  "Paquira"                   , "Pachira"          , "Nativa do Brasil"   ,
  "Paquira Aqußtica"          , "Pachira"          , "Nativa do Brasil"   ,
  "Pau Brasil"                , "Pau Brasil"       , "Nativa do Brasil"   ,
  "Pau-Brasil"                , "Pau Brasil"       , "Nativa do Brasil"   ,
  "Pereiro"                   , "Pereiro"          , "Nativa da Caatinga" ,
  "Pingo de Ouro"             , "Pingo de ouro"    , "Nativa do Brasil"   ,
  "Pingo de ouro"             , "Pingo de ouro"    , "Nativa do Brasil"   ,
  "Pinha"                     , "Pinha"            , ""                   ,
  "Pinus"                     , "Pinus"            , "Exótica"            ,
  "Poda drastica s≤ o tronco" , "Não identificada" , ""                   ,
  "PΘ de Cola"                , "Cola"             , "Exótica"            ,
  "PΘ-de-Cola"                , "Cola"             , "Exótica"            ,
  "Sabiß"                     , "Sabiá"            , ""                   ,
  "Saputi"                    , "Sapoti"           , "Exótica"            ,
  "Seara sicursea"            , "Não identificada" , ""                   ,
  "Seriguela"                 , "Siriguela"        , ""                   ,
  "Siriguela"                 , "Siriguela"        , ""                   ,
  "Sombreiro"                 , "Sombreiro"        , "Nativa do Brasil"   ,
  "Tamarindo"                 , "Tamarindo"        , "Exótica"            ,
  "Tamarino"                  , "Tamarindo"        , "Exótica"            ,
  "Umbuzeiro"                 , "Umbuzeiro"        , ""                   ,
  "azeitona"                  , "Azeitona"         , "Exótica"            ,
  "brasileirinho"             , "Brasileirinho"    , "Exótica"            ,
  "cacia"                     , "Acácia"           , "Exótica"            ,
  "cassia"                    , "Acácia"           , "Exótica"            ,
  "cassia olho de pombo"      , "Acácia"           , "Exótica"            ,
  "castanhola"                , "Castanhola"       , "Exótica"            ,
  "cola"                      , "Cola"             , "Exótica"            ,
  "ficus"                     , "Ficus Benjamim"   , "Exótica"            ,
  "ficus Benjamin"            , "Ficus Benjamim"   , "Exótica"            ,
  "ficus benjamin"            , "Ficus Benjamim"   , "Exótica"            ,
  "ficus-benjamin"            , "Ficus Benjamim"   , "Exótica"            ,
  "flamboyam"                 , "Flamboyam"        , "Exótica"            ,
  "leguminosa"                , "Leguminosa"       , ""                   ,
  "mamπo"                     , "Mamoeiro"         , "Exótica"            ,
  "mandacaru"                 , "Mandacaru"        , "Nativa da Caatinga" ,
  "marca"                     , "Não identificada" , ""                   ,
  "nim"                       , "Nim indiano"      , "Exótica"            ,
  "olho de pombo"             , "Olho-de-pom"      , ""                   ,
  "pau brasil"                , "Pau-Brasil"       , ""                   ,
  "pau-brasil"                , "Pau-Brasil"       , ""                   ,
  "pinus"                     , "Pinus"            , "Exótica"            ,
  "siriguela"                 , "Siriguela"        , ""                   ,
  "NA"                        , "Não identificada" , ""                   ,
)

arvores <- readODS::read_ods(
  "data/Arvores de Serra Talhada1.ods",
  sheet = 1,
  progress = F
) |>
  janitor::clean_names() |>
  dplyr::select(-rua, -no_da_casa) |>
  dplyr::left_join(bairros, by = c("bairro" = "bairro_original")) |>
  dplyr::left_join(especies, by = c("especie" = "especie_original")) |>
  dplyr::mutate(
    dplyr::across(
      arv,
      as.integer
    ),
    bairro = dplyr::coalesce(bairro_novo, bairro),
    especie = dplyr::coalesce(especie_novo, especie),
    dplyr::across(bairro, as.factor),
    dplyr::across(especie, as.factor),
    dplyr::across(origem, as.factor)
  ) |>
  dplyr::select(-bairro_novo) |>
  dplyr::select(-especie_novo) |>
  dplyr::relocate(origem, .after = especie)

rm(bairros)
rm(especies)

# readr::write_csv(
#   dplyr::select(arvores, especie) |>
#     dplyr::distinct() |>
#     dplyr::arrange(especie),
#   "especies.csv"
# )

geom <- sf::st_sfc(
  Map(
    sf::st_point,
    split(as.matrix(arvores[, c("latitude", "longitude")]), 1:nrow(arvores))
  ),
  crs = 31984
) |>
  sf::st_transform(crs = 4326)

arvores_sf <- sf::st_sf(arvores, geometry = geom)

sf::write_sf(arvores_sf, "arvores.geojson", driver = "GeoJSON")
sf::write_sf(arvores_sf, "arvores.parquet")
readr::write_csv(sf::st_drop_geometry(arvores_sf), "arvores.csv")
