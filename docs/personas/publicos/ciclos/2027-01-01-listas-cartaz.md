# Ciclo 2027-01-01 (tarde): o cartaz do QR das listas

- **Período:** 2027-01-01 (modo autônomo, merge com o CI verde).
- **História:** PR #1176 (issue #1175).
- **Engenharia:** nota técnica 403.
- **Rodada de personas:** LQ (`avaliacoes/2027-01-01-rodada-lq.md`).
- **Ambiente:** só no Docker local; o LXC volta por volta de 2027-01-06.

## Resumo

- **"Como ponho o QR na parede?"** O cartaz para imprimir, com a escola, a lista, o prazo e o aviso de privacidade.
- **"O QR ainda vale no dia do evento?"** A linha da lista diz o prazo e as vagas.
- **"Por que ninguém consegue se inscrever?"** A tela avisa quando as inscrições por QR estão desligadas na plataforma, antes de a escola divulgar o QR.
- **"Como se usa?"** 32 das 58 funcionalidades têm vídeo.

## P1 — Gestor escolar

**Veredito:** mantido. **Impacto médio.** O QR vai da tela para a parede sem print torto, e ela não divulga um QR que não abre.

## P2 — Secretaria municipal

**Sem impacto.** A rede não vê as listas das escolas, porque são dado pessoal.

## P3 — Rede privada

**Sem impacto.** Não tem conta de escola pública.

## P4 — Academia

**Sem impacto.** Não lê contatos.

## P5 — Órgãos de controle

**Sem impacto.** Idem.

## P6 — Terceiro setor

**Sem impacto direto.** A parceira que mobiliza as famílias com a escola usa o cartaz, com o contexto e o aviso de privacidade, no lugar de um QR solto.
