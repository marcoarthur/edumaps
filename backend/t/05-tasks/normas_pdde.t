# t/05-tasks/normas_pdde.t
# #838 (épico #837): o job NormasPdde. O recorte por dispositivo num texto
# escrito à mão (no formato do pdftotext de um PDF do DOU), a situação pelo
# acervo, a validação do manifesto e a carga com o PDF simulado. Normas
# "teste-*", escolas 6083800x e o exercício 2099: só este teste usa.
use lib qw(t/lib lib);
use Imports;
use Test::Mojo;
use utf8;
use Mojo::File qw(tempdir);
use EduMaps::Ingestion::Job::NormasPdde;

my $J = 'EduMaps::Ingestion::Job::NormasPdde';

my $TEXTO = <<'TXT';
20/12/2099, 10:15 RESOLUÇÃO Nº 99, DE 19 DE DEZEMBRO DE 2099 - RESOLUÇÃO Nº 99, DE 19 DE DEZEMBRO DE 2099 - DOU - Imprensa Nacional
DIÁRIO OFICIAL DA UNIÃO
Publicado em: 20/12/2099 | Edição: 1 | Seção: 1 | Página: 10
Órgão: Ministério da Educação/Fundo Nacional de Desenvolvimento da Educação
RESOLUÇÃO Nº 99, DE 19 DE DEZEMBRO DE 2099
Dispõe sobre os critérios de transferência dos recur-
sos do programa de teste.
CAPÍTULO I
DAS DISPOSIÇÕES GERAIS
Art. 1º Os recursos do programa destinam-se à cobertura de
despesas de custeio e de capital das escolas.
Art. 2º Os recursos poderão ser empregados em:
I - aquisição de material de consumo pedagógico;
II - contratação de serviços, como:
a) oficineiros;
b) transporte de alunos para atividades pedagógicas;
III - pequenos reparos.
Parágrafo único. É vedado o pagamento de pessoal, com ou sem
vínculo empregatício.
Art. 3º-A A prestação de contas segue a Resolução nº 15/2021.
§ 1º O prazo é de 30 dias.
§ 2º É vedada a aplicação dos recursos em:
I - gastos com pessoal;
II - pagamento, a qualquer título, a:
a) agente público da ativa;
12
RESOLUÇÃO Nº 99, DE 19 DE DEZEMBRO DE 2099 - RESOLUÇÃO Nº 99, DE 19 DE DEZEMBRO DE 2099 - DOU - Imprensa Nacional
2/3
Este conteúdo não substitui o publicado na versão certificada.
Art. 4º Esta Resolução entra em vigor na data de sua publicação.
ANEXO I
VALORES DE REFERÊNCIA
Escola urbana R$ 1.000,00
TXT

