package EduMaps::Config::Ajuda;
use strict;
use warnings;
use utf8;

# #887: a ajuda do Painel de Configuração, item a item. Servida só pela API
# de admin (GET /api/admin/config/ajuda) e montada sobre a árvore da
# AppConfig (Roles::Business::Config::AppConfig::config_ajuda). Todo item da
# árvore tem de ter uma entrada aqui: t/02-models/config_ajuda.t falha se
# faltar.
#
# Por item: o_que (o que faz), quando (quando mexer), padrao (o valor sem
# configuração, se houver) e cuidado (o risco ou o que observar, se houver).
# Texto para o administrador da instalação: sem jargão de código.

our %CATEGORIAS = (
  sistema       => 'Dados gerais da instalação. Ainda em preparação: os itens aparecem com o selo "Em breve" e não têm efeito.',
  integracoes   => 'Serviços externos que o EduMaps usa: o portal de dados abertos, o modelo de linguagem do Assistente do Censo e o bot do Telegram que avisa a administração.',
  canais        => 'Como o EduMaps fala com a comunidade escolar: e-mail, WhatsApp e Telegram, a inscrição nas listas pelo QR, o prazo de guarda dos dados pessoais e os limites dos envios.',
  aparencia     => 'O visual da plataforma. Ainda em preparação.',
  comportamento => 'Parâmetros que mudam o que as telas mostram, como os limites dos alertas do dinheiro da escola.',
  outros        => 'Reservado para itens futuros.',
);

our %GRUPOS = (
  dados_gov        => 'A vigia diária do Portal Brasileiro de Dados Abertos (dados.gov.br). Todo dia às 03:00, procura os conjuntos novos ou atualizados que interessam à educação, dá uma nota de 0 a 100 a cada um, com o motivo, e avisa a administração pelo Telegram quando há candidato forte (70 ou mais). Nada é baixado: incluir uma fonte é decisão humana.',
  osm              => 'O serviço do OpenStreetMap (Overpass) que a busca do entorno das escolas consulta. Com mais de um servidor na lista, quando o primeiro cai, a busca passa ao seguinte, em vez de falhar.',
  assistant_censo  => 'O modelo de linguagem que responde às perguntas do Assistente do Censo e confere as ações dos planos com as normas do PDDE. No provedor "auto", o EduMaps usa o modelo local (Ollama) quando ele está no ar e, senão, o provedor remoto com a chave abaixo.',
  bot_telegram     => 'O bot que manda avisos internos para a administração (cargas de dados, falhas, novas fontes candidatas). É diferente do bot público que confirma o telefone dos inscritos nas listas.',
  canais_email     => 'O servidor de e-mail que o EduMaps usa para mandar a redefinição de senha dos gestores, a confirmação dos inscritos, os resumos diários dos planos e os envios para as listas. Sem ele, nenhum e-mail sai.',
  canais_whatsapp  => 'O WhatsApp como canal de contato. No modo "link", o EduMaps só gera o link wa.me e a pessoa envia do próprio telefone; no modo "cloud", envia de verdade pela API oficial da Meta.',
  canais_telegram  => 'O bot público do Telegram que confirma o telefone de quem se inscreve nas listas pelo QR. É outro bot, diferente do de avisos internos.',
  canais_inscricao => 'A página pública em que a comunidade se inscreve nas listas da escola, aberta pelo QR. Desligada, o QR leva a uma página inexistente.',
  canais_retencao  => 'A guarda dos dados pessoais (LGPD). Uma rotina diária apaga o que não é mais necessário e anonimiza quem nunca confirmou ou está em lista desativada há muito tempo.',
  canais_envio     => 'Os envios de e-mail que os gestores fazem para as listas da escola: o ritmo, a cota diária e o tamanho máximo. Logo abaixo do item ficam o volume por escola e a suspensão de uma escola.',
  canais_whatsapp_rede => 'O preço de cada mensagem do WhatsApp, por categoria, para a estimativa do gasto de cada rede. A conta e o pagamento são da rede, direto com a Meta.',
  dinheiro         => 'Os limites que decidem quando o dinheiro da escola e da rede aparece como alerta: o saldo do PDDE parado e a execução orçamentária baixa.',
);

