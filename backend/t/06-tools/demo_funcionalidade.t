# t/06-tools/demo_funcionalidade.t
# #1135 (rodada DM, DM-01, D-DM-1): o nome da funcionalidade de cada vídeo de
# demonstração (`funcionalidade: "..."` no `demo.meta` de
# frontend/edumaps/e2e/demo/*.spec.js) é o título de uma ficha de
# docs/funcionalidades/ ou "Título: o recorte". Sem isso a cobertura dos demos
# não se mede, e o canal do YouTube espera 95% das funcionalidades com vídeo.
#
# O teste também informa (diag) a cobertura: as fichas ativas e parciais com
# ao menos um demo, e as que faltam. A cobertura não falha o teste: é a régua.
use strict;
use warnings;
use utf8;
use Test::More;
use File::Basename qw(dirname);
use Cwd qw(abs_path);

binmode Test::More->builder->$_, ':encoding(UTF-8)' for qw(output failure_output todo_output);

my $raiz = abs_path(dirname(__FILE__) . '/../../..');
my $demos = "$raiz/frontend/edumaps/e2e/demo";
my $fichas = "$raiz/docs/funcionalidades";
plan skip_all => 'sem a pasta dos demos ou das fichas' unless -d $demos && -d $fichas;

sub ler { my ($p) = @_; open my $fh, '<:encoding(UTF-8)', $p or die "$p: $!"; local $/; <$fh> }

my (%titulo, %ativa);   # título => ficha; ficha => ativa/parcial
for my $p (glob "$fichas/*/*.md") {
  my $s = ler($p);
  my ($t) = $s =~ /^titulo:\s*"?(.*?)"?\s*$/m or next;
  my ($st) = $s =~ /^status:\s*(\S+)/m;
  (my $rel = $p) =~ s{^\Q$fichas\E/}{};
  $titulo{$t} = $rel;
  $ativa{$rel} = 1 if ($st // '') =~ /^(ativo|parcial)$/;
}
ok %titulo, 'há fichas';

my %coberta;
for my $p (sort glob "$demos/*.spec.js") {
  my $s = ler($p);
  (my $nome = $p) =~ s{.*/}{};
  my ($f) = $s =~ /funcionalidade:\s*"([^"]+)"/ or do { fail("$nome: sem funcionalidade no demo.meta"); next };
  my ($base) = $f =~ /^([^:]+?)(?::\s.*)?$/;
  my $ficha = $titulo{$f} // $titulo{$base};
  ok $ficha, "$nome: \"$f\" é o título de uma ficha (ou \"Título: recorte\")"
    or diag "títulos parecidos: " . join(', ', grep { index(lc $_, lc substr($base, 0, 8)) >= 0 } sort keys %titulo);
  $coberta{$ficha} = 1 if $ficha;
}

my @ativas = sort keys %ativa;
my @com = grep { $coberta{$_} } @ativas;
diag sprintf 'Cobertura dos demos: %d de %d fichas ativas e parciais (%.0f%%; a meta do canal é 95%%).',
  scalar @com, scalar @ativas, @ativas ? 100 * @com / @ativas : 0;
diag "Sem demo: " . join(', ', grep { !$coberta{$_} } @ativas) if $ENV{DEMO_COBERTURA_LISTA};

done_testing;