subtest 'o recorte por dispositivo' => sub {
  my $t = $J->recortar($TEXTO);
  is [ map { $_->{dispositivo} } @$t ],
    [ 'Preâmbulo', 'Art. 1º', 'Art. 2º', 'Art. 2º, I', 'Art. 2º, II', 'Art. 2º, II, a', 'Art. 2º, II, b', 'Art. 2º, III',
      'Art. 2º, Parágrafo único', 'Art. 3º-A', 'Art. 3º-A, § 1º', 'Art. 3º-A, § 2º', 'Art. 3º-A, § 2º, I', 'Art. 3º-A, § 2º, II',
      'Art. 3º-A, § 2º, II, a', 'Art. 4º', 'Anexo I' ], 'os dispositivos, em ordem';
  my %d = map { ($_->{dispositivo} => $_) } @$t;
  like $d{'Preâmbulo'}{texto}, qr/transferência dos recursos do programa/, 'a palavra partida pela quebra de linha volta inteira';
  unlike $d{'Preâmbulo'}{texto}, qr/DIÁRIO OFICIAL|Publicado em|Órgão:|Imprensa Nacional|10:15/, 'sem o cabeçalho do DOU nem o da impressão';
  is $d{'Art. 1º'}{texto}, 'Os recursos do programa destinam-se à cobertura de despesas de custeio e de capital das escolas.', 'o caput em um parágrafo';
  unlike join(' ', map { $_->{texto} } @$t), qr/DAS DISPOSIÇÕES GERAIS|CAPÍTULO/, 'sem os títulos';
  is $d{'Art. 2º, II, a'}{texto}, 'Os recursos poderão ser empregados em: … II - contratação de serviços, como: … a) oficineiros;',
    'a alínea com o caput e o inciso na frente';
  like $d{'Art. 2º, Parágrafo único'}{texto}, qr/^Os recursos poderão.* … Parágrafo único\. É vedado o pagamento de pessoal, com ou sem vínculo empregatício\.$/,
    'o parágrafo com o caput';
  is $d{'Art. 2º, III'}{artigo}, 'Art. 2º', 'o artigo de cada trecho';
  unlike $d{'Art. 3º-A, § 2º, II, a'}{texto}, qr/substitui|\b12\b|Imprensa|2\/3/, 'sem o rodapé, o número de página e o título repetido';
  is $d{'Art. 3º-A, § 2º, I'}{texto}, '§ 2º. É vedada a aplicação dos recursos em: … I - gastos com pessoal;',
    'o inciso de um parágrafo leva o parágrafo (a vedação), não o caput';
  is $d{'Art. 3º-A, § 2º, II, a'}{texto}, '§ 2º. É vedada a aplicação dos recursos em: … II - pagamento, a qualquer título, a: … a) agente público da ativa;',
    'e a alínea, o parágrafo e o inciso';
  is [ grep { $d{$_}{vedacao} } sort keys %d ], [ 'Art. 2º, Parágrafo único', 'Art. 3º-A, § 2º', 'Art. 3º-A, § 2º, I', 'Art. 3º-A, § 2º, II', 'Art. 3º-A, § 2º, II, a' ],
    'a vedação: o parágrafo que veda e o que está debaixo dele, e nada mais';
  is $d{'Art. 4º'}{texto}, 'Esta Resolução entra em vigor na data de sua publicação.', 'o último artigo';
  is $J->recortar("Art. 10. Dez.\n")->[0]{dispositivo}, 'Art. 10', 'artigo de dois dígitos, sem o º';
  like $d{'Anexo I'}{texto}, qr/^ANEXO I VALORES DE REFERÊNCIA Escola urbana R\$ 1\.000,00$/, 'o anexo num trecho só';
  ok !defined $d{'Anexo I'}{artigo}, 'o anexo sem artigo';

  my $rol = "Art. 1º Um.\nANEXO\nROL DE ITENS E DAS PROIBIÇÕES\n1. ROL EXEMPLIFICATIVO\n1.1. Infraestrutura.\n1.1.1. Melhoria de tecnologia:\na) internet;\nb) alarme.\n"
    . "1.1.2. Pequenas reformas:\na) janelas.\n2. ROL TAXATIVO DAS PROIBIÇÕES\n2.1. Aquisição de arame farpado;\n2.2. Câmeras com reconhecimento\nfacial.\n";
  my %a = map { ($_->{dispositivo} => $_->{texto}) } @{ $J->recortar($rol) };
  is [ grep { /^Anexo/ } sort keys %a ], [ 'Anexo', 'Anexo, 1.1.1', 'Anexo, 1.1.2', 'Anexo, 2.1', 'Anexo, 2.2' ], 'o anexo numerado: um trecho por item folha, e o título';
  is $a{'Anexo, 2.1'}, 'ANEXO ROL DE ITENS E DAS PROIBIÇÕES … 2. ROL TAXATIVO DAS PROIBIÇÕES … 2.1. Aquisição de arame farpado;',
    'o item leva o título e o item pai (a proibição)';
  is $a{'Anexo, 1.1.1'}, 'ANEXO ROL DE ITENS E DAS PROIBIÇÕES … 1. ROL EXEMPLIFICATIVO … 1.1. Infraestrutura. … 1.1.1. Melhoria de tecnologia: a) internet; b) alarme.',
    'os pais em ordem, e as alíneas dentro do item';
  like $a{'Anexo, 2.2'}, qr/reconhecimento facial\.$/, 'o item de duas linhas';
  my %v = map { ($_->{dispositivo} => $_->{vedacao}) } @{ $J->recortar($rol) };
  is [ grep { $v{$_} } sort keys %v ], [ 'Anexo, 2.1', 'Anexo, 2.2' ], 'a vedação no anexo: o rol de proibições, não o de itens (o título fala dos dois)';
  ok !$J->recortar(qq{Art. 1º Fica aprovado o Anexo contendo o "Rol Taxativo das Proibições".\n})->[0]{vedacao}, 'o nome do anexo entre aspas não é vedação';
  ok $J->recortar(qq{Art. 1º É vedado o pagamento de "consultoria".\n})->[0]{vedacao}, 'a vedação com aspas no resto do texto continua';
  is [ map { $_->{ordem} } @$t ], [ 1 .. 17 ], 'a ordem';
};

