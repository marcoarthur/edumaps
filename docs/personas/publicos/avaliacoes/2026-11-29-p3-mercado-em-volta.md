# Reavaliação: P3 lê o mercado em volta da unidade (2026-11-29)

Quinta rodada da P3 (rede privada), a pedido do developer, logo depois da
entrega do AN-10 (#429, PR #635): "O mercado em volta da escola", público,
nos raios de 500 m, 1 km e 2 km. A anterior (2026-11-24, o salário da rede
municipal) teve o veredito **adotaria, em piloto, para escolher a cidade**.

- **Avaliou:** só a P3.
- **Material:** a página `/escola/mercado` da Escola Emilio Ribas
  (35004897, Pindamonhangaba, privada, Parque das Nações) em 1 km e 2 km,
  os perfis de dois concorrentes e a ajuda "Mercado em volta da escola".
  Telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ele faria:** o mantenedor do grupo (a escola de
  educação infantil e mais duas unidades) quer saber quantas crianças moram
  em volta, quem as atende, como os concorrentes se comparam com a unidade
  dele e se vale abrir uma unidade nova no bairro.
- ⚠️ Simulação: não substitui um mantenedor de verdade.

## O que ele fez

1. **A demanda e a oferta (2 km):** "moram cerca de 25.914 pessoas, 1.254
   delas com 0 a 4 anos… a renda média do responsável pelo domicílio é de
   R$ 4.741 (mediana R$ 3.507)". A tabela põe as 1.254 crianças de 0 a 4
   anos ao lado de 889 matrículas de creche e pré-escola no raio (373 nas
   privadas). Responde a primeira pergunta do perfil sem planilha.
2. **Quem atende:** 20 escolas no raio, 8 municipais, 3 estaduais e 9
   privadas, com as matrículas por etapa.
3. **Os concorrentes:** 8 privadas, da mais perto à mais longe, com as
   matrículas por etapa. Duas delas são **unidades do próprio grupo**: o
   "EMILIO RIBAS DE ENSINO FUNDAMENTAL COLEGIO" tem o mesmo CNPJ da
   mantenedora (06.219.904/0001-99) que a escola dele, e aparece como
   concorrente; o "EMILIO RIBAS COLEGIO DE ENSINO MEDIO" tem outro CNPJ.
4. **"Como se comparam?":** a tabela só tem as matrículas. A comparação que
   ele faria (infraestrutura, formação dos docentes, gestão) está no perfil
   de cada escola, um a um: no índice de infraestrutura do EduMaps, a
   unidade dele tem 7,9 e o Colégio Pater Noster, a 1 km, 7,7; na formação
   docente, 3,8 contra 4,7. Para comparar as 8, oito perfis abertos.
5. **"Vale abrir uma unidade neste bairro?":** a leitura parte de uma escola
   que já existe; para um ponto sem escola, é a fase 2 (#634), já aberta.
6. Um detalhe na tela: o "ESCOLA SENAI GERALDO ALCKMIN" aparece com 0 em
   todas as etapas e 224 no total (são matrículas de outra modalidade, que a
   tabela não mostra).

## O que funciona para ele

- A demanda em volta, a renda das famílias, a oferta por rede e os
  concorrentes com a distância e o mapa, sem login e com o link do raio.
- Os avisos (faixas × etapas, não é taxa de atendimento, raio em linha reta).

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QM-01 | atrapalha | **"Como os concorrentes se comparam com a minha unidade?" não tem resposta na tela.** A lista dos concorrentes só tem as matrículas; os índices do EduMaps (infraestrutura, formação docente, gestão, atendimento) estão no perfil de cada escola, um a um. Pedido: na lista dos concorrentes do mercado em volta, os índices do EduMaps de cada concorrente, com a unidade do mantenedor numa linha de referência no topo e a cor/seta de acima ou abaixo dela; ordenável por índice; o nome segue levando ao perfil. Junto: uma coluna "outras modalidades" (EJA, profissional), para o total fechar. | Emilio Ribas (35004897), 2 km: 8 concorrentes; infraestrutura 7,9 (dele) × 7,7 (Pater Noster); formação docente 3,8 × 4,7; SENAI com 224 no total e 0 nas etapas | P3, P1, P6 |
| QM-02 | atrapalha | **As unidades do próprio grupo aparecem como concorrentes.** A lista não separa as escolas da mesma mantenedora: o mantenedor de uma rede vê as próprias unidades contadas como concorrência. Pedido: marcar "mesma mantenedora" (pelo CNPJ da mantenedora do Censo) e separá-las dos concorrentes, na lista, no texto ("8 escolas privadas, 1 delas da mesma mantenedora") e no mapa; dizer que o vínculo é pelo CNPJ declarado ao Censo (unidades com outro CNPJ não são ligadas). | Emilio Ribas: o EMILIO RIBAS DE ENSINO FUNDAMENTAL COLEGIO (35288020) tem o mesmo CNPJ da mantenedora (06.219.904/0001-99) e aparece como concorrente | P3 |

Não é achado novo: o "vale abrir aqui?" num ponto sem escola é a fase 2,
já aberta como #634.

## Veredito

**Adotaria, em piloto, para escolher a cidade e ler o entorno da
unidade** (sobe: antes só escolhia a cidade). A primeira pergunta do
perfil ("quantas crianças há em volta, e quem as atende?") tem resposta na
tela. Falta comparar os concorrentes sem abrir perfil por perfil (QM-01),
não confundir as próprias unidades com a concorrência (QM-02) e o ponto
livre no mapa (#634) para decidir a expansão.

## Encaminhamento

Duas issues: QM-02 → #636 (pequena, corrige uma leitura errada da tela) e
QM-01 → #637 (os índices na lista).

## Andamento

- 2026-11-29: #636 (PR #638) e #637 (PR #639) mergeados: QM-02 e QM-01
  resolvidos. As unidades da mesma mantenedora (pelo CNPJ declarado ao
  Censo) ficam à parte; a lista dos concorrentes tem a vista "Índices do
  EduMaps", com a escola numa linha de referência e ▲/▼/=, e a coluna
  "outras modalidades". Falta o ponto livre no mapa (#634).

- 2026-11-29: #634 (PR #640) mergeado: o "vale abrir aqui?" da rodada tem
  resposta: um ponto livre no mapa da cidade, com os setores do Censo 2022
  pela faixa de idade (por km²) ou pela renda, e a mesma leitura do mercado
  em volta.
