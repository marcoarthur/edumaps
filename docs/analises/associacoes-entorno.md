# As associações do entorno da escola (#932)

**Versão da lista**: `associacoes-v1` (2026-12-16)

A base pública das associações de cultura e arte, esporte e educação perto da escola. Serve ao aponte da oficina do Projeto de Formação (#933, `assessor.md`) como **ponto de partida para pedir orçamento ou propor parceria**, nunca como recomendação.

**Origem:** a rodada OS (`docs/personas/publicos/avaliacoes/2026-12-16-oscs-parceiras.md`) e a decisão do developer de 2026-12-16: a fonte é o **CNPJ aberto da Receita Federal**, porque o Mapa das OSCs (Ipea) proíbe o uso comercial (OS-01). Embasamento: `assessor-oficinas-literatura.md`.

## A fonte

| Dado | Fonte | Observação |
|---|---|---|
| Entidade, natureza, CNAE, situação, endereço | CNPJ aberto da Receita Federal, edição mensal (`Empresas`, `Estabelecimentos`, `Municipios`) | Compartilhamento público da RFB (`arquivos.receitafederal.gov.br`, pasta `Dados/Cadastros/CNPJ/AAAA-MM`). Sem coordenadas. O município é o código TOM/SIAFI. |
| Ponto | CNEFE 2022 (IBGE), por UF | Endereço com latitude, longitude e o nível de precisão (`NV_GEO_COORD`). |
| Município (IBGE) | O de-para SIAFI das UEx do PDDE e, sem ele, o nome na UF (`clean.malha_municipio`) | Os sem correspondência ficam sem município e são contados. |

## Quem entra

1. **A natureza jurídica:** associação privada (399-9) ou fundação privada (306-9).
2. **A situação ativa** na Receita (02).
3. **A área:** a CNAE principal ou uma secundária está na lista curada (`backend/share/associacoes.yml`):
   - **cultura e arte:** organizações associativas ligadas à cultura e à arte, o ensino de dança, artes cênicas, música e arte, as artes cênicas e a produção de espetáculos, as bibliotecas e os museus;
   - **esporte:** o ensino de esportes, os clubes sociais e esportivos, a gestão de instalações e os eventos esportivos;
   - **educação:** o apoio à educação (sem as caixas escolares), o ensino de idiomas, o treinamento e outras atividades de ensino.
4. **Ficam de fora:**
   - as caixas escolares (CNAE principal 8550-3/01);
   - os CNPJs das UEx do PDDE, que são associações da própria escola (OS-04);
   - na v1, as CNAEs genéricas demais para dizer a área (9499-5/00, atividades associativas não especificadas; 9430-8/00, defesa de direitos sociais).

A área vem da CNAE declarada à Receita, que a entidade escolhe e nem sempre atualiza (OS-03). Uma associação de capoeira pode estar em esporte, em cultura ou nas duas; a busca pelo nome ("capoeira") complementa. Entidades de outros fins, como as religiosas, aparecem quando declararam uma CNAE de cultura (a 9493-6/00 é a mais comum); o cartão avisa.

## A localização

| Precisão | Como | Uso |
|---|---|---|
| `endereco` | O CEP e o número casam com um endereço do CNEFE; vale o de melhor `NV_GEO_COORD` | A distância até a escola |
| `cep` | Sem o número no CNEFE: o centro dos endereços do CEP no CNEFE | A distância, com o aviso de que é aproximada |
| sem ponto | O CEP não está no CNEFE | Só "no município" |

O IBGE não publica o centro do CEP: ele é calculado do próprio CNEFE.

## A cobertura medida (edição 2026-12, carga de 2026-12-16)

| | Entidades |
|---|---|
| Na base (ativas, com área, sem as UEx) | 268.068 |
| UEx do PDDE tiradas (OS-04) | 60.826 |
| Com o ponto do endereço | 121.532 (45%) |
| Com o centro do CEP | 124.965 (47%) |
| Sem ponto (o CEP não está no CNEFE) | 21.571 (8%) |
| Por área (uma entidade pode ter mais de uma) | cultura e arte 211.215; esporte 62.365; educação 42.803 |
| Com "capoeira" na razão social | 1.330 |

O município: 5.475 códigos da Receita pelo de-para SIAFI, 42 pelo nome na UF e 2 sem correspondência (8 entidades sem município).

No aponte, a escola vê as 10 associações mais perto a até 3 km e o total; a busca pelo nome percorre as 30 mais perto.

Desde a `assessor-v11` (#939, #936, rodada OF):
- **Menos de 3 a até 3 km** (10.148 das 29.750 escolas com o Escola e Comunidade em 2025–2026; 5.742 rurais sem nenhuma): a norma (menos de 3 orçamentos só com justificativa, Res. 15/2021, Art. 23, § 6º) e, **à parte e marcadas como mais longe**, as 5 mais perto de 3 a 20 km, além do total do município. A lista dos 3 km nunca é completada com elas.
- **A escola sem coordenada no cadastro** (2.104): a distância não é medida; o cartão diz isso e mostra as 30 primeiras do município, pelo nome.
- A consulta usa o índice espacial (a caixa `&&` antes do `ST_DWithin` em `geography`): de 688 ms para 9 ms por escola.

## O que não guarda

Só o institucional (OS-06): o CNPJ, a razão social, o nome fantasia, a natureza, as CNAEs, a data de início, o bairro, o CEP e o município. **O telefone, o e-mail, os sócios, o logradouro e o número não são gravados.** A tabela não é legível pelo papel do Assistente (`edumaps_leitor`).

## Versões

| Versão | Data | O que mudou |
|---|---|---|
| `associacoes-v1` | 2026-12-16 | Primeira versão (#932). |
