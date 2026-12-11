library(targets)
library(tarchetypes)


tar_source("R/funcoes.R")

tar_option_set(
  packages = c("readr", "dplyr", "tidyr", "purrr", "ggplot2", "targets",
               "tarchetypes", "knitr")
)

list(
  tar_target(arq_cad, "dados/cadastro.csv", format = "file"),
  tar_target(arq_2023, "dados/emprestimos_2023.csv", format = "file"),
  tar_target(arq_2024, "dados/emprestimos_2024.csv", format = "file"),
  tar_target(arq_2025, "dados/emprestimos_2025.csv", format = "file"),
  

  tar_target(arqs_anuais, c(arq_2023, arq_2024, arq_2025)),
  
  tar_target(cadastro, ler_cad(arq_cad)),
  tar_target(anuais, ler_anuais(arqs_anuais)),
  

  tar_target(dados_arrumados, arrumar_dados(anuais, cadastro)),
  

  tar_target(conferencia, gerar_conferencia(dados_arrumados)),
  

  tar_target(resumo_uni, resumir_unidade(dados_arrumados)),
  tar_target(resumo_cat, resumir_categoria(dados_arrumados)),
  tar_target(resumo_cat_ano, resumir_categoria_ano(dados_arrumados)),
  
  tar_target(resumo_sazonal, resumir_sazonalidade(dados_arrumados)),
  tar_target(resumo_ano, resumir_ano(dados_arrumados)),
  
  tar_quarto(relatorio, "relatorio.qmd")
)
