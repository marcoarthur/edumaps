// e2e/demo/lib/fala.js
//
// A narração dos demos (#978): a fala de cada passo, sintetizada pelo Kokoro
// (kokoro-fastapi, API /v1/audio/speech) que o run.sh sobe em 127.0.0.1.
// O áudio de um texto não muda: fica em cache pelo hash da voz, da velocidade
// e do texto, em e2e-demo-output/.falas/. A duração sai do cabeçalho do WAV.
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";

export const NARRACAO = process.env.DEMO_NARRACAO !== "0";
export const VOZ = process.env.DEMO_VOZ || "pf_dora";
const VELOCIDADE = Number(process.env.DEMO_VELOCIDADE || 1);
const URL_TTS = (process.env.DEMO_TTS_URL || "http://127.0.0.1:8880") + "/v1/audio/speech";

/** O texto do roteiro, limpo para a voz (sem aspas nem símbolos). */
export function paraFala(texto) {
  return texto
    .replace(/[✓→←]/g, "")
    .replace(/["“”]/g, "")
    .replace(/\bR\$\s?/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

/** Duração em ms de um WAV PCM (procura o bloco "data"). */
export function duracaoWav(buf) {
  if (buf.toString("ascii", 0, 4) !== "RIFF" || buf.toString("ascii", 8, 12) !== "WAVE") throw new Error("fala: o áudio não é WAV");
  let byteRate = 0;
  for (let i = 12; i + 8 <= buf.length; ) {
    const id = buf.toString("ascii", i, i + 4);
    let tam = buf.readUInt32LE(i + 4);
    if (id === "fmt ") byteRate = buf.readUInt32LE(i + 16);
    if (id === "data") {
      // Em streaming o tamanho pode vir como 0 ou 0xFFFFFFFF: usa o resto do arquivo.
      if (!tam || tam === 0xffffffff || i + 8 + tam > buf.length) tam = buf.length - i - 8;
      return Math.round((tam / byteRate) * 1000);
    }
    i += 8 + tam + (tam % 2);
  }
  throw new Error("fala: WAV sem o bloco de dados");
}

/**
 * Sintetiza (ou lê do cache) a fala de um texto.
 * @returns {Promise<{arquivo: string, dur_ms: number, texto: string}>}
 */
export async function sintetizar(texto, dirCache) {
  const fala = paraFala(texto);
  const chave = crypto.createHash("sha1").update(`${VOZ}|${VELOCIDADE}|${fala}`).digest("hex");
  fs.mkdirSync(dirCache, { recursive: true });
  const arquivo = path.join(dirCache, `${chave}.wav`);
  if (!fs.existsSync(arquivo)) {
    const r = await fetch(URL_TTS, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ model: "kokoro", voice: VOZ, lang_code: "p", speed: VELOCIDADE, response_format: "wav", input: fala }),
    });
    if (!r.ok) throw new Error(`fala: o Kokoro respondeu ${r.status} (${await r.text()})`);
    const tmp = `${arquivo}.${process.pid}.tmp`;
    fs.writeFileSync(tmp, Buffer.from(await r.arrayBuffer()));
    fs.renameSync(tmp, arquivo);
  }
  return { arquivo, dur_ms: duracaoWav(fs.readFileSync(arquivo)), texto: fala };
}

/** Legendas SRT a partir das falas ({t_ms, dur_ms, texto}). */
export function srt(falas) {
  const hms = (ms) => {
    const h = Math.floor(ms / 3_600_000);
    const m = Math.floor((ms % 3_600_000) / 60_000);
    const s = Math.floor((ms % 60_000) / 1000);
    const r = ms % 1000;
    const p = (n, k = 2) => String(n).padStart(k, "0");
    return `${p(h)}:${p(m)}:${p(s)},${p(r, 3)}`;
  };
  return falas.map((f, i) => `${i + 1}\n${hms(f.t_ms)} --> ${hms(f.t_ms + f.dur_ms)}\n${f.texto}\n`).join("\n");
}
