# Avaliação: P3 a P6 depois das correções do dinheiro, rodada de 2026-12-03

Rodada pedida pelo developer para fechar o ciclo com os públicos que não estavam em destaque na rodada P1/P2 ([`2026-12-03-p1-p2-dinheiro.md`](2026-12-03-p1-p2-dinheiro.md)).

- **Avaliaram:** P3, P4, P5 e P6. P1 e P2 avaliaram na rodada anterior.
- **Material:** as telas e APIs locais com os dados reais (sem login):
  - a página pública do dinheiro de Taubaté;
  - a comparação de redes de SP e do MA, com o repasse por aluno e o quadro da Amazônia Legal;
  - `/fontes`;
  - o mercado em volta de uma escola privada de São José dos Campos (INEP 35005466, raio de 1 km).

  O material inclui também as ajudas e as fichas das funcionalidades.
- **Mínimos lidos em 2024:** a carga dos mínimos de 2025 do país ainda está na fila, depois da execução de 2026. Em 2025 há só 4 entes, e isso é a carga em andamento, não um achado.
- ⚠️ É uma simulação, não substitui usuários reais.

## Achados

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| DR-01 | atrapalha | **Os mínimos legais só se leem município a município.** A pergunta da fiscalização ("que redes de SP aplicaram menos de 25% em MDE, ou ficaram na margem?") não se responde na tela: a comparação de redes não tem os mínimos declarados nem a execução. O auditor teria de abrir 645 páginas. | SP, 2024: 402 de 645 municípios declararam o MDE; 23 abaixo de 25% e 46 na margem (25% a 26%). A comparação de SP mostra folha, IDEB, piso e Fundeb da folha, mas nenhum mínimo. | P5, P6 |
| DR-02 | atrapalha | **`/fontes` não cita o dinheiro da educação.** As fontes e os métodos das telas novas não estão na página que a pesquisa e a imprensa citam: as transferências da CGU, o PDDE Info do FNDE, o SICONFI (RREO Anexos 02 e 14, DCA), a lista da Amazônia Legal do IBGE e as versões `execucao-v1`, `minimos-v2` e `uex-escola-v2`. A conferência do PDDE Info (`docs/analises/pdde-info-conferencia.md`) também não tem link. | `/api/fontes` lista 12 fontes: Censo, IDEB, INSE, SIOPE, o SICONFI só do Fundeb, as do IBGE e os índices do EduMaps. Nenhuma das cinco do dinheiro. | P4, P5, P6 |
| DR-03 | atrapalha | **A lacuna de um programa só aparece na página de cada município.** A pauta "que municípios ficaram sem a merenda federal (PNAE) em 2024?" não tem resposta na tela. O "⚠️ sem registro" está em cada página pública, mas não há onde ver a lista. | 26 municípios têm PNAE em 2023 e em 2025 e nenhum registro em 2024, Taubaté entre eles. | P6, P5 |
| DR-04 | atrapalha (dados) | **Os concorrentes sem a evolução das matrículas.** O mantenedor pergunta "a escola concorrente está crescendo ou perdendo alunos?", e a lista mostra só o total do ano. O Censo das matrículas está carregado só em 2025. | Mercado de 35005466 (São José dos Campos, 1 km): 17 concorrentes, cada um com o total de 2025, sem série. `clean.censo_matriculas`: uma edição (2025). | P3 |

**Não é achado (registro):**
- **A ação 00VI** ainda aparece com o código ("Outra ação de educação (código 00VI)") ao lado de "Apoio à educação básica", com o mesmo valor em anos diferentes. O nome oficial entra na próxima carga da CGU (#751), e isso já está no roteiro.
- **A complementação do Fundeb de Taubaté** cai de R$ 3,32 mi (2024) para R$ 763 mil (2025), com repasses só de janeiro a abril de 2025. O país tem os doze meses de 2025 carregados, então a queda é do dado e não da carga. A tela não diz por quê (VAAF, VAAT ou VAAR), e o arquivo da CGU também não separa. Fica como pergunta para uma rodada futura, se a fonte permitir.

## O que funciona

- **P3:** o mercado em volta da escola, com os concorrentes, os índices, a demanda por idade e a renda do setor, e o aviso das 21 privadas sem coordenada.
- **P4:** os métodos versionados em cada tela e a conferência do PDDE Info com a precisão da ligação medida.
- **P5:** a página pública com a série dos mínimos, a marca "na margem" e a nota do "não declarado"; o PNAE de 2024 marcado "⚠️ sem registro", com a causa provável.
- **P6:** o quadro dentro × fora da Amazônia Legal por porte (MA: 181 dentro e 36 fora) e o denominador dito.

## Vereditos

| Persona | Veredito |
|---|---|
| P3 | adotaria, em piloto (mantido): o entorno responde; a captação dos concorrentes (DR-04) é o que falta |
| P4 | adotaria (mantido), com DR-02 como a barreira para citar o dinheiro |
| P5 | adotaria em piloto (mantido; orienta produto), com DR-01 como a barreira da seleção |
| P6 | adotaria (mantido) |

## Encaminhamento proposto (pede a aprovação do developer)

| Achado | Proposta |
|---|---|
| DR-01 | Na comparação de redes, as colunas do MDE e do Fundeb 70% declarados, com a marca "abaixo", "na margem" ou "não declarado", um filtro "abaixo ou na margem" e o aviso "declarado ao Tesouro, não é a auditoria". O CSV acompanha. |
| DR-02 | Cartões em `/fontes` para a CGU, o PDDE Info, o SICONFI (execução e mínimos) e a Amazônia Legal, com o período carregado e a data da carga, e os métodos `execucao-v1`, `minimos-v2` e `uex-escola-v2` com o histórico e o link da conferência. |
| DR-03 | Na comparação de redes (seção do repasse), as redes com programa "⚠️ sem registro", por programa e ano, com o mesmo texto da causa provável. |
| DR-04 | Carregar duas ou três edições anteriores do Censo (matrículas por escola) e mostrar, na lista de concorrentes, a variação das matrículas. **Pede download** dos microdados do Censo. |
