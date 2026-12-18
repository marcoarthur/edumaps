# Nota técnica 364: os textos da imagem no Mural (#986)

Ciclo de 2026-12-18, depois da nota 363. Fecha os três últimos achados da rodada PE ([`avaliacoes/2026-12-17-mural-personalizacao-entregue.md`](../../personas/publicos/avaliacoes/2026-12-17-mural-personalizacao-entregue.md)): PE-04, PE-05 e PE-06. O PR foi mergeado com o OK do developer, depois de ele assistir ao vídeo.

| PR | Issue | O quê |
|---|---|---|
| #991 | #986 | As autoridades recusadas no texto da imagem, o selo e a data na galeria, a legenda sem repetição |

## O que foi construído

- **As autoridades (PE-04).** `EduMaps::Model::Mural::Identidade->autoridade` e a verificação no `_alt_erro`, a mesma do envio da capa, do envio da galeria e da edição. Os cargos recusados:
  - prefeito e vice-prefeito;
  - "secretário de" e "secretária municipal de";
  - vereador, deputado, governador e senador;
  - presidente da Câmara.

  Valem nos dois gêneros, no plural e sem acento. A mensagem diz a regra (CF art. 37, § 1º) e o que fazer: descrever o lugar ou a obra.
- **O selo e a data (PE-05).** A seção "A escola em imagens" leva o selo de autodeclarado, como cada publicação. A data vira "foto de 20/09/2025, informada pela escola".
- **A legenda (PE-06).** A parte da legenda que repete o texto alternativo fica com `aria-hidden="true"`; a data segue para o leitor de tela.

## Decisões de design

- **"Secretaria", sem acento, é o órgão.** "Secretaria Municipal de Educação" precisa passar, e "secretária", sem acento, escreve-se igual. A recusa no feminino exige o acento; no masculino ("secretário" ou "secretario") vale sem ele. O falso negativo ("secretaria de educação" querendo dizer a pessoa) é o custo de não barrar o órgão.
- **Cargo, não nome.** O filtro não procura nomes próprios: "a presidente do grêmio" e "a reforma paga pela prefeitura" passam. A declaração no envio e o pedido de retirada seguem cobrindo o resto.
- **No servidor, não só na tela.** A regra mora no modelo e vale para qualquer cliente; a tela só muda o rótulo ("sem nomes nem autoridades") e mostra o erro do servidor.

## Números

- **Backend:** 305 arquivos e 3.048 testes. O novo é `t/02-models/mural_autoridade.t` (25 testes); `mural_galeria.t` ganha a recusa no envio e na edição, o selo, a data e o `aria-hidden`.
- **Vitest:** os 74 arquivos de `features/gestor`; o CI rodou os 230.
- **Vídeo `mural-galeria`:** regravado, com a recusa, o selo e a data (99 s, 21 falas, sem sobreposição).
- **LXC:** o backend e o frontend; sem migração.

## Pendências

- As áreas do Mapa das OSCs (OS-01) dependem da consulta ao Ipea, a cargo do developer.
- A rodada PE fica sem achado aberto.
