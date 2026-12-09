# Ollama local na NVIDIA, Xorg só na Intel (ubaxala, 2026-12-09)

O objetivo é deixar a GPU NVIDIA inteira para o Ollama (CUDA) e o Xorg só na
GPU Intel, para usar o Ollama local como opção de inferência do EduMaps.
Vale para o host `ubaxala` (Razer, Debian 13): não é deploy, não vai ao LXC.

## O ambiente antes da mudança

| Item | Valor |
|---|---|
| GPUs | Intel UHD 630 (`00:02.0`, `i915`) e NVIDIA RTX 2080 Max-Q (`01:00.0`, `nvidia` 550.163.01, pacotes do Debian) |
| UUID da NVIDIA | `GPU-a1939ca0-65eb-9b82-b18d-025990516fef` (`nvidia-smi -L`) |
| Sessão | X11, GDM; nenhum `xorg.conf`; `/usr/share/X11/xorg.conf.d/nvidia-drm-outputclass.conf` carrega o driver X da NVIDIA |
| Render | já na Intel (`glxinfo`: Mesa Intel UHD 630) |
| NVIDIA no Xorg | provider secundário `NVIDIA-G0` (4 MiB; o Xorg aparecia no `nvidia-smi`); a NVIDIA tem as saídas `HDMI-1-0`, `DP-1-0`, `DP-1-1` |
| `PrimaryGPU` | só nos quirks da Apple (`10-quirks.conf`): sem conflito |
| PRIME | sem `prime-select`, `optimus-manager` ou `envycontrol`; só `switcheroo-control` |
| Ollama | 0.34.3, unidade systemd com `override.conf` (usuário `itaipu`, `OLLAMA_CONTEXT_LENGTH=16384`, `OLLAMA_HOST=0.0.0.0:11434`, modelos em `/home/itaipu/ollama-models`); já usava CUDA0 |
| Gargalo real | a VRAM: o `granite4.1:8b` com 16.384 de contexto punha 10 de 34 camadas na GPU (KV cache de 2 GB) e o resto na CPU |

## O que mudou (dois arquivos novos)

Sem pacote novo e sem mudança no BIOS. Os dois foram criados pelo script
`~/bin/claude/gpu-ollama.sh` (o conteúdo está abaixo), rodado com `sudo`
pelo developer.

### `/etc/X11/xorg.conf.d/20-intel-somente.conf`

```
# EduMaps (Ollama local): o Xorg só na GPU Intel; a NVIDIA fica livre para o CUDA.
# Efeito colateral: HDMI e mini-DP (ligados à NVIDIA) deixam de funcionar.
# Desfazer: apagar este arquivo e entrar de novo na sessão.
Section "ServerFlags"
    Option "AutoAddGPU" "off"
EndSection

Section "Device"
    Identifier "Intel"
    Driver     "modesetting"
    BusID      "PCI:0:2:0"
EndSection
```

`AutoAddGPU off` impede o Xorg de pôr a NVIDIA como GPU secundária. O
`Device` fixa a Intel com o `modesetting`, que já era o driver em uso.

**Efeito colateral aceito pelo developer:** o HDMI e o mini-DP saem da
NVIDIA e deixam de funcionar no X11. As saídas `DP-1`/`DP-2` (da Intel)
continuam.

### `/etc/systemd/system/ollama.service.d/20-gpu.conf`

```
# EduMaps (Ollama local): só a NVIDIA (por UUID) e menos VRAM no KV cache.
[Service]
Environment="CUDA_VISIBLE_DEVICES=GPU-a1939ca0-65eb-9b82-b18d-025990516fef"
Environment="OLLAMA_FLASH_ATTENTION=1"
Environment="OLLAMA_KV_CACHE_TYPE=q8_0"
```

O `override.conf` existente não mudou. O contexto segue em 16.384.

## Validação (2026-12-09, depois do reboot)

