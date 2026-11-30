// #610 (QE-01 da P2): os textos do painel da rede municipal inteira (a
// escola não tem folha própria no SIOPE): por que é o painel da rede, conforme
// como o município declarou no ano, e de onde vem o total.
import { faixasMeses, brlAprox } from "@/features/fontes/utils.js";
import { formatBRLCompact } from "./transformFinanceData.js";

const n = (v) => Number(v).toLocaleString("pt-BR");
// "em janeiro e fevereiro" / "de março a agosto"
const quando = (ms) => { const t = faixasMeses(ms); return t.startsWith("de ") ? t : `em ${t}`; };

/**
 * "Esta escola não aparece na folha do SIOPE de 2025, embora o município
 * declare por escola (167 escolas). Os números abaixo são de toda a rede
 * municipal e não permitem identificar quem atua nesta unidade."
 */
export function textoMotivoRede(rede, ano) {
  const fim = "Os números abaixo são de toda a rede municipal (escolas e total da Secretaria) e não permitem identificar quem atua nesta unidade.";
  const noAno = ano ? ` de ${ano}` : "";
  if (!rede) return `Esta escola não tem folha própria no SIOPE. ${fim}`;
  const esc = Number(rede.escolas_com_folha) || 0;
  if (rede.declaracao === "escola")
    return `Esta escola não aparece na folha do SIOPE${noAno}, embora o município declare por escola (${n(esc)} ${esc === 1 ? "escola" : "escolas"}). ${fim}`;
  if (rede.declaracao === "misto")
    return `${ano ? `Em ${ano}, o` : "O"} município declarou a folha por escola ${quando(rede.meses_escola)} e só no total da Secretaria, sem separar as escolas, ${quando(rede.meses_secretaria)}; esta escola não aparece nos meses por escola. ${fim}`;
  return `${ano ? `Em ${ano}, o` : "O"} município declarou a folha só no total da Secretaria, sem separar as escolas. ${fim}`;
}

/**
 * "Desse total, R$ 472,4 mi nas escolas da lista do Censo, R$ 17,1 mi no total
 * da Secretaria (sem escola) e R$ 28,2 mil em escolas que o Censo não lista."
 */
export function textoPartesRede(rede) {
  const p = rede?.partes;
  if (!p) return "";
  const partes = [
    [p.escolas, "nas escolas da lista do Censo"],
    [p.secretaria, "no total da Secretaria (sem escola)"],
    [p.fora, "em escolas que o Censo não lista"],
  ].filter(([v]) => Number(v) > 0).map(([v, r]) => `${formatBRLCompact(Number(v))} ${r}`);
  if (partes.length < 2) return "";
  return `Desse total, ${partes.slice(0, -1).join(", ")} e ${partes.at(-1)}.`;
}

const pct1 = (v) => `${Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%`;
const receitaDe = (f) => `${formatBRLCompact(Number(f.receita))}${Number(f.complementacao) > 0 ? `, com ${formatBRLCompact(Number(f.complementacao))} da complementação da União` : ""}`;

/**
 * #611 (QE-02 da P2): a folha e o Fundeb, a pergunta do conselho e a do
 * prefeito. Devolve as frases do bloco: [a parte paga, a adequação ao piso].
 * Ano com receita: "Em 2025, a rede pagou R$ 457,2 mi da remuneração pela
 * parcela de 70% do Fundeb: 77,8% da receita do Fundeb do ano (R$ 588,0 mi,
 * …)". Ano sem receita (referencia): a adequação contra o último ano.
 */
