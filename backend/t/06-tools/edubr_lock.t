# t/06-tools/edubr_lock.t
# O eduBR (pacote de outro repositório) fica fixado num pino só (#1091):
# analysis/edumapsr/inst/edubr.lock, com a tag (vX.Y.Z) e o commit.
#
# Quem instala o eduBR lê o commit desse arquivo: a imagem analytic
# (Dockerfile), o CI (analytics-tests.yml) e o deploy no LXC (Rexfile). O
# Remotes do DESCRIPTION precisa do commit escrito por extenso (o R não lê
# outro arquivo), e este teste confere que ele é o do pino. Antes, o commit
# ficava repetido à mão nos quatro lugares.
#
# Para atualizar o eduBR: versão e tag no eduBR, depois o Commit e a Tag do
# edubr.lock e o Remotes do DESCRIPTION, no mesmo PR (e a linha no memory.md).
use strict;
use warnings;
use utf8;
use Test::More;
use FindBin;
use Mojo::File qw(path);

my $raiz = path($FindBin::Bin)->child('..', '..', '..')->realpath;
my $lock = $raiz->child('analysis', 'edumapsr', 'inst', 'edubr.lock');
ok -f $lock, 'o pino do eduBR existe (analysis/edumapsr/inst/edubr.lock)';

my %pino = map { /^(\w+):\s*(.+?)\s*$/ ? ($1 => $2) : () } split /\n/, $lock->slurp;
like $pino{Commit} // '', qr/^[0-9a-f]{40}$/, 'Commit: o SHA completo';
like $pino{Tag} // '', qr/^v\d+\.\d+\.\d+$/, 'Tag: vX.Y.Z';
is $pino{Repositorio}, 'marcoarthur/eduBR', 'Repositorio';
my $sha = $pino{Commit} // 'sem-commit';

my $desc = $raiz->child('analysis', 'edumapsr', 'DESCRIPTION')->slurp;
my ($remote) = $desc =~ m{marcoarthur/eduBR\@([0-9a-f]+)};
is $remote, $sha, 'o Remotes do DESCRIPTION aponta o commit do pino';

# Os três instaladores leem o pino e não guardam outro commit do eduBR.
for my $arq ('analysis/edumapsr/Dockerfile', '.github/workflows/analytics-tests.yml',
  'backend/script/deploy/Rexfile') {
  my $txt = $raiz->child(split m{/}, $arq)->slurp;
  like $txt, qr/edubr\.lock/, "$arq lê o edubr.lock";
  my @fixos = $txt =~ m{eduBR[^\n]{0,40}?([0-9a-f]{40})}g;
  push @fixos, $txt =~ m{edubr_ref\s*=\s*'([0-9a-f]{40})'}g;
  is_deeply \@fixos, [], "$arq não repete um commit do eduBR";
}

done_testing;
