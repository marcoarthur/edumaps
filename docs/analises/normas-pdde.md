# As normas do PDDE (o acervo, #838, #857)

Épico #837, peça 1. O acervo de onde o painel "O que as normas dizem" (#840) vai tirar os trechos: as resoluções do Conselho Deliberativo do FNDE que regem o PDDE e as ações integradas, com o texto recortado por dispositivo.

## De onde vem o texto

- **Só dos PDFs oficiais do FNDE** (gov.br), um por norma. As páginas trazem a ementa e o link do PDF.
- **O MEC Normas** (`mecnormas.mec.gov.br`) é montado no navegador, sem API documentada e sem a vigência das normas: não serve de fonte do texto.
- **O link e o arquivo:** o link publicado nas páginas do MEC e do FNDE devolve a página HTML do arquivo; o PDF em si fica em `<link>/@@download/file`. O job recusa o que não começa com `%PDF`.
- **O acervo é curado à mão** no manifesto `data_pipeline/normas/pdde.yml` (versão `normas-pdde-v4`). Cada norma tem:
  - a URL oficial (vista como link numa página do MEC ou do FNDE, nunca montada);
  - o que ela altera e revoga;
  - as destinações do PDDE Info que ela rege (padrão sobre o texto da destinação), ou "geral";
  - os exercícios em que vale;
  - o ruído (#857): as linhas exatas da margem do PDF que não são da norma e saem antes do recorte (a 8/2026 traz, na margem, o recorte de um aviso em linhas soltas).
- **A procedência gravada** em cada norma: a URL, o sha256 do PDF, a data da leitura e a versão do manifesto. O PDF fica preservado no bruto da ingestão.

## A situação

Vem do próprio acervo: uma norma é **alterada** quando outra do acervo a altera, e **revogada** quando outra a revoga. A norma revogada **fica** no acervo, marcada: a ação de um exercício antigo segue ligada à norma dele.

## O recorte

O texto do PDF (pdftotext) vira um trecho por dispositivo:
- **O preâmbulo** (a ementa) e cada **artigo**, com o caput.
- **Cada parágrafo, inciso e alínea**, com o contexto na frente: o caput do artigo; e, quando o inciso é de um parágrafo, o parágrafo. Assim "Art. 4º, § 2º, II" leva "É vedada a aplicação dos recursos … em: … II - gastos com pessoal", e não se confunde com o inciso II do caput, que é uma permissão.
- **Cada anexo** é um trecho só, a não ser que seja numerado (ex.: o rol da 6/2023). Nesse caso, há um trecho por item folha, com o título do anexo e os itens pais na frente: "Anexo, 2.1" leva "ROL TAXATIVO DAS PROIBIÇÕES". O anexo inteiro num trecho só respondia a qualquer pergunta e não se citava.
- **A vedação** fica marcada em cada trecho (#839): o texto dele, ou o do dispositivo pai, fala em "vedada" ou "proibições". O inciso "II - gastos com pessoal" é vedação porque o § 2º diz "É vedada a aplicação … em:". O rol de itens permitidos não é vedação, mesmo com o título do anexo falando dos dois. O nome do anexo entre aspas ("Fica aprovado o Anexo contendo o 'Rol … das Proibições'") não conta. São 17 trechos no acervo.
- **A base** (#840, método `diretrizes-v2`) fica marcada nos trechos que autorizam um tipo de despesa. A lista é curada no manifesto (`base:`, por norma) e vale para o dispositivo e os de dentro dele ("Art. 4º" marca os incisos e o § 1º), fora as vedações. Um rótulo da lista sem trecho na norma recusa a carga dela. São 31 trechos no acervo: 8 da 15/2021, 8 da 6/2023, 4 da 24/2025, 3 da 16/2024, 2 da 17/2024 e 6 da 8/2026.
- **A consequência** (#868) fica marcada nos trechos que dizem o que acontece quando a prestação de contas falta ou tem pendência: a notificação, a suspensão do repasse, a devolução, a inadimplência. A lista é curada no manifesto (`consequencia:`), com a mesma regra de rótulo da base. Estão marcados a 15/2021 (Arts. 35, 39 e 41), a 7/2024 (Art. 11), a 11/2024 (Art. 1º, § 4º) e a 24/2025 (Art. 6º). O assessor do gestor cita esses trechos nos apontes de pendência e de prazo.
- **Reaplicar as marcas sem ler o PDF:** `--arg marcas=1` refaz a base e a consequência a partir do manifesto, sobre os trechos já carregados. Um rótulo sem trecho desfaz tudo (é uma transação).
- **Ficam de fora** o cabeçalho e o rodapé do DOU, o título repetido em cada página da impressão, a data e a hora da impressão, e os números de página.
- **A página do DOU com outros atos** é cortada do título da norma até o título do ato seguinte.

**A conferência:** os artigos têm de sair em ordem (1º, 2º, 3º…, o "3º-A" depois do 3º) e sem buraco. A norma que falha **é recusada** e sai do acervo; a carga diz por quê. É o caso do PDF da página de jornal do DOU (impresso em colunas), que sai do pdftotext com o texto embaralhado.

## O que está no acervo (2026-12-11)

| Norma | O que é | Trechos | Situação |
|---|---|---|---|
| Res. CD/FNDE nº 15/2021 | A norma geral do PDDE e das ações integradas | 368 (50 artigos) | alterada pelas 6/2022, 5/2023, 3/2024 e 11/2024 |
| nº 6/2022 | O Anexo I da 15/2021 (os valores de referência do PDDE Básico) | 4 | alterada pela 5/2023 |
| nº 5/2023 | O reajuste do valor fixo e as ações de segurança | 5 | vigente |
| nº 6/2023 | A proteção do ambiente escolar (geral) | 27 (o rol do anexo por item) | vigente |
| nº 3/2024 | O valor fixo das escolas indígenas, quilombolas e do campo | 3 | vigente |
| nº 7/2024 | O BB Gestão Ágil na comprovação (geral) | 70 | vigente |
| nº 11/2024 | O repasse às escolas com pendência, após representação ao MPF | 4 | vigente |
| nº 16/2024 | O Escola e Comunidade (Proec): oficinas, palestras e visitas do Projeto de Formação (#857) | 95 (19 artigos) | vigente |
| nº 17/2024 | O PDDE Equidade de 2024 e 2025 (SRM, Diversidades, Água e Campo), com os gastos elegíveis no Anexo III (#857) | 72 (17 artigos) | revogada pela 8/2026 |
| nº 24/2025 | O Toda Matemática | 67 (18 artigos) | vigente |
| nº 8/2026 | O PDDE Equidade a partir de 2026 (o eixo "Água, Campo e Agroecologia" com painéis solares e insumos de agroecologia) (#857) | 90 (19 artigos) | vigente |

**Recusada:** a nº 22/2023 (Criança Alfabetizada, o Cantinho da Leitura). O PDF oficial é a página de jornal do DOU, em colunas, com outros atos; o texto sai embaralhado. Precisa de outra versão do texto.

## O embedding (#839)

- **O modelo:** cada trecho tem o vetor do `bge-m3` (1024 dimensões) e o nome do modelo ao lado. O vetor de um modelo não se compara com o de outro.
- **O provedor:** o Ollama local, se responde e tem o modelo; senão, um remoto compatível com a API de embeddings da OpenAI (`EDUMAPS_EMBED_REMOTE_*`). Detalhes em `docs/admin/llm-provedor.md`.
- **O job:** o `NormasPddeEmbed` roda depois do `NormasPdde`. São 805 trechos; os 257 da #857 levaram 13 s com o Ollama local.
- **A carga guarda o vetor** do trecho cujo texto não mudou: só o trecho novo ou mudado volta sem vetor.

## A cobertura

Das 39 destinações do PDDE Info de 2025, **26 têm norma ligada** (eram 6 até a #857): o PDDE Básico e as variantes dele (15/2021 e as que a alteram), o Escola e Comunidade (16/2024) e as destinações do PDDE Equidade (17/2024; inclusive as do antigo PDDE Estrutura, que a 17/2024 põe sob o Equidade desde 31/12/2024). Sem norma própria, entre as maiores:
- **a Educação Conectada** (103.979 escolas): **não tem resolução do FNDE**. O critério de repasse sai em portaria anual da SEB/MEC (a de 2024 é a nº 22/2024) e a execução segue a regra geral, a 15/2021;
- **o Cantinho da Leitura** (17.540): a 22/2023 está no manifesto, mas o PDF oficial sai embaralhado e é recusado (acima);
- **o Escola das Adolescências** (13.435 em 2024; 7.904 em 2025) e o Ensino Médio Noturno Mais: sem link oficial localizado.

Faltam também, sem link oficial localizado em 2026-12-11: a 5/2025, que altera a 16/2024 para o ciclo 2025 do Escola e Comunidade, e a atualização de 2025 do PDDE Equidade. A tela diz "não há norma carregada para esta destinação" em vez de buscar em outra; a regra geral (15/2021) vale para todas.

## Limites

- **A alteração não é aplicada ao texto.** A 15/2021 fica com o texto original, e as que a alteram ficam como normas próprias, ligadas pela situação. O texto consolidado não existe nos PDFs.
- **A alteração citada entre aspas** (ex.: a 11/2024 reescreve o art. 38 da 15/2021) fica dentro do artigo que a faz. O "§ 4º" citado vira um parágrafo dele.
- **O exercício da 24/2025** (Toda Matemática) começa em 2026, pela adesão de dezembro de 2025 a março de 2026; a destinação ainda não aparece no PDDE Info.
