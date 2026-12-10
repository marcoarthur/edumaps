# t/02-models/diretrizes_versao.t
# #839: a versão citável do método diretrizes-v1. O registro em
# EduMaps::Model::Diretrizes::Versao, a função do pacote R
# (`diretrizes_versao()`) e o cabeçalho do documento de método têm de dizer
# a mesma versão.
use lib qw(t/lib lib);
use Imports;
use utf8;
use open ':std', ':encoding(UTF-8)';
use Mojo::File qw(path);
use EduMaps::Model::Diretrizes::Versao;

my $versao = $EduMaps::Model::Diretrizes::Versao::VERSAO;
my @hist   = @EduMaps::Model::Diretrizes::Versao::HISTORICO;
my $raiz   = path('..');

subtest 'registro' => sub {
  like $versao, qr/^diretrizes-v\d+$/, 'formato diretrizes-vN';
  is $hist[0]{versao}, $versao, 'a primeira linha do histórico é a versão atual';
  my @n = map { /-v(\d+)$/ ? $1 : -1 } map { $_->{versao} } @hist;
  is \@n, [reverse 1 .. @hist], 'histórico do mais novo ao mais antigo, sem buraco';
  for my $h (@hist) {
    like $h->{data}, qr/^\d{4}-\d{2}-\d{2}$/, "$h->{versao}: data";
    ok length($h->{mudou}) > 10, "$h->{versao}: o que mudou";
  }
};

subtest 'a mesma versão no R e no documento de método' => sub {
  my $r = $raiz->child('analysis/edumapsr/R/diretrizes.R')->slurp('UTF-8');
  my ($no_r) = $r =~ /diretrizes_versao <- function\(\) "([^"]+)"/;
  is $no_r, $versao, 'diretrizes_versao() do pacote R';
  my $doc = $raiz->child('docs/analises/diretrizes.md')->slurp('UTF-8');
  my ($no_doc) = $doc =~ /\*\*Versão do método\*\*: `([^`]+)`/;
  is $no_doc, $versao, 'cabeçalho de docs/analises/diretrizes.md';
};

done_testing;
