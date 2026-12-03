package EduMaps::Controller::GestorPdde;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use Encode ();
use EduMaps::Model::UexEscola;
use EduMaps::Model::PddeEscola;
use EduMaps::Model::PddePrestacao;

# #714 (épico #712): a UEx da escola no painel do gestor.
# Sessão do gestor (gestor#_require_gestor) + posse do cod_inep: outra
# escola recebe 403.
#
#   GET .../pdde/uex                     a ligação que vale, a sugestão e o histórico
#   GET .../pdde/uex/alternativas?q=     as UEx do município, por nome ou CNPJ
#   PUT .../pdde/uex                     { cnpj_uex } ou { sem_uex: true }
#   GET .../pdde/linha-do-tempo          os repasses por mês e ano, o calendário
#                                        usual e o repasse por aluno (#715)
#   GET .../pdde/execucao?ano=           recebido × planejado × executado por
#                                        fonte e o saldo parado (#716)
#   GET .../pdde/prestacao?ano=          a prestação de contas assistida (#717)
#   GET .../pdde/prestacao/relatorio?ano=&formato=csv   o relatório (JSON ou CSV)

my $M = 'EduMaps::Model::UexEscola';

sub _dbh($self) { $self->app->schema->storage->dbh }

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  $self->render(json => $M->da_escola($self->_dbh, $self->param('cod_inep')));
}

sub alternativas($self) {
  return unless $self->_gestor_inep_ok;
  my $q = $self->param('q') // '';
  $q = substr($q, 0, 100);
  $self->render(json => { uex => $M->alternativas($self->_dbh, $self->param('cod_inep'), $q) });
}

sub confirmar($self) {
  return unless $self->_gestor_inep_ok;
  my $in = $self->req->json;
  return $self->render(json => { error => 'Corpo JSON inválido' }, status => 400) unless ref $in eq 'HASH';
  my $out = eval { $M->confirmar($self->_dbh, $self->param('cod_inep'), $self->stash('gestor')->{id}, $in) };
  if (my $err = $@) {
    return $self->render(json => { error => $err->{error} }, status => $err->{status}) if ref $err eq 'HASH';
    $self->app->log->error("GestorPdde: $err");
    return $self->render(json => { error => 'Não foi possível salvar. Tente novamente.' }, status => 500);
  }
  $self->render(json => $out);
}

# #715: a linha do tempo. As semelhantes são as do painel (município; se
# poucas têm repasse ligado, o estado).
sub linha_do_tempo($self) {
  return unless $self->_gestor_inep_ok;
  my $inep = $self->param('cod_inep');
  my $dbh  = $self->_dbh;
  my $sem  = sub ($scope) {
    my $r = eval { $self->instantiate_model(model => 'Gestor')->similar_schools({ cod_inep => $inep, scope => $scope, limit => 30 }) };
    return [ map { $_->{id_escola} } @{ ($r && $r->{similares}) || [] } ];
  };
  my $out = EduMaps::Model::PddeEscola->linha_do_tempo($dbh, $inep, $sem->('municipio'));
  if ($out->{por_aluno} && $out->{por_aluno}{semelhantes}{n} < 3) {
    my $uf = EduMaps::Model::PddeEscola->linha_do_tempo($dbh, $inep, $sem->('estado'));
    $out->{por_aluno} = $uf->{por_aluno};
    $out->{por_aluno}{semelhantes}{escopo} = 'estado' if $out->{por_aluno};
  }
  elsif ($out->{por_aluno}) { $out->{por_aluno}{semelhantes}{escopo} = 'municipio' }
  $self->render(json => $out);
}

# #716: recebido × planejado × executado e o saldo parado.
sub execucao($self) {
  return unless $self->_gestor_inep_ok;
  my $ano = $self->param('ano');
  return $self->render(json => { error => 'Ano inválido.' }, status => 400) if defined $ano && $ano !~ /^\d{4}$/;
  my $inep = $self->param('cod_inep');
  my $dbh  = $self->_dbh;
  my $dias = eval { $self->instantiate_model(model => 'AppConfig')->dinheiro_config->{saldo_parado_dias} }
    // $EduMaps::Model::PddeEscola::SALDO_PARADO_DIAS;
  my $out = EduMaps::Model::PddeEscola->recebido_planejado($dbh, $inep, $ano);
  $out->{saldo_parado}      = EduMaps::Model::PddeEscola->saldo_parado($dbh, [$inep], $dias)->{$inep};
  $out->{saldo_parado_dias} = 0 + $dias;
  my $ctx = EduMaps::Model::PddeEscola->contexto_saldo($dbh, $inep);   # #743
  $out->{$_} = $ctx->{$_} for keys %$ctx;
  $self->render(json => $out);
}

# #717: a prestação de contas assistida do PDDE.
sub prestacao($self) {
  return unless $self->_gestor_inep_ok;
  my $ano = $self->param('ano');
  return $self->render(json => { error => 'Ano inválido.' }, status => 400) if defined $ano && $ano !~ /^\d{4}$/;
  my $out = EduMaps::Model::PddePrestacao->prestacao($self->_dbh, $self->param('cod_inep'), $ano)
    // return $self->render(json => { error => 'Escola não encontrada no Censo.' }, status => 404);
  $out->{plano_vigente_id} = EduMaps::Model::PddeEscola->plano_vigente($self->_dbh, $self->param('cod_inep'));   # #759
  $self->render(json => $out);
}

sub prestacao_relatorio($self) {
  return unless $self->_gestor_inep_ok;
  my $ano = $self->param('ano') // '';
  return $self->render(json => { error => 'Informe o ano (AAAA).' }, status => 400) unless $ano =~ /^\d{4}$/;
  my $rel = EduMaps::Model::PddePrestacao->relatorio($self->_dbh, $self->param('cod_inep'), $ano)
    // return $self->render(json => { error => 'Escola não encontrada no Censo.' }, status => 404);
  if (($self->param('formato') // '') eq 'csv') {
    my $nome = sprintf 'prestacao-pdde-%s-%s.csv', $self->param('cod_inep'), $ano;
    $self->res->headers->content_disposition(qq{attachment; filename="$nome"});
    return $self->render(data => Encode::encode('UTF-8', "\x{FEFF}" . EduMaps::Model::PddePrestacao->relatorio_csv($rel)),
      format => 'csv');
  }
  $self->render(json => $rel);
}

1;
