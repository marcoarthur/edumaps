# Nota técnica 357: as associações quando falta escola perto, a visão da rede e o levantamento do entorno (#939, #936, #937, #938, #943, #945)

Ciclo de 2026-12-16 (iii), depois da nota 356. A rodada OF ([`avaliacoes/2026-12-16-oficina-associacoes.md`](../../personas/publicos/avaliacoes/2026-12-16-oficina-associacoes.md)), feita no modo autônomo, mediu o aponte da oficina nas 29.750 escolas com o PDDE Escola e Comunidade:
- 66% têm 3 associações ou mais a até 3 km;
- 10.148 têm menos de 3; 7.749 não têm nenhuma, 5.742 delas rurais;
- 2.104 não têm a coordenada da escola;
- nenhuma tinha o entorno do OSM levantado.

Nasceram 4 issues de produto e 2 achados de engenharia. O developer mergeou as 5 PRs em 16/12.

| PR | Issue | O quê |
|---|---|---|
| #940 | #939, #936 | `assessor-v11`: a escola sem ponto e a escola com menos de 3 associações perto |
| #942 | #938 | "Levantar agora" no cartão da oficina |
| #941 | #937 | O Escola e Comunidade na visão da rede |
| #944 | #943 | O Censo dos testes no passado, com um gate |
| #946 | #945 | Os nomes do OSM sem dupla codificação, e a change que conserta os gravados |

## O que foi construído

- **`assessor-v11` (#940).** O perfil passa a devolver as associações como um objeto: as de perto (até 30, a até 3 km), o total, o total do município e a edição da base.
  - **Sem a coordenada da escola**, a distância não se mede: a frase diz isso, e o cartão mostra até 30 associações do município, pelo nome.
  - **Com 1 ou 2 perto**, a frase cita a norma: com menos de 3 orçamentos, a UEx registra a justificativa (Res. CD/FNDE 15/2021, Art. 23, § 6º). O cartão mostra à parte as 5 mais perto entre 3 e 20 km e quantas há no município.
  - **Com nenhuma**, a frase diz isso, e o cartão mostra as mais longe do mesmo jeito.
  - A consulta caiu de 688 ms para 9 ms por escola: o `ST_DWithin` sobre `geography` não usa o GiST, e a caixa `geom && ST_Expand(...)` antes dele resolve.
- **"Levantar agora" (#942).** Sem o entorno levantado, o cartão da oficina pede o levantamento ali mesmo, pela mesma API e com o mesmo cache do painel "Equipamentos no entorno" (1 km, perfil de equipamentos públicos). Acompanha o job e mostra os 5 equipamentos de visita mais perto. Depois avisa o painel, que recarrega. Sem login de gestor, diz para entrar.
- **A visão da rede (#941).** A secretaria vê as escolas da rede que receberam o Escola e Comunidade no ano corrente ou no anterior:
  - o valor e o ano;
  - quantas associações há a até 3 km de cada uma;
  - as que têm menos de 3 e as sem coordenada, com um filtro "só as com menos de 3".
  
  Goiânia: 41 escolas, nenhuma com menos de 3 (0,04 s). Salvador: 132 escolas, 1 com menos de 3 (0,13 s).
- **O Censo dos testes no passado (#944).** Cinco arquivos gravavam o Censo em 2093 a 2097. Isso vira o `max(nu_ano_censo)` global do ranking e do cluster, e quebra outros testes com `-j4`. Os anos passaram para 2003 a 2007. O `inep_teste_unico.t` acusa um INSERT em `censo_escolas` com ano literal maior que o atual, e a regra está no AGENTS.md.
- **Os nomes do OSM (#946).**
  - O `_store_features` gravava com `encode_json`, que entrega bytes ao DBD::Pg (`pg_enable_utf8`), e o texto saía duas vezes codificado ("PraÃ§a"). Passou a `to_json`.
  - A change `osm_feature_nomes_utf8` conserta, linha a linha, o que ainda se converte, e o verify falha se sobrar alguma. Na base local, 12 linhas foram consertadas.
  - O `raw_results` não muda, porque a leitura dele depende da camada a mais.

## Decisões de implementação (modo autônomo)

- **O "longe" só aparece com menos de 3 perto** e fica separado da lista de perto, para não parecer que a escola tem três orçamentos à mão.
- **A escola sem ponto vê o município pelo nome, não pela distância:** inventar um centro (o do município) daria distâncias falsas.
- **O levantamento no cartão reusa o job e o cache do painel,** em vez de um caminho novo, e o evento de fim traz a fonte, para o painel não recarregar duas vezes.
- **A visão da rede conta, não lista:** a secretaria vê quantas associações há perto de cada escola, não quais, porque a parceria escolhida é decisão da escola e do conselho.

## Validação

- **Suíte do backend:** 287 arquivos, 2.794 testes, PASS, com as cinco juntas antes do último merge.
- **Vitest:** gestor 674 testes, PASS, depois do rebase da #942; rede 66 testes, PASS.
- **CI:** verde em todas as PRs e no `main`.
- **Escolas reais:**

  | Escola | Situação | Resultado |
  |---|---|---|
  | 11009543 | sem ponto | 21 associações no município |
  | 11004240 | sem associação perto | 5 mais longe; 30 no município |
  | 52091627 | Goiânia | 46 associações perto |

  As três consultas levaram menos de 0,1 s.

## Armadilhas

- **`ST_DWithin(geom::geography, ...)` não usa o índice GiST da geometria.** Pôr `geom && ST_Expand(ponto, graus)` antes: 0,04 grau para 3 km e 0,25 para 20 km.
- **Nos binds do DBI, o `WITH` vem antes do corpo**, e a ordem dos placeholders segue o texto.
- **O handler do `eventBus.on` recebe `(payload, event)`:** a fonte vem no segundo argumento.
- **O `git stash` também guarda o arquivo de teste novo:** para provar que um gate acusa o `main`, restaurar só os arquivos antigos.

## Limitações

- **O clique real em "Levantar agora" depende do Overpass** e do login de gestor, e ainda não foi visto na tela. Os testes simulam a API.
- **A coordenada da escola** continua faltando em 2.104 escolas, que é o dado do Censo.
- **Ficaram só registrados:** o OF-06 (as entidades de nome religioso, 4,6% das mostradas, seguem na lista, com o aviso) e o OF-07 (o PDDE Diversidades). A pauta pública "quantas associações há perto das escolas" continua sem tela.

## Pendências

- **LXC (depois de 18/12):**
  - `deploy_db_dev` com `assessor_oficina_proec`, `associacoes_entorno` e `osm_feature_nomes_utf8`;
  - o backend, os minions e o frontend;
  - as cargas `INEPIdeb` e `ReceitaAssociacoes`.
- **O developer acrescenta ao Zotero** os itens lidos da literatura.
