library(shiny)
library(bslib)
library(plotly)
library(dplyr)
library(DT)

# Paleta de cores
cores <- list(
  azul_escuro  = "#03365B",
  azul_medio   = "#195C8F",
  azul_claro   = "#4285F4",
  azul_palido  = "#93D0FF",
  amarelo      = "#F4B400",
  laranja      = "#F48E00",
  cinza_bg     = "#F3F5F7",
  branco       = "#FFFFFF",
  verde        = "#0F9D58",
  vermelho     = "#FF0066",
  municipal    = "#195C8F",
  estadual     = "#4285F4",
  federal      = "#F4B400",
  privada      = "#93D0FF"
)

# Dados sintéticos realistas
anos <- 2014:2022

# Meta 1 – Educação Infantil (Indicador 1A: Pré-Escola)
mat_preescola <- data.frame(
  ano       = anos,
  Municipal = c(8400, 8650, 8900, 9100, 9350, 9400, 9200, 9050, 9300),
  Estadual  = c(1200, 1150, 1100, 1050, 980,  920,  870,  820,  780),
  Federal   = c(120,  125,  130,  128,  132,  135,  130,  125,  128),
  Privada   = c(4200, 4350, 4500, 4680, 4750, 4600, 4400, 4300, 4500)
)

# Meta 1B – Creche
mat_creche <- data.frame(
  ano       = anos,
  Municipal = c(6200, 6500, 6800, 7100, 7400, 7600, 7500, 7350, 7600),
  Estadual  = c(80,   75,   70,   65,   60,   55,   50,   45,   40),
  Federal   = c(0,    0,    0,    0,    0,    0,    0,    0,    0),
  Privada   = c(3100, 3250, 3400, 3600, 3750, 3650, 3500, 3400, 3550)
)

# Meta 2 – Ensino Fundamental
mat_fund <- data.frame(
  ano       = anos,
  Municipal = c(42000, 41500, 41000, 40500, 40200, 39800, 39500, 39200, 39000),
  Estadual  = c(28000, 27500, 27000, 26500, 26000, 25500, 25000, 24500, 24000),
  Federal   = c(350,   355,   360,   362,   365,   368,   370,   372,   375),
  Privada   = c(12000, 12200, 12400, 12600, 12800, 12600, 12400, 12200, 12500)
)

# Meta 7 – IDEB
ideb <- data.frame(
  ano              = c(2015, 2017, 2019, 2021),
  anos_iniciais    = c(5.2,  5.7,  6.0,  5.8),
  anos_finais      = c(4.3,  4.6,  4.9,  4.7),
  meta_iniciais    = c(5.3,  5.6,  5.9,  6.2),
  meta_finais      = c(4.5,  4.7,  5.0,  5.2)
)

# Meta 5 – Alfabetização
alfa <- data.frame(
  ano    = anos,
  perc   = c(76, 78, 80, 82, 84, 85, 83, 82, 85),
  meta   = rep(100, 9)
)

# Meta 15 – Profissionais com Licenciatura
formacao <- data.frame(
  categoria   = c("Com Licenciatura\nna Área", "Sem Licenciatura\nna Área",
                   "Em Formação", "Outra Formação"),
  valor       = c(68, 15, 12, 5),
  cor         = c(cores$azul_medio, cores$vermelho, cores$amarelo, cores$azul_palido)
)

# Meta 20 – Financiamento (% do PIB)
financiamento <- data.frame(
  ano       = anos,
  perc_pib  = c(5.2, 5.4, 5.6, 5.8, 5.7, 5.9, 6.0, 6.1, 6.3),
  meta      = rep(7, 9)
)

# Distribuição por sexo/cor
dist_sexo_cor_mun <- data.frame(
  categoria = c("Masculino\nBranco", "Masculino\nPardo", "Masculino\nPreto",
                "Feminino\nBranca", "Feminino\nParda", "Feminino\nPreta"),
  valor     = c(22, 35, 8, 21, 38, 9),  # %
  sexo      = c("M","M","M","F","F","F")
)


