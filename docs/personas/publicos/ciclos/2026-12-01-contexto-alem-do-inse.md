# Ciclo 2026-12-01: o contexto do IDEB além do INSE

- **Período:** 2026-12-01.
- **Histórias:** #706 (PR #710), #707 (PR #709) e #708 (PR #711), achados
  da [11ª avaliação da P2](../avaliacoes/2026-12-01-p2-contexto-ideb-conselho.md)
  e da [41ª avaliação da P4](../avaliacoes/2026-12-01-p4-contexto-ideb-replicar.md).
- **Engenharia:** nota técnica 320.

## Resumo

- **Além do INSE:** a página do contexto do IDEB mostra, para cada fator, a
  relação com o nível socioeconômico (INSE) controlado. A frase de leitura
  diz o que some e o que continua.
- **Aviso sobre a cor:** quando a cor entra na frase, a tela explica o que
  ela mede.
- **No limite:** os fatores cujo intervalo encosta no zero ficam marcados.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto baixo:** a leitura "o
território anda junto com o perfil dos alunos" ajuda a defender a escola,
sem mudar o uso dela.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Resolvido:**
CX-01. O aviso sobre a cor vai junto da frase e do quadro das pontas. A
segunda frase dá ao conselho uma leitura mais firme: o que pesa é o perfil
socioeconômico, e a distorção continua mesmo controlado o INSE.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto:** as escolas privadas não
têm IDEB por escola.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Resolvido:** CX-02 e CX-03. A parcial
está na tela, nos CSVs e no R, e o "no limite" evita citar o tipo errado.
A leitura do TGI ganha a ressalva que um parecerista pediria.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto
médio:** ao contextualizar uma rede marcada, o auditor vê se o território
pesa além do perfil dos alunos.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:** o aviso sobre a cor e
a frase do "além do INSE" evitam a manchete errada.

## O que este ciclo ensinou

- Correlação entre escolas sem controle confunde o território com o perfil
  dos alunos. Uma conta a mais, a parcial, mudou a conclusão principal.
  Vale perguntar "e controlando o INSE?" antes de publicar qualquer leitura
  de associação.
