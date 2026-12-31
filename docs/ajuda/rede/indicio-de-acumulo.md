---
titulo: "O indício de acúmulo na folha da rede"
publico: [rede]
modulo: gestor
nivel: intermediario
status: ativo
relacionadas: [conferencia-do-censo]
funcionalidade: ../../funcionalidades/busca/pessoas.md
ultima_revisao: 2026-12-30
---

# O indício de acúmulo na folha da rede

> **Para quem:** técnica da secretaria que confere a folha declarada ao SIOPE
> **Tempo de leitura:** ~4 min

## Em 30 segundos

A página lista quem da folha da rede municipal, como o município a declarou
ao SIOPE, tem a **carga horária somada acima de 60 horas** por semana ou
aparece também **na folha de outro município**, no mesmo mês. Serve para
conferir antes do próximo envio ao SIOPE e antes do tribunal de contas. É
**indício, não irregularidade**. Só a conta da própria rede vê os nomes; em
público, a comparação das redes da UF mostra apenas as contagens.

## Passo a passo

1. **Onde ir:** no painel da rede, **O indício de acúmulo na folha**.
2. **O que ver:** no alto, quantos profissionais da folha têm indício, e por
   quê (carga acima de 60 h, na folha de outro município). Embaixo, **As
   pessoas, para conferir**: o nome, a carga na rede, a carga somada, onde a
   pessoa está (as escolas da rede, o total da Secretaria, os outros
   municípios) e o motivo.
3. **O que fazer:** conferir cada nome com o RH da rede. **Baixar a lista
   (CSV)**, abaixo da tabela, leva a lista ao RH numa planilha, com as mesmas
   colunas da tela, o mês e o aviso. Se a carga ou a escola estiverem erradas
   na folha, corrigir no próximo envio ao SIOPE.
4. **Como saber que deu certo:** depois da carga nova da folha, a pessoa sai
   da lista.

## Entendendo os números

- **A pessoa é o CPF mascarado mais o nome**, como no resto da folha.
- **Cada pessoa conta uma vez por escola, função e carga.** O SIOPE repete a
  mesma pessoa na mesma escola, uma linha por fonte de recurso (Fundeb 70%,
  outras fontes). Somar as linhas dobraria a carga de quase todo mundo: em
  Mato Grosso, em dezembro de 2025, a soma pelas linhas daria 5.695 pessoas
  acima de 60 h; contando cada pessoa uma vez, são 123.
- **A carga somada** junta todos os municípios da base no mesmo mês. A carga
  na rede é só a desta rede.
- **O mês** é o mais recente do ano com a maior parte da folha em escola, fora
  janeiro (nas férias, os temporários ainda não foram contratados). Um mês que
  chegou só no total da Secretaria está parcial e fica de fora. É o mesmo mês
  da equipe das escolas.
- **Na folha de outro município:** a mesma pessoa (o CPF mascarado mais o
  nome) na folha de outra prefeitura no mesmo mês.

## Limitações conhecidas

- **É indício, não irregularidade.** Duas pessoas diferentes podem ter o
  mesmo nome e os mesmos dígitos visíveis do CPF. A Constituição permite dois
  cargos de professor, ou um de professor e outro técnico ou científico, com
  horários compatíveis (art. 37, XVI).
- A carga é a que o município declarou; carga errada na folha vira indício
  falso.
- Só entram a folha da rede municipal declarada ao SIOPE e os municípios com
  a folha carregada no EduMaps. A rede estadual não declara a folha ao SIOPE
  municipal.

## Privacidade

- Os nomes vêm da folha que o município publica no SIOPE por obrigação de
  transparência. Aqui, só a conta da própria rede os vê; a página pública
  mostra apenas as contagens de cada rede.
- O CPF não é mostrado.
- Use a lista para conferir a folha, não para expor pessoas. O CSV traz só o
  que a tela mostra (sem CPF nem contato); guarde-o como guarda a folha.

## Perguntas frequentes

- **Por que uma pessoa com 40 horas aparece?** Porque está também na folha de
  outro município no mesmo mês.
- **Por que a página pública não mostra os nomes?** Uma busca de nomes em
  todas as folhas viraria um índice de pessoas. A decisão é que os nomes
  ficam com a própria rede.

## Veja também

- [As escolas com mudança forte no Censo](conferencia-do-censo.md)
- Ficha da funcionalidade: [A equipe da escola e da rede](../../funcionalidades/busca/pessoas.md)
