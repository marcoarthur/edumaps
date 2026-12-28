# Nota técnica 397: as crianças longe da etapa e as escolas sem coordenada (#1087)

Ciclo de 2026-12-28, depois da nota 396. Achado MV-01 (atrapalha; P6, P2 e a
especialista geoespacial) da rodada MV. PR #1090, mergeado com o OK do
developer, depois da validação visual e do CI verde. O LXC está fora desde
25/12: validado só no Docker local.

## O que foi construído

- **A conta "longe" diz quanto deixa de ver.** A rota das crianças longe da etapa conta as escolas da etapa no município (em funcionamento, com matrícula na etapa, a mesma regra do resto da conta) que não têm coordenada no Censo: `escolas_sem_coordenada`, e `teto` verdadeiro quando há alguma.
- **A frase troca "cerca de" por "no máximo"** quando há escola fora, e um aviso diz quantas das escolas da etapa ficaram fora e por quê: a criança que mora ao lado de uma delas conta como longe. Sem escola fora, a frase segue igual.
- **A ajuda e a funcionalidade** explicam o teto, com o exemplo de Manaus.
- **Sem demo nova:** é uma frase de uma tela que já tem demo, como a rodada previu.

## Decisões de design

- **Dizer o teto, não corrigir a conta.** Sem um ponto para a escola, não há como saber quais setores ela atende; estimar (pelo centro do município, pelo CEP) inventaria um lugar. A tela diz o que a conta não vê e chama o número pelo que ele é.
- **Só as escolas do município.** A conta inclui as escolas de fora até a borda, mas a escola sem coordenada de fora não tem como ser localizada perto da borda; contar as do município é o que a frase consegue dizer com rastro.

## Medido na base local (Censo 2025)

| Município, etapa | A mais de 1 km | Sem coordenada |
|---|---|---|
| Manaus, creche | no máximo 26,3% | 137 de 311 |
| São Paulo, creche | no máximo 1,0% | 1.222 de 4.155 |
| Belo Horizonte, ensino médio | no máximo 8,0% | 26 de 271 |

0,5 a 1,1 s; São Paulo leva 7,2 s na primeira visita (depois vem do cache).

## Pendências

- **A rodada MV fica sem achado aberto** (MV-01 → #1087, MV-02 → #1088).
- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086, #1089 e #1090; sem `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`.
- FV-02 (decisão do developer).
