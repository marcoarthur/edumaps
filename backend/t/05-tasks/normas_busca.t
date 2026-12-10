# #839 (épico #837, peça 2): o embedding dos trechos (o job com o serviço
# simulado) e a busca híbrida restrita à destinação e ao exercício. Normas
# "teste839-*" e os exercícios 2097-2099: só este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use EduMaps::Ingestion::Job::NormasPddeEmbed;
use EduMaps::Model::Normas;

my $M = 'EduMaps::Model::Normas';

subtest 'o RRF' => sub {
  my $r = $M->rrf([qw(a b c)], [qw(c a d)]);
  is [ map { $_->[0] } @$r ], [qw(a c b d)], 'quem está nas duas listas sobe; o empate fica na ordem da primeira';
  is $r->[0][1], float(1/61 + 1/62, tolerance => 1e-12), 'a soma de 1/(k + posição)';
  is $M->rrf([], []), [], 'listas vazias';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'clean.norma_trecho.embedding_modelo ausente'
  unless $dbh->selectrow_array(q{SELECT 1 FROM pg_attribute WHERE attrelid = to_regclass('clean.norma_trecho') AND attname = 'embedding_modelo'});

my $limpar = sub { $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste839-%'}) };
$limpar->();
END { $limpar->() if $dbh }

# o "modelo" do teste: cada palavra (sem acento, minúscula) acende uma posição
my $DIM = 1024;
my $vetor = sub ($texto) {
  my @v = (0) x $DIM;
  my %vi;
  for my $w (grep { length > 2 } split /[^[:alnum:]]+/, lc $texto) {
    next if $vi{$w}++;
    my $h = 0; $h = ($h * 31 + ord) % $DIM for split //, $w;
    $v[$h] += 1;
  }
  my $n = sqrt(eval { my $s = 0; $s += $_**2 for @v; $s }) || 1;
  [ map { $_ / $n } @v ];
};

my @NORMAS = (
  # id, geral, vigência, destinação (padrão, de, até), trechos
  [ 'teste839-geral', 1, [2097, undef], undef, [
      [ 'Art. 4º, § 2º, II', 'É vedada a aplicação dos recursos em: … II - gastos com pessoal;' ],
      [ 'Art. 4º, I',        'Os recursos destinam-se à aquisição de material permanente e de consumo.' ] ] ],
  [ 'teste839-a', 0, [2098, undef], [ 'PDDE TESTE839 / Programa A%', 2098, undef ], [
      [ 'Art. 2º',  'Os recursos do Programa A financiam a compra de jogos de matemática e de material pedagógico.' ],
      [ 'Art. 3º',  'É vedada a compra de equipamentos de informática com os recursos do Programa A.' ] ] ],
  [ 'teste839-b', 0, [2098, undef], [ 'PDDE TESTE839 / Programa B%', 2098, undef ], [
      [ 'Art. 2º',  'Os recursos do Programa B financiam a compra de jogos de matemática para a biblioteca.' ] ] ],
  [ 'teste839-antiga', 1, [2090, 2096], undef, [
      [ 'Art. 1º',  'Norma antiga: a compra de jogos de matemática é permitida.' ] ] ],
);
for my $n (@NORMAS) {
  my ($id, $geral, $vig, $dest, $trechos) = @$n;
  $dbh->do(q{INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, geral, vigencia_de, vigencia_ate, n_trechos, manifesto_versao)
             VALUES (?, 'Resolução CD/FNDE', ?, 2098, '2098-01-01', 'FNDE', 'teste', ?, ?, ?, ?, ?, 'teste')}, undef,
    $id, length $id, "https://www.gov.br/fnde/$id.pdf", $geral, @$vig, scalar @$trechos);
  $dbh->do(q{INSERT INTO clean.norma_destinacao (norma_id, padrao, exercicio_de, exercicio_ate) VALUES (?,?,?,?)}, undef, $id, @$dest) if $dest;
  my $o = 0;
  $dbh->do(q{INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao) VALUES (?,?,?,?,?,?)}, undef,
    $id, ++$o, $_->[0], ($_->[0] =~ /^(Art\. \S+)/)[0], $_->[1], ($_->[1] =~ /vedad/ ? 1 : 0)) for @$trechos;
}

my @IDS = map { $_->[0] } @NORMAS;
my $job = EduMaps::Ingestion::Job::NormasPddeEmbed->new(app => $t->app);
my @recebidos;

subtest 'o embedding dos trechos' => sub {
  no warnings 'redefine';
  local *EduMaps::Ingestion::Job::NormasPddeEmbed::embed = sub ($self, $textos) {
    push @recebidos, @$textos;
    return { modelo => 'bge-m3', motivo => 'teste', vetores => [ map { $vetor->($_) } @$textos ] };
  };
  local $EduMaps::Ingestion::Job::NormasPddeEmbed::LOTE = 2;
  my $r = $job->run({ so => join(',', @IDS) });
  is $r->{trechos}, 6, 'os 6 trechos';
  is $r->{modelos}, ['bge-m3'], 'um modelo só';
  like $recebidos[0], qr/^Resolução CD\/FNDE nº \d+\/2098, Art\. /, 'o texto leva a norma e o dispositivo na frente';
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.norma_trecho WHERE norma_id LIKE 'teste839-%' AND embedding_modelo = 'bge-m3' AND embedding IS NOT NULL}), 6, 'gravados com o modelo';
  @recebidos = ();
  is $job->run({ so => join(',', @IDS) })->{trechos}, 0, 'de novo: nada a fazer';
  is $job->run({ so => 'teste839-b', refazer => 1 })->{trechos}, 1, 'refazer: os da norma pedida';

  local *EduMaps::Ingestion::Job::NormasPddeEmbed::embed = sub ($self, $textos) { { modelo => 'bge-m3', vetores => [] } };
  like dies { $job->run({ so => 'teste839-b', refazer => 1 }) }, qr/0 vetores para 1 trechos/, 'o serviço devolveu menos vetores';
};