subtest 'a página do DOU com outros atos' => sub {
  my $pagina = "PORTARIA Nº 7, DE 1º DE JANEIRO DE 2099\nArt. 1º Alterar a estrutura de outro órgão.\n"
    . $TEXTO =~ s/ANEXO I\n.*\z//sr
    . "PORTARIA Nº 8, DE 2 DE JANEIRO DE 2099\nArt. 1º Outro ato.\n";
  my $t = $J->recortar($pagina, numero => 99, ano => 2099);
  like $t->[0]{texto}, qr/^RESOLUÇÃO Nº 99/, 'começa no título da norma';
  is $t->[-1]{dispositivo}, 'Art. 4º', 'e para antes do ato seguinte, não no título repetido da própria norma';
  unlike join(' ', map { $_->{texto} } @$t), qr/outro órgão|Outro ato/, 'sem os outros atos';
  is scalar @{ $J->recortar($pagina, numero => 55, ano => 2099) }, scalar @{ $J->recortar($pagina) }, 'sem o título no texto, fica tudo';
};

subtest 'a ordem dos artigos' => sub {
  is $J->conferir_ordem($J->recortar($TEXTO)), undef, 'o fixture em ordem (1º, 2º, 3º-A, 4º)';
  like $J->conferir_ordem($J->recortar("Art. 1º Um.\nArt. 3º Três.\n")), qr/depois do 1 veio o 3/, 'o buraco';
  my $ok = "Art. 1º Um.\nArt. 2º Dois.\nI - item;\nArt. 2º-A Dois-A.\nArt. 3º Três.\n";
  is $J->conferir_ordem($J->recortar($ok)), undef, 'em ordem, com o 2º-A';
  like $J->conferir_ordem($J->recortar("Art. 4º Quatro.\nArt. 5º Cinco.\nArt. 1º Um.\n")), qr/primeiro artigo é o 4/, 'a página embaralhada';
  is $J->conferir_ordem($J->recortar("Sem artigo nenhum.\n")), 'nenhum artigo reconhecido', 'sem artigo';
};

subtest 'a situação pelo acervo' => sub {
  my $s = $J->situacoes([
    { id => 'a', altera => [], revoga => [] },
    { id => 'b', altera => ['a'], revoga => [] },
    { id => 'c', altera => [], revoga => ['b'] },
  ]);
  is $s->{a}{situacao}, 'alterada', 'a alterada';
  is $s->{a}{alterada_por}, ['b'], 'por quem';
  is $s->{b}{situacao}, 'revogada', 'a revogada fica, marcada';
  is $s->{c}{situacao}, 'vigente', 'a vigente';
};

my $dir = tempdir;
my $manifesto = sub ($yml) { my $f = $dir->child('m.yml'); $f->spew($yml, 'UTF-8'); "$f" };

