---
titulo: Mural Público da Escola
modulo: gestor
status: planejado
audiencia: [gestor, comunidade, secretaria]
relacionadas: [planos-gestao, documentos-planos, relacoes-institucionais, reunioes-atas, pesquisas, dinheiro-da-escola, visao-da-rede]
---

# Mural Público da Escola

> Módulo: `gestor` · Status: ⚪ planejado (épico #962) · Público: gestor, comunidade, secretaria

## O que é

Uma página pública da escola, sem login, com parte do que a gestão já registra. A escola não escreve nada de novo: publica com um clique e despublica com outro. O que pode ir ao Mural:
- as ações e as metas do plano;
- os documentos (a versão atual);
- as parcerias com entidades com CNPJ;
- as deliberações das reuniões, escritas para publicar;
- o resultado agregado das pesquisas;
- o demonstrativo do PDDE: o recebido, que é dado oficial, e o gasto, autodeclarado.

## Capacidades (planejadas)

- **Publicar com prévia.** O gestor vê a entrada como ela vai aparecer antes de confirmar. Tudo começa não publicado, e despublicar tira a entrada do ar na hora.
- **Página da escola.** A página é indexável e cronológica, com filtro por tipo. Cada entrada tem o selo "dado autodeclarado pela gestão". Por tipo, a página mostra quantos itens a escola tem e quantos publicou.
- **Proteção de dados.** O Mural nunca publica a ata, resposta livre de pesquisa, contato de pessoa ou a relação com família. Pesquisa só com 10 respostas ou mais. O responsável de uma ação aparece pelo cargo.
- **Contestação.** Uma entidade pode contestar a parceria publicada, e o gestor responde.
- **A rede.** A secretaria vê o Mural das escolas, pode suspendê-lo e liga o modo período eleitoral, a seu critério.
- **Histórico.** Fica guardado o que foi ao ar e quando, mesmo que a origem seja apagada.

O Mural é voluntário e não substitui o portal de transparência da prefeitura ou do estado.

## Andamento

- **#953 (a base):** pronta. O sistema guarda o que foi ao ar com a data e com quem publicou ou despublicou. Mostra a prévia antes de publicar e acompanha as mudanças da origem. Quando a origem é apagada, a entrada vira histórico interno. Um filtro barra CPF, e-mail, telefone e os campos que nunca vão a público. O contador e o feed público funcionam pela API.
- **Ainda não visível:** nenhum tipo de conteúdo foi plugado; eles entram a partir da #955. A página pública é a #954.

## Referências

- Spec v1.1: [`docs/analises/mural-publico-spec.md`](../../analises/mural-publico-spec.md)
- Avaliação (rodada MP): [`docs/personas/publicos/avaliacoes/2026-12-17-mural-publico.md`](../../personas/publicos/avaliacoes/2026-12-17-mural-publico.md)
- Literatura: [`docs/analises/mural-publico-literatura.md`](../../analises/mural-publico-literatura.md)
