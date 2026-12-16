# Avaliação: as OSCs do entorno como parceiras da escola (proposta, 2026-12-16)

Rodada sobre uma **proposta de feature nova**, trazida pelo developer: o "Módulo de Parcerias com OSCs". A ideia é integrar o Mapa das Organizações da Sociedade Civil (Ipea) para que a gestora ache, perto da escola, OSCs que possam fazer atividades complementares (o exemplo é a capoeira, com a Lei estadual de Goiás nº 23.937/2025), ver a base legal e exportar a lista. **O foco é a P1.**

A pergunta da rodada: **a proposta responde uma pergunta da diretora, com dado que se pode usar e pelo caminho que a lei dá à escola?** E, pela decisão de 2026-12-10 (o escopo antes dos pilotos), **ela serve aos públicos P1 a P6 e tem embasamento na literatura, lido antes?**

- **Avaliaram:**
  - P1, a diretora (o foco);
  - P2, a secretaria, que é quem assina a parceria fora do PDDE e indica o articulador do Proec;
  - P5, o conselho, pelo uso do dinheiro do PDDE sem favorecimento;
  - P6, o terceiro setor, que aqui é o outro lado (a OSC que seria achada).
- **Não se aplica:**
  - P3: a rede privada contrata direto, sem PDDE nem MROSC; reavaliar se pedir;
  - P4: não é dado de pesquisa dela (e a licença do Mapa limita a redistribuição, ver OS-01).
- **Material:**
  - a proposta (seções 1 a 11);
  - o que a base já tem: o Censo Escolar (`tp_atividade_complementar`), os repasses do PDDE por escola (`clean.pdde_fnde_repasse`), as UEx (`clean.pdde_uex`), o acervo de normas do PDDE (`clean.norma_trecho`), os equipamentos do entorno (OSM) e o assessor do gestor;
  - a verificação das fontes, feita na web (leis, Mapa das OSCs, MROSC, programas), com as URLs abaixo.
- ⚠️ É uma simulação: não substitui usuários reais. A rodada não baixou nenhuma base.

## O que já está na base e muda a proposta

**1. O dinheiro para a oficina já chega à escola, pelo PDDE.** O caminho que a proposta não vê é o PDDE, não o MROSC:

| Ação do PDDE (2025) | Escolas municipais | Mediana por escola | O que a norma diz |
|---|---|---|---|
| Escola e Comunidade | 17.889 | R$ 2.500 | Res. CD/FNDE 16/2024, Art. 2º: "fomentar a parceria entre a escola, a família e a comunidade, na perspectiva da educação integral"; Art. 13: o recurso paga "oficinas, palestras, visitas guiadas ou outras iniciativas previstas no Projeto de Formação" |
| Diversidades – Relações Étnico-Raciais | 13.557 | R$ 3.700 | Res. CD/FNDE 17/2024 (Anexo III, os gastos elegíveis); a capoeira é tema da cultura afro-brasileira |

As duas normas já estão no acervo de normas do produto e no assessor (avaliação `assessor-normas-avaliacao-v1`, P03 e P05). Quem gasta é a UEx, com a **pesquisa de preços** da Res. CD/FNDE 15/2021: isonomia e impessoalidade, "sem qualquer espécie de favorecimento" (Art. 20), preferência pelo "mercado local" (Art. 21) e propostas formais com CNPJ ou CPF, endereço e telefone (Art. 22, § 2º, II).

**2. Quem oferece atividade complementar.** No Censo 2025, 26.370 escolas municipais oferecem atividade complementar (`tp_atividade_complementar` 1 ou 2), de 107.372 com a informação. Em Goiânia, o exemplo da proposta: 309 escolas municipais em funcionamento, 57 com atividade complementar, 41 com o Escola e Comunidade de 2025 e nenhuma com o Diversidades – Relações Étnico-Raciais.

**3. As UEx são OSCs.** O Mapa das OSCs classifica APMs e caixas escolares como OSCs (subárea "Associações de pais, professores, alunos e afins"). Sem filtro, a própria escola, e as vizinhas, apareceriam como "parceiras". A base já tem os CNPJs de 118.784 UEx (`pdde_fnde_repasse.cnpj_uex`) para tirá-las.

