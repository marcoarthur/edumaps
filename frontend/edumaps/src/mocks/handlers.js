// src/mocks/handlers.js
// Barrel: cada feature registra seus próprios handlers aqui.
import { schoolsHandlers } from "@/features/schools/mocks/handlers.js";
import { networkCompareHandlers } from "@/features/network-compare/mocks/handlers.js";
import { clusterGeotagHandlers } from "@/features/cluster-geotag/mocks/handlers.js";
import { gestorPesquisasHandlers } from "@/features/gestor/mocks/handlers.js";
import { gestorReunioesHandlers } from "@/features/gestor/mocks/reunioesHandlers.js";
import { gestorInventarioHandlers } from "@/features/gestor/mocks/inventarioHandlers.js";
import { gestorRelacoesHandlers } from "@/features/gestor/mocks/relacoesHandlers.js";
import { gestorDocumentosHandlers } from "@/features/gestor/mocks/documentosHandlers.js";
import { gestorCanaisHandlers } from "@/features/gestor/mocks/canaisHandlers.js";
import { gestorEnviosHandlers } from "@/features/gestor/mocks/enviosHandlers.js";
import { gestorOsmHandlers } from "@/features/gestor/mocks/osmHandlers.js";
import { gestorInfluenciaHandlers } from "@/features/gestor/mocks/influenciaHandlers.js";
import { gestorRelatoriosHandlers, redeRelatoriosHandlers } from "@/features/gestor/mocks/relatoriosHandlers.js";
import { gestorPlanosHandlers } from "@/features/gestor/mocks/planosHandlers.js";
import { gestorMuralHandlers } from "@/features/gestor/mocks/muralHandlers.js";
import { gestorAssessorHandlers } from "@/features/gestor/mocks/assessorHandlers.js";
import { gestorIdebEsperadoHandlers } from "@/features/gestor/mocks/idebEsperadoHandlers.js";
import { gestorGestaoCensoHandlers } from "@/features/gestor/mocks/gestaoCensoHandlers.js";   // #992
import { gestorFormacoesHandlers } from "@/features/gestor/mocks/formacoesHandlers.js";   // #993
import { configHandlers } from "@/features/config/mocks/configHandlers.js";
import { redeHandlers } from "@/features/rede/mocks/redeHandlers.js";
import { telemetryHandlers } from "@/features/admin/mocks/telemetryHandlers.js";
import { chatHandlers } from "@/features/chat/mocks/chatHandlers.js";
import { fontesHandlers } from "@/features/fontes/mocks/handlers.js";
import { rankingRecorteHandlers } from "@/features/ranking-recorte/mocks/handlers.js";
import { baseAnaliseHandlers } from "@/features/base-analise/mocks/handlers.js";
import { contextoIdebHandlers } from "@/features/contexto-ideb/mocks/handlers.js";
import { pedidosHandlers } from "@/features/pedidos/mocks/handlers.js";   // #1031
import { autoavaliacaoHandlers } from "@/features/autoavaliacao/mocks/handlers.js";   // #1033

export const handlers = [
  ...contextoIdebHandlers,
  ...pedidosHandlers,
  ...autoavaliacaoHandlers,
  ...schoolsHandlers,
  ...networkCompareHandlers,
  ...clusterGeotagHandlers,
  ...gestorPesquisasHandlers,
  ...gestorAssessorHandlers,
  ...gestorMuralHandlers,
  ...gestorIdebEsperadoHandlers,
  ...gestorGestaoCensoHandlers,
  ...gestorFormacoesHandlers,
  ...gestorReunioesHandlers,
  ...gestorInventarioHandlers,
  ...gestorRelacoesHandlers,
  ...gestorDocumentosHandlers,
  ...gestorCanaisHandlers,
  ...gestorEnviosHandlers,
  ...gestorOsmHandlers,
  ...gestorInfluenciaHandlers,
  ...gestorRelatoriosHandlers,
  ...redeRelatoriosHandlers,
  ...gestorPlanosHandlers,
  ...redeHandlers,
  ...configHandlers,
  ...telemetryHandlers,
  ...chatHandlers,
  ...fontesHandlers,
  ...rankingRecorteHandlers,
  ...baseAnaliseHandlers,
];