subtest 'o manifesto' => sub {
  my $m = $J->ler_manifesto;
  ok scalar @{ $m->{normas} } >= 12, 'o manifesto do repositório é válido';
  my ($geral) = grep { $_->{id} eq 'res-cd-fnde-15-2021' } @{ $m->{normas} };
  ok $geral->{geral}, 'a 15/2021 é geral';
  require EduMaps::Data::Allowlist;
  my $al = EduMaps::Data::Allowlist->new;
  ok !(grep { !$al->validate_url($_->{url}) } @{ $m->{normas} }), 'todas as URLs dentro da allowlist';
  my $base = "versao: normas-pdde-v3\nnormas:\n";
  my $n = "  - {id: X, tipo: R, numero: 1, ano: 2099, data_ato: 2099-01-01, orgao: FNDE, ementa: e, url: 'https://www.gov.br/x.pdf', vigencia_de: 2099, destinacoes: ['P%%']%s}\n";
  like dies { $J->ler_manifesto($manifesto->($base . sprintf($n, '') . sprintf($n, ''))) }, qr/id repetido: X/, 'id repetido';
  like dies { $J->ler_manifesto($manifesto->($base . sprintf($n, ', altera: [Y]'))) }, qr/referência fora do acervo: Y/, 'referência fora do acervo';
  like dies { $J->ler_manifesto($manifesto->($base . sprintf($n, ', url: "http://exemplo.com/x.pdf"'))) }, qr/url não é/, 'URL fora do gov.br';
  like dies { $J->ler_manifesto($manifesto->($base . sprintf($n, ', base: "Art. 4º"'))) }, qr/base não é lista/, 'base em texto, não lista';
  like dies { $J->ler_manifesto($manifesto->($base . sprintf($n, ', ruido: "Con"'))) }, qr/ruido não é lista/, 'ruído em texto, não lista';
  is [ map { $_->{id} } grep { @{ $_->{base} } } @{ $m->{normas} } ],
    [qw(res-cd-fnde-15-2021 res-cd-fnde-6-2023 res-cd-fnde-24-2025 res-cd-fnde-16-2024 res-cd-fnde-17-2024 res-cd-fnde-8-2026)],
    'as normas com dispositivos de base';
  # #857: a Escola e Comunidade e o PDDE Equidade com norma própria; a 8/2026 revoga a 17/2024
  my %n = map { ($_->{id} => $_) } @{ $m->{normas} };
  is $n{'res-cd-fnde-8-2026'}{revoga}, ['res-cd-fnde-17-2024'], 'a 8/2026 revoga a 17/2024';
  is $n{'res-cd-fnde-17-2024'}{vigencia_ate}, 2025, 'a 17/2024 vale até 2025';
  is $J->situacoes($m->{normas})->{'res-cd-fnde-17-2024'}{situacao}, 'revogada', 'situação: revogada';
};

subtest 'o ruído da margem do PDF (#857)' => sub {
  my $txt = "Art. 1º Os recursos destinam-se\nCon\nConte\n  acessí  \nà cobertura de despesas.\nConteúdo da escola.\n";
  is $J->sem_ruido($txt, ['Con', 'Conte', 'acessí']), "Art. 1º Os recursos destinam-se\nà cobertura de despesas.\nConteúdo da escola.\n",
    'só a linha inteira igual sai (a palavra no meio do texto fica)';
  is $J->sem_ruido($txt, []), $txt, 'sem ruído no manifesto, o texto fica igual';
  my $tr = $J->recortar($J->sem_ruido($txt, ['Con', 'Conte', 'acessí']), numero => 99, ano => 2099);
  is $tr->[0]{texto}, 'Os recursos destinam-se à cobertura de despesas. Conteúdo da escola.', 'o artigo sem o ruído';
};

