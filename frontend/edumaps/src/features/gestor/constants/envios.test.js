// src/features/gestor/constants/envios.test.js
import { describe, it, expect } from "vitest";
import { ApiError } from "@/shared/api/client.js";
import {
  OPERACOES,
  seloEnvio,
  mensagemMotivo,
  mensagemErroEnvio,
  localParaIsoUtc,
} from "./envios.js";

describe("constants/envios", () => {
  it("tem as seis operações do contrato", () => {
    expect(OPERACOES.map((o) => o.valor)).toEqual([
      "aviso",
      "informacao",
      "pedido",
      "convite",
      "lembrete",
      "alerta",
    ]);
  });

  it("selo do pausado_cota diz que é a cota do dia", () => {
    expect(seloEnvio("pausado_cota").rotulo).toBe("Pausado (cota do dia)");
    expect(seloEnvio("xyz").rotulo).toBe("xyz");
  });

  it("tem mensagem para todos os motivos do 409", () => {
    for (const motivo of [
      "status",
      "smtp_indisponivel",
      "envio_desligado",
      "escola_suspensa",
      "alvo_inexistente",
      "sem_destinatarios",
      "acima_do_teto",
      "cota_insuficiente",
      "sem_email_gestor",
    ]) {
      expect(mensagemMotivo({ motivo })).toBeTruthy();
    }
    expect(mensagemMotivo({ motivo: "cota_insuficiente", saldo: 3 })).toContain("restam 3");
    expect(mensagemMotivo({ motivo: "acima_do_teto", teto: 10 })).toContain("10 destinatários");
    expect(mensagemMotivo({ motivo: "outro" })).toBeNull();
  });

  it("mensagemErroEnvio: 401 → null, 409 desconhecido usa a mensagem do servidor", () => {
    expect(mensagemErroEnvio(new ApiError("x", { status: 401 }))).toBeNull();
    expect(mensagemErroEnvio(new ApiError("Do servidor", { status: 409, data: {} }))).toBe("Do servidor");
    expect(mensagemErroEnvio(new Error("rede"), "padrão")).toBe("padrão");
  });

  it("converte datetime-local (hora local) para ISO UTC sem milissegundos", () => {
    const valor = "2026-11-03T08:30";
    const esperado = new Date(2026, 10, 3, 8, 30).toISOString().replace(".000Z", "Z");
    expect(localParaIsoUtc(valor)).toBe(esperado);
    expect(localParaIsoUtc("")).toBeNull();
    expect(localParaIsoUtc("lixo")).toBeNull();
  });
});

// #1181: a frase "chegou a quem" e os plurais
import { fraseEnvio, plural } from "./envios.js";

const env = (status, c, extra = {}) => ({ status, contadores: c, ...extra });

describe("fraseEnvio (#1181)", () => {
  it("rascunho não tem frase", () => {
    expect(fraseEnvio(env("rascunho", {}))).toBeNull();
    expect(fraseEnvio(null)).toBeNull();
  });
  it("concluído, com ignorados e saídas", () => {
    const f = fraseEnvio(env("concluido", { destinatarios: 120, enviados: 117, falhas: 0, ignorados: 3, optouts: 1 }));
    expect(f.texto).toBe("Saiu para 117 das 120 pessoas. 3 pessoas ficaram de fora por ter saído da lista ou ter os dados removidos antes do envio. 1 pessoa saiu da lista a partir deste envio.");
    expect(f.falhas).toBe(0);
  });
  it("uma pessoa só", () => {
    expect(fraseEnvio(env("concluido", { destinatarios: 1, enviados: 1 })).texto).toBe("Saiu para 1 da 1 pessoa.");
  });
  it("em andamento, pausado e cancelado", () => {
    expect(fraseEnvio(env("enviando", { destinatarios: 50, enviados: 20 })).texto).toMatch(/^Já saiu para 20 das 50 pessoas; o resto sai aos poucos/);
    expect(fraseEnvio(env("pausado_cota", { destinatarios: 50, enviados: 40 })).texto).toMatch(/o resto sai amanhã/);
    expect(fraseEnvio(env("cancelado", { destinatarios: 50, enviados: 10, falhas: 2 })).texto)
      .toBe("Cancelado: saiu para 10 das 50 pessoas; 38 pessoas não recebem mais. 2 falharam: o e-mail ou o contato pode estar errado.");
  });
  it("agendado diz quando", () => {
    expect(fraseEnvio(env("agendado", { destinatarios: 0 }, { agendado_para: "2027-01-10T12:00:00Z" })).texto).toMatch(/^Sai em .*2027.*\.$/);
  });
  it("plural", () => {
    expect(plural(1, "pessoa", "pessoas")).toBe("1 pessoa");
    expect(plural(0, "pessoa", "pessoas")).toBe("0 pessoas");
  });
});
