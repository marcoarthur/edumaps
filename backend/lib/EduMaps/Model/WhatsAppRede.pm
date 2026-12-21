package EduMaps::Model::WhatsAppRede;
use Mojo::Base -base, -signatures;
use utf8;
use Digest::SHA qw(hmac_sha256_hex);
use Mojo::Util qw(secure_compare);
use Mojo::JSON qw(encode_json);

# ============================================================================
# O WhatsApp da rede nas listas da escola (#1032, rodada OP, OP-06), fase 2
# ============================================================================
#
# "Quero avisar os pais pelo WhatsApp, e quem paga é a rede" (P1/P2). Decisões
# do developer (20 e 21/12/2026):
#   - a conta da Meta (o número e a cobrança) é da REDE, cadastrada por ela;
#   - o token e o segredo do app ficam cifrados com a chave mestra
#     (EDUMAPS_CONFIG_MASTER_KEY) e nunca voltam à tela;
#   - "Testar a conexão" lê o número e os modelos na Meta antes de ligar;
#   - o admin pode suspender a rede;
#   - o gasto é a CONTAGEM das mensagens cobradas (webhook de status da Meta)
#     vezes o preço por categoria registrado pelo admin no Painel; é sempre
#     "estimativa", e sem preço mostra só a contagem (nunca R$ 0).
#
# Fora da janela de 24 h a Meta só aceita MODELO aprovado. Os modelos da rede,
# um por tipo, seguem um contrato de parâmetros:
#   {{1}}           o nome da escola (o EduMaps preenche)
#   {{2}}..{{n-1}}  os campos que a escola preenche (data, local, link...)
#   {{n}}           o link para sair da lista (o EduMaps preenche)
# Logo, um modelo usável tem 2 parâmetros ou mais.
#
# A rede é (tp_dependencia, co_municipio), como nos vínculos (#394). A escola
# pertence à rede da sua linha mais recente do Censo.

our @TIPOS = qw(reuniao pesquisa prazo);
our %TIPO_ROTULO = (
  reuniao  => 'Convocação de reunião',
  pesquisa => 'Aviso de pesquisa',
  prazo    => 'Lembrete de prazo',
);
our $GRAPH_CLASS = 'EduMaps::WhatsApp::Graph';
our $CAMPOS_MAX  = 8;
our $CAMPO_MAX   = 200;

