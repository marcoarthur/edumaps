// src/app/routes.js
import PrivacidadePage, { ExclusaoPage, SairPage } from "@/features/privacidade";
import HomePage from "@/features/home";
import { NetworkComparePage, NetworkProfilePage } from "@/features/network-compare";
import { ClusterGeotagPage } from "@/features/cluster-geotag";
import { FontesPage } from "@/features/fontes";
import { EstiloPage } from "@/features/estilo";
import { CompararRedesPage } from "@/features/comparar-redes";
import { ContextoIdebPage, FluxoRedesPage } from "@/features/contexto-ideb";
import { MapaUfPage } from "@/features/mapa-uf";
import { AnalisesPage } from "@/features/analises";
import { RankingRecortePage } from "@/features/ranking-recorte";
import { BaseAnalisePage } from "@/features/base-analise";
import { ChatPage, ChatHistoricoPage } from "@/features/chat";
import { ConfigPage, ConsentimentoVersoesPage, RedeContasPage, AdesoesNacionaisPage, FormacoesNacionaisPage, ConfigAjudaPage } from "@/features/config";
import { RedePage,
  RedeEscolasPage,
  RedeMuralPage,
  RedeFormacoesPage, RedeCalendarioPage, RedeConferenciaCensoPage, RedeAcumuloPage, RedeEquipePage, RedePedidosPage, RedeAutoavaliacaoPage, RedeWhatsappPage, RedeConvitePage, RedeRelatorioPage, RedeIndicadoresPage, RedeDocumentoPage, RedeDinheiroPage, RedeIdebEsperadoPage, RedeRelatoriosPage, RedeRelatoriosSalvosPage, RedeRelatorioSalvoPage } from "@/features/rede";
import { AdminTelemetryPage } from "@/features/admin";
import { PublicaRespostaPage } from "@/features/resposta";
import { InscricaoPublicaPage } from "@/features/inscricao";
import {
  GestorAcessoPage,
  GestorPanelPage,
  GestorPesquisasPage,
  GestorPesquisasWizardPage,
  GestorPesquisasResultadosPage,
  GestorContatosPage,
  GestorListasPage,
  GestorListaCartazPage,
  GestorReunioesPage,
  GestorReunioesWizardPage,
  GestorReuniaoDetailPage,
  GestorInventarioPage,
  GestorRelacoesPage,
  GestorRelacaoDetailPage,
  GestorPlanosPage,
  GestorDinheiroPage,
  GestorPrestacaoRelatorioPage,
  GestorManutencaoPage,
  GestorFormacaoPage,
  GestorCalendarioPage,
  GestorConferenciaCensoPage,
  GestorEquipePage,
  GestorPedidosPage,
  GestorAutoavaliacaoPage,
  GestorAutoavaliacaoEditarPage,
  GestorMuralPage,
  GestorPlanoDetailPage,
  GestorPlanoRelatorioPage,
  GestorDocumentosPage,
  GestorEnviosPage,
  GestorSegmentosPage,
  GestorRelatoriosPage,
  GestorRelatoriosSalvosPage,
  GestorRelatorioSalvoPage,
  GestorEsqueciSenhaPage,
  GestorRedefinirSenhaPage,
} from "@/features/gestor";
import {
  SchoolSearchPage,
  SchoolRankingPage,
  SchoolPayrollPage,
  PisoListaPage,
  SchoolFinancePage,
  MunicipioFinanceiroPage,
  MunicipioDinheiroPage,
  MercadoPage,
  MercadoPontoPage,
  SchoolPanelPage,
  SchoolProfilePage,
  SchoolSearchPageRx,
} from "@/features/schools";

