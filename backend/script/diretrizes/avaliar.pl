#!/usr/bin/env perl
# O gate do método diretrizes-v1 (#839): roda o conjunto de avaliação contra
# o banco e o serviço analítico configurados e escreve o relatório.
#
#   cd backend
#   EDUMAPS_DB_HOST=127.0.0.1 ANALYTICS_URL=http://127.0.0.1:8000 \
#     perl -Ilib script/diretrizes/avaliar.pl [--so V01,B02] [--saida ../docs/analises/diretrizes-avaliacao-v2.md]
#
# Usa a config do Painel (o provedor e a trava do remoto), como a tela usará.
use Mojo::Base -strict, -signatures;
use FindBin;
use lib "$FindBin::Bin/../../lib";
use open ':std', ':encoding(UTF-8)';
use Getopt::Long;
use Mojo::File qw(path);
use Mojo::JSON qw(encode_json);
use Mojo::Server;
use POSIX qw(strftime);
use EduMaps::Model::Diretrizes;
use EduMaps::Model::Diretrizes::Avaliacao;

my $raiz = path($FindBin::Bin)->dirname->dirname->dirname;
GetOptions(
  'conjunto=s' => \(my $conjunto = $raiz->child('data_pipeline/normas/avaliacao-diretrizes-v3.yml')->to_string),
  'saida=s'    => \(my $saida),
  'so=s'       => \(my $so),
) or die "uso: avaliar.pl [--conjunto yml] [--saida md] [--so id,id]\n";

my $A = 'EduMaps::Model::Diretrizes::Avaliacao';
my $conj = $A->ler($conjunto);
my %so = map { ($_ => 1) } split /,/, $so // '';
my @acoes = grep { !%so || $so{ $_->{id} } } @{ $conj->{acoes} };

my $app = Mojo::Server->new->build_app('EduMaps');
$app->log->level('warn');
my $deps = EduMaps::Model::Diretrizes->deps_do_app($app);

my (@pares, %llm, %emb);
for my $a (@acoes) {
  my $r = eval { EduMaps::Model::Diretrizes->classificar($a, $deps) } // { estado => 'erro', erro => ($@ =~ s/\s+$//r) };
  $llm{"$r->{llm}{model} ($r->{llm}{provider})"}++ if $r->{llm};
  $emb{ $r->{modo_busca} // '?' }++;
  my $sc = $A->pontuar_uma($a, $r);
  printf "%-4s %-14s %-14s (modelo: %-13s %s) %s %s\n", $a->{id}, $a->{estado}, $r->{estado}, $r->{estado_modelo} // '-', $r->{regra} // '',
    ($sc->{grave} ? 'GRAVE' : $sc->{dispositivo_ok} ? 'ok' : $sc->{estado_ok} ? 'disp' : 'x'),
    join('; ', map { $_->{dispositivo} } @{ $r->{citados} // [] });
  push @pares, [ $a, $r ];
}
my $s = $A->resumo(\@pares);
printf "\nestado: %d/%d; estado+dispositivo: %d/%d; erro grave: %d; vedação falsa: %d\n",
  @{ $s->{total} }{qw(estado_ok n dispositivo_ok n grave vedacao_falsa)};

if ($saida) {
  my ($modelo) = sort { $llm{$b} <=> $llm{$a} } keys %llm;
  my $md = $A->relatorio($conj, \@pares, {
    versao => $EduMaps::Model::Diretrizes::Versao::VERSAO, data => strftime('%Y-%m-%d', localtime),
    modelo => $modelo // '—', provedor => join(', ', sort keys %llm) || '—',
    embedding => join(', ', map { "$_: $emb{$_}" } sort keys %emb),
  });
  path($saida)->spew($md, 'UTF-8');
  say "relatório: $saida";
}
