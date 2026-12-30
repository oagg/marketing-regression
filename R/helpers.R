suppressPackageStartupMessages(library(ggplot2))
options(stringsAsFactors = FALSE, scipen = 5)
dir.create("results", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)
theme_set(theme_minimal(base_size = 12) + theme(plot.title.position = "plot"))
check_columns <- function(data, required) {
  missing <- setdiff(required, names(data))
  if (length(missing)) stop("Faltan columnas: ", paste(missing, collapse = ", "))
  if (!nrow(data)) stop("El archivo no contiene filas.")
}
save_table <- function(data, name) write.csv(data, file.path("results", paste0(name, ".csv")), row.names = FALSE, na = "")
save_plot <- function(plot, name, width = 10, height = 5.5) {
  ggsave(file.path("figures", paste0(name, ".png")), plot = plot, width = width, height = height, dpi = 150, bg = "white")
}
write_findings <- function(lines) writeLines(enc2utf8(lines), "results/conclusiones.md", useBytes = TRUE)
save_session <- function() writeLines(capture.output(sessionInfo()), "results/session-info.txt")