my $busca = sub (%q) {
  my $emb = exists $q{embedding} ? delete $q{embedding} : $vetor->($q{texto});
  $M->buscar($dbh, { modelo => 'bge-m3', embedding => $emb, %q });
};

subtest 'só as normas da destinação e do exercício' => sub {
  my $r = $busca->(texto => 'compra de jogos de matemática', destinacao => 'PDDE TESTE839 / Programa A 2098', exercicio => 2098);
  is $r->{modo}, 'hibrido', 'o modo';
  ok $r->{propria}, 'há norma própria da destinação';
  my %normas = map { ($_->{norma_id} => 1) } @{ $r->{trechos} };
  ok $normas{'teste839-a'}, 'a norma do programa';
  ok !$normas{'teste839-b'}, 'nunca a de outro programa, mesmo com o texto quase igual';
  ok !$normas{'teste839-antiga'}, 'nem a geral fora da vigência';
  is $r->{trechos}[0]{norma_id}, 'teste839-a', 'a do programa em primeiro';
  is $r->{trechos}[0]{dispositivo}, 'Art. 2º', 'o trecho que fala da compra de jogos';
  like $r->{trechos}[0]{norma}, qr/^Resolução CD\/FNDE nº \d+\/2098$/, 'o nome da norma';
  like $r->{trechos}[0]{url_oficial}, qr{^https://www\.gov\.br/}, 'a URL oficial';
  ok $r->{trechos}[0]{pos_texto} && $r->{trechos}[0]{pos_vetor}, 'nas duas listas';

  my $antes = $busca->(texto => 'compra de jogos de matemática', destinacao => 'PDDE TESTE839 / Programa A 2097', exercicio => 2097);
  ok !$antes->{propria}, '2097: a destinação ainda não tem norma própria';
  is [ sort keys %{{ map { ($_->{norma_id} => 1) } @{ $antes->{trechos} } }} ], ['teste839-geral'], 'só a geral vigente';

  my $vedacao = $busca->(texto => 'pagamento de pessoal', destinacao => 'PDDE TESTE839 / Programa B 2099', exercicio => 2099);
  is $vedacao->{trechos}[0]{dispositivo}, 'Art. 4º, § 2º, II', 'a vedação da geral vale para o outro programa';
  ok $vedacao->{trechos}[0]{vedacao}, 'marcada como vedação';

  # a vedação vem sempre, mesmo quando a busca não a acha
  my $vigia = $busca->(texto => 'compra de jogos de matemática', destinacao => 'PDDE TESTE839 / Programa A 2098', exercicio => 2098);
  is [ map { "$_->{norma_id} $_->{dispositivo}" } @{ $vigia->{vedacoes} } ],
     [ 'teste839-a Art. 3º', 'teste839-geral Art. 4º, § 2º, II' ], 'as vedações das normas da ação, todas';
  my $b = $busca->(texto => 'compra de jogos de matemática', destinacao => 'PDDE TESTE839 / Programa B 2098', exercicio => 2098);
  is [ map { $_->{norma_id} } @{ $b->{vedacoes} } ], [ 'teste839-geral' ], 'nunca a vedação de outro programa';
};

subtest 'sem o vetor, só o texto' => sub {
  my $r = $busca->(texto => 'compra de jogos de matemática', destinacao => 'PDDE TESTE839 / Programa A 2098', exercicio => 2098, embedding => undef);
  is $r->{modo}, 'texto', 'o modo diz que foi só o texto';
  is $r->{trechos}[0]{norma_id}, 'teste839-a', 'e acha a norma do programa';
  ok !defined $r->{trechos}[0]{pos_vetor}, 'sem posição no vetor';

  my $outro = $M->buscar($dbh, { texto => 'compra de jogos', destinacao => 'PDDE TESTE839 / Programa A 2098', exercicio => 2098,
                                 embedding => $vetor->('compra de jogos'), modelo => 'outro-modelo' });
  is $outro->{modo}, 'texto_sem_vetores', 'vetores de outro modelo não se comparam';
};

subtest 'sem norma' => sub {
  my $r = $busca->(texto => 'compra de jogos', destinacao => 'PDDE TESTE839 / Programa A', exercicio => 2050);
  is $r->{modo}, 'sem_norma', 'nenhuma norma vigente no exercício';
  is $r->{trechos}, [], 'sem trechos';
  is $r->{vedacoes}, [], 'nem vedações';
  like dies { $M->buscar($dbh, { texto => 'x', exercicio => 2098 }) }, qr/obrigatórios/, 'sem a destinação';
};

done_testing;
