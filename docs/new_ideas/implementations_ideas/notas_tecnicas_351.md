# Nota técnica 351: o CNPJ fictício não liga concorrentes no mercado (#909)

Ciclo de 2026-12-15, no modo autônomo, depois da nota 350. Veio da rodada PV (`docs/personas/publicos/avaliacoes/2026-12-15-mercado-do-grupo.md`, P3). A PR #910 foi mergeada com o OK do developer ("pode fazer o merge da PR quando o CI passar").

## O problema

- O mercado em volta (#429) põe à parte as unidades da mesma mantenedora (#636), pelo CNPJ que a escola declara ao Censo.
- O Censo 2025 traz `99999999999999` para 3.346 escolas privadas em funcionamento, em 594 municípios. É o "maior grupo" do país.
- Das 2.326 com coordenada, 1.942 têm outra com o mesmo CNPJ a até 2 km. Para elas, as concorrentes saíam da lista.
- Santo André (35133735), a 1 km: 22 escolas como "a mesma mantenedora" e só 3 como concorrentes.

## A correção

- `EduMaps::Model::Mercado->cnpj_valido`: 14 dígitos, não todos iguais, e os dois dígitos verificadores certos.
- Basta validar o CNPJ da escola do centro: se ele é inválido, não liga ninguém; se é válido, uma vizinha com CNPJ inválido nunca é igual a ele.
- A nota da tela, a ajuda (`mercado-em-volta.md`) e a capacidade dizem a regra.

## Medido

| | Valor |
|---|---|
| CNPJs distintos das privadas no Censo 2025 | 33.938 |
| Inválidos entre eles | 1 (o fictício) |
| Grupos reais que perdem o vínculo | nenhum |
| Santo André (35133735), 1 km | de 22 e 3 para 0 e 25 (Docker local) |

## Testes

- `t/04-api/school/mercado.t`:
  - o fixture do #636 usava `60000000000101`, que é inválido, e passa a `60000000000113`;
  - o subteste novo cobre o fictício, o dígito errado, a volta com o válido e a função.
- Vitest: a nota em `MercadoPage.test.js`.
- Suítes: backend com 280 arquivos e 2.752 testes; frontend com 224 arquivos e 1.914 testes; o build passa; CI verde.

## Lição

Um identificador declarado pelo próprio informante pede validação antes de servir de chave de junção. O Censo usa valores fictícios no lugar do "não informado".

## Pendências

- O LXC depois de 18/12: o backend e o frontend.
- **Decisão do developer:** a exportação do raio e o painel do grupo (481 mantenedoras com 4 unidades ou mais), abertos ou pagos.