export const routes = [
  { path: "/", component: HomePage },
  { path: "/privacidade", component: PrivacidadePage },
  { path: "/fontes", component: FontesPage },
  { path: "/estilo", component: EstiloPage },   // #1008: guia visual, fora do menu
  { path: "/ranking", component: RankingRecortePage },
  { path: "/base-analise", component: BaseAnalisePage },
  { path: "/privacidade/exclusao/:token", component: ExclusaoPage },
  { path: "/privacidade/sair/:token", component: SairPage },
  { path: "/municipio/compare", component: NetworkComparePage },
  { path: "/municipio/perfil", component: NetworkProfilePage },
  { path: "/cluster/geotag", component: ClusterGeotagPage },
  { path: "/escola/ranking", component: SchoolRankingPage },
  { path: "/escola/payroll", component: SchoolPayrollPage },
  { path: "/municipio/piso", component: PisoListaPage },   // #601
  { path: "/escola/financeiro", component: SchoolFinancePage },
  { path: "/municipio/financeiro", component: MunicipioFinanceiroPage },   // #614
  { path: "/municipio/dinheiro", component: MunicipioDinheiroPage },   // #722
  { path: "/municipio/comparar-redes", component: CompararRedesPage },   // #648
  { path: "/municipio/contexto-ideb", component: ContextoIdebPage },   // #692
  { path: "/ideb/fluxo-redes", component: FluxoRedesPage },   // #882
  { path: "/uf/mapa", component: MapaUfPage },   // #825
  { path: "/analises", component: AnalisesPage },   // #829
  { path: "/escola/mercado", component: MercadoPage },   // #429
  { path: "/mercado", component: MercadoPontoPage },   // #634
  { path: "/escola/panel", component: SchoolPanelPage },
  { path: "/escola/perfil", component: SchoolProfilePage },
  { path: "/gestor", component: GestorAcessoPage },
  { path: "/gestor/esqueci-senha", component: GestorEsqueciSenhaPage },
  { path: "/gestor/redefinir-senha", component: GestorRedefinirSenhaPage },
  { path: "/gestor/painel", component: GestorPanelPage },
  { path: "/gestor/pesquisas", component: GestorPesquisasPage },
  { path: "/gestor/pesquisas/nova", component: GestorPesquisasWizardPage },
  { path: "/gestor/pesquisas/editar", component: GestorPesquisasWizardPage },
  { path: "/gestor/pesquisas/resultados", component: GestorPesquisasResultadosPage },
  { path: "/chat/censo", component: ChatPage },
  { path: "/chat/historico", component: ChatHistoricoPage },
  { path: "/config", component: ConfigPage },
  { path: "/config/consentimento", component: ConsentimentoVersoesPage },
  { path: "/config/rede", component: RedeContasPage },
  { path: "/config/adesoes", component: AdesoesNacionaisPage },   // #869
  { path: "/config/formacoes", component: FormacoesNacionaisPage },   // #993
  { path: "/config/ajuda", component: ConfigAjudaPage },   // #887
  { path: "/rede", component: RedePage },
  { path: "/rede/convite/:token", component: RedeConvitePage },
  { path: "/rede/escolas", component: RedeEscolasPage },   // #1011
  { path: "/rede/mural", component: RedeMuralPage },   // #1011
  { path: "/rede/formacoes", component: RedeFormacoesPage },   // #1011
  { path: "/rede/calendario", component: RedeCalendarioPage },   // #1029
  { path: "/rede/censo", component: RedeConferenciaCensoPage },   // #1030
  { path: "/rede/equipe", component: RedeEquipePage },   // #1116
  { path: "/rede/acumulo", component: RedeAcumuloPage },   // #1117
  { path: "/rede/pedidos", component: RedePedidosPage },   // #1031
  { path: "/rede/autoavaliacao", component: RedeAutoavaliacaoPage },   // #1033
  { path: "/rede/whatsapp", component: RedeWhatsappPage },   // #1032
  { path: "/rede/indicadores", component: RedeIndicadoresPage },
  { path: "/rede/dinheiro", component: RedeDinheiroPage },   // #719
  { path: "/rede/ideb-esperado", component: RedeIdebEsperadoPage },   // #697
  { path: "/rede/relatorios/salvos/:id", component: RedeRelatorioSalvoPage },   // #1092
  { path: "/rede/relatorios/salvos", component: RedeRelatoriosSalvosPage },
  { path: "/rede/relatorios", component: RedeRelatoriosPage },
  { path: "/rede/documento", component: RedeDocumentoPage },
  { path: "/rede/escolas/:inep/planos/:id/relatorio", component: RedeRelatorioPage },
  { path: "/admin", component: AdminTelemetryPage },
  { path: "/gestor/contatos", component: GestorContatosPage },
  { path: "/gestor/listas", component: GestorListasPage },
  { path: "/gestor/listas/cartaz", component: GestorListaCartazPage }, // #1175
  { path: "/gestor/envios", component: GestorEnviosPage },
  { path: "/gestor/segmentos", component: GestorSegmentosPage },
  { path: "/gestor/reunioes", component: GestorReunioesPage },
  { path: "/gestor/reunioes/nova", component: GestorReunioesWizardPage },
  { path: "/gestor/reunioes/:id", component: GestorReuniaoDetailPage },
  { path: "/gestor/reunioes/:id/editar", component: GestorReunioesWizardPage },
  { path: "/gestor/inventario", component: GestorInventarioPage },
  { path: "/gestor/relacoes", component: GestorRelacoesPage },
  { path: "/gestor/relacoes/:id", component: GestorRelacaoDetailPage },
  { path: "/gestor/dinheiro", component: GestorDinheiroPage },
  { path: "/gestor/dinheiro/prestacao", component: GestorPrestacaoRelatorioPage },
  { path: "/gestor/manutencao", component: GestorManutencaoPage },
  { path: "/gestor/formacao", component: GestorFormacaoPage },   // #993
  { path: "/gestor/calendario", component: GestorCalendarioPage },   // #1029
  { path: "/gestor/censo", component: GestorConferenciaCensoPage },   // #1030
  { path: "/gestor/equipe", component: GestorEquipePage },   // #1116
  { path: "/gestor/pedidos", component: GestorPedidosPage },   // #1031
  { path: "/gestor/autoavaliacao", component: GestorAutoavaliacaoPage },   // #1033
  { path: "/gestor/autoavaliacao/:ano/editar", component: GestorAutoavaliacaoEditarPage },   // #1033
  { path: "/gestor/mural", component: GestorMuralPage },   // #1010
  { path: "/gestor/planos", component: GestorPlanosPage },
  { path: "/gestor/planos/:id", component: GestorPlanoDetailPage },
  { path: "/gestor/planos/:id/relatorio", component: GestorPlanoRelatorioPage },
  { path: "/gestor/documentos", component: GestorDocumentosPage },
  // salvos antes de qualquer padrão que os capture (fase 3 do #219)
  { path: "/gestor/relatorios/salvos", component: GestorRelatoriosSalvosPage },
  { path: "/gestor/relatorios/salvos/:id", component: GestorRelatorioSalvoPage },
  { path: "/gestor/relatorios", component: GestorRelatoriosPage },
  { path: "/p/:token", component: PublicaRespostaPage },
  { path: "/inscricao/:token", component: InscricaoPublicaPage },
  { path: "/escola/search", component: SchoolSearchPageRx },
];

