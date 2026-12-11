use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use lib 't/lib';
use EduMaps::Model::Assessor;

# #870 (AS-03): a educação especial sem o recurso no Censo. O aponte puro, e
# no banco: o assessor sincroniza o plano de manutenção (a escola sem a tela
# aberta) e "já resolvido" (descartar) não volta.

my $A = 'EduMaps::Model::Assessor';
my $sinal = sub ($inc) { (grep { $_->{sinal} eq 'inclusao_sem_recurso' } @{ $A->sinais({ manutencao => { essenciais_abertas => [], inclusao => $inc } }) })[0] };
my @nec = ({ id => 1, chave => 'material_educacao_especial', descricao => 'Material pedagógico de educação especial', categoria => 'essencial' },
           { id => 2, chave => 'sala_aee', descricao => 'Sala de atendimento educacional especializado', categoria => 'desejavel' });

subtest 'o aponte' => sub {
  my $s = $sinal->({ necessidades => \@nec, matricula_especial => [ { ano => 2025, matriculas => 35 }, { ano => 2024, matriculas => 20 } ] });
  ok $s, 'dispara';
  is $s->{frase}, 'A educação especial passou de 20 para 35 alunos (Censo 2024 a 2025), e o Censo 2025 não declara material pedagógico de educação especial nem sala de atendimento educacional especializado. Se a escola já tem, marque como já resolvido no plano de manutenção.', 'a frase com N para M e o ano';
  is $s->{chave}, 'censo:2025', 'a chave pelo ano do Censo';
  $s = $sinal->({ necessidades => [ $nec[0] ], matricula_especial => [ { ano => 2025, matriculas => 1 } ] });
  like $s->{frase}, qr/^A escola tem 1 aluno da educação especial \(Censo 2025\), e o Censo 2025 não declara material pedagógico de educação especial\./, 'um Censo só';
  ok !$sinal->({ necessidades => [], matricula_especial => [ { ano => 2025, matriculas => 35 } ] }), 'o Censo declara: nada';
  ok !$sinal->({ necessidades => \@nec, matricula_especial => [ { ano => 2025, matriculas => 0 } ] }), 'sem matrícula: nada';
  my $g = $A->guia('inclusao_sem_recurso', $s->{dados});
  is $g->{link}, '/gestor/manutencao', 'a tela do plano de manutenção';
  like $g->{sugestao}{acao}{descricao}, qr/^Prover para a educação especial: material pedagógico/, 'a sugestão';
  is $g->{sugestao}{necessidade}, undef, 'a necessidade já existe';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
my $INEP = '60870001';
my $limpar = sub {
  $dbh->do('DELETE FROM clean.assessor_apontes WHERE cod_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.censo_matriculas WHERE co_entidade = ?', undef, $INEP);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', undef, $INEP);
};
$limpar->();
END { $limpar->() if $dbh }

subtest 'no banco: a sincronização e o "já resolvido"' => sub {
  for my $ano (2093, 2094) {
    $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
               tp_situacao_funcionamento, in_material_ped_edu_esp, in_sala_atendimento_especial)
               VALUES (?, ?, 'Escola Inclusão', 3, 6087001, 'Vila 870', 'ZZ', 1, 0, 1)}, undef, $ano, $INEP);
    $dbh->do(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_esp) VALUES (?, ?, 300, ?)},
             undef, $ano, $INEP, $ano == 2093 ? 8 : 14);
  }
  my $r = $A->atualizar($dbh, $INEP);
  my ($a) = grep { $_->{sinal} eq 'inclusao_sem_recurso' } @{ $r->{apontes} };
  ok $a, 'o aponte, sem o gestor abrir o plano de manutenção';
  like $a->{frase}, qr/^A educação especial passou de 8 para 14 alunos \(Censo 2093 a 2094\), e o Censo 2094 não declara material pedagógico de educação especial\./, '…com a matrícula e o ano (a sala de AEE o Censo declara)';
  my ($n) = $dbh->selectrow_array(q{SELECT count(*) FROM clean.manutencao_necessidades WHERE cod_inep = ? AND chave = 'material_educacao_especial' AND situacao = 'aberta'}, undef, $INEP);
  is $n, 1, 'a necessidade no plano de manutenção';
  ok !(grep { $_->{sinal} eq 'necessidade_sem_fonte' && grep { $_->{descricao} =~ /educação especial/ } @{ $_->{dados}{necessidades} } } @{ $r->{apontes} }), 'não repete no aponte de necessidades sem fonte';

  $dbh->do(q{UPDATE clean.manutencao_necessidades SET situacao = 'descartada', motivo_descarte = 'já temos o material' WHERE cod_inep = ? AND chave = 'material_educacao_especial'}, undef, $INEP);
  $r = $A->atualizar($dbh, $INEP);
  ok !(grep { $_->{sinal} eq 'inclusao_sem_recurso' } @{ $r->{apontes} }), '"já resolvido": o aponte sai';
  $r = $A->atualizar($dbh, $INEP);
  ok !(grep { $_->{sinal} eq 'inclusao_sem_recurso' } @{ $r->{apontes} }), '…e não volta na sincronização seguinte';
};

done_testing;
