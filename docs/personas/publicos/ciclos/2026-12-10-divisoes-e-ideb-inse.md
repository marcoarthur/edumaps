# Ciclo 2026-12-10: as divisões do IBGE no mapa da rede e o IDEB contra o esperado pelo INSE

- **Período:** 2026-12-10.
- **Histórias:** #827 (GE-03) e #825 parte 2 (GE-01), da persona especialista em análise geoespacial.
- **Engenharia:** nota técnica 333. Sem rodada de personas de público neste ciclo: os vereditos se mantêm, e o impacto abaixo é estimado pelo que cada público vê.

## Resumo

- No contexto do IDEB, o mapa da rede mostra as áreas da cidade (distritos, subdistritos ou bairros do IBGE) onde se concentram as escolas de IDEB baixo, com a tabela e o CSV.
- No mapa da UF, o IDEB de cada rede é comparado ao que o nível socioeconômico (INSE) dos alunos sugere, nas redes municipais e estaduais, com o aviso de que a diferença não é efeito da gestão.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto pequeno:** ela vê em que área da cidade a escola dela está e se a área concentra IDEB baixo. A pergunta dela segue sendo a da escola.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto médio:**
- nas cidades grandes, a área da cidade onde as escolas de IDEB baixo se concentram (Cidade Tiradentes, em SP; a Maré, no Rio), que é onde se decide reforço e transporte;
- a rede dele contra o esperado pelo INSE, entre as da UF: responde à objeção "a nossa rede atende alunos mais pobres". O aviso de que não é efeito da gestão vale para ele também.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria, em piloto (mantido). **Sem impacto:** as duas peças são sobre as redes públicas. As áreas da cidade podem ajudar a ler o mercado, mas o raio segue sendo a ferramenta dele.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto alto:**
- o método do IDEB contra o INSE com versão citável (`ideb-inse-uf-v1`), o n e o R² na tela, e os termos da conta no CSV;
- as áreas do IBGE com o mínimo declarado de escolas, um recorte intramunicipal que ela não tinha.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto médio:** o IDEB contra o esperado aponta as redes abaixo do que o perfil sugere, uma triagem para a auditoria, nas duas redes (a estadual é do Tribunal de Contas do Estado). A tela diz que não é efeito da gestão: serve para escolher onde olhar, não para concluir.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:** a pauta sai das duas peças ("na Maré, 13 de 14 escolas no pior quintil"; "Campinas está 0,85 ponto abaixo do que o perfil dos alunos sugere"), com o CSV. O R² baixo e o aviso evitam a manchete "a pior gestão do estado".
