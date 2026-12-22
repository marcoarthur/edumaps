---
titulo: Equipamentos no entorno
modulo: gestor
status: ativo
audiencia: [gestor]
relacionadas: [painel, painel-escola]
---

# Equipamentos no entorno

> Módulo: `gestor` · Status: 🟢 ativo · Público: gestor

## Resumo

O gestor enxerga, no mapa e em resumo, os **equipamentos públicos ao redor da
escola** — transporte, saúde, educação, assistência social, cultura e lazer,
segurança e administração — e pode atualizá-los sob demanda.

## Para quem

Gestores escolares e equipes que planejam o dia a dia da escola considerando o
território em volta.

## O que o sistema permite

- Sistema pode escolher **quais catálogos** de equipamentos interessam (ex.:
  transporte, saúde) e o **raio** observado ao redor da escola (de 100 m a
  10 km).
- Sistema pode **desenhar no mapa** a escola, o raio observado e cada
  equipamento, com **nome quando disponível**, agrupados por categoria, com
  legenda que liga/desliga cada categoria.
- Sistema pode **resumir por categoria** a quantidade de equipamentos
  encontrados.
- Sistema pode **atualizar** os equipamentos sob demanda, sobrescrevendo a
  seleção anterior, e **avisar** quando os dados existentes são recentes
  (menos de 7 dias) antes de refazê-los.
- Sistema pode **acompanhar o andamento** da busca e avisar de falhas.
- Sistema pode **medir as vias em volta** na mesma busca, por padrão quando
  o raio é de 500 m a 1 km (o gestor pode desmarcar), e mostrar a **confiabilidade do mapa** na tela,
  com aviso quando há pouca via mapeada (menos de 5 km de via por km², uma
  referência do EduMaps, não oficial). As vias não entram no resumo nem no
  mapa de equipamentos.
- Sistema pode informar a **completude da malha viária** no entorno (metros de
  via por km², no buffer de 500 m) como **medida de confiabilidade** dos dados
  do OpenStreetMap: onde há pouca malha mapeada, o viés de cobertura é alto e os
  equipamentos encontrados merecem menos confiança. É um indicador de qualidade
  do dado, não de mobilidade, e distingue "sem via no entorno" (dado fraco) de
  "não houve extração" (sem o que afirmar).

## Valor

Apoia decisões de território — acessibilidade, segurança, parcerias e oferta de
serviços no bairro — reunindo, no painel da escola, informação pública do
OpenStreetMap que normalmente ficaria dispersa.

## Limitações conhecidas

- **A confiabilidade é uma densidade de vias, não uma porcentagem:** não há
  malha oficial de referência para dizer "N% mapeado". O corte de 5 km/km² é
  uma referência do EduMaps; em área rural, pouca via também é normal.
- **Medir as vias limita o raio a 500 m – 1 km**, para não sobrecarregar a API
  pública do OpenStreetMap. As ruas são buscadas à parte, só nos 500 m da
  medida: se o serviço de mapas não responder a tempo (comum em cidade
  densa), os equipamentos ficam e a confiabilidade fica "não medida".
- **Mais de um servidor do mapa** (#1055): a administração pode pôr outros
  servidores do OpenStreetMap em ordem; quando o primeiro cai, a busca passa
  ao seguinte, em vez de falhar.

## Relacionadas

- [Painel do gestor](painel.md)
- [Painel da escola](../analise/painel-escola.md)