ui <- page_navbar(
  title = tags$span(
    tags$img(src = "https://upload.wikimedia.org/wikipedia/commons/d/da/Bras%C3%A3o_de_Diadema_-_SP.svg?utm_source=commons.wikimedia.org&utm_campaign=index&utm_content=original",
             height = "32px", style = "margin-right:10px; vertical-align:middle;"),
    "Plano Municipal de Educação – Diadema"
  ),
  theme = bs_theme(
    version       = 5,
    bg            = cores$cinza_bg,
    fg            = cores$azul_escuro,
    primary       = cores$azul_medio,
    secondary     = cores$azul_claro,
    success       = cores$verde,
    warning       = cores$amarelo,
    danger        = cores$vermelho,
    base_font     = font_google("Lato"),
    heading_font  = font_google("Montserrat", wght = c(600, 700)),
    font_scale    = 0.95,
    `navbar-bg`   = cores$azul_escuro,
    `navbar-color` = "#FFFFFF"
  ),
  window_title = "PME Diadema",

  # CSS customizado
  header = tags$head(
    tags$style(HTML(sprintf("
      :root {
        --azul-escuro:  %s;
        --azul-medio:   %s;
        --azul-claro:   %s;
        --azul-palido:  %s;
        --amarelo:      %s;
        --verde:        %s;
        --vermelho:     %s;
      }

      body { background: var(--azul-escuro) url('') no-repeat; }

      .navbar-brand { font-weight: 700; letter-spacing: .5px; }

      .kpi-card {
        background: #FFFFFF;
        border-radius: 12px;
        padding: 20px 24px;
        box-shadow: 0 2px 12px rgba(3,54,91,.10);
        border-left: 5px solid var(--azul-medio);
        transition: transform .2s, box-shadow .2s;
        height: 100%%;
      }
      .kpi-card:hover { transform: translateY(-3px); box-shadow: 0 6px 20px rgba(3,54,91,.18); }
      .kpi-card.amarelo  { border-left-color: var(--amarelo); }
      .kpi-card.verde    { border-left-color: var(--verde); }
      .kpi-card.vermelho { border-left-color: var(--vermelho); }
      .kpi-card.azul-cl  { border-left-color: var(--azul-claro); }

      .kpi-label  { font-size: .78rem; font-weight: 600; text-transform: uppercase;
                    letter-spacing: .8px; color: #6c8494; margin-bottom: 4px; }
      .kpi-value  { font-size: 2.1rem; font-weight: 700; color: var(--azul-escuro);
                    line-height: 1.1; }
      .kpi-delta  { font-size: .82rem; margin-top: 6px; }
      .kpi-delta.pos { color: var(--verde); }
      .kpi-delta.neg { color: var(--vermelho); }
      .kpi-delta.neu { color: #999; }

      .section-card {
        background: #FFFFFF;
        border-radius: 12px;
        padding: 20px;
        box-shadow: 0 2px 12px rgba(3,54,91,.08);
        margin-bottom: 20px;
      }
      .section-card .card-title {
        font-size: .9rem;
        font-weight: 700;
        color: var(--azul-medio);
        text-transform: uppercase;
        letter-spacing: .6px;
        margin-bottom: 14px;
        padding-bottom: 10px;
        border-bottom: 2px solid #eef2f7;
      }

      .nav-tabs .nav-link.active { background: var(--azul-medio) !important; color: #fff !important; }
      .nav-tabs .nav-link { color: var(--azul-medio); }

      .gauge-wrapper { text-align: center; padding: 10px 0; }
      .gauge-value   { font-size: 2.4rem; font-weight: 700; color: var(--azul-escuro); }
      .gauge-label   { font-size: .78rem; color: #6c8494; text-transform: uppercase; letter-spacing:.6px; }

      .page-header {
        background: linear-gradient(135deg, var(--azul-escuro) 0%%, var(--azul-medio) 100%%);
        border-radius: 12px;
        color: #fff;
        padding: 22px 28px;
        margin-bottom: 22px;
        box-shadow: 0 4px 18px rgba(3,54,91,.25);
      }
      .page-header h4 { margin: 0; font-weight: 700; font-size: 1.15rem; }
      .page-header p  { margin: 4px 0 0; opacity: .75; font-size: .85rem; }

      .dataTables_wrapper .dataTables_filter input {
        border: 1px solid #c8d8e8;
        border-radius: 6px;
        padding: 4px 10px;
      }

      /* Fundo do app */
      #app-main { padding: 20px; background: %s; min-height: 100vh; }
    ", cores$azul_escuro, cores$azul_medio, cores$azul_claro, cores$azul_palido,
       cores$amarelo, cores$verde, cores$vermelho, cores$cinza_bg)))
  ),

  # ==========================================================
  #  ABA 1 – Visão Geral
  # ==========================================================
  nav_panel(
    title = "Visão Geral",
    div(id = "app-main",

      div(class = "page-header",
        tags$h4("Plano Municipal de Educação de Diadema (2015 – 2025)"),
        tags$p("Monitoramento dos indicadores educacionais — 21 Metas estratégicas")
      ),

      # KPIs
      fluidRow(
        column(3, div(class = "kpi-card",
          div(class = "kpi-label", "Total de Matrículas (2022)"),
          div(class = "kpi-value", "82.423"),
          div(class = "kpi-delta pos", "▲ +3,2% vs 2014")
        )),
        column(3, div(class = "kpi-card amarelo",
          div(class = "kpi-label", "IDEB – Anos Iniciais (2021)"),
          div(class = "kpi-value", "5,8"),
          div(class = "kpi-delta neg", "▼ Meta: 6,2")
        )),
        column(3, div(class = "kpi-card verde",
          div(class = "kpi-label", "Docentes com Licenciatura"),
          div(class = "kpi-value", "68%"),
          div(class = "kpi-delta pos", "▲ Meta: 100% até 2024")
        )),
        column(3, div(class = "kpi-card azul-cl",
          div(class = "kpi-label", "Investimento em Educação"),
          div(class = "kpi-value", "6,3%"),
          div(class = "kpi-delta neu", "◉ do orçamento municipal")
        ))
      ),

      br(),

      fluidRow(
        # Gráfico de matrículas totais
        column(8,
          div(class = "section-card",
            div(class = "card-title", "Evolução das Matrículas por Etapa de Ensino (2014–2022)"),
            plotlyOutput("plot_geral_linhas", height = "320px")
          )
        ),
        # Distribuição por dependência
        column(4,
          div(class = "section-card",
            div(class = "card-title", "Distribuição por Dependência Administrativa (2022)"),
            plotlyOutput("plot_geral_donut", height = "320px")
          )
        )
      ),

      fluidRow(
        column(6,
          div(class = "section-card",
            div(class = "card-title", "IDEB – Evolução x Meta Nacional"),
            plotlyOutput("plot_ideb", height = "280px")
          )
        ),
        column(6,
          div(class = "section-card",
            div(class = "card-title", "Financiamento da Educação (% Orçamento Municipal)"),
            plotlyOutput("plot_financiamento", height = "280px")
          )
        )
      )
    )
  ),

  # ==========================================================
  #  ABA 2 – Metas por Etapa
  # ==========================================================
  nav_panel(
    title = "Metas por Etapa",
    div(id = "app-main",

      div(class = "page-header",
        tags$h4("Metas por Etapa de Ensino"),
        tags$p("Detalhamento dos indicadores de matrícula e atendimento")
      ),

      navset_tab(

        # — Meta 1 ——————————————
        nav_panel("Meta 1 · Educação Infantil",
          br(),
          fluidRow(
            column(3, div(class = "kpi-card",
              div(class = "kpi-label", "Indicador 1A – Pré-Escola (2022)"),
              div(class = "kpi-value", "14.708"),
              div(class = "kpi-delta pos", "▲ +9,5% vs 2014")
            )),
            column(3, div(class = "kpi-card amarelo",
              div(class = "kpi-label", "Indicador 1B – Creche (2022)"),
              div(class = "kpi-value", "11.190"),
              div(class = "kpi-delta pos", "▲ +22,7% vs 2014")
            )),
            column(3, div(class = "kpi-card verde",
              div(class = "kpi-label", "Cobertura Pré-Escola (4–5 anos)"),
              div(class = "kpi-value", "92,4%"),
              div(class = "kpi-delta pos", "▲ Meta: 100%")
            )),
            column(3, div(class = "kpi-card azul-cl",
              div(class = "kpi-label", "Cobertura Creche (0–3 anos)"),
              div(class = "kpi-value", "58,1%"),
              div(class = "kpi-delta neu", "◉ Meta: 50% (atingida)")
            ))
          ),
          br(),
          fluidRow(
            column(7,
              div(class = "section-card",
                div(class = "card-title", "Matrículas Pré-Escola Regular por Dependência Administrativa"),
                plotlyOutput("plot_1a_area", height = "300px")
              )
            ),
            column(5,
              div(class = "section-card",
                div(class = "card-title", "Distribuição por Dependência (2022)"),
                plotlyOutput("plot_1a_donut", height = "300px")
              )
            )
          ),
          fluidRow(
            column(12,
              div(class = "section-card",
                div(class = "card-title", "Matrículas na Creche por Dependência Administrativa"),
                plotlyOutput("plot_1b_area", height = "280px")
              )
            )
          )
        ),

        # — Meta 2 ——————————————
        nav_panel("Meta 2 · Ensino Fundamental",
          br(),
          fluidRow(
            column(3, div(class = "kpi-card",
              div(class = "kpi-label", "Total Matrículas (2022)"),
              div(class = "kpi-value", "75.875"),
              div(class = "kpi-delta neg", "▼ -6,4% vs 2014")
            )),
            column(3, div(class = "kpi-card verde",
              div(class = "kpi-label", "Cobertura 6–14 anos"),
              div(class = "kpi-value", "98,7%"),
              div(class = "kpi-delta pos", "▲ Universalização")
            )),
            column(3, div(class = "kpi-card amarelo",
              div(class = "kpi-label", "Municipal (2022)"),
              div(class = "kpi-value", "39.000"),
              div(class = "kpi-delta neg", "▼ -7,1% vs 2014")
            )),
            column(3, div(class = "kpi-card azul-cl",
              div(class = "kpi-label", "Estadual (2022)"),
              div(class = "kpi-value", "24.000"),
              div(class = "kpi-delta neg", "▼ -14,3% vs 2014")
            ))
          ),
          br(),
          fluidRow(
            column(8,
              div(class = "section-card",
                div(class = "card-title", "Matrículas Ensino Fundamental por Dependência Administrativa"),
                plotlyOutput("plot_2a_combo", height = "320px")
              )
            ),
            column(4,
              div(class = "section-card",
                div(class = "card-title", "Participação por Rede (2022)"),
                plotlyOutput("plot_2a_pizza", height = "320px")
              )
            )
          )
        ),

        # — Meta 5 ——————————————
        nav_panel("Meta 5 · Alfabetização",
          br(),
          fluidRow(
            column(4, div(class = "kpi-card verde",
              div(class = "kpi-label", "Alfabetizados até 8 anos (2022)"),
              div(class = "kpi-value", "85%"),
              div(class = "kpi-delta pos", "▲ +9 p.p. vs 2014")
            )),
            column(4, div(class = "kpi-card",
              div(class = "kpi-label", "Meta (Lei 13.005/2014)"),
              div(class = "kpi-value", "100%"),
              div(class = "kpi-delta neu", "◉ até 2024")
            )),
            column(4, div(class = "kpi-card amarelo",
              div(class = "kpi-label", "Diferença para a Meta"),
              div(class = "kpi-value", "-15 p.p."),
              div(class = "kpi-delta neg", "▼ Atenção requerida")
            ))
          ),
          br(),
          fluidRow(
            column(8,
              div(class = "section-card",
                div(class = "card-title", "Percentual de Crianças Alfabetizadas até os 8 Anos"),
                plotlyOutput("plot_alfa", height = "320px")
              )
            ),
            column(4,
              div(class = "section-card",
                div(class = "card-title", "Gauge – Progresso da Meta 5"),
                plotlyOutput("plot_alfa_gauge", height = "320px")
              )
            )
          )
        )
      )
    )
  ),

  # ==========================================================
  #  ABA 3 – Profissionais da Educação
  # ==========================================================
  nav_panel(
    title = "Profissionais",
    div(id = "app-main",

      div(class = "page-header",
        tags$h4("Metas 15–18 · Profissionais da Educação"),
        tags$p("Formação, valorização e planos de carreira dos profissionais do magistério")
      ),

      fluidRow(
        column(3, div(class = "kpi-card verde",
          div(class = "kpi-label", "Docentes com Licenciatura"),
          div(class = "kpi-value", "68%"),
          div(class = "kpi-delta pos", "▲ Meta 15: 100% até 2024")
        )),
        column(3, div(class = "kpi-card",
          div(class = "kpi-label", "Docentes em Pós-Graduação"),
          div(class = "kpi-value", "34%"),
          div(class = "kpi-delta pos", "▲ Meta 16: 50%")
        )),
        column(3, div(class = "kpi-card amarelo",
          div(class = "kpi-label", "Piso Salarial Nacional"),
          div(class = "kpi-value", "R$ 4.580"),
          div(class = "kpi-delta pos", "▲ Meta 17: cumprida")
        )),
        column(3, div(class = "kpi-card azul-cl",
          div(class = "kpi-label", "Plano de Carreira Atualizado"),
          div(class = "kpi-value", "Sim"),
          div(class = "kpi-delta pos", "▲ Meta 18: cumprida")
        ))
      ),

      br(),

      fluidRow(
        column(5,
          div(class = "section-card",
            div(class = "card-title", "Nível de Formação dos Docentes (2022)"),
            plotlyOutput("plot_formacao_donut", height = "340px")
          )
        ),
        column(7,
          div(class = "section-card",
            div(class = "card-title", "Evolução da Formação Continuada (2014–2022)"),
            plotlyOutput("plot_formacao_linha", height = "340px")
          )
        )
      )
    )
  ),

  # ==========================================================
  #  ABA 4 – Dados Detalhados
  # ==========================================================
  nav_panel(
    title = "Dados",
    div(id = "app-main",

      div(class = "page-header",
        tags$h4("Tabelas de Dados Completas"),
        tags$p("Série histórica de indicadores educacionais – Diadema (2014–2022)")
      ),

      fluidRow(
        column(12,
          div(class = "section-card",
            div(class = "card-title", "Matrículas por Etapa e Dependência Administrativa"),
            selectInput("sel_etapa", "Selecione a Etapa:",
              choices = c("Pré-Escola", "Creche", "Ensino Fundamental"),
              width = "300px"
            ),
            DTOutput("tabela_matriculas")
          )
        )
      ),

      br(),

      fluidRow(
        column(6,
          div(class = "section-card",
            div(class = "card-title", "Indicadores IDEB"),
            DTOutput("tabela_ideb")
          )
        ),
        column(6,
          div(class = "section-card",
            div(class = "card-title", "Financiamento da Educação"),
            DTOutput("tabela_financiamento")
          )
        )
      )
    )
  )
)

server <- function(input, output, session) {

  # Configuração padrão plotly
  pl_config <- function(p) {
    p |>
      config(
        displaylogo = FALSE,
        modeBarButtonsToRemove = c("pan2d","select2d","lasso2d","autoScale2d",
                                   "hoverClosestCartesian","hoverCompareCartesian",
                                   "toggleSpikelines")
      )
  }

  layout_base <- list(
    paper_bgcolor = "rgba(0,0,0,0)",
    plot_bgcolor  = "rgba(0,0,0,0)",
    font          = list(family = "Lato, sans-serif", color = cores$azul_escuro),
    legend        = list(orientation = "h", y = -0.18, x = 0.5, xanchor = "center",
                         bgcolor = "rgba(0,0,0,0)"),
    margin        = list(l = 10, r = 10, t = 10, b = 10)
  )

  xaxis_base <- list(showgrid = FALSE, zeroline = FALSE, color = "#6c8494")
  yaxis_base <- list(showgrid = TRUE, gridcolor = "#eef2f7", zeroline = FALSE,
                     color = "#6c8494")

  # Visão Geral

  output$plot_geral_linhas <- renderPlotly({
    df <- data.frame(
      ano = anos,
      `Pré-Escola` = mat_preescola$Municipal + mat_preescola$Estadual +
                     mat_preescola$Federal + mat_preescola$Privada,
      Creche = mat_creche$Municipal + mat_creche$Estadual +
               mat_creche$Federal + mat_creche$Privada,
      `Ens. Fundamental` = mat_fund$Municipal + mat_fund$Estadual +
                            mat_fund$Federal + mat_fund$Privada
    )
    cores_l <- c(cores$azul_medio, cores$amarelo, cores$verde)
    p <- plot_ly()
    nomes <- c("Pré-Escola", "Creche", "Ens. Fundamental")
    for (i in seq_along(nomes)) {
      y_vals <- df[[i + 1]]
      p <- add_trace(p, x = anos, y = y_vals, name = nomes[i], type = "scatter",
                     mode = "lines+markers",
                     line = list(color = cores_l[i], width = 2.5),
                     marker = list(color = cores_l[i], size = 6),
                     fill = if (i == 1) "tozeroy" else "none",
                     fillcolor = if (i == 1) "rgba(25,92,143,.08)" else "rgba(0,0,0,0)")
    }
    p |> layout(modifyList(layout_base,
                            list(xaxis = xaxis_base, yaxis = yaxis_base))) |>
         pl_config()
  })

  output$plot_geral_donut <- renderPlotly({
    labels <- c("Municipal", "Estadual", "Federal", "Privada")
    vals   <- c(55900, 25200, 530, 16600)  # aprox 2022
    plot_ly(labels = labels, values = vals, type = "pie", hole = 0.52,
            marker = list(colors = c(cores$azul_medio, cores$azul_claro,
                                     cores$amarelo, cores$azul_palido),
                          line = list(color = "#fff", width = 2)),
            textinfo = "label+percent",
            hoverinfo = "label+value+percent",
            textfont = list(size = 11)) |>
      layout(modifyList(layout_base, list(showlegend = FALSE))) |>
      pl_config()
  })

  output$plot_ideb <- renderPlotly({
    p <- plot_ly()
    p <- add_trace(p, x = ideb$ano, y = ideb$anos_iniciais, name = "IDEB Anos Iniciais",
                   type = "scatter", mode = "lines+markers",
                   line = list(color = cores$azul_medio, width = 2.5),
                   marker = list(color = cores$azul_medio, size = 8))
    p <- add_trace(p, x = ideb$ano, y = ideb$anos_finais, name = "IDEB Anos Finais",
                   type = "scatter", mode = "lines+markers",
                   line = list(color = cores$azul_claro, width = 2.5),
                   marker = list(color = cores$azul_claro, size = 8))
    p <- add_trace(p, x = ideb$ano, y = ideb$meta_iniciais, name = "Meta Iniciais",
                   type = "scatter", mode = "lines",
                   line = list(color = cores$amarelo, width = 1.5, dash = "dash"))
    p <- add_trace(p, x = ideb$ano, y = ideb$meta_finais, name = "Meta Finais",
                   type = "scatter", mode = "lines",
                   line = list(color = cores$laranja, width = 1.5, dash = "dash"))
    p |> layout(modifyList(layout_base, list(xaxis = xaxis_base, yaxis = yaxis_base))) |>
         pl_config()
  })

  output$plot_financiamento <- renderPlotly({
    p <- plot_ly()
    p <- add_bars(p, x = anos, y = financiamento$perc_pib,
                  name = "% Orçamento",
                  marker = list(color = cores$azul_medio,
                                line = list(color = "#fff", width = 0.5)))
    p <- add_trace(p, x = anos, y = financiamento$meta, name = "Meta (7%)",
                   type = "scatter", mode = "lines",
                   line = list(color = cores$vermelho, width = 2, dash = "dash"))
    p |> layout(modifyList(layout_base,
                            list(xaxis = xaxis_base, yaxis = yaxis_base,
                                 barmode = "group"))) |>
         pl_config()
  })

  # Meta 1

  output$plot_1a_area <- renderPlotly({
    p <- plot_ly()
    deps <- c("Municipal","Estadual","Federal","Privada")
    cores_d <- c(cores$municipal, cores$estadual, cores$federal, cores$privada)
    for (i in seq_along(deps)) {
      p <- add_trace(p, x = anos, y = mat_preescola[[deps[i]]], name = deps[i],
                     type = "scatter", mode = "lines",
                     stackgroup = "one",
                     line = list(color = cores_d[i], width = 0.5),
                     fillcolor = paste0(cores_d[i], "CC"))
    }
    p |> layout(modifyList(layout_base, list(xaxis = xaxis_base, yaxis = yaxis_base))) |>
         pl_config()
  })

  output$plot_1a_donut <- renderPlotly({
    vals_2022 <- c(mat_preescola$Municipal[9], mat_preescola$Estadual[9],
                   mat_preescola$Federal[9], mat_preescola$Privada[9])
    plot_ly(labels = c("Municipal","Estadual","Federal","Privada"),
            values = vals_2022, type = "pie", hole = 0.55,
            marker = list(colors = c(cores$municipal, cores$estadual,
                                     cores$federal, cores$privada),
                          line = list(color = "#fff", width = 2)),
            textinfo = "label+percent",
            textfont = list(size = 11)) |>
      layout(modifyList(layout_base, list(showlegend = FALSE))) |>
      pl_config()
  })

  output$plot_1b_area <- renderPlotly({
    p <- plot_ly()
    deps <- c("Municipal","Estadual","Privada")
    cores_d <- c(cores$municipal, cores$estadual, cores$privada)
    for (i in seq_along(deps)) {
      p <- add_trace(p, x = anos, y = mat_creche[[deps[i]]], name = deps[i],
                     type = "scatter", mode = "lines",
                     stackgroup = "one",
                     line = list(color = cores_d[i], width = 0.5),
                     fillcolor = paste0(cores_d[i], "CC"))
    }
    p |> layout(modifyList(layout_base, list(xaxis = xaxis_base, yaxis = yaxis_base))) |>
         pl_config()
  })

  # Meta 2

  output$plot_2a_combo <- renderPlotly({
    p <- plot_ly()
    deps <- c("Municipal","Estadual","Federal","Privada")
    cores_d <- c(cores$municipal, cores$estadual, cores$federal, cores$privada)
    for (i in seq_along(deps)) {
      p <- add_bars(p, x = anos, y = mat_fund[[deps[i]]], name = deps[i],
                    marker = list(color = cores_d[i]))
    }
    total <- rowSums(mat_fund[, deps])
    p <- add_trace(p, x = anos, y = total, name = "Total",
                   type = "scatter", mode = "lines+markers",
                   yaxis = "y2",
                   line = list(color = cores$amarelo, width = 2.5),
                   marker = list(color = cores$amarelo, size = 7))
    p |> layout(modifyList(layout_base,
                            list(barmode = "stack",
                                 xaxis  = xaxis_base,
                                 yaxis  = yaxis_base,
                                 yaxis2 = list(overlaying = "y", side = "right",
                                               showgrid = FALSE, color = "#6c8494",
                                               title = "Total")))) |>
         pl_config()
  })

  output$plot_2a_pizza <- renderPlotly({
    vals_2022 <- c(mat_fund$Municipal[9], mat_fund$Estadual[9],
                   mat_fund$Federal[9], mat_fund$Privada[9])
    plot_ly(labels = c("Municipal","Estadual","Federal","Privada"),
            values = vals_2022, type = "pie",
            marker = list(colors = c(cores$municipal, cores$estadual,
                                     cores$federal, cores$privada),
                          line = list(color = "#fff", width = 2)),
            textinfo = "label+percent",
            textfont = list(size = 11)) |>
      layout(modifyList(layout_base, list(showlegend = FALSE))) |>
      pl_config()
  })

  # Meta 5

  output$plot_alfa <- renderPlotly({
    p <- plot_ly()
    p <- add_bars(p, x = anos, y = alfa$perc, name = "Alfabetizados (%)",
                  marker = list(color = cores$azul_medio,
                                line = list(color = "#fff", width = 0.5)))
    p <- add_trace(p, x = anos, y = alfa$meta, name = "Meta (100%)",
                   type = "scatter", mode = "lines",
                   line = list(color = cores$vermelho, width = 2, dash = "dash"))
    p |> layout(modifyList(layout_base,
                            list(xaxis = xaxis_base,
                                 yaxis = modifyList(yaxis_base, list(range = c(0, 110)))))) |>
         pl_config()
  })

  output$plot_alfa_gauge <- renderPlotly({
    plot_ly(
      type = "indicator",
      mode = "gauge+number+delta",
      value = 85,
      delta = list(reference = 76, increasing = list(color = cores$verde)),
      gauge = list(
        axis = list(range = list(0, 100),
                    tickwidth = 1, tickcolor = "#ccc", tickvals = c(0,25,50,75,100)),
        bar   = list(color = cores$azul_medio),
        bgcolor = cores$cinza_bg,
        borderwidth = 0,
        steps = list(
          list(range = c(0, 50),  color = "#fde8ef"),
          list(range = c(50, 75), color = "#fff3cd"),
          list(range = c(75, 100), color = "#e8f5e9")
        ),
        threshold = list(
          line = list(color = cores$vermelho, width = 3),
          thickness = 0.75, value = 100
        )
      ),
      number = list(suffix = "%", font = list(size = 40, color = cores$azul_escuro))
    ) |>
    layout(modifyList(layout_base,
                      list(margin = list(l = 20, r = 20, t = 30, b = 10)))) |>
    pl_config()
  })

  # Profissionais

  output$plot_formacao_donut <- renderPlotly({
    plot_ly(labels = formacao$categoria, values = formacao$valor,
            type = "pie", hole = 0.50,
            marker = list(colors = formacao$cor,
                          line = list(color = "#fff", width = 2)),
            textinfo = "label+percent",
            textfont = list(size = 11)) |>
      layout(modifyList(layout_base, list(showlegend = FALSE))) |>
      pl_config()
  })

  output$plot_formacao_linha <- renderPlotly({
    df_form <- data.frame(
      ano = anos,
      licenc   = c(58, 60, 62, 63, 65, 66, 67, 67, 68),
      posgrad  = c(24, 26, 27, 29, 30, 31, 32, 33, 34),
      especial = c(14, 15, 16, 17, 18, 19, 19, 19, 20)
    )
    p <- plot_ly()
    series <- list(
      list(y = df_form$licenc,   name = "Com Licenciatura",  cor = cores$azul_medio),
      list(y = df_form$posgrad,  name = "Pós-Graduação",     cor = cores$verde),
      list(y = df_form$especial, name = "Especialização",    cor = cores$amarelo)
    )
    for (s in series) {
      p <- add_trace(p, x = anos, y = s$y, name = s$name, type = "scatter",
                     mode = "lines+markers",
                     line = list(color = s$cor, width = 2.5),
                     marker = list(color = s$cor, size = 7))
    }
    p |> layout(modifyList(layout_base,
                            list(xaxis = xaxis_base,
                                 yaxis = modifyList(yaxis_base,
                                   list(ticksuffix = "%"))))) |>
         pl_config()
  })

  # Tabelas

  output$tabela_matriculas <- renderDT({
    df <- switch(input$sel_etapa,
      "Pré-Escola"        = mat_preescola,
      "Creche"            = mat_creche,
      "Ensino Fundamental" = mat_fund
    )
    df$Total <- rowSums(df[, -1])
    colnames(df) <- c("Ano", "Municipal", "Estadual", "Federal", "Privada", "Total")

    datatable(df, rownames = FALSE, options = list(pageLength = 9, dom = "ft")) |>
      formatRound(2:6, 0) |>
      formatStyle("Total",
        background = styleColorBar(df$Total, cores$azul_palido),
        backgroundSize = "100% 90%", backgroundRepeat = "no-repeat",
        backgroundPosition = "center") |>
      formatStyle("Municipal", color = cores$azul_medio, fontWeight = "bold")
  })

  output$tabela_ideb <- renderDT({
    df_ideb <- ideb |>
      select(Ano = ano,
             `Anos Iniciais` = anos_iniciais,
             `Meta Iniciais` = meta_iniciais,
             `Anos Finais`   = anos_finais,
             `Meta Finais`   = meta_finais)
    datatable(df_ideb, rownames = FALSE,
              options = list(pageLength = 4, dom = "ft")) |>
      formatStyle("Anos Iniciais",
        color = styleInterval(c(4.5, 5.5), c(cores$vermelho, cores$amarelo, cores$verde))) |>
      formatStyle("Anos Finais",
        color = styleInterval(c(4.0, 5.0), c(cores$vermelho, cores$amarelo, cores$verde)))
  })

  output$tabela_financiamento <- renderDT({
    df_fin <- financiamento |>
      rename(Ano = ano, `% Orçamento` = perc_pib, `Meta (%)` = meta)
    df_fin$`Diferença (p.p.)` <- round(df_fin$`% Orçamento` - df_fin$`Meta (%)`, 1)
    datatable(df_fin, rownames = FALSE,
              options = list(pageLength = 9, dom = "ft")) |>
      formatStyle("Diferença (p.p.)",
        color = styleInterval(0, c(cores$vermelho, cores$verde)))
  })
}

shinyApp(ui, server)
