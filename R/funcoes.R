ler_cad <- function(caminho) {
  read_csv2(
    caminho,
    locale = locale(encoding = "latin1"),
    col_types = "ccfi"
    )
}

ler_anuais <- function(caminhos) {
  caminhos <- set_names(caminhos)
  
  map_dfr(caminhos, ~ read_csv2(
    .x,
    na = "-",
    col_types = "cdddddddddddd"
  ), .id = "arquivo")
}

arrumar_dados <- function(dados_anuais, cadastro) {
  
  ordem_mes <- c("jan", "fev", "mar", "abr",
                 "mai", "jun", "jul", "ago",
                 "set", "out", "nov", "dez")
  
  dados_anuais |> 
    mutate(ano = parse_number(arquivo)) |> 
    pivot_longer(cols = jan:dez, names_to = "mes", values_to = "emprestimos") |> 
    mutate(mes = factor(mes, levels = ordem_mes)) |> 
    left_join(cadastro, by = "codigo", relationship = "many-to-one") |> 
    mutate(emprestimos_por_livros = round(emprestimos/acervo, 2))
}

gerar_conferencia <- function(dados_arrumados) {
  somas_anuais <- dados_arrumados |> 
    group_by(ano) |> 
    summarise(soma = sum(emprestimos, na.rm = TRUE), .groups = "drop")
  
  list(
    linhas = nrow(dados_arrumados),
    ausentes = sum(is.na(dados_arrumados$emprestimos)),
    somas = somas_anuais
  )
}

resumir_unidade <- function(dados_arrumados) {
  dados_arrumados |> 
    group_by(codigo, nome, vinculo) |> 
    summarise(
      meses_registrados = sum(!is.na(emprestimos)), 
      total_ano = sum(emprestimos, na.rm = TRUE),
      media_mensal = mean(emprestimos_por_livros, na.rm = TRUE),
      .groups = "drop"
    ) |> 
    arrange(desc(media_mensal))
}

resumir_categoria <- function(dados_arrumados) {
  dados_arrumados |> 
    group_by(vinculo) |> 
    summarise(
      unidades = n_distinct(codigo),
      total_ano = sum(emprestimos, na.rm = TRUE),
      media_mensal = mean(emprestimos_por_livros, na.rm = TRUE),
      .groups = "drop"
    )
}

resumir_categoria_ano <- function(dados_arrumados) {
  dados_arrumados |> 
    group_by(vinculo, ano) |> 
    summarise(
      total_ano = sum(emprestimos, na.rm = TRUE),
      .groups = "drop"
    ) |> 
    pivot_wider(names_from = ano, values_from = total_ano)
}

resumir_sazonalidade <- function(dados_arrumados) {
  dados_arrumados |> 
    group_by(ano, mes) |> 
    summarise(media = mean(emprestimos_por_livros, na.rm = TRUE), .groups = "drop")
}

resumir_ano <- function(dados_arrumados) {
  dados_arrumados |> 
    group_by(ano) |> 
    summarise(media = mean(emprestimos_por_livros, na.rm = TRUE), .groups = "drop")
}