/**
 * Endereços antigos que mudaram de lugar ou deixaram de existir → destino.
 * `/about` era a página "Sobre o Refactor" (removida na #392): vai para a home.
 */
export const REDIRECIONAMENTOS = { "/about": "/" };

/** @param {string} pathname @returns {string|null} destino, ou null */
export function redirecionamento(pathname) {
  const clean = pathname.split("?")[0].replace(/\/+$/, "") || "/";
  return REDIRECIONAMENTOS[clean] ?? null;
}

/**
 * Encontra a rota correspondente ao pathname.
 *
 * O roteador do projeto é de rotas exatas, mas a fase 2 precisou de um
 * segmento dinâmico: o link público de resposta (`/p/:token`). O match é feito
 * segmento a segmento e cada `:param` captura exatamente um segmento.
 *
 * @param {string} pathname
 * @returns {{path: string, component: object, params: Record<string,string>}|null}
 */
export function matchRoute(pathname) {
  const clean = (p) => p.split("?")[0].replace(/\/+$/, "") || "/";

  for (const route of routes) {
    const pattern = clean(route.path).split("/").filter(Boolean);
    const path = clean(pathname).split("/").filter(Boolean);

    if (pattern.length !== path.length) continue;

    const params = {};
    let ok = true;
    for (let i = 0; i < pattern.length; i += 1) {
      if (pattern[i].startsWith(":")) {
        params[pattern[i].slice(1)] = decodeURIComponent(path[i]);
      } else if (pattern[i] !== path[i]) {
        ok = false;
        break;
      }
    }
    if (ok) return { path: route.path, component: route.component, params };
  }

  return null;
}