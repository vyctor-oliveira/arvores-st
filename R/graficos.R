gerar_mapa_sao_cristovao <- function(arvores_sf, caminho) {
  dir.create(dirname(caminho), recursive = TRUE, showWarnings = FALSE)

  sc_utm <- arvores_sf |>
    dplyr::filter(bairro_censo == "São Cristóvão") |>
    sf::st_transform(crs = 31984)

  coords <- sf::st_coordinates(sc_utm)
  # Recorte urbano de ~360 m x 240 m centrado na área de maior densidade do bairro
  cx <- stats::median(coords[, "X"])
  cy <- stats::median(coords[, "Y"])
  xlim <- c(cx - 180, cx + 180)
  ylim <- c(cy - 120, cy + 120)

  em_recorte <- coords[, "X"] >= xlim[1] & coords[, "X"] <= xlim[2] &
    coords[, "Y"] >= ylim[1] & coords[, "Y"] <= ylim[2]

  sc_recorte <- sc_utm[em_recorte, ]
  copas_recorte <- sf::st_buffer(
    sc_recorte,
    dist = pmax(sc_recorte$copa_diametro_m / 2, 0.4),
    nQuadSegs = 24
  )

  # Barra de escala métrica (0 a 100 m) e seta Norte no canto superior
  escala_x0 <- xlim[1] + 16
  escala_y0 <- ylim[2] - 14
  escala_df <- data.frame(
    xmin = c(escala_x0, escala_x0 + 25, escala_x0 + 50),
    xmax = c(escala_x0 + 25, escala_x0 + 50, escala_x0 + 100),
    ymin = escala_y0 - 3,
    ymax = escala_y0,
    cor = c("#111827", "#ffffff", "#111827")
  )
  escala_lbl <- data.frame(
    x = c(escala_x0, escala_x0 + 25, escala_x0 + 50, escala_x0 + 100),
    y = escala_y0 + 5,
    lbl = c("0", "25", "50", "100 m")
  )

  norte_x <- xlim[2] - 20
  norte_y <- ylim[2] - 26

  p <- ggplot2::ggplot() +
    ggplot2::geom_sf(
      data = copas_recorte,
      fill = "#4ade80",
      color = "#14532d",
      linewidth = 0.35,
      alpha = 0.85
    ) +
    ggplot2::geom_rect(
      data = escala_df,
      ggplot2::aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
      fill = escala_df$cor,
      color = "#111827",
      linewidth = 0.4
    ) +
    ggplot2::geom_text(
      data = escala_lbl,
      ggplot2::aes(x = x, y = y, label = lbl),
      size = 3,
      fontface = "bold",
      color = "#111827"
    ) +
    ggplot2::annotate(
      "segment",
      x = norte_x,
      xend = norte_x,
      y = norte_y - 10,
      yend = norte_y + 10,
      linewidth = 0.9,
      color = "#111827",
      arrow = ggplot2::arrow(length = ggplot2::unit(0.22, "cm"), type = "closed")
    ) +
    ggplot2::annotate(
      "text",
      x = norte_x,
      y = norte_y + 17,
      label = "N",
      size = 3.8,
      fontface = "bold",
      color = "#111827"
    ) +
    ggplot2::coord_sf(
      crs = sf::st_crs(31984),
      datum = sf::st_crs(31984),
      xlim = xlim,
      ylim = ylim,
      expand = FALSE
    ) +
    ggplot2::labs(
      title = "Recorte do Bairro São Cristóvão — Serra Talhada (PE)",
      subtitle = sprintf(
        "Área circular real das copas em escala métrica (EPSG:31984) · %d árvores · cobertura bruta: %.1f m²",
        nrow(sc_recorte),
        sum(sc_recorte$area_copa_m2, na.rm = TRUE)
      ),
      caption = "Reprodução da Figura 2 (Lundgren, Silva & Almeida, 2013) a partir dos dados georreferenciados do censo (2011–2012)."
    ) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      panel.background = ggplot2::element_rect(fill = "#f8fafc", color = "#334155", linewidth = 0.7),
      plot.background = ggplot2::element_rect(fill = "#ffffff", color = NA),
      panel.grid.major = ggplot2::element_line(color = "#e2e8f0", linewidth = 0.35),
      axis.title = ggplot2::element_blank(),
      axis.text = ggplot2::element_text(size = 8, color = "#475569"),
      plot.title = ggplot2::element_text(face = "bold", color = "#0f172a"),
      plot.subtitle = ggplot2::element_text(color = "#334155", size = 9.5),
      plot.caption = ggplot2::element_text(color = "#64748b", size = 8)
    )

  ggplot2::ggsave(
    filename = caminho,
    plot = p,
    width = 9,
    height = 6.2,
    dpi = 180,
    bg = "#ffffff"
  )

  caminho
}

