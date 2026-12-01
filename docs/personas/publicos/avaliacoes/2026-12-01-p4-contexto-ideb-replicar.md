# Reavaliação: P4 replica o TGI de São José dos Campos em Taubaté (2026-12-01)

Quadragésima primeira rodada da P4 (academia), sobre o épico #689 (o
contexto do IDEB, #690 a #696). A anterior (2026-11-28, quadragésima) teve o
veredito **adotaria**, com QR-01 → #627 (#630) entregue.

- **Avaliou:** a P4, junto com a P2 (avaliação irmã:
  [2026-12-01-p2-contexto-ideb-conselho.md](2026-12-01-p2-contexto-ideb-conselho.md)).
- **Material:**
  - a página "O que pesa no IDEB da rede" de São José dos Campos e de
    Taubaté;
  - o cartão "Contexto do IDEB do EduMaps" em Fontes e o método em
    `docs/analises/contexto-do-ideb.md`;
  - a base de análise de SP com os blocos desempenho, inse e contexto;
  - o CSV das redes de SP e o script `contexto_ideb_replicar.R`, rodado no
    host contra a API local.
- **O trabalho que ela faria:** replicar o TGI de Epifânio (2025) em outra
  rede do Vale do Paraíba, como o próprio TGI sugere, e testar a hipótese
  central: o território pesa mais do que a gestão. Para o artigo, ela quer
  separar o efeito do território do efeito do nível socioeconômico dos
  alunos.
- ⚠️ Simulação: não substitui uma pesquisadora de verdade.

## O que ela fez

1. **A replicação.** Com o script, a síntese de Taubaté saiu em segundos, a
   partir da base pública. Os coeficientes batem com a página, e a
   referência ao TGI e a versão citável estão em Fontes. É o que ela pedia
   desde a primeira rodada.
2. **O território além do INSE.** A frase da tela junta "o território e o
   perfil dos alunos". Ela refez a conta com a correlação parcial (Spearman,
   controlando pelo INSE da escola), a pergunta que um parecerista faria:

   | Rede, etapa | Fator do setor | ρ | ρ parcial (controlando o INSE) |
   |---|---|---|---|
   | Taubaté, anos iniciais | renda média | +0,47 | −0,01 |
   | São José dos Campos, anos iniciais | renda média | +0,49 | +0,07 |
   | São José dos Campos, anos iniciais | % analfabetos | −0,43 | −0,08 |
   | São José dos Campos, anos finais | renda média | +0,63 | +0,19 |
   | São José dos Campos, anos finais | % pretos | −0,50 | −0,21 |

   Com o INSE na conta, quase toda a relação do território some. O
   território do setor e o nível socioeconômico dos alunos medem, em boa
   parte, a mesma coisa. A tela não deixa ver isso, e a frase pode ser lida
   como dois efeitos separados.
3. **O tipo no limite do zero.** Em Taubaté, o analfabetismo do setor sai
   "nula" na tela (intervalo de −0,59 a +0,01) e "negativa" no script R
   (de −0,61 a −0,02). O gerador do bootstrap é outro, como o método avisa.
   Mas o que muda é a classificação, não só a segunda casa. Quem citar o
   tipo de um fator no limite pode citar errado.

## O que funciona para ela

- A base do TGI para qualquer rede: o setor de cada escola, os
  indicadores, a raça na matrícula, a distorção e o INSE, com dicionário e
  versão.
- O script R que reproduz os ρ, a versão `contexto-v2` e o histórico em
  Fontes.
- O CSV das redes da UF, para comparar cidades.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| CX-02 | atrapalha | **A tela não separa o território do nível socioeconômico dos alunos.** Pedido: <ul><li>para os fatores do território (renda, cor, analfabetismo, saneamento), a correlação parcial controlando pelo INSE da escola, ao lado do ρ, com o intervalo;</li><li>uma frase de leitura que diga se o território ainda pesa além do INSE (por exemplo, "com o INSE na conta, a renda do setor deixa de acompanhar o IDEB");</li><li>a parcial no CSV da síntese e no das redes da UF.</li></ul> | Taubaté, anos iniciais: renda ρ +0,47 → parcial −0,01. São José dos Campos: renda +0,49 → +0,07 (anos iniciais) e +0,63 → +0,19 (anos finais). | P4, P2, P6 |
| CX-03 | detalhe | **O tipo muda entre a plataforma e o R quando o intervalo encosta no zero.** Pedido: marcar "no limite" o fator com uma ponta do intervalo a menos de 0,03 do zero, na tela e nos CSVs, e dizer no método que nesses casos o tipo depende do gerador. | Taubaté, analfabetismo do setor: "nula" na tela (−0,59 a +0,01) e "negativa" no R (−0,61 a −0,02). | P4 |

## Veredito

**Adotaria** (mantido). A plataforma entrega a base e a replicação que o TGI
fez à mão. Para o artigo, falta separar o território do perfil dos alunos
(CX-02).

## Encaminhamento

Duas issues, abertas com a aprovação do developer: CX-02 → #707 e CX-03 → #708.

## Andamento

- CX-02 → #707, entregue (#709, 2026-12-01): a correlação controlando o INSE em cada fator (contexto-v3), na tela, nos CSVs, no R e na comparação entre as redes; a segunda frase de leitura. Taubaté: renda +0,47 → −0,01, "some com o INSE".
- CX-03 → #708, entregue (#711, 2026-12-01): a marca "no limite" (ponta a menos de 0,03 do zero) no ρ e na parcial; o analfabetismo de Taubaté marcado na tela e no R.