## A verificação das fontes da proposta

| Afirmação da proposta | O que se verificou | Fonte |
|---|---|---|
| Lei GO 23.937/2025, art. 3º, VII | **Confere, palavra por palavra.** A lei é de 11/12/2025 e institui a Política Estadual de Salvaguarda e Incentivo à Capoeira. Mas: são diretrizes de "estimular", sem programa nem repasse (Art. 4º, dotações próprias); depende de regulamentação (Art. 5º), que não foi achada; a comunidade da capoeira "deverá ser consultada" (Art. 2º, IV) | DOE/GO nº 24.680, suplemento, de 11/12/2025 |
| PL 4193/2023 "autoriza parcerias" | **Não autoriza nada: é projeto.** Está na Câmara, apensado ao PL 3047/2015, com relator designado em 15/04/2026; não foi aprovado | `dadosabertos.camara.leg.br/api/v2/proposicoes/2383541` |
| Base federal da capoeira na escola | **A proposta não cita a principal.** Estatuto da Igualdade Racial (Lei 12.288/2010), Art. 22, § 2º: "É facultado o ensino da capoeira nas instituições públicas e privadas pelos capoeiristas e mestres tradicionais, pública e formalmente reconhecidos" | planalto.gov.br, Lei 12.288/2010 |
| A escola "propõe parceria" com a OSC | **A escola não celebra parceria pelo MROSC.** Quem celebra é o Município (Lei 13.019/2014, Art. 2º, II e V), com chamamento público como regra (Art. 24). O acordo de cooperação sem repasse dispensa o chamamento (Art. 29), mas também é do Município. A UEx é entidade privada, não "administração pública". E o MROSC **não se aplica** ao PDDE (Art. 3º, VII, que exclui o art. 22 da Lei 11.947/2009) | planalto.gov.br, Lei 13.019/2014 |
| Mapa das OSCs: "mais de 897 mil OSCs ativas" | **O número não tem fonte.** O Ipea publica 879.326 ativas até 2023; o relatório de 2025, 891.222 (2023) e 917.647 (2024); a metodologia, cerca de 972 mil registros em set/2025, dos quais 644 mil ativos. O total inclui inaptas, mais de 280 mil religiosas e cerca de 15% de filiais | mapaosc.ipea.gov.br (posts 186 e 114, metodologia; relatório estatístico 2025) |
| API pública com paginação, licença a verificar | **A API existe (Swagger), mas sem paginação documentada; o caminho real é `/api/api/...`.** As bases saem em CSV (~336 MB, coleta de agosto de 2026) com dicionário. **A licença não é aberta: os termos de uso proíbem a reprodução e a distribuição "para fins comerciais"** | mapaosc.ipea.gov.br/api/docs, /base-dados, /termosuso |
| Área de atuação "tags FASFIL", com "capoeira" | **Não há área "capoeira".** As macroáreas seguem a Fasfil, delimitadas pela CNAE e pela COPNI, com mineração de texto na razão social, e a OSC pode autodeclarar áreas (`bo_oficial`). A CNAE 9493-6/00 é "organizações associativas ligadas à cultura e à arte" e a 8591-1/00, "ensino de esportes": nenhuma diz capoeira | nota técnica do Mapa (2019) |
| Latitude e longitude prontas | **O método de geolocalização não é descrito.** A API traz `geo_lat`, `geo_lng` e `geo_centroid_municipio`, o que sugere que, sem ponto, cai no centroide do município; não está confirmado | mapaosc.ipea.gov.br/api/docs |
| Dados de dirigentes e contato | **Existem na base** (responsável legal, e-mail, telefone, parte autodeclarada). São dados pessoais | registro da API |

## Avaliações