gerar_histogramas_cobertura <- function(arvores_sf, caminho) {
  dir.create(dirname(caminho), recursive = TRUE, showWarnings = FALSE)

  dados <- sf::st_drop_geometry(arvores_sf) |>
    dplyr::filter(!is.na(origem)) |>
    dplyr::mutate(
      grupo = dplyr::if_else(
        origem == "Exótica",
        "Exóticas",
        "Nativas (Caatinga + Brasil)"
      )
    )

  nativas <- dados |> dplyr::filter(grupo == "Nativas (Caatinga + Brasil)")
  exoticas <- dados |> dplyr::filter(grupo == "Exóticas")

  med_nat <- stats::median(nativas$area_copa_m2, na.rm = TRUE)
  avg_nat <- mean(nativas$area_copa_m2, na.rm = TRUE)

  med_exo <- stats::median(exoticas$area_copa_m2, na.rm = TRUE)
  avg_exo <- mean(exoticas$area_copa_m2, na.rm = TRUE)

  p_nat <- ggplot2::ggplot(nativas, ggplot2::aes(x = area_copa_m2)) +
    ggplot2::geom_histogram(
      binwidth = 5,
      boundary = 0,
      fill = "#1b9e77",
      color = "#064e3b",
      linewidth = 0.25,
      alpha = 0.9
    ) +
    ggplot2::geom_vline(
      xintercept = avg_nat,
      linetype = "dashed",
      color = "#0f172a",
      linewidth = 0.7
    ) +
    ggplot2::geom_vline(
      xintercept = med_nat,
      linetype = "dotted",
      color = "#b91c1c",
      linewidth = 0.8
    ) +
    ggplot2::labs(
      title = "A. Histograma das áreas de cobertura (m²) — Árvores Nativas",
      subtitle = sprintf(
        "n = %d (Caatinga + Brasil) · Média = %.2f m² (tracejado) · Mediana = %.2f m² (pontilhado) · Máx = %.2f m²",
        nrow(nativas),
        avg_nat,
        med_nat,
        max(nativas$area_copa_m2, na.rm = TRUE)
      ),
      x = "Área de cobertura da copa (m²)",
      y = "Nº de árvores"
    ) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", color = "#0f172a", size = 11.5),
      plot.subtitle = ggplot2::element_text(color = "#334155", size = 9),
      panel.grid.minor = ggplot2::element_blank()
    )

  p_exo <- ggplot2::ggplot(exoticas, ggplot2::aes(x = area_copa_m2)) +
    ggplot2::geom_histogram(
      binwidth = 5,
      boundary = 0,
      fill = "#d95f02",
      color = "#7c2d12",
      linewidth = 0.2,
      alpha = 0.9
    ) +
    ggplot2::geom_vline(
      xintercept = avg_exo,
      linetype = "dashed",
      color = "#0f172a",
      linewidth = 0.7
    ) +
    ggplot2::geom_vline(
      xintercept = med_exo,
      linetype = "dotted",
      color = "#b91c1c",
      linewidth = 0.8
    ) +
    ggplot2::coord_cartesian(xlim = c(0, 120)) +
    ggplot2::labs(
      title = "B. Histograma das áreas de cobertura (m²) — Árvores Exóticas",
      subtitle = sprintf(
        "n = %d · Média = %.2f m² (tracejado) · Mediana = %.2f m² (pontilhado) · Máx = %.2f m² (eixo exibido até 120 m²)",
        nrow(exoticas),
        avg_exo,
        med_exo,
        max(exoticas$area_copa_m2, na.rm = TRUE)
      ),
      x = "Área de cobertura da copa (m²)",
      y = "Nº de árvores",
      caption = "Reprodução da Figura 3 (Lundgren, Silva & Almeida, 2013) com área circular A = pi * (D/2)^2."
    ) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", color = "#0f172a", size = 11.5),
      plot.subtitle = ggplot2::element_text(color = "#334155", size = 9),
      plot.caption = ggplot2::element_text(color = "#64748b", size = 8),
      panel.grid.minor = ggplot2::element_blank()
    )

  combinado <- patchwork::wrap_plots(p_nat, p_exo, ncol = 1)

  ggplot2::ggsave(
    filename = caminho,
    plot = combinado,
    width = 9.5,
    height = 7.5,
    dpi = 180,
    bg = "#ffffff"
  )

  caminho
}