subtest 'a marca base (diretrizes-v2)' => sub {
  my $tr = $J->recortar($TEXTO, numero => 99, ano => 2099);
  is $J->marcar_base($tr, ['Art. 2º', 'Art. 9º']), ['Art. 9º'], 'o rótulo sem trecho volta (erro de digitação)';
  my %b = map { ($_->{dispositivo} => $_->{base}) } @$tr;
  ok $b{'Art. 2º'} && $b{'Art. 2º, I'} && $b{'Art. 2º, II, a'}, 'o dispositivo e os de dentro dele';
  ok !$b{'Art. 2º, Parágrafo único'}, 'a vedação de dentro não é base';
  ok !$b{'Art. 1º'} && !$b{'Art. 3º-A'}, 'os de fora, não';
  my $t1 = [ { dispositivo => 'Art. 1º', vedacao => 0 }, { dispositivo => 'Art. 10', vedacao => 0 }, { dispositivo => 'Anexo, 1.2', vedacao => 0 }, { dispositivo => 'Anexo, 10.1', vedacao => 0 } ];
  $J->marcar_base($t1, ['Art. 1º', 'Anexo, 1']);
  is [ map { $_->{base} } @$t1 ], [1, 0, 1, 0], 'o prefixo para no separador: "Art. 1º" não marca o art. 10';
};

my $t = Test::Mojo->new('EduMaps');
$t->app->log->level('fatal');
my $dbh = $t->app->schema->storage->dbh;
plan skip_all => 'clean.norma ausente' unless $dbh->selectrow_array("SELECT to_regclass('clean.norma')");
my @INEP = ('60838001', '60838002');
my $limpar = sub {
  $dbh->do(q{DELETE FROM clean.norma WHERE id LIKE 'teste-%'});
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep::text = ANY(?)', undef, \@INEP);
};
$limpar->();
END { $limpar->() if $dbh }

