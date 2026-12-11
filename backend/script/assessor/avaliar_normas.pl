#!/usr/bin/env perl
# O gate de "o que a norma permite" (#858): roda o conjunto de avaliação
# contra o acervo do banco configurado e escreve o relatório.
#
#   cd backend
#   EDUMAPS_DB_HOST=127.0.0.1 perl -Ilib script/assessor/avaliar_normas.pl \
#     [--saida ../docs/analises/assessor-normas-avaliacao-v1.md]
#
# Sai com 1 se houver trecho de vedação mostrado (o erro grave).
use Mojo::Base -strict, -signatures;
use FindBin;
use lib "$FindBin::Bin/../../lib";
use open ':std', ':encoding(UTF-8)';
use Getopt::Long;
use Mojo::File qw(path);
use Mojo::Server;
use POSIX qw(strftime);
use EduMaps::Model::Assessor::Normas;
use EduMaps::Model::Assessor::Versao;

my $raiz = path($FindBin::Bin)->dirname->dirname->dirname;
GetOptions(
  'conjunto=s' => \(my $conjunto = $raiz->child('data_pipeline/normas/avaliacao-assessor-normas-v1.yml')->to_string),
  'saida=s'    => \(my $saida),
) or die "uso: avaliar_normas.pl [--conjunto yml] [--saida md]\n";
my $N = 'EduMaps::Model::Assessor::Normas';
my $conj = $N->ler_conjunto($conjunto);
my $app = Mojo::Server->new->build_app('EduMaps');
$app->log->level('warn');
my $dbh = $app->schema->storage->dbh;
my @res = map { [ $_, $N->pontuar($dbh, $_) ] } @{ $conj->{casos} };
my $s = $N->resumo_avaliacao(\@res, $dbh);
printf "%-4s %s\n", $_->[0]{id}, $_->[1]{ok} ? 'ok' : join('; ', @{ $_->[1]{falhas} }) for @res;
printf "\ncobertura: %d/%d; trechos de vedação mostrados: %d; acervo: %d trechos de base, %d de vedação\n",
  @$s{qw(ok n graves)}, @{ $s->{acervo} }{qw(base vedacao)};
if ($saida) {
  path($saida)->spew($N->relatorio_avaliacao($conj, \@res, $s, strftime('%Y-%m-%d', localtime)), 'UTF-8');
  say "relatório: $saida";
}
exit($s->{graves} ? 1 : 0);
