use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use Test::Mojo;
use File::Temp qw(tempdir);
use Encode ();
use Mojo::File qw(path);
use lib 't/lib';

# #932 (rodada OS): as associações do entorno. A lista curada, a leitura da
# Receita (natureza, situação, área, caixas escolares, UEx), o município (SIAFI
# e nome) e a localização pelo CNEFE (o endereço, o centro do CEP, nenhum).
# ZIPs mínimos montados aqui, com o layout real.

my $JOB = 'EduMaps::Ingestion::Job::ReceitaAssociacoes';
ok eval "require $JOB; 1", "carrega o job" or diag $@;
my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $job = $JOB->new(app => $t->app, log => $t->app->log);

subtest 'a lista curada' => sub {
  my $L = $job->lista;
  like $L->{versao}, qr/^associacoes-v\d+$/, 'versão citável';
  my $doc = path($t->app->home, '..', 'docs/analises/associacoes-entorno.md')->slurp('UTF-8');
  my ($no_doc) = $doc =~ /\*\*Versão da lista\*\*: `(associacoes-v\d+)`/;
  is $no_doc, $L->{versao}, 'a mesma versão no docs/analises/associacoes-entorno.md';
  is $job->areas('9312300', '8591100', '9493600'), [qw(cultura esporte)], 'as áreas pelas CNAEs';
  is $job->areas('9499500'), [], 'a genérica não dá área';
  is [ map { $job->numero($_) } '123', '0123', 'S/N', 'SN', '0', '', '12A' ], [ 123, 123, undef, undef, undef, undef, 12 ], 'o número';
  is $job->nome_norm('São João d\'Aliança'), 'SAO JOAO D ALIANCA', 'o nome sem acento';
};

my $dbh = $t->app->schema->storage->dbh;
my $UEX = '44444444000144';
my $limpar = sub {
  $dbh->do(q{DELETE FROM clean.associacoes WHERE sigla_uf = 'RR' AND cnpj ~ '^(1111|2222|5555)'});
  $dbh->do(q{DELETE FROM clean.receita_municipio WHERE codigo_receita IN ('9932', '9933', '9934')});
  $dbh->do(q{DELETE FROM clean.pdde_uex WHERE cnpj_uex = ?}, undef, $UEX);
  $dbh->do(q{DELETE FROM clean.malha_municipio WHERE codigo_ibge = '6093302'});
};
$limpar->();
END { $limpar->() if $dbh }

my $tmp = tempdir(CLEANUP => 1);
my $zip = sub ($dir, $nome, $texto) {
  mkdir $dir;
  my $csv = "$dir/$nome.csv";
  path($csv)->spew(Encode::encode('latin1', $texto));
  system('zip', '-qj', "$dir/$nome.zip", $csv) == 0 or die "zip falhou";
  unlink $csv;
};
my $est = sub (@c) { join(';', map { qq{"$_"} } @c) . "\n" };
# basico;ordem;dv;matriz;fantasia;situação;data;motivo;cidade_ext;país;início;CNAE;CNAEs sec;tipo;logradouro;número;compl.;bairro;CEP;UF;município
my $R = "$tmp/2093-12";
$zip->($R, 'Empresas0', join '', map { $est->(@$_) }
  [ '11111111', 'ASSOCIACAO DE CAPOEIRA AXÉ', '3999', '16', '0,00', '05', '' ],
  [ '22222222', 'CLUBE ESPORTIVO DA VILA', '3999', '16', '0,00', '05', '' ],
  [ '33333333', 'EMPRESA LTDA', '2062', '49', '0,00', '01', '' ],
  [ '44444444', 'APM DA ESCOLA', '3999', '16', '0,00', '05', '' ],
  [ '55555555', 'FUNDACAO CULTURAL', '3069', '16', '0,00', '05', '' ],
  [ '66666666', 'CAIXA ESCOLAR', '3999', '16', '0,00', '05', '' ]);
$zip->($R, 'Estabelecimentos0', join '', map { $est->(@$_) }
  [ qw(11111111 0001 91 1), 'GRUPO AXÉ', '02', '', '', '', '', '20100315', '9312300', '8591100,9493600', 'RUA', 'A', '123', '', 'CENTRO', '69301000', 'RR', '9932', '95', '99999999', 'cap@x.org' ],
  [ qw(22222222 0001 92 1), '', '02', '', '', '', '', '19990101', '9312300', '', 'RUA', 'B', 'S/N', '', 'VILA', '69301001', 'RR', '9933' ],
  [ qw(22222222 0002 73 2), '', '08', '', '', '', '', '19990101', '9312300', '', 'RUA', 'B', '1', '', 'VILA', '69301001', 'RR', '9933' ],
  [ qw(33333333 0001 33 1), '', '02', '', '', '', '', '20000101', '9312300', '', 'RUA', 'C', '1', '', 'X', '69301000', 'RR', '9932' ],
  [ qw(44444444 0001 44 1), '', '02', '', '', '', '', '20000101', '9493600', '', 'RUA', 'D', '1', '', 'X', '69301000', 'RR', '9932' ],
  [ qw(55555555 0001 55 1), '', '02', '', '', '', '', '20000101', '9499500', '', 'RUA', 'E', '1', '', 'X', '69301000', 'RR', '9932' ],
  [ qw(55555555 0002 36 2), 'MUSEU DA VILA', '02', '', '', '', '', '20000101', '9102301', '', 'RUA', 'F', '7', '', 'X', '69999999', 'RR', '9934' ],
  [ qw(66666666 0001 66 1), '', '02', '', '', '', '', '20000101', '8550301', '9493600', 'RUA', 'G', '1', '', 'X', '69301000', 'RR', '9932' ],
  [ qw(11111111 0002 72 2), '', '02', '', '', '', '', '20100315', '9312300', '', 'RUA', 'H', '1', '', 'X', '01001000', 'SP', '7107' ]);
