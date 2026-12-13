---
titulo: "Fontes de dados"
publico: [administrador]
modulo: administrador
nivel: intermediario
status: ativo
relacionadas: [execucao-de-jobs]
funcionalidade: ../../funcionalidades/plataforma/fontes-de-dados.md
ultima_revisao: 2026-12-13
---

# Fontes de dados

> **Para quem:** Administrador  
> **Tempo de leitura:** ~4 min

## Em 30 segundos
Gerenciamento e acompanhamento das fontes de dados utilizadas pelo EduMaps.

## Passo a passo
1. **Onde ir:** Administração → Fontes de dados
2. **Verificar** status de cada fonte
3. **Acompanhar** última atualização
4. **Investigar** falhas quando houver

## Novas fontes no dados.gov.br
Todo dia às 03:00, o EduMaps procura no Portal Brasileiro de Dados Abertos os
conjuntos novos ou atualizados que interessam à educação. Ele dá uma nota de 0
a 100 a cada um, com o motivo, e recomenda **avaliar a inclusão** (70 ou
mais), **acompanhar** (40 a 69) ou **ignorar**. Nada é baixado.

1. **Chave:** entre em dados.gov.br com a sua conta gov.br e gere a chave em
   "Minha Conta". Depois grave-a em Configurações → Integrações → Portal de
   Dados Abertos → Chave da API.
2. **Aviso:** para receber os candidatos no Telegram, libere a ação
   `admin_notification` no Bot Telegram.
3. **Consultar:** os resultados ficam no banco; as consultas prontas estão no
   guia técnico `docs/admin/job-monitoramento-dados-abertos.md`.

Sem a chave, o monitoramento não roda e registra o motivo.

## Limitações conhecidas
- Algumas fontes têm atualizações periódicas fora do controle direto.
- Falhas podem ser temporárias.
- **Acidentes da ANTT:** a fonte só informa a rodovia e o quilômetro. O
  município de cada acidente sai dos marcos quilométricos da ANTT. A nota da
  carga mostra quantos acidentes ficaram sem município e por quê (sem marco no
  trecho, trecho fora do padrão, ponto fora do mapa municipal). Esses acidentes
  não entram na contagem de nenhuma escola. Se o número subir de uma carga para
  outra, confira se a camada de marcos foi atualizada. Os acidentes cobrem
  **só as rodovias federais concedidas**.

## Privacidade
Respeitar políticas das fontes oficiais.

## Veja também
- [Execução de jobs](execucao-de-jobs.md)
