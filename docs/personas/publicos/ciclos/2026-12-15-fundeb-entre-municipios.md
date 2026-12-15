# Ciclo 2026-12-15 (v): o Fundeb com versão, precisão e entre municípios

- **Período:** 2026-12-15.
- **Histórias:** #905, #906 e #907 (PR #908).
- **Engenharia:** nota técnica 350.
- **Rodada de personas:** a rodada FU ([`avaliacoes/2026-12-15-fundeb-na-pauta.md`](../avaliacoes/2026-12-15-fundeb-na-pauta.md)).

## Resumo

Sem a receita oficial, o número do Fundeb passa a dizer o que é: "a base dos 70% que o município declarou", com a precisão medida contra a receita onde há as duas fontes. Com complementação da União, a base deixa de fora, em mediana, cerca de 63% dela. O método tem versão (`minimos-v4`). A comparação das redes municipais ganha a tabela do Fundeb de todas as redes da UF, ordenada pela complementação por matrícula. O CSV público e a base de análise trazem as mesmas colunas.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Sem impacto:** não lê o Fundeb do município.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto baixo:** o documento do conselho não chama mais a base declarada de Fundeb inteiro.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria, em piloto (mantido). **Sem impacto:** não recebe Fundeb.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido), com a condição do FU-02 **atendida**. **Impacto alto:** o número tem versão e precisão, e a base de análise traz o Fundeb com a origem.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido). **Impacto médio:** o conselheiro lê o que o número é e quanto ele pode errar.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:** a pauta "quem depende mais da União" sai de uma tabela da UF, com o CSV.