export function textosFolhaFundeb(f, ano) {
  if (!f || !(Number(f.receita) > 0)) return [];
  const out = [];
  const custo = Number(f.custo_piso_ano) || 0;
  const custoTxt = custo > 0 ? `cerca de ${brlAprox(custo)} no ano (13 salários, pelo piso proporcional à carga)` : "";
  if (!f.referencia) {
    if (f.pago_70 != null && f.parte_70 != null) {
      const meses = Number(f.meses_folha) || 0;
      out.push(`Em ${f.ano_receita}, a rede pagou ${formatBRLCompact(Number(f.pago_70))} da remuneração pela parcela de 70% do Fundeb: ${pct1(f.parte_70)} da receita do Fundeb do ano (${receitaDe(f)}).`
        + (meses > 0 && meses < 12 ? ` A folha do SIOPE tem só ${meses} ${meses === 1 ? "mês" : "meses"} do ano: a parte do ano inteiro é maior.` : ""));
      // #618 (QG-01 da P5): meses que vieram pela metade puxam a parte para baixo
      const inc = f.meses_incompletos ?? [];
      if (inc.length && f.estimada_descartada != null) {
        // #664 (QG-12 da P5): a estimativa passaria de 100% e a declarada não
        const t = faixasMeses(inc);
        out.push(`${t.charAt(0).toUpperCase()}${t.slice(1)} ${inc.length === 1 ? "veio" : "vieram"} pela metade ou ${inc.length === 1 ? "falta" : "faltam"} na folha do SIOPE. `
          + `Com ${inc.length === 1 ? "esse mês" : "esses meses"} no valor de um mês típico, a parte passaria de 100% da receita (${pct1(f.estimada_descartada)}): `
          + `${inc.length === 1 ? "esse mês pode ter sido pago" : "esses meses podem ter sido pagos"} por outra fonte, e a estimativa não vale. Vale a parte declarada, acima.`);
      } else if (inc.length && f.parte_70_estimada != null) {
        const t = faixasMeses(inc);
        out.push(`${t.charAt(0).toUpperCase()}${t.slice(1)} ${inc.length === 1 ? "veio" : "vieram"} pela metade ou ${inc.length === 1 ? "falta" : "faltam"} na folha do SIOPE: a parte acima fica abaixo da real. `
          + `Com ${inc.length === 1 ? "esse mês" : "esses meses"} no valor de um mês típico (a mediana dos meses completos, sem dezembro), a parte seria de cerca de ${pct1(f.parte_70_estimada)} (estimativa).`);
      }
    }
    if (custo > 0 && f.parte_70_com_piso != null)
      out.push(Number(f.parte_70_com_piso) === Number(f.parte_70)
        ? `Pôr todos no piso somaria ${custoTxt}: a parte paga pela parcela de 70% ficaria praticamente a mesma (${pct1(f.parte_70_com_piso)} da receita).`
        : `Pôr todos no piso somaria ${custoTxt}: a parte paga pela parcela de 70% iria a ${pct1(f.parte_70_com_piso)} da receita.`);
    return out;
  }
  out.push(`A receita do Fundeb${ano ? ` de ${ano}` : " deste ano"} ainda não foi publicada: o balanço anual (DCA) sai até 30 de abril do ano seguinte. A última publicada é a de ${f.ano_receita}: ${receitaDe(f)}.`);
  if (custo > 0 && f.parte_custo_piso != null)
    out.push(`Pôr todos no piso custaria ${custoTxt}, o equivalente a ${pct1(f.parte_custo_piso)} da receita do Fundeb de ${f.ano_receita}.`);
  return out;
}


/**
 * #614 (QF-01 da P2): no painel aberto pelo município, onde a rede declarou
 * a folha no ano. "Em 2025, o município declarou a folha por escola em
 * todos os meses (167 escolas). Os números abaixo são de toda a rede
 * municipal: as escolas e o total da Secretaria."
 */
export function textoDeclaracaoRede(rede, ano) {
  const fim = "Os números abaixo são de toda a rede municipal: as escolas e o total da Secretaria.";
  if (!rede) return fim;
  const abre = ano ? `Em ${ano}, o` : "O";
  const esc = Number(rede.escolas_com_folha) || 0;
  if (rede.declaracao === "escola")
    return `${abre} município declarou a folha por escola em todos os meses (${n(esc)} ${esc === 1 ? "escola" : "escolas"}). ${fim}`;
  if (rede.declaracao === "misto")
    return `${abre} município declarou a folha por escola ${quando(rede.meses_escola)} e só no total da Secretaria, sem separar as escolas, ${quando(rede.meses_secretaria)}. ${fim}`;
  return `${abre} município declarou a folha só no total da Secretaria, sem separar as escolas. ${fim}`;
}

/** #614: o endereço do painel da rede pelo município, com o ano. */
export function urlPainelRede(codigoIbge, ano = null) {
  if (!codigoIbge) return null;
  return `/municipio/financeiro?codigo_ibge=${codigoIbge}${ano ? `&ano=${ano}` : ""}`;
}

/**
 * #650 (QG-05 da P5): a declaração parcial provável da rede, em frase. A
 * razão de alunos da rede municipal por profissional do magistério pago no
 * ano, contra o critério (2,5x a mediana das redes da UF ou o corte fixo).
 * @param {{ razao: number, matriculas: number, magisterio: number, mediana?: number, limite: number, base: "uf"|"fixo" }|null} p
 * @param {number|null} ano
 */
