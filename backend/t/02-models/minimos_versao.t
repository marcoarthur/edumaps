use Mojo::Base -strict;
use utf8;
use Test2::V0;
use Mojo::File qw(curfile);
use EduMaps::Model::MinimosEducacao;

# #905 (FU-02): a versão citável do método dos mínimos é a mesma no código,
# no histórico de /fontes e nos textos que dizem qual é a atual.
my $M = 'EduMaps::Model::MinimosEducacao';
my $v = $EduMaps::Model::MinimosEducacao::METODO;
like $v, qr/^minimos-v\d+$/, 'a versão';
is $EduMaps::Model::MinimosEducacao::HISTORICO[0]{versao}, $v, 'a primeira linha do histórico é a atual';
my %visto;
ok !$visto{ $_->{versao} }++, "$_->{versao} uma vez no histórico" for @EduMaps::Model::MinimosEducacao::HISTORICO;

my $docs = curfile->dirname->dirname->dirname->dirname->child('docs');
for my $f (qw(ajuda/comunidade/dinheiro-da-educacao.md ajuda/comunidade/base-de-analise.md
              ajuda/comunidade/comparar-redes-municipais.md ajuda/comunidade/fontes-e-metodologia.md
              analises/minimos-fontes.md)) {
  my $p = $docs->child(split m{/}, $f);
  skip_all("docs/ fora do checkout (deploy)") unless -e $p;
  my $t = $p->slurp('UTF-8');
  like $t, qr/\Q`$v`\E/, "$f cita a versão atual";
}
done_testing;
