# Nota técnica 396: o mercado da escola sem coordenada no Censo (#1088)

Ciclo de 2026-12-28, depois da nota 395. Achado MV-02 (atrapalha; P3) da
rodada MV. PR #1089, mergeado com o OK do developer, depois da validação
visual e do CI verde. O LXC está fora desde 25/12: validado só no Docker
local.

## O que foi construído

- **O mercado da escola sem coordenada deixa de ser um beco.** A resposta `sem_coordenada` traz o município (código e nome); a tela explica o caso (cerca de uma em cada três privadas) e leva a `/mercado?ibge=…&inep=…`, com o botão "Marcar no mapa onde a escola fica".
- **O mercado do ponto aceita a escola** (`inep`, opcional). `Mercado->em_volta_ponto` passa a escola ao `_leitura` como `excluir` e `cnpj`: ela sai dos concorrentes, as unidades da mesma mantenedora ficam à parte e a resposta traz `escola` (com `tem_coordenada` e `mesmo_municipio`, sem o CNPJ).
- **A contagem das privadas sem coordenada exclui a escola do centro.** A demo achou: a frase contava a própria escola cujo lugar acabara de ser marcado.
- **A tela do ponto** mostra a instrução, avisa quando o ponto cai em outro município que o do Censo e mantém o `inep` no endereço.
- **Demo** `mercado-escola-sem-coordenada` (40 s), com o município fictício Serra do Sol (UF "ZZ"): malha, 16 setores e 5 escolas no seed (o banco de fixtures não tem setores do Censo 2022).

## Decisões de design

- **O ponto fica no endereço, não no banco.** Gravar o lugar marcado exigiria dizer de quem é a correção, revisá-la e decidir se outras telas a usam; o Censo é a fonte. O link guarda o ponto, o que basta para o mantenedor voltar e compartilhar.
- **A mesma leitura do mercado da escola**, não uma tela nova: o mercado do ponto já respondia tudo, faltava saber de qual escola se tratava (para tirá-la dos concorrentes e separar as irmãs).
- **O aviso de outro município, não um bloqueio:** a escola pode ficar na divisa, e o clique pode errar a cidade.

## O que a rodada mediu

13.699 das 42.454 privadas em funcionamento (32%) não têm coordenada no Censo 2025, com 2,04 milhões de matrículas, em 1.775 municípios; o catálogo de escolas na base também não tem o ponto delas.

## Pendências

- **#1087 (MV-01)**, as escolas sem coordenada na conta das crianças longe da etapa.
- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086 e #1089; sem `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`.
- FV-02 (decisão do developer).
