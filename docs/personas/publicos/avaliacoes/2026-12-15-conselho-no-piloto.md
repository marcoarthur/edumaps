# Avaliação: o conselho no piloto, de 2026-12-15

Rodada pedida pelo developer ("nova rodada de curadoria"). O tema é **o conselho no piloto da P2**: pelo posicionamento da P5 (decisão do developer, 29/11), o CACS-Fundeb entra na oferta do município, e a secretaria mostra a ele o que o EduMaps tem. A pergunta: o documento que a secretaria imprime para o conselho responde ao que a lei pede ao CACS? E o conselheiro pode conferir sem depender de quem ele fiscaliza?

- **Avaliaram:** P5 (o conselheiro do CACS-Fundeb que recebe a prestação de contas) e P2 (a secretaria, que imprime o documento).
- **Não se aplica:**
  - P1: a escola não lê o documento da rede;
  - P3: a rede privada não recebe Fundeb;
  - P4: não há método novo;
  - P6: a página pública não muda nesta rodada.
- **Material:**
  - o documento da rede (`/rede/documento`), com as seções do painel, das metas, dos custos e do dinheiro;
  - a página pública do dinheiro da educação no município (`/municipio/dinheiro`);
  - uma conta de rede de teste ligada à rede municipal de Salvador (414 escolas), na base local, apagada no fim;
  - as atribuições do CACS na Lei 14.113/2020 (art. 33): acompanhar a aplicação do Fundeb, emitir parecer sobre a prestação de contas, supervisionar o Censo Escolar e a proposta orçamentária, acompanhar o PNATE e o programa da EJA.
- ⚠️ É uma simulação, não substitui usuários reais.

## Medições na base local (2026-12-15)

**1. O que o documento traz de Salvador, na ordem.**

| Seção | O que vem |
|---|---|
| Resumo | 414 escolas, 0 com plano vigente |
| Escolas e planos | **414 linhas "Sem plano vigente"** (cerca de 10 páginas) |
| Metas comparáveis | nenhuma (sem plano, sem meta) |
| Custos por fonte | vazio (sem plano) |
| O dinheiro da educação | os repasses, a execução e os mínimos, as escolas no FNDE, o link para a página pública |

**2. O Fundeb no documento.**

- Nos repasses, a linha "Complementação da União ao Fundeb" traz R$ 295,8 milhões em 2025, a única com "FUNDEB".
- Nos mínimos (SICONFI, RREO Anexo 14), o Fundeb na remuneração dos profissionais está em 93,47%, ou R$ 1,098 bilhão. A base implícita é de cerca de R$ 1,175 bilhão, mas ela não está escrita em lugar nenhum.
- A receita do Fundeb não está carregada (a tabela dos mínimos guarda só o valor aplicado e o percentual).

**3. As atribuições do CACS.**

| Atribuição (Lei 14.113/2020, art. 33) | No documento |
|---|---|
| Acompanhar a aplicação | os mínimos (MDE 25,73%, Fundeb 70% em 93,47%), com o aviso de que é o declarado e não a verificação legal |
| Acompanhar a EJA | o alerta da execução: a subfunção EJA pagou 3,8% da dotação atualizada |
| Acompanhar o PNATE | o repasse: R$ 10,8 mil em 2025; a execução não aparece |
| Supervisionar o Censo | **as matrículas não estão no documento**; estão no painel da rede, na seção "As matrículas da rede" |

**4. Conferir sem a secretaria.** O documento traz o link para a página pública do dinheiro da educação no município, com os mesmos mínimos, os mesmos repasses e a mesma execução, sem login.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| CS-01 | atrapalha | **O Fundeb do documento é só a complementação da União.** Quem lê "Fundeb: R$ 295,8 milhões" nos repasses entende que é o Fundeb inteiro. A base dos 70% (cerca de R$ 1,175 bilhão) não aparece. | Medição 2. | P5, P2 |
| CS-02 | atrapalha | **Numa rede sem planos, o documento do conselho são 10 páginas de "Sem plano vigente" antes do dinheiro.** O documento é ordenado para os planos da escola. O conselho pergunta pelo dinheiro, e no começo do piloto não há plano. | Medição 1: 0 de 414 escolas com plano. | P5, P2 |
| CS-03 | atrapalha | **O documento não traz as matrículas, que o CACS supervisiona.** A distribuição do Fundeb segue as matrículas do Censo. A série existe no painel da rede, mas não vai para o papel. | Medição 3. | P5 |

**Não é achado:**

- **O PNATE sem a execução** (P5). Não há fonte da execução do PNATE carregada; o repasse aparece. Fica como lacuna de dado, não de tela.
- **O CACS sem conta própria** (P5). Pela decisão de 29/11, o conselho entra pela oferta do município, e a página pública já serve à conferência independente.

## O que funciona

- **P5:**
  - os mínimos vêm com a fonte e o aviso de que o declarado não é a verificação legal;
  - o alerta da EJA responde a uma atribuição do CACS;
  - o link para a página pública deixa conferir sem pedir à secretaria.
- **P2:** um documento só, com data e cargo, sem o nome de quem emitiu.

## Vereditos

| Persona | Veredito |
|---|---|
| P5 | adotaria em piloto (mantido); o documento precisa abrir pelo dinheiro e dizer o Fundeb inteiro |
| P2 | adotaria em piloto (mantido) |
| P1, P3, P4, P6 | não se aplica |

## Encaminhamento

**Issues abertas com a aprovação do developer (15/12):** #901 (CS-01), #902 (CS-02) e #903 (CS-03).

### O que se propôs

Um ciclo, **"o documento do conselho"**:

1. **CS-01, o Fundeb inteiro:**
   - escrever a base dos 70% (o valor aplicado sobre o percentual, marcado como "calculado do declarado") e a complementação da União como parte dela;
   - renomear a linha dos repasses para "Complementação da União ao Fundeb (parte do Fundeb)".
   - Carregar a receita do Fundeb do RREO (a mesma API do SICONFI) é melhor, mas é carga nova, que precisa da permissão de download.
2. **CS-02, a ordem do conselho:** um modo "para o conselho" no documento, que abre pelo dinheiro (mínimos, Fundeb, EJA, PNATE, FNDE) e resume os planos numa linha quando não há plano vigente ("0 de 414 escolas com plano vigente"), com a lista por escola só quando houver plano.
3. **CS-03, as matrículas:** a série das matrículas da rede por etapa no documento, com a fonte (Censo Escolar).