export function textoDeclaracaoParcial(p, ano = null) {
  if (!p) return "";
  const n = (v, d = 0) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: d, maximumFractionDigits: d });
  const ref = p.base === "uf"
    ? `mais de 2,5 vezes a mediana das redes municipais da UF (${n(p.mediana, 1)})`
    : "acima de 30, o corte usado quando a UF tem poucas redes com folha";
  return `Declaração parcial provável: ${ano ? `em ${ano}, ` : ""}a folha declarada ao SIOPE tem ${n(p.magisterio)} `
    + `profissionais do magistério para ${n(p.matriculas)} alunos da rede municipal (${n(p.razao, 1)} por profissional, ${ref}). `
    + "Os totais, a folha por aluno e a parte do Fundeb devem estar abaixo dos reais: confira a declaração antes de comparar.";
}

/** #650: a nota neutra da parte do Fundeb fora do comum, ou "". */
export function textoFundebNota(nota) {
  if (nota === "acima_100") return "A parte paga passa de 100% da receita do ano: pode ser saldo do ano anterior ou erro de declaração.";
  if (nota === "abaixo_50") return "A parte paga fica abaixo de 50% da receita do ano: confira a declaração e as outras fontes da folha.";
  return "";
}

/**
 * #659 (QG-10 da P5): por que a folha por aluno da rede inteira difere da
 * conta entre as escolas (#619), em frase.
 * @param {{ matriculas: number, meses_estimados?: number[] }|null} x
 */
export function textoFolhaPorAlunoRede(x) {
  if (!x) return "";
  const est = (x.meses_estimados ?? []).length;
  return `A folha inteira declarada ao SIOPE (escolas, Secretaria e apoio) sobre as ${Number(x.matriculas).toLocaleString("pt-BR")} matrículas da rede municipal`
    + (est ? `, com ${est === 1 ? "o mês pela metade ou que falta" : `os ${est} meses pela metade ou que faltam`} no valor de um mês típico` : "")
    + ". É a conta da comparação das redes."
    // #667 (QG-13 da P5): a mesma marca e o mesmo corte da comparação
    + (x.estimativa_fragil ? ` A estimativa soma ${textoPesoRede(x).replace("+", "")} à declarada, acima do corte de ${x.fragil_min_peso ?? 10}%: é uma estimativa frágil, como na comparação.` : "")
    + " A folha por aluno entre as escolas, mais abaixo, é outra conta: a mediana das escolas, só nos meses completos e sem a Secretaria.";
}

/** #667: o peso da estimativa da rede ("+18,2%"), vazio sem mês estimado. */
export function textoPesoRede(x) {
  if (x?.peso_estimativa == null || !(x.meses_estimados ?? []).length) return "";
  return `+${Number(x.peso_estimativa).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 })}%`;
}

/**
 * #675 (QG-17 da P5): as escolas municipais do Censo com e sem folha no ano.
 * "6 de 15 escolas municipais com folha declarada (48% das matrículas)."
 */
export function textoEscolasComFolha(x) {
  if (!x?.escolas) return "";
  const pctCom = x.matriculas ? Math.round(100 - (100 * x.matriculas_sem) / x.matriculas) : 100;
  return `${x.com_folha} de ${x.escolas} ${x.escolas === 1 ? "escola municipal" : "escolas municipais"} do Censo com folha declarada no ano (${pctCom}% das matrículas).`;
}

/** #675: o aviso junto da folha por aluno entre as escolas (só acima do corte). */
export function textoAvisoSemFolha(x) {
  if (!x?.aviso) return "";
  const n = x.escolas - x.com_folha;
  return `${n} ${n === 1 ? "escola municipal, com" : "escolas municipais, com"} ${Number(x.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}% das matrículas, ${n === 1 ? "não tem" : "não têm"} nenhuma linha na folha do SIOPE.`
    + " Os profissionais delas devem estar lançados nas escolas que aparecem: a folha por aluno destas fica acima da real, e a comparação entre as escolas não descreve a rede.";
}

/** #659: a comparação das redes da UF com esta rede destacada. */
export function urlCompararRedes(x, codigoIbge) {
  return `/municipio/comparar-redes?uf=${x.uf}&ano=${x.ano}&destaque=${codigoIbge}`;
}
