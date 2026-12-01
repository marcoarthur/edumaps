# Ciclo 2026-12-01: o contexto do IDEB da rede (épico #689)

- **Período:** 2026-12-01.
- **Origem:** o TGI de Iago Epifânio (FFLCH-USP, 2025), sobre a rede
  municipal de São José dos Campos, generalizado para qualquer rede. Não veio
  de uma avaliação de persona.
- **Histórias:** #690 a #696 (PRs #699 a #705). Backlog: #697 e #698.
- **Engenharia:** nota técnica 319.

## Resumo

- **Nova página:** "O que pesa no IDEB da rede". Para qualquer rede
  municipal e etapa, ela mostra o quanto o IDEB das escolas acompanha o
  território do setor censitário, o perfil dos alunos e a gestão e a
  estrutura. Junto vêm:
  - a frase de leitura;
  - o mapa da rede sobre o território;
  - as escolas nas pontas, lado a lado;
  - a rede entre as redes da UF.
- **Reprodução:** a base de análise ganha o bloco do contexto, há um CSV
  das redes da UF e um script R que refaz a conta, com a versão citável em
  Fontes.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto médio:** o perfil e o mapa
mostram o território da escola. A diretora ganha um argumento contra a
comparação crua do IDEB.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria, em piloto numa rede (mantido). **Impacto alto:** a
página responde "o que pesa no IDEB da minha rede", e os extremos dão o
quadro para o conselho pedir política intersetorial. Precisa de uma rodada
para confirmar que o texto contextualiza, sem culpar as escolas.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto:** as escolas privadas não
têm IDEB por escola.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto alto:** a base do TGI vem
pronta para qualquer rede, com versão citável, CSV das redes da UF e script
R que reproduz a síntese. A comparação entre cidades, que o TGI propõe como
pesquisa futura, fica a um download.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto
médio:** o quadro "gastam mais e entregam menos" ganha o contexto da rede,
com um link em cada rede marcada.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:** o mapa e a frase são a
matéria "a nota da escola reflete o bairro". Os avisos (associação não é
causa, falácia ecológica, texto sobre raça neutro) seguram a leitura.

## O que este ciclo ensinou

- Um trabalho acadêmico local vira produto quando a plataforma já tem os
  dados. O teste de viabilidade antes do épico mostrou que a conta só se
  sustenta dentro de cada rede.
- Duas premissas minhas estavam erradas: escolaridade por setor e colunas
  na base. Elas só apareceram ao abrir o código. Planejar com o inventário
  na mão evita a correção depois.
