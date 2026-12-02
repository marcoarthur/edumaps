# Os mínimos legais da educação: de onde vêm (#721, #739)

> Pesquisa de 2026-12-02. Atualizar quando o OData do SIOPE voltar ou o vigia
> encerrar.

## O que o EduMaps usa hoje

O **RREO Anexo 14** (demonstrativo simplificado) da API DataLake do SICONFI.
Ele traz o "% Aplicado Até o Bimestre" em quatro contas: MDE, Fundeb 70% e as
duas partes do VAAT. É a fonte da #721 (`clean.siconfi_minimos_educacao`,
método `minimos-v1`).

**Cobertura numa amostra de 30 municípios (2024, 6º bimestre):**

- MDE e Fundeb 70%: **17 de 30**;
- VAAT: 8 (só existe para quem recebe a complementação);
- dos 16 municípios com RREO Simplificado, só 6 trazem as linhas;
- faltaram também alguns com RREO completo: Belém (1501402), 2702801,
  2706307 e 3545407.

Onde falta, a tela diz **"não declarado"** e nunca mostra zero.

O **"% mínimo a aplicar" declarado não serve:** Taubaté declarou 0,15. O
alerta usa o mínimo legal fixo (25, 70, 50 e 15%).

## O que foi procurado para completar (#739)

| Fonte | Endereço | Resultado em 2026-12-02 |
|---|---|---|
| RREO **Anexo 08** (MDE) no SICONFI | `apidatalake.tesouro.gov.br/.../rreo`, `no_anexo=RREO-Anexo 08` | **Não existe na API.** O RREO de Taubaté e o de SP trazem os anexos 01 a 07, 09 a 11, 13 e 14. O Anexo 08 é gerado pelo SIOPE. |
| **Relatório de indicadores do SIOPE** | `fnde.gov.br/siope/indicadoresFinanceirosEEducacionais.do` (POST: `cod_uf`, `cod_muni` com 6 dígitos, `numAnoPesquisa`, `formato`) | Exige **reCAPTCHA** em todos os formatos (HTML, XLS, PDF e CSV): "É necessário validar o captcha". **Fora:** a automação não contorna CAPTCHA. |
| **OData do FNDE `DADOS_ABERTOS_SIOPE`** (usado pelos pacotes `tesouror`/R e `tesouropy`) | `fnde.gov.br/olinda-ide/servico/DADOS_ABERTOS_SIOPE/versao/v1/odata/`; a função `Dados_Gerais_Siope(Ano_Consulta, Num_Peri, Sig_UF)` e a de indicadores | O serviço **existe** (um serviço inexistente dá 404), mas responde **500** (`NullPointerException`) em tudo, inclusive em `$metadata` e `aplicacao`. É a fonte certa, se voltar. |
| Portal de dados abertos do FNDE e dados.gov.br | `fnde.gov.br/dadosabertos/...`; `dados.gov.br/api/publico/...` | O FNDE não expõe a API CKAN; o dados.gov.br exige token. |
| **MSC orçamentária** do SICONFI | `apidatalake.tesouro.gov.br/.../msc_orcamentaria` | Tem a despesa por fonte, função e subfunção até para quem não declara no Anexo 14 (Dueré/TO, 2024: 2.284 linhas). Mas o código de acompanhamento `educacao_saude` (1001 = MDE) vem **vazio**. Calcular o MDE daí seria refazer o Anexo 8 (a receita de impostos, as deduções, os restos a pagar e o Fundeb), e o resultado seria uma **estimativa do EduMaps**, não o declarado. **Decisão:** não agora; fica registrado como possibilidade. |

## O vigia

`tools/siope/vigia_odata.sh` faz uma checagem leve por dia:

- `$metadata`, mais uma consulta com `$top=1` (SP, 2024, 6º bimestre);
- tudo vai para um log em `~/.local/state/edumaps/vigia_siope/`;
- quando o OData responder 200 com dado, avisa pelo `notify.sh` e para;
- depois de 14 dias sem resposta, avisa e encerra.

Para agendar (configuração da máquina, a cargo do developer):

```bash
(crontab -l 2>/dev/null; echo '17 9 * * * /home/itaipu/Code/Data/leaflet/tools/siope/vigia_odata.sh') | crontab -
```

## Se o OData voltar

1. **Medir a cobertura** na mesma amostra de 30 (frente aos 17 do Anexo 14)
   e conferir os valores dos 17 que têm os dois.
2. **Planejar a carga** com a origem marcada (SICONFI × SIOPE), **sem
   sobrescrever** o declarado ao Tesouro. Onde as duas fontes existirem e
   divergirem, mostrar as duas.

## Se não voltar

A #739 é registrada como "não serve, por enquanto", e a lacuna continua dita
na tela ("não declarado"). Um pedido e-SIC ao FNDE (o CSV dos indicadores por
município e o status do OData) fica como próximo passo possível.