my $ISO = q{to_char(%s AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')};
sub _iso ($col) { sprintf $ISO, $col }

# ---------------------------------------------------------------------------
# cifra (pgcrypto, como o AppConfig)
# ---------------------------------------------------------------------------

sub _chave ($key) {
  die "EDUMAPS_CONFIG_MASTER_KEY não definida — não é possível cifrar segredos.\n"
    unless defined $key && length $key;
  return $key;
}

sub _cifrar ($dbh, $plain, $key) {
  return scalar $dbh->selectrow_array(q{SELECT encode(pgp_sym_encrypt(?, ?), 'hex')}, undef, $plain, _chave($key));
}

sub _decifrar ($dbh, $hex, $key) {
  return scalar $dbh->selectrow_array(q{SELECT pgp_sym_decrypt(decode(?, 'hex'), ?)}, undef, $hex, _chave($key));
}

# ---------------------------------------------------------------------------
# a rede
# ---------------------------------------------------------------------------

# A rede da escola: [tp_dependencia, co_municipio] ou undef.
sub rede_da_escola ($class, $dbh, $cod_inep) {
  my $r = $dbh->selectrow_arrayref(
    q{SELECT tp_dependencia::int, co_municipio::int FROM clean.censo_escolas
       WHERE co_entidade = ? ORDER BY nu_ano_censo DESC LIMIT 1}, undef, $cod_inep + 0);
  return $r && defined $r->[0] ? [ @$r ] : undef;
}

# A rede pedida (tp_dependencia, co_municipio) se for da conta; ou a única.
sub rede_da_conta ($class, $in, $redes) {
  if (defined $in->{tp_dependencia} || defined $in->{co_municipio}) {
    my ($r) = grep { $_->[0] == ($in->{tp_dependencia} // 0) && $_->[1] == ($in->{co_municipio} // 0) } @$redes;
    return $r;
  }
  return @$redes == 1 ? $redes->[0] : undef;
}

sub _linha ($dbh, $rede) {
  return $dbh->selectrow_hashref(
    q{SELECT * FROM clean.rede_whatsapp_contas WHERE tp_dependencia = ? AND co_municipio = ?},
    undef, @$rede);
}

sub _modelos ($dbh, $rede) {
  my $rows = $dbh->selectall_arrayref(
    q{SELECT tipo, nome, idioma, situacao, categoria, parametros, corpo,
             } . _iso('verificado_em') . q{ AS verificado_em
        FROM clean.rede_whatsapp_modelos WHERE tp_dependencia = ? AND co_municipio = ?},
    { Slice => {} }, @$rede);
  my %por = map { $_->{tipo} => $_ } @$rows;
  return [ map {
    my $m = $por{$_};
    $m ? { %$m, rotulo => $TIPO_ROTULO{$_}, parametros => defined $m->{parametros} ? 0 + $m->{parametros} : undef,
           usavel => _usavel($m) ? \1 : \0 }
       : { tipo => $_, rotulo => $TIPO_ROTULO{$_}, nome => undef, usavel => \0 }
  } @TIPOS ];
}

sub _usavel ($m) {
  return ($m->{situacao} // '') eq 'APPROVED' && ($m->{parametros} // 0) >= 2
      && ($m->{parametros} - 2) <= $CAMPOS_MAX;
}

# A conta para a tela da rede: nunca o token nem o segredo.
sub conta ($class, $dbh, $rede) {
  my $c = _linha($dbh, $rede);
  my %base = (tp_dependencia => $rede->[0], co_municipio => $rede->[1]);
  return { %base, configurada => \0, ligado => \0, modelos => _modelos($dbh, $rede) } unless $c;
  return {
    %base,
    configurada     => \1,
    waba_id         => $c->{waba_id},
    phone_number_id => $c->{phone_number_id},
    numero_exibicao => $c->{numero_exibicao},
    token_definido  => \1,
    webhook_caminho => "/api/canais/whatsapp/webhook/$c->{verify_token}",
    verify_token    => $c->{verify_token},
    ligado          => $c->{ligado} ? \1 : \0,
    verificado_em   => scalar $dbh->selectrow_array('SELECT ' . _iso('?::timestamptz'), undef, $c->{verificado_em}),
    suspenso        => $c->{suspenso_em} ? \1 : \0,
    suspenso_motivo => $c->{suspenso_motivo},
    modelos         => _modelos($dbh, $rede),
  };
}

# Cadastra ou altera a conta e os modelos. $in: waba_id, phone_number_id,
# token?, app_secret?, modelos? {tipo => {nome, idioma}}. Credencial nova
# desliga o envio até testar de novo. Devolve (1) ou (undef, mensagem).
sub salvar ($class, $dbh, $gestor_id, $rede, $in, $key) {
  my $atual = _linha($dbh, $rede);
  my %v;
  for my $k (qw(waba_id phone_number_id)) {
    my $x = $in->{$k} // ($atual ? $atual->{$k} : undef);
    $x = defined $x ? "$x" =~ s/\s+//gr : '';
    return (undef, $k eq 'waba_id' ? 'A conta WhatsApp Business (WABA) é um número de 5 a 25 dígitos.'
                                   : 'O identificador do número (phone_number_id) é um número de 5 a 25 dígitos.')
      unless $x =~ /^\d{5,25}$/;
    $v{$k} = $x;
  }
  my %seg;
  for my $k (qw(token app_secret)) {
    my $x = $in->{$k};
    $x = defined $x ? "$x" =~ s/^\s+|\s+$//gr : '';
    if (length $x) {
      return (undef, $k eq 'token' ? 'O token de acesso parece incompleto (mínimo de 20 caracteres).'
                                   : 'O segredo do app parece incompleto (mínimo de 16 caracteres).')
        if length($x) < ($k eq 'token' ? 20 : 16) || length($x) > 4096;
      $seg{$k} = $x;
    }
    elsif (!$atual) {
      return (undef, $k eq 'token' ? 'Informe o token de acesso da conta.' : 'Informe o segredo do app (para conferir o webhook).');
    }
  }
  my %mod;
  if (ref $in->{modelos} eq 'HASH') {
    for my $t (keys %{ $in->{modelos} }) {
      return (undef, "Tipo de modelo desconhecido: $t.") unless $TIPO_ROTULO{$t};
      my $m = $in->{modelos}{$t} // {};
      my $nome = defined $m->{nome} ? "$m->{nome}" =~ s/^\s+|\s+$//gr : '';
      my $idioma = defined $m->{idioma} && length $m->{idioma} ? "$m->{idioma}" : 'pt_BR';
      return (undef, "$TIPO_ROTULO{$t}: o nome do modelo tem só letras minúsculas, números e _ .")
        if length $nome && $nome !~ /^[a-z0-9_]{1,512}$/;
      return (undef, "$TIPO_ROTULO{$t}: idioma inválido (ex.: pt_BR).") unless $idioma =~ /^[a-z]{2}(_[A-Z]{2})?$/;
      $mod{$t} = length $nome ? { nome => $nome, idioma => $idioma } : undef;
    }
  }

  my $mudou_cred = !$atual || %seg || grep { $v{$_} ne $atual->{$_} } qw(waba_id phone_number_id);
  $dbh->begin_work;
  my $ok = eval {
    if ($atual) {
      $dbh->do(
        q{UPDATE clean.rede_whatsapp_contas
             SET waba_id = ?, phone_number_id = ?,
                 token_cifrado = COALESCE(?, token_cifrado),
                 app_secret_cifrado = COALESCE(?, app_secret_cifrado),
                 ligado = CASE WHEN ? THEN false ELSE ligado END,
                 verificado_em = CASE WHEN ? THEN NULL ELSE verificado_em END,
                 numero_exibicao = CASE WHEN ? THEN NULL ELSE numero_exibicao END,
                 atualizado_por = ?, atualizado_em = now()
           WHERE tp_dependencia = ? AND co_municipio = ?}, undef,
        @v{qw(waba_id phone_number_id)},
        ($seg{token} ? _cifrar($dbh, $seg{token}, $key) : undef),
        ($seg{app_secret} ? _cifrar($dbh, $seg{app_secret}, $key) : undef),
        ($mudou_cred ? 1 : 0) x 3, $gestor_id, @$rede);
    }
    else {
      my $vt = scalar $dbh->selectrow_array(q{SELECT encode(gen_random_bytes(24), 'hex')});
      $dbh->do(
        q{INSERT INTO clean.rede_whatsapp_contas
            (tp_dependencia, co_municipio, waba_id, phone_number_id, token_cifrado,
             app_secret_cifrado, verify_token, atualizado_por)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)}, undef,
        @$rede, @v{qw(waba_id phone_number_id)}, _cifrar($dbh, $seg{token}, $key),
        _cifrar($dbh, $seg{app_secret}, $key), $vt, $gestor_id);
    }
    for my $t (keys %mod) {
      if (my $m = $mod{$t}) {
        $dbh->do(
          q{INSERT INTO clean.rede_whatsapp_modelos (tp_dependencia, co_municipio, tipo, nome, idioma)
            VALUES (?, ?, ?, ?, ?)
            ON CONFLICT (tp_dependencia, co_municipio, tipo) DO UPDATE
               SET nome = EXCLUDED.nome, idioma = EXCLUDED.idioma, situacao = NULL, categoria = NULL,
                   parametros = NULL, corpo = NULL, verificado_em = NULL
             WHERE rede_whatsapp_modelos.nome <> EXCLUDED.nome OR rede_whatsapp_modelos.idioma <> EXCLUDED.idioma},
          undef, @$rede, $t, @$m{qw(nome idioma)});
      }
      else {
        $dbh->do(q{DELETE FROM clean.rede_whatsapp_modelos WHERE tp_dependencia = ? AND co_municipio = ? AND tipo = ?},
                 undef, @$rede, $t);
      }
    }
    # sem nenhum modelo usável, o envio não pode ficar ligado
    $dbh->do(
      q{UPDATE clean.rede_whatsapp_contas c SET ligado = false
         WHERE tp_dependencia = ? AND co_municipio = ? AND ligado
           AND NOT EXISTS (SELECT 1 FROM clean.rede_whatsapp_modelos m
                            WHERE m.tp_dependencia = c.tp_dependencia AND m.co_municipio = c.co_municipio
                              AND m.situacao = 'APPROVED' AND m.parametros BETWEEN 2 AND ?)},
      undef, @$rede, $CAMPOS_MAX + 2);
    1;
  };
  if ($ok) { $dbh->commit; return (1) }
  my $err = $@;
  $dbh->rollback;
  die $err;
}

sub _graph ($class, $dbh, $c, $key, %o) {
  my $gc = $o{graph_class} // $GRAPH_CLASS;
  (my $f = "$gc.pm") =~ s{::}{/}g;
  require $f unless $gc->can('new');
  return $gc->new(token => _decifrar($dbh, $c->{token_cifrado}, $key));
}

# Lê o número e os modelos na Meta. Devolve (conta) ou (undef, [status, msg]).
sub testar ($class, $dbh, $rede, $key, %o) {
  my $c = _linha($dbh, $rede) or return (undef, [404, 'Cadastre a conta antes de testar.']);
  my $g = $class->_graph($dbh, $c, $key, %o);
  my $n = $g->numero($c->{phone_number_id});
  return (undef, [502, "Não foi possível ler o número na Meta. $n->{error}"]) unless $n->{ok};
  my $mods = $dbh->selectall_arrayref(
    q{SELECT tipo, nome, idioma FROM clean.rede_whatsapp_modelos WHERE tp_dependencia = ? AND co_municipio = ?},
    { Slice => {} }, @$rede);
  for my $m (@$mods) {
    my $r = $g->modelo($c->{waba_id}, $m->{nome}, $m->{idioma});
    return (undef, [502, "Não foi possível ler o modelo \"$m->{nome}\" na Meta. $r->{error}"]) unless $r->{ok};
    $dbh->do(
      q{UPDATE clean.rede_whatsapp_modelos
           SET situacao = ?, categoria = ?, parametros = ?, corpo = ?, verificado_em = now()
         WHERE tp_dependencia = ? AND co_municipio = ? AND tipo = ?}, undef,
      ($r->{encontrado} ? (uc($r->{situacao} // ''), uc($r->{categoria} // ''), $r->{parametros}, $r->{corpo})
                        : ('NAO_ENCONTRADO', undef, undef, undef)),
      @$rede, $m->{tipo});
  }
  $dbh->do(
    q{UPDATE clean.rede_whatsapp_contas SET numero_exibicao = ?, verificado_em = now()
       WHERE tp_dependencia = ? AND co_municipio = ?}, undef, $n->{numero}, @$rede);
  return ($class->conta($dbh, $rede));
}

# Liga ou desliga o envio da rede. (1) ou (undef, [status, msg]).
sub ligar ($class, $dbh, $rede, $ligar) {
  my $c = _linha($dbh, $rede) or return (undef, [404, 'Cadastre a conta antes de ligar.']);
  if ($ligar) {
    return (undef, [409, 'A administração suspendeu o WhatsApp desta rede.']) if $c->{suspenso_em};
    return (undef, [409, 'Teste a conexão antes de ligar.']) unless $c->{verificado_em};
    return (undef, [409, 'Nenhum modelo aprovado na Meta com os campos esperados. Confira os modelos e teste de novo.'])
      unless grep { ${ $_->{usavel} } } @{ _modelos($dbh, $rede) };
  }
  $dbh->do(q{UPDATE clean.rede_whatsapp_contas SET ligado = ?, atualizado_em = now()
              WHERE tp_dependencia = ? AND co_municipio = ?}, undef, ($ligar ? 1 : 0), @$rede);
  return (1);
}

# Remove a conta (e os modelos). O histórico do gasto fica nos envios.
sub remover ($class, $dbh, $rede) {
  return $dbh->do(q{DELETE FROM clean.rede_whatsapp_contas WHERE tp_dependencia = ? AND co_municipio = ?},
                  undef, @$rede) > 0;
}

# ---------------------------------------------------------------------------
# administração
# ---------------------------------------------------------------------------

sub admin_lista ($class, $dbh) {
  return $dbh->selectall_arrayref(
    q{SELECT c.tp_dependencia::int, c.co_municipio::int, m.nome AS municipio, m.uf,
             c.numero_exibicao, c.ligado, } . _iso('c.verificado_em') . q{ AS verificado_em,
             } . _iso('c.suspenso_em') . q{ AS suspenso_em, c.suspenso_motivo
        FROM clean.rede_whatsapp_contas c
        LEFT JOIN LATERAL (SELECT no_municipio AS nome, sg_uf AS uf FROM clean.censo_escolas
                            WHERE co_municipio = c.co_municipio LIMIT 1) m ON true
       ORDER BY m.uf, m.nome, c.tp_dependencia},
    { Slice => {} });
}

sub suspender ($class, $dbh, $rede, $motivo) {
  $motivo = defined $motivo ? "$motivo" =~ s/^\s+|\s+$//gr : '';
  return (undef, [400, 'Informe o motivo da suspensão (3 a 500 caracteres).'])
    if length($motivo) < 3 || length($motivo) > 500;
  my $n = $dbh->do(q{UPDATE clean.rede_whatsapp_contas SET suspenso_em = now(), suspenso_motivo = ?, ligado = false
                      WHERE tp_dependencia = ? AND co_municipio = ?}, undef, $motivo, @$rede);
  return $n > 0 ? (1) : (undef, [404, 'Esta rede não tem conta do WhatsApp.']);
}

sub reativar ($class, $dbh, $rede) {
  my $n = $dbh->do(q{UPDATE clean.rede_whatsapp_contas SET suspenso_em = NULL, suspenso_motivo = NULL
                      WHERE tp_dependencia = ? AND co_municipio = ?}, undef, @$rede);
  return $n > 0 ? (1) : (undef, [404, 'Esta rede não tem conta do WhatsApp.']);
}

# ---------------------------------------------------------------------------
# a escola
# ---------------------------------------------------------------------------

# O WhatsApp para a escola: { disponivel, motivo?, modelos: [usáveis] }.
# Escola de rede sem conta: disponivel 0 e motivo 'sem_conta' (a tela esconde).
sub para_escola ($class, $dbh, $cod_inep) {
  my $rede = $class->rede_da_escola($dbh, $cod_inep) or return { disponivel => 0, motivo => 'sem_conta', modelos => [] };
  my $c = _linha($dbh, $rede) or return { disponivel => 0, motivo => 'sem_conta', modelos => [] };
  my @usaveis = map { +{ tipo => $_->{tipo}, rotulo => $_->{rotulo}, campos => $_->{parametros} - 2,
                         corpo => $_->{corpo}, categoria => $_->{categoria} } }
                grep { ${ $_->{usavel} } } @{ _modelos($dbh, $rede) };
  my $motivo = $c->{suspenso_em} ? 'suspenso' : !$c->{ligado} ? 'desligado' : !@usaveis ? 'sem_modelo' : undef;
  return { disponivel => $motivo ? 0 : 1, ($motivo ? (motivo => $motivo) : ()), rede => $rede,
           numero => $c->{numero_exibicao}, modelos => \@usaveis };
}

# O modelo usável do tipo, para a escola (undef se não houver).
sub modelo_da_escola ($class, $dbh, $cod_inep, $tipo) {
  my $p = $class->para_escola($dbh, $cod_inep);
  my ($m) = grep { $_->{tipo} eq ($tipo // '') } @{ $p->{modelos} };
  return $m;
}

# Valida os campos da escola para o modelo: (\@campos) ou (undef, mensagem).
sub validar_campos ($class, $modelo, $campos) {
  $campos = [] unless ref $campos eq 'ARRAY';
  return (undef, "O modelo \"$modelo->{rotulo}\" pede $modelo->{campos} campo(s).")
    unless @$campos == $modelo->{campos};
  my @ok;
  for my $i (0 .. $#$campos) {
    my $v = defined $campos->[$i] && !ref $campos->[$i] ? "$campos->[$i]" : '';
    $v =~ s/\s+/ /g;
    $v =~ s/^ | $//g;
    return (undef, sprintf('Preencha o campo %d (até %d caracteres).', $i + 1, $CAMPO_MAX))
      if !length $v || length $v > $CAMPO_MAX;
    push @ok, $v;
  }
  return (\@ok);
}

# O texto do modelo com os parâmetros (para a prévia e o histórico).
sub texto ($class, $corpo, $params) {
  my $t = $corpo // '';
  $t =~ s/\{\{(\d+)\}\}/defined $params->[$1 - 1] ? $params->[$1 - 1] : "{{$1}}"/ge;
  return $t;
}

# O enviador da rede da escola: coderef ($to, $tipo, \@params) -> {ok, mensagem_id|error}.
sub enviador ($class, $dbh, $cod_inep, $key, %o) {
  my $rede = $class->rede_da_escola($dbh, $cod_inep) or return;
  my $c = _linha($dbh, $rede) or return;
  my $g = $class->_graph($dbh, $c, $key, %o);
  my %mod = map { $_->{tipo} => $_ } @{ _modelos($dbh, $rede) };
  return sub ($to, $tipo, $params) {
    my $m = $mod{$tipo} or return { ok => 0, error => 'modelo indisponível' };
    return $g->enviar_modelo($c->{phone_number_id}, $to, $m->{nome}, $m->{idioma}, $params);
  };
}

# ---------------------------------------------------------------------------
# webhook de status (o gasto)
# ---------------------------------------------------------------------------

sub por_verify_token ($class, $dbh, $tok) {
  return undef unless defined $tok && $tok =~ /^[0-9a-f]{48}$/;
  return $dbh->selectrow_hashref(q{SELECT * FROM clean.rede_whatsapp_contas WHERE verify_token = ?}, undef, $tok);
}

# X-Hub-Signature-256: "sha256=<hmac hex do corpo com o segredo do app>".
sub assinatura_ok ($class, $dbh, $conta, $corpo, $cabecalho, $key) {
  return 0 unless defined $cabecalho && $cabecalho =~ /^sha256=([0-9a-f]{64})$/i;
  my $esperado = hmac_sha256_hex($corpo // '', _decifrar($dbh, $conta->{app_secret_cifrado}, $key));
  return secure_compare(lc $1, $esperado) ? 1 : 0;
}

my %ORDEM = (sent => 1, delivered => 2, read => 3, failed => 4);

# Registra os status do payload. Só mensagens do número da conta e de envios
# WhatsApp de escolas da rede. Devolve quantas linhas mudaram.
sub registrar_status ($class, $dbh, $conta, $payload) {
  return 0 unless ref $payload eq 'HASH' && ref $payload->{entry} eq 'ARRAY';
  my $n = 0;
  for my $e (@{ $payload->{entry} }) {
    for my $ch (@{ ref $e eq 'HASH' && ref $e->{changes} eq 'ARRAY' ? $e->{changes} : [] }) {
      my $v = ref $ch eq 'HASH' ? $ch->{value} : undef;
      next unless ref $v eq 'HASH' && ref $v->{statuses} eq 'ARRAY';
      next unless (($v->{metadata} // {})->{phone_number_id} // '') eq $conta->{phone_number_id};
      for my $s (@{ $v->{statuses} }) {
        next unless ref $s eq 'HASH' && defined $s->{id} && $ORDEM{ $s->{status} // '' };
        my $p = ref $s->{pricing} eq 'HASH' ? $s->{pricing} : {};
        my $cobrada = exists $p->{billable} ? ($p->{billable} && $p->{billable} ne 'false' ? 1 : 0) : undef;
        $n += $dbh->do(
          q{UPDATE clean.canal_envio_destinatarios d
               SET wa_situacao = CASE WHEN COALESCE(?, 0) >= COALESCE(
                                        CASE d.wa_situacao WHEN 'sent' THEN 1 WHEN 'delivered' THEN 2
                                                           WHEN 'read' THEN 3 WHEN 'failed' THEN 4 END, 0)
                                      THEN ? ELSE d.wa_situacao END,
                   wa_cobrada = CASE WHEN ?::boolean IS NULL THEN d.wa_cobrada
                                     ELSE COALESCE(d.wa_cobrada, false) OR ?::boolean END,
                   wa_categoria = COALESCE(?, d.wa_categoria),
                   wa_atualizado_em = now()
              FROM clean.canal_envios ev
             WHERE d.wa_mensagem_id = ? AND ev.id = d.envio_id AND ev.canal = 'whatsapp'
               AND (SELECT ARRAY[ce.tp_dependencia::int, ce.co_municipio::int] FROM clean.censo_escolas ce
                     WHERE ce.co_entidade = ev.cod_inep ORDER BY ce.nu_ano_censo DESC LIMIT 1)
                   = ARRAY[?::int, ?::int]}, undef,
          $ORDEM{ $s->{status} }, $s->{status}, $cobrada, $cobrada,
          (defined $p->{category} ? lc $p->{category} : undef),
          "$s->{id}", $conta->{tp_dependencia}, $conta->{co_municipio}) + 0;
      }
    }
  }
  return $n;
}

# ---------------------------------------------------------------------------
# o gasto
# ---------------------------------------------------------------------------

# Preço da categoria (R$ por mensagem) ou undef.
sub _preco ($precos, $cat) { defined $cat ? $precos->{ lc $cat } : undef }

# O gasto por mês e por escola das redes. $precos: {utility => 0.04, ...}.
# { meses: [{ mes, cobradas, estimativa|null, sem_preco, escolas: [...] }], precos }
sub gasto ($class, $dbh, $redes, $precos, %o) {
  my $meses = $o{meses} // 6;
  return { meses => [], precos => $precos } unless @$redes;
  my $rows = $dbh->selectall_arrayref(
    q{WITH r AS (SELECT * FROM unnest(?::int[], ?::int[]) AS r(tp, mun)),
          esc AS (
            SELECT DISTINCT ON (ce.co_entidade) ce.co_entidade, ce.no_entidade, ce.tp_dependencia, ce.co_municipio
              FROM clean.censo_escolas ce WHERE ce.co_municipio IN (SELECT mun FROM r)
             ORDER BY ce.co_entidade, ce.nu_ano_censo DESC)
      SELECT to_char(d.processado_em AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM') AS mes,
             ev.cod_inep, esc.no_entidade AS escola, COALESCE(d.wa_categoria, '') AS categoria,
             count(*)::int AS cobradas
        FROM clean.canal_envio_destinatarios d
        JOIN clean.canal_envios ev ON ev.id = d.envio_id AND ev.canal = 'whatsapp'
        JOIN esc ON esc.co_entidade = ev.cod_inep
        JOIN r ON r.tp = esc.tp_dependencia AND r.mun = esc.co_municipio
       WHERE d.wa_cobrada
         AND d.processado_em >= date_trunc('month', now() AT TIME ZONE 'America/Sao_Paulo')
                                  AT TIME ZONE 'America/Sao_Paulo' - make_interval(months => ? - 1)
       GROUP BY 1, 2, 3, 4
       ORDER BY 1 DESC, 3},
    { Slice => {} }, [ map { $_->[0] } @$redes ], [ map { $_->[1] } @$redes ], $meses);

  my (%mes, @ordem);
  for my $r (@$rows) {
    my $m = $mes{ $r->{mes} } //= do { push @ordem, $r->{mes}; { mes => $r->{mes}, cobradas => 0, valor => 0, sem_preco => 0, esc => {}, eo => [] } };
    my $e = $m->{esc}{ $r->{cod_inep} } //= do {
      push @{ $m->{eo} }, $r->{cod_inep};
      { cod_inep => 0 + $r->{cod_inep}, escola => $r->{escola}, cobradas => 0, valor => 0, sem_preco => 0 } };
    my $p = _preco($precos, $r->{categoria});
    for my $x ($m, $e) {
      $x->{cobradas} += $r->{cobradas};
      if (defined $p) { $x->{valor} += $p * $r->{cobradas} } else { $x->{sem_preco} += $r->{cobradas} }
    }
  }
  my $fmt = sub ($x) {
    # sem preço para alguma categoria: só a contagem (nunca um R$ parcial ou R$ 0)
    estimativa => ($x->{sem_preco} ? undef : 0 + sprintf('%.2f', $x->{valor})),
    sem_preco  => 0 + $x->{sem_preco},
  };
  return {
    precos => $precos,
    meses  => [ map {
      my $m = $mes{$_};
      +{ mes => $_, cobradas => $m->{cobradas}, $fmt->($m),
         escolas => [ map { my $e = $m->{esc}{$_}; +{ cod_inep => $e->{cod_inep}, escola => $e->{escola},
                                                      cobradas => $e->{cobradas}, $fmt->($e) } } @{ $m->{eo} } ] }
    } @ordem ],
  };
}

# Estimativa de um envio antes de disparar: destinatários × preço da categoria
# do modelo. { categoria, preco|null, estimativa|null }.
sub estimativa_envio ($class, $precos, $categoria, $n) {
  my $p = _preco($precos, $categoria);
  return { categoria => (defined $categoria ? lc $categoria : undef), preco => $p,
           estimativa => defined $p ? 0 + sprintf('%.2f', $p * $n) : undef };
}

1;
