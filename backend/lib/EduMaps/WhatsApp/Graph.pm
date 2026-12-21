package EduMaps::WhatsApp::Graph;
use Mojo::Base -base, -signatures;
use utf8;
use Mojo::UserAgent;
use Mojo::URL;

# ============================================================================
# Cliente mínimo da WhatsApp Cloud API (Graph) para a conta da REDE (#1032)
# ============================================================================
#
# Só o que o EduMaps usa com a conta da rede:
#   numero($phone_number_id)                 o número (display_phone_number, verified_name)
#   modelo($waba_id, $nome, $idioma)         o modelo aprovado (status, category, corpo)
#   enviar_modelo($phone_number_id, $to, $nome, $idioma, \@params)
#
# Toda resposta é { ok => 1, ... } ou { ok => 0, status, error }. O token nunca
# aparece no erro. Nos testes, a classe é trocada por uma falsa (opção
# `graph_class` de quem a constrói): nada sai para a Meta.

has token => sub { die "EduMaps::WhatsApp::Graph: token ausente\n" };
has base  => 'https://graph.facebook.com/v20.0';
has ua    => sub { Mojo::UserAgent->new(request_timeout => 20, connect_timeout => 10) };

sub _get ($self, $path, %q) {
  my $url = Mojo::URL->new($self->base . $path)->query(%q);
  return $self->_res($self->ua->get($url => { Authorization => 'Bearer ' . $self->token }));
}

sub _post ($self, $path, $json) {
  return $self->_res($self->ua->post($self->base . $path => { Authorization => 'Bearer ' . $self->token } => json => $json));
}

sub _res ($self, $tx) {
  my $res  = $tx->res;
  my $json = eval { $res->json };
  return { ok => 1, json => $json } if $res->is_success;
  my $msg = ref $json eq 'HASH' && ref $json->{error} eq 'HASH' ? $json->{error}{message} : undef;
  $msg //= $tx->error ? $tx->error->{message} : 'falha desconhecida';
  return { ok => 0, status => $res->code // 0, error => "Meta: $msg" };
}

sub numero ($self, $phone_number_id) {
  my $r = $self->_get("/$phone_number_id", fields => 'display_phone_number,verified_name');
  return $r unless $r->{ok};
  my $j = $r->{json} // {};
  return { ok => 1, numero => $j->{display_phone_number}, nome => $j->{verified_name} };
}

# O modelo pelo nome e idioma. { ok, encontrado, situacao, categoria, corpo, parametros }
sub modelo ($self, $waba_id, $nome, $idioma) {
  my $r = $self->_get("/$waba_id/message_templates", name => $nome, fields => 'name,language,status,category,components');
  return $r unless $r->{ok};
  my ($t) = grep { ($_->{name} // '') eq $nome && ($_->{language} // '') eq $idioma }
            @{ ref $r->{json} eq 'HASH' && ref $r->{json}{data} eq 'ARRAY' ? $r->{json}{data} : [] };
  return { ok => 1, encontrado => 0 } unless $t;
  my ($body) = grep { uc($_->{type} // '') eq 'BODY' } @{ $t->{components} // [] };
  my $texto = $body ? $body->{text} // '' : '';
  my %n = map { $_ => 1 } $texto =~ /\{\{(\d+)\}\}/g;
  return { ok => 1, encontrado => 1, situacao => $t->{status}, categoria => $t->{category},
           corpo => $texto, parametros => scalar(keys %n) };
}

sub enviar_modelo ($self, $phone_number_id, $to, $nome, $idioma, $params) {
  my $r = $self->_post("/$phone_number_id/messages", {
    messaging_product => 'whatsapp',
    to                => $to,
    type              => 'template',
    template          => {
      name       => $nome,
      language   => { code => $idioma },
      components => [ { type => 'body', parameters => [ map { +{ type => 'text', text => "$_" } } @$params ] } ],
    },
  });
  return $r unless $r->{ok};
  my $j = $r->{json} // {};
  my $id = ref $j->{messages} eq 'ARRAY' && ref $j->{messages}[0] eq 'HASH' ? $j->{messages}[0]{id} : undef;
  return { ok => 1, mensagem_id => $id };
}

1;