subtest 'a carga, a vigência e a cobertura' => sub {
  my $f = $manifesto->(<<'YML');
versao: normas-pdde-v9
normas:
  - id: teste-geral
    tipo: Resolução CD/FNDE
    numero: 98
    ano: 2098
    data_ato: 2098-01-02
    orgao: FNDE
    ementa: A norma geral de teste.
    url: https://www.gov.br/fnde/pt-br/acesso-a-informacao/legislacao/resolucoes/2098/teste-geral.pdf
    geral: true
    vigencia_de: 2098
    vigencia_ate: 2098
  - id: teste-programa
    tipo: Resolução CD/FNDE
    numero: 99
    ano: 2099
    data_ato: 2099-12-19
    orgao: FNDE
    ementa: O programa de teste.
    url: https://www.gov.br/fnde/pt-br/acesso-a-informacao/legislacao/resolucoes/2099/teste-programa.pdf
    revoga: [teste-geral]
    base: ["Art. 1º", "Art. 2º"]
    vigencia_de: 2099
    destinacoes: ["TESTE PDDE / Programa de Teste%"]
YML
  my $job = $J->new(app => $t->app, log => $t->app->log, max_retries => 0);
  my @pedidos;
  no warnings 'redefine';
  local *EduMaps::Ingestion::Job::NormasPdde::obter_pdf = sub ($self, $n, $args) { push @pedidos, $n->{url}; "/nao/existe/$n->{id}.pdf" };
  local *EduMaps::Ingestion::Job::NormasPdde::extrair_texto = sub ($self, $pdf) { $TEXTO };
  my $n = $job->run({ manifesto => $f });
  is $n, 34, '17 trechos por norma';
  is scalar @pedidos, 2, 'um PDF por norma';
  my $r = $dbh->selectall_hashref(q{SELECT id, situacao, revogada_por, n_trechos, manifesto_versao, geral FROM clean.norma WHERE id LIKE 'teste-%'}, 'id');
  is $r->{'teste-geral'}{situacao}, 'revogada', 'a revogada fica no acervo, marcada';
  is $r->{'teste-geral'}{revogada_por}, ['teste-programa'], 'e diz por quem';
  is $r->{'teste-programa'}{n_trechos}, 17, 'o número de trechos';
  is $r->{'teste-programa'}{manifesto_versao}, 'normas-pdde-v9', 'a versão do manifesto';
  my ($tsv) = $dbh->selectrow_array(q{SELECT count(*) FROM clean.norma_trecho WHERE norma_id = 'teste-programa' AND tsv @@ plainto_tsquery('portuguese', 'oficineiros')});
  is $tsv, 1, 'a busca de texto em português acha o trecho';

  # a norma de texto embaralhado é recusada e sai do acervo; as outras ficam
  local *EduMaps::Ingestion::Job::NormasPdde::extrair_texto = sub ($self, $pdf) {
    $pdf =~ /teste-geral/ ? "Art. 4º Quatro.\nArt. 1º Um.\n" : $TEXTO };
  $job->run({ manifesto => $f });
  ok !$dbh->selectrow_array(q{SELECT 1 FROM clean.norma WHERE id = 'teste-geral'}), 'a embaralhada sai do acervo';
  ok $dbh->selectrow_array(q{SELECT 1 FROM clean.norma WHERE id = 'teste-programa'}), 'a outra fica';
  like dies { $job->run({ manifesto => $f, so => 'teste-geral' }) }, qr/1 norma\(s\) recusada\(s\): teste-geral \(o primeiro artigo é o 4\)/,
    'todas recusadas: a carga falha';

  # de novo: idempotente, e o vetor do trecho de texto igual fica
  $dbh->do(q{UPDATE clean.norma_trecho SET embedding = array_fill(0.5, ARRAY[1024])::vector, embedding_modelo = 'bge-m3'
              WHERE norma_id = 'teste-programa' AND ordem = 3});
  $job->run({ manifesto => $f, so => 'teste-programa' });
  is $dbh->selectrow_array(q{SELECT embedding_modelo FROM clean.norma_trecho WHERE norma_id = 'teste-programa' AND ordem = 3}), 'bge-m3',
    'recarregar guarda o vetor do trecho igual';
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.norma_trecho WHERE norma_id = 'teste-programa' AND vedacao}), 5, 'a vedação gravada';
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.norma_trecho WHERE norma_id = 'teste-programa'}), 17, 'recarregar não duplica';
  is $dbh->selectrow_array(q{SELECT count(*) FROM clean.norma_trecho WHERE norma_id = 'teste-programa' AND base}), 7,
    'a base gravada: os arts. 1º e 2º e os de dentro, fora o parágrafo que veda';

  # o rótulo de base errado recusa a norma (sem a marca, o "há base" sumiria calado)
  my $orig = Mojo::File::path($f)->slurp('UTF-8');
  (my $f2 = $orig) =~ s/base: \["Art\. 1º", "Art\. 2º"\]/base: ["Art. 1º", "Art. 22"]/;
  like dies { $job->run({ manifesto => $manifesto->($f2), so => 'teste-programa' }) }, qr/teste-programa \(marca sem trecho: Art\. 22\)/,
    'o rótulo de base sem trecho recusa a norma';
  $job->run({ manifesto => $manifesto->($orig), so => 'teste-programa' });

  # a cobertura do exercício: a destinação com norma e a sem
  $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, destinacao, programa) VALUES (?, ?, ?, 'TESTE')}, undef, @$_)
    for [ 2099, $INEP[0], 'TESTE PDDE / Programa de Teste 2099' ], [ 2099, $INEP[1], 'TESTE PDDE / Outro 2099' ],
        [ 2098, $INEP[0], 'TESTE PDDE / Programa de Teste 2098' ];
  my $c = $J->cobertura($dbh, 2099);
  my %sem = map { ($_->{destinacao} => 1) } @{ $c->{sem_norma} };
  my ($com) = grep { $_->{destinacao} =~ /Programa de Teste/ } @{ $c->{com} };
  is $com->{normas}, ['teste-programa'], 'a destinação com a norma dela';
  ok $sem{'TESTE PDDE / Outro 2099'}, 'a destinação sem norma aparece';
  ok !(grep { $_->{destinacao} =~ /Programa de Teste/ } @{ $c->{sem_norma} }), 'e a coberta não';
  my $c98 = $J->cobertura($dbh, 2098);
  ok((grep { $_->{destinacao} =~ /Programa de Teste 2098/ } @{ $c98->{sem_norma} }), 'antes da vigência, a mesma destinação fica sem norma');
};

done_testing;