$zip->($R, 'Municipios', join '', map { $est->(@$_) } [ '9932', 'BOA VISTA TESTE' ], [ '9933', 'VILA ACAO' ], [ '9934', 'NAO EXISTE' ]);
my $C = "$tmp/cnefe";
$zip->($C, '14_RR', "COD_UNICO_ENDERECO;COD_UF;CEP;NUM_ENDERECO;DSC_MODIFICADOR;LATITUDE;LONGITUDE;NV_GEO_COORD\n"
  . "1;14;69301000;123;;2.800000;-60.700000;3\n"
  . "2;14;69301000;123;;2.800100;-60.700100;1\n"
  . "3;14;69301000;125;;2.810000;-60.710000;1\n"
  . "4;14;69301001;10;;2.000000;-60.000000;1\n"
  . "5;14;69301001;0;SN;2.200000;-60.200000;1\n");

subtest 'a carga' => sub {
  $dbh->do(q{INSERT INTO clean.pdde_uex (cnpj_uex, codigo_ibge, uf, codigo_siafi, acao, ano_mes, valor, origem_municipio)
             VALUES (?, '6093201', 'RR', '9932', 'TESTE932', '209301', 1, 'siafi')}, undef, $UEX);
  $dbh->do(q{INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES ('6093302', 'Vila Ação', 'RR')});
  my $n = $job->run({ dir => $R, cnefe => $C, uf => 'RR' });
  is $n, 3, 'três entidades: a de capoeira, o clube e o museu';
  my $a = $dbh->selectall_hashref(q{SELECT cnpj, razao_social, nome_fantasia, areas, codigo_ibge, localizacao, nv_geo_coord, edicao, versao,
                                           round(ST_Y(geom)::numeric, 4) AS lat, round(ST_X(geom)::numeric, 4) AS lon
                                      FROM clean.associacoes WHERE sigla_uf = 'RR' AND cnpj ~ '^(1111|2222|5555)'}, 'cnpj');
  is [ sort keys %$a ], [qw(11111111000191 22222222000192 55555555000236)], 'fora: a baixada, a empresa, a UEx, a sem área, a caixa escolar e a de outra UF';
  my $cap = $a->{'11111111000191'};
  is [ @$cap{qw(razao_social nome_fantasia)} ], [ 'ASSOCIACAO DE CAPOEIRA AXÉ', 'GRUPO AXÉ' ], 'o nome, em latin1';
  is $cap->{areas}, [qw(cultura esporte)], 'as áreas';
  is [ @$cap{qw(codigo_ibge localizacao nv_geo_coord lat lon)} ], [ '6093201', 'endereco', 1, '2.8001', '-60.7001' ], 'o município pelo SIAFI; o ponto do endereço, o de melhor precisão';
  my $clube = $a->{'22222222000192'};
  is [ @$clube{qw(codigo_ibge localizacao lat lon)} ], [ '6093302', 'cep', '2.1000', '-60.1000' ], 'o município pelo nome; sem número, o centro do CEP';
  my $museu = $a->{'55555555000236'};
  is [ @$museu{qw(codigo_ibge localizacao lat)} ], [ undef, undef, undef ], 'sem CEP no CNEFE nem município: sem ponto';
  is [ @$cap{qw(edicao)} ], ['2093-12'], 'a edição pelo nome do diretório';
  my %orig = map { @$_ } @{ $dbh->selectall_arrayref(q{SELECT codigo_receita, origem FROM clean.receita_municipio WHERE codigo_receita IN ('9932','9933','9934')}) };
  is \%orig, { 9932 => 'siafi', 9933 => 'nome', 9934 => 'nao_resolvido' }, 'o de-para do município';
  my $cols = $dbh->selectcol_arrayref(q{SELECT column_name FROM information_schema.columns WHERE table_schema = 'clean' AND table_name = 'associacoes'});
  ok !(grep { /telefone|email|logradouro|numero|socio/ } @$cols), 'só o institucional (OS-06)';

  is $job->run({ dir => $R, cnefe => $C, uf => 'RR' }), 3, 'recarregar substitui, não duplica';
};

done_testing;
