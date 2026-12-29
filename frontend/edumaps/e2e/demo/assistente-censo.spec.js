// e2e/demo/assistente-censo.spec.js
//
// Demo (#1095, rodada AC): a diretora pergunta ao Assistente do Censo pela
// escola dela. O IDEB e os alunos saem das consultas prontas (as mesmas dos
// painéis), a conferência mostra todas as consultas, e a nota manda conferir
// no painel. @analytics: o Assistente responde do serviço R do Docker local,
// com dados públicos reais de uma escola de Taubaté (SP), e o texto é do
// modelo local (Ollama). A conta da diretora é fictícia.
import { test, expect } from "./lib/demo.js";

test("assistente-censo @demo @analytics", async ({ demo, page }) => {
  test.setTimeout(720_000);
  demo.meta({
    titulo: "Perguntar ao Assistente do Censo pela minha escola",
    descricao:
      "A diretora pergunta em português o IDEB da escola e os alunos de cada etapa. O Assistente responde com as mesmas consultas dos painéis, mostra cada consulta para conferência e avisa quando um número não vem delas.",
    funcionalidade: "Assistente do Censo",
    publicos: ["gestor"],
  });

  const respostas = page.getByTestId("chat-resposta");
  const pergunta = page.getByRole("textbox", { name: "Pergunta para o Assistente do Censo" });
  const perguntar = async (texto, narracao) => {
    const antes = await respostas.count();
    await demo.digitar(pergunta, texto, narracao);
    await demo.clicar(page.getByRole("button", { name: "Enviar pergunta" }), "Ela envia a pergunta.");
    await expect(respostas).toHaveCount(antes + 1, { timeout: 300_000 });
    return respostas.nth(antes);
  };

  // Cena 1 — Onde fica.
  await demo.cena("O Assistente do Censo", "Diretora (demonstração), dados públicos reais");
  await demo.ir("/chat/censo", "A diretora abre o Assistente do Censo.");
  await demo.destacar(page.getByTestId("chat-escopo"), "As perguntas valem para a escola dela e o município, que vêm da conta.", 2.5);

  // Cena 2 — O IDEB.
  await demo.cena("O IDEB da escola e o da rede", "A mesma fonte dos painéis");
  const ideb = await perguntar(
    "Qual o IDEB da minha escola na última edição, e como ele se compara com o da rede municipal?",
    "Ela pergunta o IDEB da escola, para a reunião de pais.",
  );
  await demo.destacar(ideb, "O IDEB da escola, o oficial da rede e a edição, das mesmas consultas dos painéis.", 3);
  const sql = page.getByText("Ver SQL executado").last();
  await demo.clicar(sql, "Embaixo, a consulta que trouxe os números, para conferir.");
  await demo.pausa(1.5);

  // Cena 3 — Os alunos.
  await demo.cena("A matrícula da escola", "A série das edições do Censo");
  const alunos = await perguntar(
    "A matrícula da minha escola caiu nas últimas edições do Censo?",
    "Depois, ela pergunta se a matrícula caiu.",
  );
  await demo.destacar(alunos, "A matrícula de cada edição, da mesma série do painel.", 3);
  // o aviso aparece quando o modelo escreve um número que não veio das
  // consultas (o modelo local às vezes calcula ou inventa um)
  const aviso = page.getByTestId("chat-numeros-sem-fonte").last();
  if (await aviso.count()) {
    await demo.destacar(aviso, "Aqui o modelo escreveu um número que não veio de nenhuma consulta, e a tela avisa qual é.", 3);
  }
  const consultas = page.getByTestId("chat-consultas").last();
  if (await consultas.count()) {
    await demo.clicar(consultas.locator("summary"), "Quando há mais de uma consulta, a conferência lista todas.");
    await demo.pausa(1.5);
  }

  // Cena 4 — Conferir.
  await demo.cena("Conferir antes de usar", "O painel é a referência");
  await demo.destacar(page.getByTestId("chat-llm").last(), "A resposta diz qual modelo respondeu: aqui, o modelo local.", 2);
  await demo.destacar(page.getByTestId("chat-nota-painel").last(), "E lembra que o painel da escola é a referência.", 2.5);
  demo.nota("O aviso amarelo só aparece quando a resposta traz um número que não veio de nenhuma consulta. Se o modelo não redigir, a tela mostra a tabela do resultado.");
  await demo.pausa(1);
});
