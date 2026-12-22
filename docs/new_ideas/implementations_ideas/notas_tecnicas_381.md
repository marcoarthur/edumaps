# Nota técnica 381: o ano de referência no documento do conselho (#1050)

Ciclo de 2026-12-22, depois da nota 380. Achado CV-02 (P5, "atrapalha") da
rodada CV, o último dela. PR #1053, mergeado com o OK do developer.

## O que foi construído

- **O documento da rede, modo "Para o conselho":**
  - o seletor "Ano de referência" (fora da impressão), com o ano corrente e os quatro anteriores;
  - o ano impresso no cabeçalho, com as seções que ele rege;
  - as fotos do Mural, os pedidos às escolas e a autoavaliação recebem o ano por prop e recarregam quando ele muda (as rotas já aceitavam `?ano=`).
- **O padrão:** de janeiro a março, o ano anterior; de abril em diante, o corrente. O ano vai para a URL (`?ano=`); um ano fora da lista é ignorado.

## Decisões

- **O padrão pelo trimestre** (decisão de implementação, avisada ao developer): o conselho analisa o ano que passou no primeiro trimestre; abrir em janeiro no ano novo, quase vazio, era o defeito. O cabeçalho sempre diz o ano.
- **Só frontend:** as três rotas já validam o ano (a autoavaliação aceita até 10 anos atrás; os pedidos e o Mural, 20AA).
- **O custo por fonte segue com o exercício dele:** é outro recorte (previsto pelo prazo, executado pela execução) e já tinha o seletor próprio.
- **Cada seção ignora a resposta de um ano que já não é o escolhido**, para a troca rápida não mostrar o ano anterior.

## Testes e validação

- `RedeDocumentoAno.test.js` (com a data fixada em fevereiro e abril de 2027). Vitest de `rede`: 32 arquivos. Auditoria da conta: 32/32. CI verde.
- Deploy local e no LXC (o bundle com o seletor nos dois).

## Pendências

- A rodada CV está entregue (#1048, #1049, #1050). Fica a medida de São Paulo com as vias, quando o Overpass voltar.
