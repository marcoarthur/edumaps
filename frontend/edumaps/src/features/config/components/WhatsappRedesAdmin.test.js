import { describe, it, expect } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import WhatsappRedesAdmin from "./WhatsappRedesAdmin.svelte";

describe("WhatsappRedesAdmin (#1032)", () => {
  it("lista as redes e suspende com motivo", async () => {
    let suspensa = null;
    let redes = [{ tp_dependencia: 3, co_municipio: 1100015, municipio: "Alta Floresta D'Oeste", uf: "RO",
                   numero_exibicao: "+55 69 99999-0000", ligado: true, suspenso_em: null, suspenso_motivo: null }];
    server.use(
      http.get("/api/admin/canais/whatsapp-redes", () => HttpResponse.json({ redes, precos: {} })),
      http.post("/api/admin/canais/whatsapp-redes/:tp/:mun/suspender", async ({ params, request }) => {
        suspensa = { ...params, ...(await request.json()) };
        redes = [{ ...redes[0], ligado: false, suspenso_em: "2026-12-21T10:00:00Z", suspenso_motivo: suspensa.motivo }];
        return HttpResponse.json({ ok: 1 });
      }),
    );
    render(WhatsappRedesAdmin);
    expect(await screen.findByText("Rede municipal de Alta Floresta D'Oeste/RO")).toBeInTheDocument();
    expect(screen.getByTestId("wa-rede")).toHaveTextContent("ligada");
    await fireEvent.click(screen.getByRole("button", { name: "Suspender" }));
    await fireEvent.click(screen.getAllByRole("button", { name: "Suspender" }).at(-1));
    expect(await screen.findByText("Informe o motivo da suspensão.")).toBeInTheDocument();
    await fireEvent.input(screen.getByLabelText(/Motivo/), { target: { value: "Reclamação de spam." } });
    await fireEvent.click(screen.getAllByRole("button", { name: "Suspender" }).at(-1));
    await waitFor(() => expect(suspensa).toMatchObject({ tp: "3", mun: "1100015", motivo: "Reclamação de spam." }));
    expect(await screen.findByText(/suspensa: Reclamação de spam\./)).toBeInTheDocument();
  });
});
