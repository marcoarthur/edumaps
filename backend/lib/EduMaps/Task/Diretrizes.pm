package EduMaps::Task::Diretrizes;
use Mojo::Base 'Mojolicious::Plugin', -signatures;
use utf8;
use EduMaps::Model::Diretrizes;
use EduMaps::Model::Diretrizes::Consulta;

# #840: a consulta da escola às normas do PDDE roda na fila `analytics` (o
# embedding e o modelo de linguagem levam de 6 a 15 s). O job grava o
# resultado na própria consulta; a tela a acompanha pelo id
# (GET /api/gestor/:cod_inep/diretrizes/consultas/:id).
sub register ($self, $app, $config) {
  $app->minion->add_task(diretrizes_consultar => sub ($job, $id) {
    my $deps = EduMaps::Model::Diretrizes->deps_do_app($job->app);
    my $s = EduMaps::Model::Diretrizes::Consulta->processar($deps, $id);
    $job->finish({ consulta => 0 + $id, situacao => $s });
  });
}

1;
