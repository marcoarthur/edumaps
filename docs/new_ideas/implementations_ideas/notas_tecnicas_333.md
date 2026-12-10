# Nota técnica 333: as divisões do IBGE no mapa da rede e o IDEB contra o esperado pelo INSE (#827, #825)

Ciclo de 2026-12-10, depois do ciclo da nota 332. Fecha o backlog da primeira avaliação da persona especialista em análise geoespacial: a GE-03 (#827) e a parte 2 da GE-01 (#825). As decisões de desenho foram do developer, e cada merge teve o OK dele.

## O ponto de partida

- No contexto do IDEB, o mapa do território mostrava as escolas sobre os setores censitários. Nas capitais são milhares de setores, e a concentração das escolas de IDEB baixo não se lia.
- O IDEB da rede no mapa da UF punha no fundo as redes mais pobres. A pergunta "a rede está abaixo do que o perfil dos alunos sugere?" não tinha resposta.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #827 (GE-03) | #835 | **As divisões do IBGE no mapa da rede.**<br>A change `clean_setor_divisao`: o distrito, o subdistrito e o bairro de cada setor (do GPKG dos setores de 2022) e a MV `analytics.mv_divisao_municipio`, com o contorno de cada área.<br>O loader `SetoresCenso2022 so=divisao`, que lê só os atributos.<br>No território: o seletor de nível (o padrão é o que tem mais áreas com cor), a área colorida pela parte das escolas no 1º quintil do IDEB da rede, com um mínimo de 8 escolas com IDEB, a tabela das áreas e o CSV. Os pontos passam a ser os quintis do IDEB da rede. |
| #825 (GE-01), parte 2 | #836 | **O IDEB contra o esperado pelo INSE** (`ideb-inse-uf-v1`, `mapa-uf-v3`).<br>Por UF, etapa e rede, a reta de mínimos quadrados do IDEB médio das redes contra o INSE médio das mesmas escolas. O resíduo, em pontos do IDEB, em escala divergente: −0,6, −0,2, +0,2 e +0,6.<br>Na tela: o n e o R², e a frase de que o resíduo não é efeito da gestão. No cartão: o IDEB, o INSE e o esperado. O CSV leva os termos da conta. Cartão próprio em `/fontes`. |

## Decisões

- **O nível, não o distrito.** Só São Paulo tem distritos de verdade (96). O Rio tem 1 distrito, 33 subdistritos e 162 bairros; Porto Alegre, só bairros. Um nível fixo deixaria a maioria das capitais com uma área só. O seletor mostra os níveis com 2 áreas ou mais; o subdistrito, só quando há mais subdistritos que distritos.
- **A área colorida pela parte, com mínimo de 8 escolas.** Área com poucas escolas teria 0% ou 100% por acaso. Abaixo do mínimo, a área fica sem cor e a tabela diz quantas escolas tem.
- **A reta entre as redes, sem peso.** A pergunta é sobre a rede: um peso pelo n de escolas faria a capital decidir a reta. O IDEB e o INSE são das mesmas escolas, para o resíduo não vir de escolas diferentes nos dois lados.
- **Os mínimos da reta:** a rede com 3 escolas com IDEB e INSE; a reta com 10 redes. Abaixo disso, a tela avisa e não colore.
- **Quebras fixas em pontos do IDEB, não quintis.** O resíduo tem um zero com sentido (o esperado), como as variações; as quebras o preservam.
- **Feito por último, nasce para as duas redes.** O mesmo método vale na estadual, com o ensino médio.

## Resultados (base local, IDEB 2023)

| Peça | Número |
|---|---|
| Divisões, país | 25.697 áreas, 29 MB na MV, o refresh em cerca de 2 min |
| São Paulo, municipal, anos iniciais, distritos | Cidade Tiradentes: 17 de 19 escolas no 1º quintil; Vila Jacuí: 1 de 8 |
| Rio, municipal, subdistritos | Maré: 13 de 14 |
| São Paulo, estadual, ensino médio | Grajaú: 24 de 25 |
| IDEB contra o INSE, SP, municipal, anos iniciais | 334 redes, R² 0,18; Campinas −0,85 (39 escolas); Penápolis +1,08 |
| IDEB contra o INSE, SP, estadual, ensino médio | 213 redes, R² 0,12; Itaquaquecetuba −0,38 |
| IDEB contra o INSE, MG, municipal, anos iniciais | 302 redes, R² 0,37; Juiz de Fora −1,17 |

**Main ao fim do ciclo:** backend com 256 arquivos e 2.405 testes; vitest com 208 arquivos e 1.835 testes. As imagens Docker locais foram conferidas (md5 e bundle).

## Achados registrados, não apurados

- **O INSE explica pouco das diferenças entre as redes:** 18% em SP, 37% em MG. O resíduo é a maior parte e mistura a gestão com a cobertura do SAEB, a composição da rede e a oferta. Por isso a tela não o apresenta como ranking de gestão.
- **Muitas redes ficam de fora:** em SP, nos anos iniciais, 311 dos 645 municípios não têm 3 escolas com IDEB e INSE.
- **Campinas, grande e abaixo do esperado** (−0,85 com 39 escolas), não é efeito de rede pequena. Vale uma olhada no contexto do IDEB da rede antes de qualquer leitura.

## O que deu errado e foi corrigido

- **A carga no host** quis gravar o bruto em `/srv/edumaps/raw`. `EDUMAPS_RAW_DIR` no scratchpad, com um symlink do GPKG, fez o `preservar_raw` reaproveitar o arquivo.
- **A MV criada sem dados** dava 500 nos testes da API. Passou a ser criada com dados; o banco de CI foi revertido com `--to` e reimplantado.
- **No navegador:** os pontos escondiam as áreas (ficaram menores no modo de áreas), e o aviso do recorte aparecia no modo de áreas (agora só nos setores).
- **O valor esperado da inclinação no teste da reta** foi calculado à mão errado. Conferido fora, em Python (b 0,9394, a 1,2758, R² 0,594), e fixado.

## Pendências

- O deploy no LXC: os itens do roteiro `docs/admin/deploy-lxc-2026-11-16.md` (a change `clean_setor_divisao` com a carga `so=divisao`, e backend e frontend).
- O backlog geoespacial (GE-01 a GE-03) está entregue. Uma próxima passada da persona especialista pode avaliar o que mudou.
