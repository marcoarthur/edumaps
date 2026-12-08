---
name: plano-de-negocios
description: Keep the EduMaps business plan (~/Documents/EduMaps/Business-Plan, separate git repo) in step with development. Use at the end of every development cycle (with the nota técnica and the ciclos file), after every persona round (P1–P6 verdicts/findings), and whenever the developer makes a business decision (positioning, pricing, pilots, deploy state). Conducted by the Estrategista de negócios persona.
---

# Skill: plano-de-negocios

## Propósito

Manter o plano de negócios do EduMaps **sempre atualizado com o progresso do
desenvolvimento**. O plano vive num repositório **separado e local**:
`~/Documents/EduMaps/Business-Plan` (git, sem remoto, uma tag por versão).
Quem conduz é a persona **Estrategista de negócios**
([`docs/personas/estrategista-de-negocios.md`](../../docs/personas/estrategista-de-negocios.md)),
que guarda a memória de cada passada.

## Quando rodar (obrigatório)

| Gatilho | O que entra no plano |
|---|---|
| **Fim de ciclo** (passo 8 do Workflow, junto da nota técnica e de `docs/personas/publicos/ciclos/`) | as funcionalidades entregues, o "o que a tela responde" de cada público afetado, o estado atual (contagens, testes) |
| **Rodada de personas** (`docs/personas/publicos/avaliacoes/`) | vereditos, o "o que falta" de cada público (os achados e as issues abertas) |
| **Decisão de negócio do developer** (posicionamento, preço, piloto, ambiente hospedado no ar, usuário real) | a seção afetada, com a data e "decisão do developer" |

Um ciclo sem impacto para o negócio também registra a passada (na memória da
persona), com o motivo, e não gera versão.

## Fontes (só fatos com rastro)

1. `docs/personas/publicos/ciclos/` e `avaliacoes/` — o que mudou para cada público, vereditos e achados.
2. `docs/funcionalidades/README.md` — a contagem de funcionalidades por status (🟢/🟡/⚪/🔴).
3. A última nota técnica (`docs/new_ideas/implementations_ideas/notas_tecnicas_N.md`) — números das telas e os testes.
4. `memory.md` — decisões do developer e pendências (ex.: deploy do LXC).
5. `gh issue list` — as issues abertas que respondem ao "o que falta" de cada público.
6. `/fontes` (`EduMaps::Fontes`) — fontes e métodos versionados.

Nada de número inventado. Faixas de receita seguem **ilustrativas**; preço,
posicionamento e a escolha dos pilotos são **decisões do developer** — a
persona propõe (marcando "proposta") e não decide.

## O que atualizar

| Arquivo (no repositório do plano) | Seções |
|---|---|
| `publicos-alvo.md` | por público: "o que a tela responde hoje", o veredito e "o que falta" (com as issues); a matriz de priorização se o veredito mudar |
| `business-plan.md` | "O que mudou" (uma linha por versão), §3.1 por público, §3.3 estado atual, §6.1 inventário, §6.3 lacunas, §9 riscos, §11 próximos passos |
| `sumario-executivo.md` | a tabela "Estado atual", os vereditos dos seis públicos, riscos e próximos passos (só se mudaram) |
| `README.md` | a versão e a data de cada documento |

O marketing (`marketing/`) e o parecer de sprint são históricos: só mudam
quando o developer pedir.

## Versão

- **v2.x (menor):** a cada ciclo ou rodada com impacto. Um ciclo e a rodada
  que o originou podem sair na mesma versão.
- **vN.0 (maior):** a tese comercial, os públicos ou o modelo de receita mudam.
- Cabeçalho de cada documento: "vX.Y de DD/MM/AAAA"; rodapé idem.
- Em `business-plan.md`, "O que mudou" ganha a linha da versão no topo.

## Passos

1. **Ativar a persona:** ler `docs/personas/estrategista-de-negocios.md`
   (perfil, pendências, última passada) e a versão atual
   (`git -C ~/Documents/EduMaps/Business-Plan describe --tags`).
2. **Levantar** o que mudou desde a última passada, pelas fontes acima
   (`git log --since` no EduMaps ajuda).
3. **Conferir** o plano contra os fatos: frase desatualizada, número velho,
   veredito diferente, lacuna já resolvida, risco que caiu. Corrigir com a
   marca "Corrigido na vX.Y" quando o plano afirmava algo errado.
4. **Editar** os `.md` da raiz (os de `docs/` são symlinks). PT-BR claro,
   frases curtas, tabelas para comparação.
5. **Gerar:** `make build` e os PDFs dos três documentos revistos
   (`make business-plan.pdf publicos-alvo.pdf sumario-executivo.pdf`; o
   alvo `marketing.pdf` não tem fonte).
6. **Versionar no repositório do plano:**
   ```bash
   cd ~/Documents/EduMaps/Business-Plan
   git add -A && git commit -m "docs: plano de negócios vX.Y (DD/MM/AAAA)" -m "<o que mudou, por público>"
   git tag -a vX.Y -m "Plano de negócios vX.Y (DD/MM/AAAA)"
   ```
   Sem remoto: **não** criar nem dar push para remoto sem o OK do developer
   (o plano tem estratégia e preço; é privado).
7. **Registrar a passada** na persona (entrada datada, versão, o que mudou,
   pendências) e commitar no EduMaps (`docs(docs): ...`, com
   `[ajuda: não se aplica]`). O conteúdo do plano **não** é copiado para o
   repositório do EduMaps — só a referência à versão.
8. **Avisar** no fim do ciclo (a mensagem do `notify.sh` de "Ciclo
   concluído" cita a versão do plano).

## Anti-padrões

- Atualizar o plano só no fim de vários ciclos: o atraso é o que a v2.0
  precisou corrigir (do 10/10 ao 07/12, a v1.0 ficou com 5 lacunas que já
  estavam resolvidas).
- Tratar o veredito simulado como validação: o plano diz sempre que as
  personas são simulações e que não há usuário real até haver.
- Copiar a ficha técnica: o plano fala da **pergunta respondida para o
  público**, não de rotas, telas ou issues como fim.
- Escrever no repositório `eduBR` (somente leitura) ou publicar o plano.
