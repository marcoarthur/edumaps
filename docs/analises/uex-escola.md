# A ligação da UEx à escola (`uex-escola-v1`)

Issue #714, épico #712 (o dinheiro da escola). Código: `EduMaps::Model::UexEscola`.

## O problema

O PDDE é pago à **Unidade Executora (UEx)**, a associação da escola. A carga
mensal da CGU (`clean.pdde_uex`, #713) traz o CNPJ e o nome da UEx, mas **não o
INEP da escola**. Também não achamos uma base aberta do FNDE com os dois juntos
(verificado em 2026-12-01). Por isso a ligação UEx → escola sai do nome, dentro
do município, e o gestor confirma.

## O método

1. **Candidatos:** as escolas públicas (federal, estadual e municipal) do Censo
   no município da UEx, em qualquer situação de funcionamento, porque uma escola
   que fechou depois pode ter recebido o repasse. A UEx sem município resolvido
   não liga.
2. **Normalização do nome**, igual dos dois lados:
   - tira acento, caixa e pontuação;
   - tira as palavras da associação (Caixa Escolar, APM/APMF/APP, Conselho
     Escolar, Círculo de Pais e Mestres…), as genéricas (escola, ensino,
     colégio…), os títulos (Prof., Profa., Dona, Padre…) e as preposições;
   - as siglas de tipo (EMEF, EMEI, EMEFI, EE, EEEFM, CMEI…) viram **marcas**:
     municipal ou estadual, infantil, fundamental ou médio;
   - abreviações comuns do nome próprio: STA → SANTA, STO → SANTO, N SRA →
     NOSSA SENHORA.
3. **Pontuação:** Dice ponderado sobre os **conjuntos** de palavras (a ordem não
   importa: a UEx põe o tipo antes do nome e o Censo depois). O peso de cada
   palavra é o IDF entre as escolas do município, para que as palavras raras
   pesem mais. Palavras a uma letra de distância casam (SOUSA × SOUZA) quando as
   duas têm 5 letras ou mais.
4. **Desempate pelo tipo:**
   - mesma dependência: +0,05; dependência conflitante (municipal × estadual):
     −0,25;
   - etapa em comum: +0,03; etapas sem interseção (EMEI × EMEF): −0,20.
   - A dependência da escola vem do Censo, não do nome.
5. **Confiança**, pela pontuação (limitada a 1 na exibição) e pela margem para o
   segundo candidato (calculada antes do limite):

   | Confiança | Pontuação | Margem |
   |---|---|---|
   | alta | ≥ 0,85 | ≥ 0,15 |
   | média | ≥ 0,65 | ≥ 0,10 |
   | baixa | o resto com candidato | |

   Duas escolas com o mesmo nome no município dão margem zero: a ligação é
   **baixa** e fica para o gestor.

## O que vale

- **A confirmação do gestor** (`clean.uex_escola_confirmacao`) vale sobre tudo. O
  gestor confirma a sugestão, escolhe outra UEx do município ou marca "sem UEx".
- Sem confirmação, vale a **ligação automática alta ou média**, desde que a UEx
  não tenha sido confirmada para outra escola.
- O resultado fica materializado em `analytics.pdde_escola_mes`, por escola, mês
  e UEx, com a origem (gestor ou automática), a confiança e a versão. Ele é
  refeito por município pelo job `ligar_uex_escola` e a cada confirmação.
- As UEx sem escola ligada são contadas por rede
  (`/api/redes/:ibge/pdde/uex-nao-ligadas`).

## Limitações

- Nome muito diferente entre a UEx e o Censo fica sem ligação até o gestor
  confirmar.
- O PDDE pago à prefeitura (EEx) não tem escola e fica no total da rede.
- Os limiares são os do plano. A calibração na carga real de 2023 a 2025, com
  uma amostra conferida à mão, pode mudá-los, e qualquer mudança sobe a versão.
