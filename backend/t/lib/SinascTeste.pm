package SinascTeste;
use strict;
use warnings;
use DBI;

# Os testes que gravam em clean.sinasc_nascidos e o teste do watchdog de
# travamento (t/05-tasks/ingestion_runner.t, "Detecta stall") rodam um de
# cada vez. O watchdog do Runner conta as linhas de clean.sinasc_nascidos como
# sinal de progresso (#801). Com `prove -j4`, um teste gravando nascidos no
# meio do "stall" de 1 s parecia progresso, e o watchdog não abortava. Quem
# grava nascidos ou testa o stall chama `travar` antes. A trava é de sessão,
# numa conexão só dela, e sai sozinha quando o processo acaba. Mesmo padrão
# do ConfigSnapshot.

our $TRAVA         = 4_157_041_801;   # chave da advisory lock (fixa, só dos testes)
our $ESPERA_MAXIMA = '10min';
my  $CONEXAO;

# travar($dbh): com a conexão do teste (clonada); travar(): pelo ambiente
# (EDUMAPS_DB_*), para quem não tem app. Sem banco, não há o que travar.
sub travar {
  my ($dbh) = @_;
  return 1 if $CONEXAO;
  $CONEXAO = $dbh
    ? $dbh->clone({ AutoCommit => 1, RaiseError => 1, PrintError => 0 })
    : eval {
        my $dsn = sprintf 'dbi:Pg:dbname=%s;host=%s;port=%s',
          $ENV{EDUMAPS_DB_NAME} // 'edumaps_ci', $ENV{EDUMAPS_DB_HOST} // '127.0.0.1', $ENV{EDUMAPS_DB_PORT} // 5432;
        DBI->connect($dsn, $ENV{EDUMAPS_DB_USER} // 'ci', $ENV{EDUMAPS_DB_PASS} // 'ci',
                     { AutoCommit => 1, RaiseError => 1, PrintError => 0 });
      };
  return 0 unless $CONEXAO;
  $CONEXAO->do("SET lock_timeout = '$ESPERA_MAXIMA'");
  $CONEXAO->do('SELECT pg_advisory_lock(?)', {}, $TRAVA);
  return 1;
}

sub soltar {
  my $c = $CONEXAO or return;
  undef $CONEXAO;
  eval { $c->do('SELECT pg_advisory_unlock(?)', {}, $TRAVA); $c->disconnect; 1 };
}

END { soltar() }

1;
