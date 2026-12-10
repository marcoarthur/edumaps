# #839 (épico #837, peça 2): o que as normas dizem sobre a ação. O
# orquestrador (EduMaps::Model::Diretrizes) com o serviço analítico
# simulado: o embedding só local sem o Painel liberar, os candidatos (a busca
# e TODAS as vedações), a resposta sem norma sem chamar o modelo, o
# embedding fora do ar (só o texto) e os trechos citados de volta.
# Normas "teste839c-*" e o exercício 2096: só este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Model::Diretrizes;

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'clean.norma_trecho.base ausente'
  unless $dbh->selectrow_array(q{SELECT 1 FROM pg_attribute WHERE attrelid = to_regclass('clean.norma_trecho') AND attname = 'base'});

my $limpar = sub { $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste839c-%'}) };
$limpar->();
END { $limpar->() if $dbh }

$dbh->do(q{INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, geral, vigencia_de, vigencia_ate, n_trechos, manifesto_versao)
           VALUES ('teste839c-geral', 'Resolução CD/FNDE', 96, 2096, '2096-01-01', 'FNDE', 'teste', 'https://www.gov.br/fnde/x.pdf', true, 2096, 2096, 3, 'teste')});
my $o = 0;
$dbh->do(q{INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao, base) VALUES ('teste839c-geral', ?, ?, ?, ?, ?, ?)}, undef, ++$o, @$_)
  for [ 'Art. 4º, III', 'Art. 4º', 'Os recursos destinam-se … III - na aquisição de material de consumo;', 0, 1 ],
      [ 'Art. 4º, § 2º, II', 'Art. 4º', '§ 2º. É vedada a aplicação dos recursos em: … II - gastos com pessoal;', 1, 0 ],
      [ 'Art. 4º, § 2º, IV', 'Art. 4º', '§ 2º. É vedada a aplicação dos recursos em: … IV - tarifas bancárias;', 1, 0 ];

# o serviço analítico simulado
package Fake {
  sub new ($c, %a) { bless { chamadas => [], %a }, $c }
  sub run_normas_embed ($s, $textos, $opts = {}) {
    push @{ $s->{chamadas} }, [ embed => $opts ];
    die "fora do ar\n" if $s->{embed_falha};
    return { modelo => 'bge-m3', vetores => [ [ (0.1) x 1024 ] ] };
  }
  sub run_normas_classificar ($s, $args) {
    push @{ $s->{chamadas} }, [ classificar => $args ];
    my ($cit) = grep { $_->{dispositivo} eq $s->{cita} } @{ $args->{candidatos} };
    return { estado => $s->{estado}, citados => [ $cit ? $cit->{id} : () ], justificativa => 'ok', estado_modelo => $s->{estado},
             regra => undef, versao => 'diretrizes-vX', llm => { provider => 'mock' } };
  }
}

my $Q = { acao => 'aquisição de material de consumo', destinacao => 'PDDE / PDDE Basico - 1 Parcela', exercicio => 2096 };
my $M = 'EduMaps::Model::Diretrizes';

subtest 'a classificação com os candidatos' => sub {
  my $a = Fake->new(estado => 'ha_base', cita => 'Art. 4º, III');
  my $r = $M->classificar($Q, { dbh => $dbh, analytics => $a, config => { provider => 'x' }, permite_remoto => 0 });
  is $a->{chamadas}[0], [ embed => { local_apenas => 1 } ], 'sem o Painel liberar: o embedding só local';
  my $args = $a->{chamadas}[1][1];
  ok !$args->{permite_remoto}, 'e a classificação também';
  is $args->{config}, { provider => 'x' }, 'a config do Painel vai junto';
  my @disp = map { $_->{dispositivo} } @{ $args->{candidatos} };
  my %bc = map { ($_->{dispositivo} => $_->{base}) } @{ $args->{candidatos} };
  ok $bc{'Art. 4º, III'} && !$bc{'Art. 4º, § 2º, II'}, 'a marca base vai ao classificador (diretrizes-v2)';
  ok( (grep { $_ eq 'Art. 4º, § 2º, II' } @disp) && (grep { $_ eq 'Art. 4º, § 2º, IV' } @disp), 'as vedações estão entre os candidatos');
  is scalar(@disp), scalar(keys %{{ map { ($_ => 1) } @disp }}), 'sem repetir';
  ok !grep({ exists $_->{url_oficial} } @{ $args->{candidatos} }), 'só o necessário vai ao R';

  is $r->{estado}, 'ha_base', 'o estado';
  is $r->{versao}, $EduMaps::Model::Diretrizes::Versao::VERSAO, 'a versão do registro';
  is $r->{citados}[0]{dispositivo}, 'Art. 4º, III', 'o trecho citado de volta';
  is $r->{citados}[0]{base}, 1, 'e é de base';
  like $r->{citados}[0]{url_oficial}, qr{^https://www\.gov\.br/}, 'com a URL oficial';
  is $r->{normas}[0]{nome}, 'Resolução CD/FNDE nº 96/2096', 'as normas consultadas';
  is $r->{modo_busca}, 'texto_sem_vetores', 'o vetor simulado não é do acervo (sem embedding): o modo diz';
};

subtest 'o Painel libera o remoto' => sub {
  my $a = Fake->new(estado => 'ha_vedacao', cita => 'Art. 4º, § 2º, II');
  my $r = $M->classificar($Q, { dbh => $dbh, analytics => $a, permite_remoto => 1 });
  is $a->{chamadas}[0], [ embed => { local_apenas => '' } ], 'o embedding sem a trava';
  ok $a->{chamadas}[1][1]{permite_remoto}, 'a classificação também';
  is $r->{citados}[0]{vedacao}, 1, 'o trecho citado é vedação';
};

subtest 'o embedding fora do ar: só o texto' => sub {
  my $a = Fake->new(estado => 'ha_base', cita => 'Art. 4º, III', embed_falha => 1);
  my $r = $M->classificar($Q, { dbh => $dbh, analytics => $a });
  is $r->{modo_busca}, 'texto', 'o modo';
  like $r->{aviso}, qr/só pelo texto/, 'e o aviso';
  is $r->{estado}, 'ha_base', 'classifica mesmo assim';
};

subtest 'sem norma vigente: não encontrei sem chamar o modelo' => sub {
  my $a = Fake->new(estado => 'ha_base', cita => 'Art. 4º, III');
  my $r = $M->classificar({ %$Q, exercicio => 2095 }, { dbh => $dbh, analytics => $a });
  is $r->{estado}, 'nao_encontrei', 'o estado';
  is $r->{motivo}, 'sem_norma', 'o motivo';
  ok !grep({ $_->[0] eq 'classificar' } @{ $a->{chamadas} }), 'o modelo não foi chamado';
  like dies { $M->classificar({ acao => 'x' }, { dbh => $dbh, analytics => $a }) }, qr/obrigatórios/, 'sem a destinação';
};

done_testing;
