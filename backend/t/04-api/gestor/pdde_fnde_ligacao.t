# t/04-api/gestor/pdde_fnde_ligacao.t
# #729 (épico #712): a ligação v2 — gestor > FNDE > nome (alta ou média) — e
# a UEx que representa várias escolas (fração pelo pago do FNDE no ano;
# partes iguais quando falta o pago de alguma escola).
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use open ':std', ':encoding(UTF-8)';
use EduMaps::Model::UexEscola;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $has = $dbh->selectrow_array("SELECT to_regclass('clean.pdde_fnde_repasse')");
skip_all('clean.pdde_fnde_repasse ausente (migration nao aplicada)') unless $has;

my $M    = 'EduMaps::Model::UexEscola';
my $IBGE = '9972901';   # município fictício
my %E = (A => '60729101', B => '60729102', C => '60729103', D => '60729104', E => '60729105', F => '60729106', G => '60729107');
my %U = map { $_ => "607291000001$_" } qw(01 02 03 04 05);
my $ANO = 2088;   # nenhum outro teste usa (o FNDE é global)

my $limpar = sub {
  $dbh->do('DELETE FROM clean.pdde_uex WHERE codigo_ibge = ?', {}, $IBGE);
  $dbh->do('DELETE FROM clean.uex_escola_sugestao WHERE codigo_ibge = ?', {}, $IBGE);
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_ibge = ?', {}, $IBGE);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE ano = ?', {}, $ANO);
  $dbh->do('DELETE FROM clean.uex_escola_confirmacao WHERE codigo_inep = ANY(?)', {}, [ values %E ]);
  $dbh->do('DELETE FROM clean.uex_escola_auditoria WHERE codigo_inep = ANY(?)', {}, [ values %E ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?) AND nu_ano_censo = 2025', {}, [ values %E ]);
};
$limpar->();
END { $limpar->() if $has }

my %NOME = (A => 'EMEF ALFA', B => 'EMEF BRAVO', C => 'EMEF CHARLIE', D => 'EMEF DELTA', E => 'EMEF ECHO', F => 'EMEF FOXTROT', G => 'EMEF GOLF');
$dbh->do('INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, tp_situacao_funcionamento)
          VALUES (2025, ?, ?, 3, ?, 1)', {}, $E{$_}, $NOME{$_}, $IBGE) for sort keys %E;

my $cgu = sub ($cnpj, $nome, $am, $valor) {
  $dbh->do(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
             VALUES (?, ?, ?, 'ZZ', '0515', ?, ?, 'cnpj')}, {}, $cnpj, $nome, $IBGE, $am, $valor);
};
$cgu->($U{'01'}, 'APM EMEF ALFA', "${ANO}04", 1000);       # o nome diz A; o FNDE diz B
$cgu->($U{'02'}, 'CAIXA ESCOLAR CONSORCIO', "${ANO}04", 800);  # UEx de C e D
$cgu->($U{'03'}, 'APM EMEF ECHO', "${ANO}04", 500);        # o FNDE diz E; o gestor de E confirma a 04
$cgu->($U{'04'}, 'ASSOCIACAO QUALQUER', "${ANO}04", 70);
$cgu->($U{'05'}, 'CAIXA ESCOLAR OUTRO CONSORCIO', "${ANO}04", 100);  # UEx de F e G, só F com pago

my $fnde = sub ($inep, $cnpj, $pago) {
  $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, cnpj_uex, uf, destinacao, programa, pago_total)
             VALUES (?, ?, ?, 'ZZ', 'PDDE / PDDE Basico - 1 Parcela', 'PDDE', ?)}, {}, $ANO, $inep, $cnpj, $pago);
};
$fnde->($E{B}, $U{'01'}, 900);
$fnde->($E{C}, $U{'02'}, 300);
$fnde->($E{D}, $U{'02'}, 100);
$fnde->($E{E}, $U{'03'}, 500);
$fnde->($E{F}, $U{'05'}, 80);
$fnde->($E{G}, $U{'05'}, undef);

$dbh->do('INSERT INTO clean.uex_escola_confirmacao (codigo_inep, cnpj_uex) VALUES (?, ?)', {}, $E{E}, $U{'04'});

$M->calcular_municipio($dbh, $IBGE);
my $pdde = sub ($inep) {
  $dbh->selectall_arrayref(q{SELECT cnpj_uex, valor::float8, origem, confianca, fracao::float8, versao
                               FROM analytics.pdde_escola_mes WHERE codigo_inep = ? ORDER BY cnpj_uex}, {}, $inep);
};

subtest 'o FNDE vale sobre o nome' => sub {
  my ($s) = $dbh->selectrow_array('SELECT codigo_inep FROM clean.uex_escola_sugestao WHERE cnpj_uex = ?', {}, $U{'01'});
  is($s, $E{A}, 'pelo nome, a UEx 01 iria para A');
  is($pdde->($E{A}), [], 'A não recebe: o FNDE diz que a 01 é de B');
  is($pdde->($E{B}), [[ $U{'01'}, 1000, 'fnde', 'fnde', 1, 'uex-escola-v2' ]], 'B recebe pela ligação do FNDE');
};

subtest 'a UEx de várias escolas: a fração pelo pago do FNDE' => sub {
  is($pdde->($E{C}), [[ $U{'02'}, 600, 'fnde', 'fnde', 0.75, 'uex-escola-v2' ]], 'C: 300 de 400 do pago -> 75% de 800');
  is($pdde->($E{D}), [[ $U{'02'}, 200, 'fnde', 'fnde', 0.25, 'uex-escola-v2' ]], 'D: 25%');
  is($pdde->($E{F})->[0][4], 0.5, 'F e G: sem o pago de G, partes iguais');
  is($pdde->($E{G})->[0][1], 50, 'G: metade de 100');
};

subtest 'o gestor vale sobre o FNDE' => sub {
  is($pdde->($E{E}), [[ $U{'04'}, 70, 'gestor', 'confirmada', 1, 'uex-escola-v2' ]], 'E recebe a UEx que o gestor confirmou, não a do FNDE');
};

subtest 'o painel do gestor e a busca' => sub {
  my $b = $M->da_escola($dbh, $E{B});
  is($b->{ligacao}{origem}, 'fnde', 'a ligação de B é do FNDE');
  is($b->{ligacao}{cnpj_uex}, $U{'01'}, 'a UEx 01');
  my $a = $M->da_escola($dbh, $E{A});
  is($a->{ligacao}, undef, 'A fica sem ligação automática (a UEx sugerida é de B pelo FNDE)');
  my ($alt) = grep { $_->{cnpj_uex} eq $U{'01'} } @{ $M->alternativas($dbh, $E{A}, '') };
  is($alt->{fnde_para}, $E{B}, 'a busca diz que a 01 está ligada pelo FNDE a B');
};

done_testing;