our %ITENS = (
  # ------------------------------------------------------------ sistema
  'system.installation_name' => {
    o_que  => 'O nome da instalação, para o cabeçalho e os e-mails (por exemplo, o nome da rede).',
    quando => 'Quando o item estiver disponível, ao instalar o EduMaps para uma rede.',
    cuidado => 'Em breve: hoje ainda não tem efeito.',
  },
  'system.timezone' => {
    o_que  => 'O fuso das datas e horas mostradas aos gestores.',
    quando => 'Só se a instalação atende uma rede fora do horário de Brasília.',
    padrao => 'America/Sao_Paulo (as rotinas diárias já usam este fuso).',
    cuidado => 'Em breve: hoje ainda não tem efeito.',
  },

  # ------------------------------------------------------------ dados.gov.br
  'integrations.dados_gov.api_key' => {
    o_que  => 'A chave que autoriza o EduMaps a consultar o catálogo do dados.gov.br. Sem ela, a vigia diária não consulta nada e registra "sem chave".',
    quando => 'Uma vez, ao ligar a vigia, e de novo se a chave for revogada ou trocada no portal.',
    cuidado => 'A chave é pessoal: quem a gera entra no dados.gov.br com a própria conta gov.br e abre "Minha Conta". Fica cifrada e nunca é mostrada de volta; para trocar, grave a nova.',
  },
  'integrations.osm.overpass_urls' => {
    o_que  => 'Os servidores do Overpass que a busca do entorno usa, em ordem. Quando o primeiro não responde depois de 3 tentativas, a busca passa ao próximo, e o log diz qual respondeu.',
    quando => 'Quando o servidor de sempre fica fora do ar por horas (em 21 e 22/12/2026 foram cerca de 19 horas), ou para pôr um servidor próprio na frente.',
    padrao => 'Só https://overpass-api.de/api/interpreter.',
    cuidado => 'Cada servidor público tem a sua política de uso: confira se ela permite o volume da instalação. Só endereços https; até 5. Os equipamentos já buscados não mudam com o servidor.',
  },
  'integrations.dados_gov.enabled' => {
    o_que  => 'Liga ou desliga a vigia diária das 03:00.',
    quando => 'Para pausar a vigia (por exemplo, se o portal estiver instável) sem apagar a chave.',
    padrao => 'Ligado.',
    cuidado => 'A mudança vale a partir da execução seguinte, sem reiniciar nada. Ao religar, a vigia coleta desde a última execução que deu certo.',
  },

  # ------------------------------------------------------------ Assistente do Censo
  'integrations.assistant_censo.api_key' => {
    o_que  => 'A chave da conta no provedor de linguagem remoto (Gemini, OpenAI ou Groq) que responde ao Assistente do Censo quando o modelo local não está no ar.',
    quando => 'Ao contratar ou trocar o provedor remoto, ou se a chave vazar.',
    cuidado => 'Cada pergunta respondida pelo provedor remoto consome a cota da conta. A chave fica cifrada e nunca é mostrada de volta.',
  },
  'integrations.assistant_censo.provider' => {
    o_que  => 'Quem responde: "auto" (o modelo local se estiver no ar, senão o remoto), "ollama" (só o local) ou um provedor remoto fixo (gemini, openai, groq).',
    quando => 'Para obrigar o uso só do local (nenhum texto sai do servidor) ou só do remoto.',
    padrao => 'auto.',
    cuidado => 'Um provedor remoto recebe o texto das perguntas. Com "ollama", se o modelo local cair, o Assistente fica sem resposta.',
  },
  'integrations.assistant_censo.model' => {
    o_que  => 'O nome do modelo no provedor escolhido (por exemplo, gemini-flash-lite-latest).',
    quando => 'Ao trocar de provedor ou quando o provedor aposenta o modelo em uso.',
    cuidado => 'O nome tem de existir no provedor; um nome errado faz o Assistente responder com erro. Teste uma pergunta depois de salvar.',
  },
  'integrations.assistant_censo.url' => {
    o_que  => 'O endereço da API do provedor. Vazio, vale o endereço padrão de cada provedor.',
    quando => 'Só com um provedor compatível hospedado em outro endereço (um proxy ou um serviço próprio).',
    padrao => 'Vazio (o padrão do provedor).',
  },
  'integrations.assistant_censo.diretrizes_remoto' => {
    o_que  => 'Se a conferência das ações dos planos com as normas do PDDE pode usar o provedor remoto quando o modelo local não está no ar.',
    quando => 'Ligue só se aceitar que a descrição das ações saia do servidor para o provedor remoto.',
    padrao => 'Desligado: a conferência roda só no modelo local, e a descrição das ações não sai do servidor.',
    cuidado => 'Ligado, o texto que a escola escreveu nas ações vai para o provedor remoto.',
  },

  # ------------------------------------------------------------ Bot Telegram (interno)
  'integrations.bot_telegram.token' => {
    o_que  => 'A credencial do bot interno, gerada no Telegram pelo @BotFather.',
    quando => 'Ao criar o bot ou se o token vazar (gere um novo no @BotFather e grave aqui).',
    cuidado => 'Quem tem o token controla o bot. Fica cifrado e nunca é mostrado de volta.',
  },
  'integrations.bot_telegram.chat_id' => {
    o_que  => 'Para onde o bot manda os avisos: o número de um grupo (começa com -100) ou de uma pessoa.',
    quando => 'Ao trocar o grupo da equipe que acompanha a plataforma.',
    cuidado => 'O bot precisa ter sido adicionado ao grupo. Use o botão de mensagem de teste para conferir.',
  },
  'integrations.bot_telegram.enabled' => {
    o_que  => 'Liga ou desliga todos os avisos do bot interno.',
    quando => 'Para silenciar o bot temporariamente sem perder a configuração.',
    padrao => 'Desligado: nada é enviado sem decisão da administração.',
  },
  'integrations.bot_telegram.allowed_actions' => {
    o_que  => 'Quais avisos o bot manda. ingest_done, ingest_failed e ingest_stall: uma carga de dados terminou, falhou ou travou. admin_notification: avisos para a administração, como as fontes candidatas da vigia do dados.gov.br. system_bot_*: eventos do sistema por gravidade (info, warn, error, trace), como o login de um gestor. Os demais estão reservados.',
    quando => 'Para receber só o que a equipe acompanha de fato.',
    padrao => 'Nenhum: só os marcados são enviados.',
    cuidado => 'system_bot_info e system_bot_trace podem gerar muitas mensagens.',
  },

  # ------------------------------------------------------------ E-mail
  'canais.email.smtp_host' => {
    o_que  => 'O servidor que entrega os e-mails (o SMTP do provedor de e-mail da rede).',
    quando => 'Ao configurar o e-mail pela primeira vez ou trocar de provedor.',
  },
  'canais.email.smtp_port' => {
    o_que  => 'A porta do servidor: 587 (com STARTTLS) ou 465 (TLS direto) são as comuns.',
    quando => 'Conforme o que o provedor de e-mail indica.',
    cuidado => 'Porta e TLS andam juntos: 587 ou 465 pedem "Usar TLS" ligado.',
  },
  'canais.email.smtp_user' => {
    o_que  => 'O usuário de login no servidor de e-mail, se ele exigir.',
    quando => 'Ao configurar o e-mail ou trocar a conta de envio.',
  },
  'canais.email.smtp_password' => {
    o_que  => 'A senha dessa conta no servidor de e-mail.',
    quando => 'Ao configurar o e-mail ou quando a senha da conta mudar.',
    cuidado => 'Use uma conta só para envio, com senha de aplicativo se o provedor oferecer. Fica cifrada e nunca é mostrada de volta.',
  },
  'canais.email.smtp_tls' => {
    o_que  => 'Cifra a conexão com o servidor de e-mail.',
    quando => 'Deixe ligado; desligue só se o servidor for interno e não aceitar TLS.',
    cuidado => 'Sem TLS, a senha e o conteúdo dos e-mails trafegam sem proteção.',
  },
  'canais.email.from' => {
    o_que  => 'O endereço que aparece como remetente (por exemplo, nao-responda@rede.gov.br).',
    quando => 'Ao configurar o e-mail.',
    cuidado => 'Use um endereço do mesmo domínio da conta de envio; senão, muitos e-mails caem no spam ou são recusados.',
  },
  'canais.email.from_name' => {
    o_que  => 'O nome que aparece ao lado do remetente.',
    quando => 'Quando o item estiver disponível.',
    cuidado => 'Em breve: hoje ainda não tem efeito.',
  },
  'canais.email.public_base_url' => {
    o_que  => 'O endereço pelo qual as pessoas abrem o EduMaps (por exemplo, https://edumaps.rede.gov.br). Vai dentro dos links dos e-mails.',
    quando => 'Ao configurar o e-mail e sempre que o endereço da plataforma mudar.',
    cuidado => 'Sem ele, o "Esqueci minha senha" dos gestores fica escondido e os resumos diários dos planos não saem.',
  },
  'canais.email.enabled' => {
    o_que  => 'Liga ou desliga todo envio de e-mail.',
    quando => 'Ligue depois de preencher o servidor, o remetente e a URL pública.',
    padrao => 'Desligado.',
    cuidado => 'Desligado, nenhum e-mail sai: nem a redefinição de senha, nem os resumos, nem os envios para as listas.',
  },

  # ------------------------------------------------------------ WhatsApp
  'canais.whatsapp.provider' => {
    o_que  => '"link": o EduMaps só gera o link wa.me e a pessoa envia do próprio telefone. "cloud": envio de verdade pela API oficial da Meta (WhatsApp Cloud API).',
    quando => 'Passe para "cloud" quando a rede tiver a conta empresarial na Meta.',
    padrao => 'link.',
    cuidado => 'O modo "cloud" tem custo por conversa na Meta.',
  },
  'canais.whatsapp.token' => {
    o_que  => 'A credencial permanente da API da Meta (modo "cloud").',
    quando => 'Ao ativar o modo "cloud" ou se o token vazar.',
    cuidado => 'Fica cifrado e nunca é mostrado de volta.',
  },
  'canais.whatsapp.phone_number_id' => {
    o_que  => 'O número do WhatsApp da rede, pelo identificador que a Meta mostra no painel dela (não é o telefone).',
    quando => 'Ao ativar o modo "cloud" ou trocar o número.',
  },
  'canais.whatsapp.enabled' => {
    o_que  => 'Liga ou desliga o WhatsApp como canal.',
    quando => 'Ligue depois de escolher o provedor e, no modo "cloud", o token e o número.',
    padrao => 'Desligado.',
  },
  'canais.whatsapp.template_confirmacao' => {
    o_que  => 'O nome da mensagem-modelo, aprovada na Meta, que leva o código de confirmação do telefone a quem se inscreve pelo QR.',
    quando => 'Depois que a Meta aprovar o modelo.',
    cuidado => 'Sem o modelo, o WhatsApp não é oferecido para confirmar o telefone.',
  },
  'canais.whatsapp.template_idioma' => {
    o_que  => 'O idioma do modelo, exatamente como cadastrado na Meta.',
    quando => 'Só se o modelo foi cadastrado em outro idioma.',
    padrao => 'pt_BR.',
  },

  # ------------------------------------------------------------ Telegram público
  'canais.telegram.token' => {
    o_que  => 'A credencial do bot público que confirma o telefone dos inscritos, gerada pelo @BotFather.',
    quando => 'Ao criar o bot público ou se o token vazar.',
    cuidado => 'Use um bot diferente do bot de avisos internos. Fica cifrado e nunca é mostrado de volta.',
  },
  'canais.telegram.bot_username' => {
    o_que  => 'O nome de usuário do bot público, sem o @. Vai no link que o inscrito abre (t.me/<usuário>).',
    quando => 'Ao criar o bot público.',
  },
  'canais.telegram.recebimento' => {
    o_que  => 'Como o EduMaps recebe as respostas do Telegram. "polling": o EduMaps pergunta ao Telegram de tempos em tempos (serve em qualquer instalação). "webhook": o Telegram chama o EduMaps (exige endereço público com HTTPS).',
    quando => 'Passe para "webhook" em produção, com endereço público; o painel logo abaixo registra o webhook.',
    padrao => 'polling.',
  },
  'canais.telegram.webhook_secret' => {
    o_que  => 'Uma senha combinada entre o Telegram e o EduMaps no modo "webhook", para recusar chamadas falsas.',
    quando => 'Ao ativar o modo "webhook". Use um texto longo e aleatório.',
    cuidado => 'Depois de trocar, registre o webhook de novo pelo painel abaixo do item. Fica cifrado.',
  },
  'canais.telegram.enabled' => {
    o_que  => 'Liga ou desliga o Telegram como canal de confirmação nas listas.',
    quando => 'Ligue depois do token e do usuário do bot.',
    padrao => 'Desligado.',
  },

  # ------------------------------------------------------------ Autoinscrição
  'canais.inscricao.enabled' => {
    o_que  => 'Liga ou desliga a página pública de inscrição nas listas, aberta pelo QR.',
    quando => 'Ligue quando as escolas forem divulgar os QR.',
    padrao => 'Desligado.',
    cuidado => 'Desligada, os QR já impressos levam a uma página inexistente.',
  },
  'canais.inscricao.public_base_url' => {
    o_que  => 'O endereço público usado para montar o link de cada QR.',
    quando => 'Ao ligar a inscrição e se o endereço da plataforma mudar.',
    cuidado => 'Os QR já impressos guardam o endereço antigo: se ele deixar de funcionar, é preciso reimprimir.',
  },
  'canais.inscricao.rate_max' => {
    o_que  => 'Quantas inscrições o mesmo aparelho (endereço de internet) pode mandar no mesmo QR dentro da janela. Barra robôs.',
    quando => 'Aumente se uma escola inscreve muita gente de uma rede só (por exemplo, o wi-fi da escola numa reunião).',
    padrao => '10.',
  },
  'canais.inscricao.rate_window_seconds' => {
    o_que  => 'O tamanho da janela, em segundos, do limite acima.',
    quando => 'Junto com o limite, se ele bloquear inscrições legítimas.',
    padrao => '60.',
  },

  # ------------------------------------------------------------ Retenção
  'canais.retencao.enabled' => {
    o_que  => 'Liga ou desliga a rotina diária de guarda dos dados pessoais.',
    quando => 'Deixe ligada. Desligue só por pouco tempo, por exemplo durante uma auditoria.',
    padrao => 'Ligado.',
    cuidado => 'Desligada, dados pessoais ficam guardados além do necessário, o que contraria a LGPD.',
  },
  'canais.retencao.metadados_dias' => {
    o_que  => 'Em quantos dias o endereço de internet (já anonimizado) e o navegador de cada inscrição são apagados.',
    quando => 'Se a política de privacidade da rede pedir outro prazo.',
    padrao => '90 dias.',
  },
  'canais.retencao.pendentes_dias' => {
    o_que  => 'Em quantos dias quem se inscreveu e nunca confirmou nenhum contato é anonimizado.',
    quando => 'Se a política de privacidade da rede pedir outro prazo.',
    padrao => '180 dias.',
  },
  'canais.retencao.listas_inativas_meses' => {
    o_que  => 'Em quantos meses os membros de uma lista desativada são anonimizados (menos quem está em outra lista ativa da escola).',
    quando => 'Se a política de privacidade da rede pedir outro prazo.',
    padrao => '12 meses.',
  },

  # ------------------------------------------------------------ Envios
  'canais.envio.enabled' => {
    o_que  => 'Liga ou desliga os envios de e-mail dos gestores para as listas.',
    quando => 'Para parar todos os envios de uma vez (por exemplo, se o provedor de e-mail reclamar de volume).',
    padrao => 'Ligado (mas nada sai sem o e-mail configurado).',
    cuidado => 'Desligado, os envios em andamento ficam parados.',
  },
  'canais.envio.ritmo_por_minuto' => {
    o_que  => 'Quantos e-mails um envio entrega por minuto.',
    quando => 'Baixe se o provedor de e-mail limitar o volume; suba se ele permitir mais.',
    padrao => '60 (de 1 a 600).',
  },
  'canais.envio.cota_diaria_escola' => {
    o_que  => 'O máximo de e-mails que cada escola envia por dia. Um envio que chega à cota pausa e continua no dia seguinte.',
    quando => 'Conforme o limite diário do provedor de e-mail dividido entre as escolas.',
    padrao => '500.',
  },
  'canais.envio.max_destinatarios' => {
    o_que  => 'O número máximo de pessoas num único envio.',
    quando => 'Se as listas das escolas forem maiores que o teto.',
    padrao => '2000.',
  },

  # o WhatsApp das redes (#1032): o preço só serve à estimativa do gasto
  (map {
    my ($cat, $rot) = @$_;
    ("canais.whatsapp_rede.preco_$cat" => {
      o_que   => "O preço, em reais, de uma mensagem cobrada da categoria $rot no WhatsApp. A rede vê o gasto estimado: as mensagens cobradas vezes este preço.",
      quando  => 'Quando a Meta publicar uma tabela de preços nova para o Brasil.',
      padrao  => 'Vazio: a rede vê só quantas mensagens foram cobradas, sem valor.',
      cuidado => 'É uma estimativa. Quem cobra é a Meta, direto da rede; o EduMaps não recebe nem repassa.',
    })
  } ([utility => 'utilidade'], [marketing => 'marketing'], [authentication => 'autenticação'])),

  # ------------------------------------------------------------ Aparência
  'appearance.theme' => {
    o_que  => 'O tema visual padrão (claro ou escuro).',
    quando => 'Quando o item estiver disponível.',
    cuidado => 'Em breve: hoje ainda não tem efeito.',
  },

  # ------------------------------------------------------------ Comportamento
  'behavior.default_ano' => {
    o_que  => 'O ano que as telas usam por padrão nos dados por ano.',
    quando => 'Quando o item estiver disponível.',
    cuidado => 'Em breve: hoje ainda não tem efeito.',
  },
  'dinheiro.pdde.saldo_parado_dias' => {
    o_que  => 'Depois de quantos dias um repasse do PDDE sem nenhuma execução registrada no plano aparece como "saldo parado" na escola e na rede, e entra no resumo diário dos alertas. O prazo conta do fim do mês do repasse.',
    quando => 'Encurte para cobrar mais cedo; alongue se a rede costuma executar mais devagar por motivo conhecido.',
    padrao => '120 dias.',
  },
  'dinheiro.execucao.limite_pago' => {
    o_que  => 'Abaixo de que percentual do orçamento atualizado da educação efetivamente pago o exercício fechado aparece como "execução baixa" na visão da rede (dados do SICONFI, por subfunção).',
    quando => 'Se a rede adota outra meta de execução.',
    padrao => '70%.',
  },
);

sub categoria ($) { $CATEGORIAS{ $_[0] } }
sub grupo ($)     { $GRUPOS{ $_[0] } }
sub item ($)      { $ITENS{ $_[0] } }

1;
