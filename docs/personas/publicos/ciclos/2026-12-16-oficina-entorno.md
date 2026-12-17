# Ciclo 2026-12-16 (iii): as associações quando falta escola perto, a visão da rede e o levantamento do entorno

- **Período:** 2026-12-16.
- **Histórias:**

  | PR | Issue(s) |
  |---|---|
  | #940 | #939, #936 |
  | #942 | #938 |
  | #941 | #937 |
  | #944 | #943 |
  | #946 | #945 |

- **Engenharia:** nota técnica 357.
- **Rodada de personas:** a rodada OF ([`avaliacoes/2026-12-16-oficina-associacoes.md`](../avaliacoes/2026-12-16-oficina-associacoes.md)) mediu o aponte da oficina nas 29.750 escolas com o Escola e Comunidade e originou o ciclo, no modo autônomo. O developer mergeou as PRs.

## Resumo

O aponte da oficina passa a funcionar onde falhava: no campo e na escola sem ponto.
- **Escola sem coordenada:** o cartão diz que a distância não pode ser medida e mostra as associações do município, pelo nome.
- **Escola com menos de três associações perto:** o cartão lembra que, com menos de três orçamentos, a UEx registra a justificativa. Mostra à parte as mais perto até 20 km e quantas há no município.
- **Levantar o entorno:** o cartão levanta ali mesmo os equipamentos para visita guiada (bibliotecas, museus, praças).
- **Visão da rede:** a secretaria vê quais escolas receberam o Escola e Comunidade e quantas têm menos de três associações perto.

Fora da tela, os nomes do OpenStreetMap com acento deixam de sair quebrados, e os testes deixam de gravar o Censo em anos futuros.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido; as três ressalvas da rodada OF atendidas). **Impacto alto:**
- na escola rural ou com poucas associações perto, a tela diz o que a norma prevê e onde procurar;
- na escola sem coordenada, a tela deixa de afirmar o que não mediu;
- a visita guiada de custo zero aparece com um clique, sem sair do cartão.

O clique real ainda não foi visto na tela.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido; ressalva da rodada OF atendida). **Impacto médio:**
- a visão da rede mostra o Escola e Comunidade por escola, com o valor e as associações a até 3 km;
- as escolas com menos de três ficam destacadas, e há um filtro só para elas: é o insumo do chamamento ou do acordo de cooperação, que são da secretaria.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria em piloto (mantido). **Sem impacto:** a escola privada não recebe o PDDE.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto baixo:** a cobertura das associações perto das escolas foi medida e publicada na avaliação, e os nomes dos equipamentos do OSM saem corretos. Não há acesso pela API.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; ressalva da rodada OF atendida). **Impacto médio:**
- com menos de três perto, a tela cita a norma (Res. CD/FNDE 15/2021, Art. 23, § 6º), que é o ponto em que a cotação de fachada aparece;
- as mais longe ficam separadas e marcadas, sem completar a lista de perto.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto médio:** na zona rural, a associação até 20 km passa a aparecer para a escola, à parte. A pauta "quantas associações há perto das escolas" segue sem tela pública.