| Critério | Resultado |
|---|---|
| `glxinfo \| grep "OpenGL renderer"` | `Mesa Intel(R) UHD Graphics 630 (CFL GT2)`, direct rendering ✅ |
| `nvidia-smi` sem processo do Xorg | "No running processes found"; `xrandr --listproviders` só com o `modesetting` ✅ |
| Ollama na NVIDIA por UUID, sem erro de CUDA | `inference compute ... filter_id=GPU-a1939ca0-... library=CUDA name=CUDA0 ... available="7.7 GiB"` ✅ |
| Desktop depois do reboot | X11 com o glamor na Intel; sem llvmpipe ✅ |

O ganho de VRAM, com o `granite4.1:8b` e o contexto de 16.384:

| | Antes | Depois |
|---|---|---|
| Camadas na GPU | 10 de 34 | **41 de 41** (`100% GPU`) |
| KV cache | 2.048 MiB (f16) | 1.360 MiB (q8_0, flash attention) |
| VRAM usada | ~5,2 GB de modelo, o resto na CPU | 6,5 de 8 GB |
| Geração | parte na CPU (~495% de CPU) | ~53 tokens/s |

## Desfazer

```
sudo bash ~/bin/claude/gpu-ollama.sh --reverter   # apaga os dois arquivos e reinicia o Ollama
```

Depois, sair da sessão e entrar de novo (ou reiniciar). Sem o script, dá no
mesmo apagar os dois arquivos, rodar `systemctl daemon-reload` e `systemctl
restart ollama`, e entrar de novo na sessão.

## O script (`~/bin/claude/gpu-ollama.sh`)

```bash
#!/bin/bash
# EduMaps — Ollama local na NVIDIA, Xorg só na Intel (2026-12-09).
#   sudo bash gpu-ollama.sh             aplica
#   sudo bash gpu-ollama.sh --reverter  desfaz (apaga os dois arquivos)
# Não instala pacote nem mexe no BIOS. Não reinicia o display: depois de
# aplicar (ou reverter), saia da sessão e entre de novo (ou reinicie).
set -euo pipefail

XORG=/etc/X11/xorg.conf.d/20-intel-somente.conf
DROPIN=/etc/systemd/system/ollama.service.d/20-gpu.conf
UUID=GPU-a1939ca0-65eb-9b82-b18d-025990516fef

[ "$(id -u)" = 0 ] || { echo "rode com sudo" >&2; exit 1; }

if [ "${1:-}" = "--reverter" ]; then
  rm -fv "$XORG" "$DROPIN"
  systemctl daemon-reload
  systemctl restart ollama
  echo "Revertido. Saia da sessão e entre de novo para o Xorg voltar a carregar a NVIDIA."
  exit 0
fi

# confere que a GPU do UUID é a que está no sistema (nada às cegas)
nvidia-smi -L | grep -q "$UUID" || { echo "UUID $UUID não encontrado em nvidia-smi -L" >&2; exit 1; }
for f in "$XORG" "$DROPIN"; do
  [ -e "$f" ] && { echo "$f já existe; não sobrescrevo. Confira e apague antes." >&2; exit 1; }
done

install -d -m 755 /etc/X11/xorg.conf.d /etc/systemd/system/ollama.service.d

cat > "$XORG" <<'EOF'
(o conteúdo de 20-intel-somente.conf, acima)
EOF

cat > "$DROPIN" <<EOF
(o conteúdo de 20-gpu.conf, acima)
EOF

chmod 644 "$XORG" "$DROPIN"
systemctl daemon-reload
systemctl restart ollama
```

## Notas

- **Depois de reiniciar o `ubaxala`, a stack local não volta sozinha.**
  - Religar os contêineres com `docker start` (sem recriar).
  - Recriar o banco de CI com `EDUMAPS_CI_PORT=55432 db/fixtures/ci_db.sh up`: o certificado dele fica em `/tmp/edumaps-ci`, que o reboot apaga.
  - Se o Docker já tiver tentado subir o `edumaps-ci-db`, ele recria `ca.crt` como diretório de root. Apagar com `docker run --rm -v /tmp:/t alpine:3 rm -rf /t/edumaps-ci` antes.
- **Modelos maiores:** o `qwen3.5:9b` (6,6 GB) com 16.384 de contexto pode não caber inteiro. O próximo ajuste é o contexto (8.192), medido com `ollama ps` (coluna PROCESSOR).
