package EduMaps::Controller::GestorEquipe;
use Mojo::Base 'EduMaps::Controller::Gestor', -signatures;
use utf8;
use EduMaps::Model::FolhaEquipe;

# #1116 (rodada BP, BP-01): a equipe da escola pela folha do SIOPE.
#   GET .../:cod_inep/equipe[?ano=AAAA] → { escola, rede, tambem_em_outra, ... }
# Só a escola da conta (_gestor_inep_ok). A folha por escola já é pública; o
# CPF nunca sai.

sub mostrar($self) {
  return unless $self->_gestor_inep_ok;
  my $ano = $self->param('ano');
  return $self->render(status => 400, json => { erro => 'ano_invalido' })
    if defined $ano && $ano ne '' && $ano !~ /^\d{4}$/;
  my $out = eval { EduMaps::Model::FolhaEquipe->escola($self->app->schema->storage->dbh, $self->param('cod_inep'),
    ano => (defined $ano && $ano ne '' ? $ano : undef)) };
  unless ($out) { $self->app->log->error("GestorEquipe: $@"); return $self->render(json => { error => 'Não foi possível carregar a equipe agora.' }, status => 500) }
  $self->render(json => $out);
}

1;
