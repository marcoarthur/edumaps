# Nota técnica 406: os envios dizem a quem chegou (#1181)

Ciclo de 2027-01-02, à tarde (modo autônomo, merge com o CI verde). Uma rodada de personas (EV) e um PR, mergeado com o CI verde. O LXC segue fora até ~2027-01-06.

## O que foi construído

| PR | Issue | Entrega |
|---|---|---|
| #1182 | #1181 | O detalhe do envio responde a quem chegou, com o atalho para as falhas; a página "Envios às listas", com o nome da escola; a coluna E-mail só no e-mail; os plurais; o rodapé do e-mail sem "escola Escola"; o demo `gestor-envios` |

### A frase

`fraseEnvio(envio)`, em `constants/envios.js`, é pura. Lê os contadores que a API já devolve (`destinatarios`, `enviados`, `falhas`, `ignorados`, `optouts`) e monta a frase conforme o estado:

| Estado | A frase diz |
|---|---|
| agendado | quando sai |
| enviando | quantas já saíram, e que o resto sai aos poucos |
| pausado pela cota | quantas já saíram, e que o resto sai amanhã |
| suspenso | quantas saíram antes da suspensão |
| cancelado | quantas saíram, e quantas não recebem mais: as que não foram enviadas nem falharam nem ficaram de fora |
| concluído | a quantas chegou |

Devolve também `falhas`, para a tela mostrar "Ver quem falhou", que aplica o filtro "Falharam" da tabela. Quadros com zero saem; Destinatários e Enviados ficam sempre (D-EV-1).

- O verbo é "saiu para", não "chegou a". O sistema sabe que o servidor de e-mail aceitou a mensagem, não que ela foi lida (não há rastreio de abertura, por decisão).

### O rodapé

`_envelope` escrevia `na lista "%s" da escola %s`, e o nome da escola quase sempre começa por "Escola". O nome passou para parênteses. Artigo e gênero variam ("Colégio", "EMEF", "Centro"), e os parênteses não dependem de nenhum dos dois.

### O demo

`gestor-envios` monta no banco de fixtures:
- a lista "Famílias do 5º ano", criada pelo `Canal->criar_lista`;
- 24 contatos fictícios em `exemplo.test`;
- o aviso de uma semana atrás, já concluído: 21 enviados, 2 com falha (550) e 1 que saiu da lista.

O e-mail da plataforma é fictício (`smtp.exemplo.test`, como no demo `rede-convites`), para a página não abrir com "e-mail indisponível". O vídeo vai até a prévia, sem disparar, e o backend do demo não tem worker.

## Armadilhas

- `getByLabel("Mensagem")` casa também a prévia (`aria-label="Prévia da mensagem"`): o demo usa `getByRole("textbox", { exact: true })`.
- `t/04-api/canais/envios.t` não roda no banco local: a versão do schema do Minion no banco local é mais nova que a do Mojo::Pg do host. O CI rodou e passou.

## Testes

- vitest: 277 arquivos e 2233 testes passam; o build passa.
- `t/02-models/canal_envio.t` passa com o rodapé novo.
- Demo `gestor-envios` (70 s narrado).
- CI verde; imagens locais reconstruídas, md5 do `Envios.pm` e o bundle conferidos, as duas filas de pé.

## Pendências

- Na prévia do demo, o link de saída aparece relativo (`/privacidade/sair/…`). Fica para conferir no LXC com o `public_base_url` real.
- O cabeçalho com seis links segue como detalhe.