**P1 — a diretora (foco).** "Recebi R$ 2.500 do Escola e Comunidade e o Projeto de Formação pede oficinas; quero capoeira, porque metade dos meus alunos é negra e a Lei 10.639 está no PPP. Quem, perto da escola, pode dar a oficina, e como eu contrato sem errar na prestação de contas?"
- **Funcionaria:** a lista do entorno, por distância, com o CNPJ ativo, responde o "quem" e ajuda a pesquisa de preços (as três propostas do mercado local).
- **Bloqueia:** a proposta leva a diretora a "propor parceria" e "formalizar" pelo caminho errado (OS-02). Ela não assina termo de colaboração; ou contrata o serviço com o PDDE, pela UEx, ou pede à secretaria. Uma tela que mostra o PL 4193/2023 como base legal leva ao erro na prestação de contas e na conversa com a secretaria (OS-07).
- **Atrapalha:** "capoeira" não é filtro que o dado sustente (OS-03); a própria APM e as das vizinhas aparecem como parceiras (OS-04); uma OSC no centroide do município aparece "a 2 km" (OS-05).
- **Veredito:** **adotaria com ressalvas**, se a pergunta for a do dinheiro que ela já tem (o PDDE) e a tela disser quem assina o quê. Como está escrita, **não adotaria**: o caminho legal está errado.

**P2 — a secretaria.** Ela é o "administrador público" do MROSC e indica o articulador do Proec (Res. 16/2024, Art. 5º, II). Quer ver as OSCs que já atuam com as escolas da rede antes de um chamamento, e evitar que cada escola "feche parceria" por conta própria.
- **Veredito:** adotaria em piloto (mantido), com a condição do OS-02: a tela da escola leva ao articulador da rede quando o caminho não é o PDDE.

**P5 — o conselho.** O Conselho Escolar valida o Projeto de Formação (Res. 16/2024, Art. 16, IV, b, e V, a). Uma lista "recomendada" pelo sistema, ordenada por algo que não seja a distância, vira favorecimento (Res. 15/2021, Art. 20).
- **Veredito:** adotaria em piloto (mantido), se a lista for neutra (ordem por distância, sem nota nem "melhores"), com a data e a fonte, e se o sistema não guardar a escolha como indicação.

**P6 — o terceiro setor (o outro lado).** A ONG de capoeira gostaria de ser achada, mas não com o endereço de casa do mestre (muitas associações pequenas têm a sede na residência do dirigente) nem com o telefone pessoal. E o Mapa das OSCs não autoriza reproduzir a base num produto pago (OS-01).
- **Veredito:** adotaria (mantido), com a condição do OS-06.

## Achados

