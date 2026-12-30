// e2e/demo/gestor-calendario.spec.js
//
// Demo (#1153, rodada DN): a diretora abre o calendário da escola e vê, numa
// página, o que vence este mês: a ação do plano atrasada no alto, a reunião do
// conselho e a próxima ação, por semana. Dados fictícios do seed
// (backend/script/e2e_demo.pl, demo gestor-calendario), com as datas relativas
// ao dia da gravação.
import { test, expect } from "./lib/demo.js";

test("gestor-calendario @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "O calendário da escola: o que vence este mês",
    descricao:
      "A diretora vê numa página os prazos que a escola já tem no EduMaps: o atrasado no alto, com o link, e o resto por semana (o plano de gestão, a reunião do conselho). Ela filtra por tipo e leva tudo à agenda do celular. O calendário não cria prazo novo.",
    funcionalidade: "O calendário da escola e da rede",
    publicos: ["gestor"],
  });

  // Cena 1 — A frase do alto.
  await demo.cena("O que vence este mês?", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/calendario", "A diretora abre o calendário da escola.");
  const pagina = page.getByTestId("gestor-calendario");
  await expect(pagina.getByRole("heading", { name: "O calendário da escola" })).toBeVisible();
  const frase = pagina.getByTestId("resposta-frase").first();
  await expect(frase).toContainText("atrasad");
  await demo.destacar(frase, "No alto, a resposta: um prazo atrasado, o que vence no mês e qual é o próximo.", 4);

  // Cena 2 — O atrasado e o resto por semana.
  await demo.cena("O atrasado no alto", "Qualquer que seja o mês");
  const atrasados = page.getByTestId("calendario-atrasados");
  await expect(atrasados).toContainText("Comprar os livros do cantinho de leitura");
  await demo.destacar(atrasados, "A compra dos livros, do plano de gestão, passou do prazo: fica no alto, com o link para a ação.", 4);
  const reuniao = page.getByTestId("calendario-item").filter({ hasText: "Reunião do conselho escolar" });
  await expect(reuniao).toBeVisible();
  await demo.destacar(reuniao, "A reunião do conselho, agendada no EduMaps, aparece na semana dela.", 3);
  const formacao = page.getByTestId("calendario-item").filter({ hasText: "Formar os professores" });
  await expect(formacao).toBeVisible();
  await demo.destacar(formacao, "E a próxima ação do plano, no prazo: a situação vem em palavras, pela regra do plano.", 3);

  // Cena 3 — O filtro e a agenda.
  await demo.cena("Só as reuniões, e a agenda do celular", "O calendário não cria prazo novo");
  const filtro = page.getByTestId("calendario-filtro");
  await expect(filtro).toBeVisible();
  await demo.destacar(filtro, "Ela pode mostrar só um tipo de prazo, como as reuniões ou o plano.", 3);
  await demo.destacar(page.getByTestId("calendario-ics"), "E baixar o arquivo da agenda, que leva os prazos ao calendário do celular.", 3);
  await demo.destacar(page.getByTestId("calendario-nota"),
    "Para mudar um prazo, ela abre o item: o calendário só junta o que já está no EduMaps.", 3.5);
  await demo.pausa(1);
});
