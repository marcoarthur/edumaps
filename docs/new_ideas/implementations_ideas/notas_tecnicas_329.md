# Nota técnica 329: a rodada DU, das prefeituras que seguram o PDDE às crianças da idade (#797–#801)

Ciclo de 2026-12-08 a 2026-12-09. A rodada com os seis públicos depois da nota 328 achou cinco perguntas sem resposta na tela (DU-01 a DU-05). As cinco viraram histórias e foram entregues. Cada plano teve as decisões do developer, e cada merge teve o OK dele. O download do SINASC (DU-05) também teve a permissão dele.

## O ponto de partida

A rodada (`docs/personas/publicos/avaliacoes/2026-12-08-todas-as-personas.md`) usou as telas da nota 328 sobre os dados reais:
- o PDDE retido aparecia escola por escola, sem a lista das prefeituras que o seguram;
- o mercado da escola pública não mostrava as vizinhas na mesma etapa;
- a comparação de redes só tinha o total, e em SP a perda está na pré-escola (−7,9%), com o fundamental crescendo;
- a série do mercado do raio não separava as etapas;
- nenhuma tela dizia se a queda da pré-escola era de crianças ou de alunos que mudaram de escola.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #797 (DU-01) | #805 | **As prefeituras com o PDDE retido.** Na comparação de redes há a lista da UF, por rede, com as escolas, o valor sem pagar e o exercício da pendência, e a linha do país. A pendência só da UEx é contexto: aparece numa frase, e a coluna só quando alguma rede tem valor. |
| #798 (DU-02) | #804 | **As escolas públicas vizinhas na mesma etapa.** No painel da escola, abaixo da tabela de etapas, o raio de 500 m, 1 km ou 2 km. Mostra quantas vizinhas ganharam e perderam alunos, e cada uma com a variação. As que fecharam e as que abriram aparecem marcadas. |
| #799 (DU-03) | #803 | **As matrículas das redes por etapa.** O seletor de etapa na comparação de redes, a frase da UF por etapa e o CSV com todas as etapas. O mínimo de mil alunos olha a rede inteira. |
| #800 (DU-04) | #802 | **A série do mercado por etapa.** Um quadro com as etapas, o seletor e a frase que destaca a divergência do total. Creche e pré-escola ficam separadas. |
| #801 (DU-05) | #806 | **As crianças da idade pelo SINASC.** A change `sinasc_nascidos` guarda os nascidos vivos por município de residência da mãe e por mês, de 2017 a 2025 (2025 preliminar). Nas outras redes do município, a creche e a pré-escola mostram as crianças da idade de cada edição ao lado das matrículas de todas as redes. |

## Decisões

- **A coorte escolar, não o ano civil.** A idade conta em 31 de março da edição, a data de corte da matrícula. Na pré-escola de 2023 entram os nascidos de abril de 2017 a março de 2019. Somar por ano civil desalinharia a geração da matrícula em um quarto.
- **Um ano só conta com as 27 UFs.** A cobertura é por arquivo. Se faltar algum ano da coorte, o total da edição fica nulo, em vez de aparecer um número menor que o real. O dado preliminar (2025) é marcado na frase.
- **O nascido não é o morador de hoje, e a tela diz isso.** O SINASC conta onde a mãe morava no nascimento. As crianças mudam de cidade e algumas morrem. É a ordem de grandeza da geração, não a população da idade.
- **O R conta e o arquivo não fica.** O `.dbc` (~10 a 80 MB por UF) é baixado, contado e apagado pelo serviço analítico, que devolve só as contagens e o md5. O host está na allowlist (`datasus_sinasc`), com os caminhos DNRES consolidado e PRELIM.
- **`read.dbc` do GitHub, no commit fixado.** O pacote saiu do CRAN. O developer escolheu o GitHub no commit `52e0b15e`, igual no Dockerfile, no CI e no Rexfile, em vez de um leitor próprio do formato.
- **A carga retoma de onde parou.** São 243 arquivos e cerca de 3h30. O `--arg retomar=1` pula os arquivos já carregados, e cada arquivo entra numa transação própria (apaga e regrava).
- **As vizinhas são só as públicas, e a prefeitura ganha do empate no retido.** As duas regras vêm dos planos do #798 e do #797, coerentes com a nota 328.

## Resultados

- **Taubaté, de 2023 a 2025:** na pré-escola, as crianças da idade caíram 8,1% (7.939 → 7.295), e as matrículas de todas as redes 6,3% (7.827 → 7.335). A queda acompanha a geração. Na creche, as crianças −6,1% (com dado preliminar), e as matrículas −1,6%.
- **País:** 2.923.441 nascidos em 2017 e 2.389.271 em 2024.
- **PDDE retido, 2025:** 73 prefeituras, 646 escolas e R$ 5.108.232 no país. No AM: 3 prefeituras, 207 escolas e R$ 1.233.411, nada pago.
- **EMEI Albertina (35211576), 1 km, pré-escola:** a escola perdeu 34 alunos (−25,6%), três vizinhas ganharam 40 e uma perdeu 33.
- **SP, de 2023 a 2025, por etapa:** pré −7,9% (430 redes perderam), creche −3,6%, anos iniciais +1,4%.
- **35005466, a 2 km:** o privado +5%, mas a pré-escola privada −13,8%, e os anos finais +14%.
- **Main ao fim do ciclo:** backend com 253 arquivos e 2.373 testes; vitest com 198 arquivos e 1.762 testes; R com 2.408 testes. Docker local reconstruído, com os md5 conferidos.

## O que deu errado e foi corrigido

- **O download do SINASC caiu no timeout do R.** O `download.file` tem 60 s por padrão, e o arquivo da BA não chegou a tempo. O timeout passou a 1800 s.
- **Alguns arquivos têm extensão maiúscula.** `DNSP2018.DBC` não existia como `.dbc`. A função tenta o `.DBC` quando o `.dbc` falha.
- **O watchdog da carga abortou um arquivo lento.** O Runner mede o progresso pelas tabelas da carga e não via `clean.sinasc_nascidos`. Passou a contar essa tabela. O arquivo abortado entrou na nova tentativa.
- **Códigos falsos repetidos nos testes.** Dois municípios de teste dividiam o prefixo de 6 dígitos, que é o código do SINASC. Cada teste ganhou códigos com prefixos próprios.
- **692 nascidos sem município.** O SINASC usa `UF0000` para o município ignorado. Esses nascidos ficam fora, e o log os lista.

## Deploy no LXC

O roteiro (`docs/admin/deploy-lxc-2026-11-16.md`) tem os cinco itens. O #801 pede `deploy_db_dev`, `deploy_analytics_dev` (com o `read.dbc`), os deploys do backend, do minion e do frontend e, por fim, a carga `SinascNascidos` no backend, de cerca de 3h30.