| Id | Gravidade | O quê | Para quem |
|---|---|---|---|
| OS-01 | **bloqueia** (pré-requisito) | **A licença do Mapa das OSCs proíbe a reprodução e a distribuição "para fins comerciais".** O EduMaps tem oferta paga (P2, P3). Antes de qualquer carga: consultar o Ipea (mapaosc@ipea.gov.br) ou usar só o que é aberto (o CNPJ da Receita Federal, com natureza jurídica, CNAE, situação e endereço), sem as áreas de atuação do Mapa. **Decisão do developer.** | P1, P2, P6 |
| OS-02 | **bloqueia** | **O caminho legal da proposta está errado para a escola.** A escola não celebra parceria pelo MROSC (quem celebra é o Município, com chamamento como regra), e o MROSC não se aplica ao PDDE. O que a diretora pode fazer sozinha é contratar o serviço com o PDDE, pela UEx, com a pesquisa de preços (Res. 15/2021, Arts. 20 a 22), dentro do Projeto de Formação (Escola e Comunidade) ou dos gastos elegíveis (Diversidades). O resto (acordo de cooperação, termo de colaboração) é da secretaria. A tela tem de dizer **quem assina** cada caminho. | P1, P2 |
| OS-03 | atrapalha | **"Capoeira" não é área de atuação nem CNAE.** Identificar exige o nome (mineração de texto), com falsos positivos e negativos. O filtro honesto é a área (cultura e arte, esporte, educação, assistência) com uma busca pelo nome, e o aviso de que a classificação é do Ipea, parte por algoritmo. | P1 |
| OS-04 | atrapalha | **As APMs e caixas escolares são OSCs no Mapa.** Precisam sair da lista pelos CNPJs das UEx que a base já tem (118.784). | P1, P5 |
| OS-05 | atrapalha | **A geolocalização não tem método publicado** e pode ser o centroide do município. A distância só vale para ponto de endereço. As OSCs sem ponto aparecem à parte ("no município, sem localização"). | P1 |
| OS-06 | atrapalha | **LGPD: endereço e contato.** A tela mostra só o institucional (nome, CNPJ, natureza jurídica, área, bairro e distância). O endereço completo, o telefone e os dirigentes não vêm do EduMaps: a OSC os informa na proposta. A tabela não ganha GRANT para o `edumaps_leitor` se trouxer dados pessoais. | P1, P6 |
| OS-07 | atrapalha | **A base legal tem de ser curada, versionada e dizer o status.** O cartão não pode dizer que o PL 4193/2023 "autoriza". O que vale: a norma do PDDE da destinação (Res. 16/2024 e 17/2024, já no acervo), o Estatuto da Igualdade Racial (Art. 22, § 2º, uma faculdade), a Lei 10.639/2003 no tema, e a lei estadual onde houver (GO 23.937/2025, que "estimula" e depende de regulamentação). Entra no módulo de normas, não num link solto. | P1, P2 |
| OS-08 | **bloqueia** (decisão de 2026-12-10) | **Falta a literatura lida.** A coleção EduMaps do Zotero não tem nada sobre a parceria entre escola e comunidade, a educação integral ou a avaliação do Mais Educação (há só a coleção "Capoeira", de história social). Pela decisão de 2026-12-10, a feature precisa do embasamento lido antes da proposta. Candidatas a ler (a localizar, não lidas): as avaliações do Programa Mais Educação, os textos sobre territórios educativos e o Guia de Orientações do Projeto de Formação (SEB/MEC, citado no Art. 13, § 2º, da Res. 16/2024). | todos |
| OS-09 | detalhe | Números e métricas da proposta: o "897 mil" não tem fonte (usar o número do Ipea com a data e o recorte); a métrica "parcerias formalizadas" não é medível sem o retorno da escola. | — |

## Leitura da curadoria

A proposta acerta o público e a necessidade, mas parte do lugar errado. A pergunta da P1 não é "quem é OSC perto de mim", é **"tenho o dinheiro e a norma para uma oficina: quem perto da escola pode dar, e como contrato sem errar?"**. Essa pergunta o produto já sabe começar a responder: o repasse por escola, a norma da destinação e o assessor estão na base. O que falta é a lista do entorno, e ela depende de uma fonte com licença que permita o uso (OS-01).

Por isso a curadoria propõe **reformular** a feature como um aponte do assessor ("oficinas do Projeto de Formação: quem pode dar"), e não como um módulo à parte. Ele seria ligado à destinação do PDDE e diria quem assina cada caminho.

## Decisões do developer (2026-12-16)

- **A fonte (OS-01):** o CNPJ aberto da Receita Federal, e não o Mapa das OSCs. Sem as áreas de atuação do Mapa: a área sai da natureza jurídica e da CNAE.
- **O enquadramento:** um aponte do assessor ligado ao PDDE, e não um módulo à parte.
- **A literatura (OS-08):** lida antes da issue, em [`docs/analises/assessor-oficinas-literatura.md`](../../../analises/assessor-oficinas-literatura.md). O developer acrescenta os itens ao Zotero, que é somente leitura para o agente.

## Encaminhamento proposto na rodada

1. **Decisões do developer, antes de qualquer issue:**
   - a fonte (OS-01): consultar o Ipea sobre o uso no produto pago, ou começar só com o CNPJ aberto da Receita (sem as áreas de atuação do Mapa);
   - a literatura (OS-08): ler e registrar no Zotero o embasamento antes de propor a issue de produto;
   - o enquadramento: aponte do assessor ligado ao PDDE (proposto) ou módulo à parte (como na proposta).
2. **Depois das decisões, uma proposta de épico** com OS-02 a OS-07 como critérios: o caminho e quem assina; a área com a busca pelo nome e o aviso; sem UEx; distância só com ponto; só o institucional; a base legal no módulo de normas, com o status.
3. **Não abrir issue de ingestão** enquanto o OS-01 estiver aberto.
