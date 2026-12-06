# t/02-models/metodos_dinheiro_versao.t
# #771 (DR-02): os métodos do dinheiro da educação publicados em /fontes. Em
# cada modelo, a primeira linha do histórico é a versão em uso; a ajuda
# pública cita a versão atual de cada um.
use lib qw(t/lib lib);
use Imports;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::File qw(path);
use EduMaps::Model::ExecucaoEducacao;
use EduMaps::Model::MinimosEducacao;
use EduMaps::Model::UexEscola;

no warnings 'once';
my %em_uso = (
  ExecucaoEducacao => $EduMaps::Model::ExecucaoEducacao::METODO,
  MinimosEducacao  => $EduMaps::Model::MinimosEducacao::METODO,
  UexEscola        => $EduMaps::Model::UexEscola::VERSAO,
);
my $ajuda = path('../docs/ajuda/comunidade/dinheiro-da-educacao.md')->slurp('UTF-8');

for my $m (sort keys %em_uso) {
  subtest $m => sub {
    no strict 'refs';
    my @hist = @{"EduMaps::Model::${m}::HISTORICO"};
    ok @hist, 'tem histórico';
    is $hist[0]{versao}, $em_uso{$m}, 'a primeira linha do histórico é a versão em uso';
    for my $h (@hist) {
      like $h->{data}, qr/^\d{4}-\d{2}-\d{2}$/, "$h->{versao}: data";
      ok length($h->{mudou}) > 10, "$h->{versao}: o que mudou";
    }
    like $ajuda, qr/\Q`$em_uso{$m}`\E/, 'a ajuda cita a versão atual';
  };
}

done_testing;
