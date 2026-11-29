# Nota técnica 293: o mercado em volta da escola (#429)

Um PR: #635. AN-10 da curadoria das personas P3 a P6 (2026-11-14), a dor
central da P3 (rede privada), em aberto desde então por decisão de produto.

## As decisões (developer, 2026-11-28, todas as recomendadas)

1. **Acesso:** pública, sem login (dado agregado por setor censitário; as
   escolas já são públicas).
2. **Recorte:** raios de 500 m, 1 km e 2 km, os da camada `influencia-v1`;
   setores ponderados pela área dentro do raio.
3. **Entrada:** fase 1 a partir da escola; fase 2, um ponto livre no mapa
   (#634).
4. **P3:** piloto, sem mudar o plano de negócios; reavaliar depois.

## O que foi construído

- `GET /api/school/:cod_inep/mercado?raio=` (`EduMaps::Model::Mercado`),
  calculado na hora, sem migração:
  - **demanda:** os setores (`malha_setor_censitario` × `censo2022_setor`)
    que tocam o buffer geográfico da escola, cada um pela fração da área
    dele dentro do raio; crianças por faixa (0–4, 5–9, 10–14, 15–19),
    população, renda do responsável (média e mediana, ponderadas pelos
    responsáveis); setores com a idade suprimida contados à parte (#154);
  - **oferta:** as escolas em funcionamento do raio (Censo mais recente),
    por rede, com a privada conveniada (`in_poder_publico_parceria`) à parte,
    e as matrículas por etapa;
  - **concorrentes:** as privadas do raio com a distância, as matrículas por
    etapa, a categoria e a conveniada; as públicas para o mapa; as privadas
    do município sem coordenada.
- **Desempenho:** a primeira versão levava 2,8 s (o `ST_DWithin` na
  geografia não usa o índice). Uma caixa em graus no GiST antes
  (`geometry && ST_Expand(centro, raio/50.000)`, folga de mais de 2x até 60°
  de latitude) levou a ~0,4 s.
- **Página `/escola/mercado`** (o raio no endereço), links no perfil e no
  painel da escola; a tabela faixa × etapa × matrículas; o mapa (Leaflet)
  com a paleta categórica validada no skill dataviz para todos os pares
  (pública azul, privada laranja, conveniada verde-água; a tabela dos
  concorrentes é a leitura em texto, alívio do contraste do verde-água).
- **Fontes:** `ibge_setores` (Censo 2022 por setor) no catálogo.

## Resultado

- SENAC Pindamonhangaba (35004681), 1 km: 13.416 moradores, 779 de 0 a 4
  anos, renda média do responsável R$ 3.676; 2 concorrentes privados
  (1 conveniada); 2 km: 1.681 crianças de 0 a 4 anos e 12 concorrentes.

## Testes

- `t/04-api/school/mercado.t` (fixtures no Atlântico: setor de 0,04° em
  volta da escola, a fração da área, a renda, a oferta por rede, a
  conveniada, os concorrentes, a sem coordenada, os raios, 400/404).
- `MercadoPage.test.js`.
- O primeiro CI do PR falhou no validador da ajuda (`modulo: analise`; os
  módulos da ajuda são os perfis): corrigido para `comunidade`.

## Pendente

- LXC: a carga dos setores do Censo 2022 (`SetoresCenso2022`, ~1,5 GB,
  com o `unzip` da #587 na imagem do minion), `deploy_backend_dev` e
  `deploy_frontend_dev`.
- Fase 2 (#634): um ponto livre no mapa.
- Reavaliar a P3 com a leitura.
