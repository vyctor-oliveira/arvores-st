publicar_assets_wiki <- function(
  fig_sao_cristovao,
  fig_histogramas,
  dir_wiki = "wiki"
) {
  dir_figuras <- file.path(dir_wiki, "figuras")
  dir.create(dir_figuras, recursive = TRUE, showWarnings = FALSE)

  dest_sc <- file.path(dir_figuras, basename(fig_sao_cristovao))
  dest_hist <- file.path(dir_figuras, basename(fig_histogramas))
  file.copy(fig_sao_cristovao, dest_sc, overwrite = TRUE)
  file.copy(fig_histogramas, dest_hist, overwrite = TRUE)

  sidebar_path <- file.path(dir_wiki, "_Sidebar.md")
  sidebar_lines <- c(
    "### Árvores de Serra Talhada",
    "",
    "- [Início](Home)",
    "- [O Censo Arborístico](Censo-Arboristico)",
    "- [Cobertura e Espécies (Artigo 1)](Cobertura-e-Especies)",
    "- [Classes Sociais e Bairros (Artigo 2)](Classes-Sociais-e-Bairros)",
    "- [Enriquecimento `{flora}`](Enriquecimento-Flora)",
    "- [Banco de Dados SQLite](Banco-de-Dados-SQLite)",
    "- [Mapa Interativo e GeoJSON](Mapa-Interativo-e-GeoJSON)",
    "- [Pipeline e Reprodução](Pipeline-e-Reproducao)"
  )
  writeLines(sidebar_lines, sidebar_path, useBytes = TRUE)

  footer_path <- file.path(dir_wiki, "_Footer.md")
  footer_lines <- c(
    "Censo Arborístico de Serra Talhada – PE (UFRPE/UAST & PMST, 2011–2012) · Gerado automaticamente com `{targets}` + `{tarchetypes}` + Quarto (`format: gfm`)."
  )
  writeLines(footer_lines, footer_path, useBytes = TRUE)

  c(dest_sc, dest_hist, sidebar_path, footer_path)
}

renderizar_pagina_wiki <- function(qmd_path, dest_md, deps = NULL) {
  invisible(deps)
  dir.create(dirname(dest_md), recursive = TRUE, showWarnings = FALSE)

  tmp_dir <- tempfile("wiki_render_")
  dir.create(tmp_dir, recursive = TRUE, showWarnings = FALSE)
  on.exit(unlink(tmp_dir, recursive = TRUE), add = TRUE)

  tmp_qmd <- file.path(tmp_dir, basename(qmd_path))
  file.copy(qmd_path, tmp_qmd, overwrite = TRUE)

  quarto::quarto_render(
    input = tmp_qmd,
    execute_dir = getwd(),
    quiet = TRUE
  )

  tmp_md <- sub("\\.qmd$", ".md", tmp_qmd)
  if (!file.exists(tmp_md)) {
    stop("Saída Markdown esperada não encontrada: ", tmp_md)
  }
  file.copy(tmp_md, dest_md, overwrite = TRUE)
  dest_md
}

formatar_resumo_readme <- function(
  arvores_limpas,
  tab_variedade,
  bairros_resumo_df
) {
  total_arvores <- nrow(arvores_limpas)
  n_especies_ident <- sum(!grepl("^Não identificada", tab_variedade$especie))
  n_podas <- sum(arvores_limpas$poda_drastica)
  pct_podas <- round(100 * n_podas / total_arvores, 2)
  area_bruta_total <- sum(bairros_resumo_df$area_copa_bruta_m2)
  area_liquida_total <- sum(bairros_resumo_df$area_copa_liquida_m2)
  sobreposicao_total <- round(100 * (1 - area_liquida_total / area_bruta_total), 2)
  altura_media_geral <- round(mean(arvores_limpas$altura_m, na.rm = TRUE), 2)
  copa_diam_medio <- round(mean(arvores_limpas$copa_diametro_m, na.rm = TRUE), 2)

  fmt_br <- function(x, dec = 2) {
    format(round(x, dec), big.mark = ".", decimal.mark = ",", nsmall = dec, trim = TRUE)
  }
  fmt_int <- function(x) {
    format(as.integer(x), big.mark = ".", decimal.mark = ",", trim = TRUE)
  }

  tbl <- data.frame(
    Indicador = c(
      "Total de árvores georreferenciadas",
      "Bairros do censo (bairros oficiais)",
      "Espécies identificadas (resolvidas no `{flora}`)",
      "Espécies endêmicas do Brasil (`{flora}`)",
      "Espécies ameaçadas MMA 2022 (`EN`)",
      "Árvores com poda drástica",
      "Altura média / diâmetro médio de copa",
      "Cobertura arbórea bruta / líquida"
    ),
    Valor = c(
      fmt_int(total_arvores),
      "10 (9)",
      paste0(n_especies_ident, " (47)"),
      "7 (63 indivíduos)",
      "1 (*Paubrasilia echinata* — 30 indivíduos)",
      paste0(fmt_int(n_podas), " (", fmt_br(pct_podas), "%)"),
      paste0(fmt_br(altura_media_geral), " m / ", fmt_br(copa_diam_medio), " m"),
      paste0(
        fmt_br(area_bruta_total, 1), " m² / ",
        fmt_br(area_liquida_total, 1), " m² (sobreposição: ",
        fmt_br(sobreposicao_total), "%)"
      )
    ),
    stringsAsFactors = FALSE
  )

  knitr::kable(tbl, format = "pipe", align = c("l", "r"))
}
