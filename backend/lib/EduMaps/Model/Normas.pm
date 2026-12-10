package EduMaps::Model::Normas;
use Mojo::Base -strict, -signatures;
use utf8;

# #839 (épico #837, peça 2): a busca nas normas do PDDE.
#
# A pergunta é a descrição de uma ação da escola, com a destinação do PDDE
# Info que paga a ação e o exercício. A busca só olha as normas que valem
# para aquela destinação naquele exercício (o padrão de
# clean.norma_destinacao) e as gerais vigentes no exercício: NUNCA a norma
# de outro programa ou de outro ano, mesmo que o texto seja parecido.
#
# Híbrida: o texto (tsvector em português, ts_rank_cd) e o vetor (o cosseno
# do embedding, só dos trechos do mesmo modelo da pergunta), combinados por
# RRF (reciprocal rank fusion, k = 60): cada trecho soma 1/(k + posição) em
# cada lista onde aparece. Sem o vetor da pergunta (o modelo fora do ar),
# só o texto, e a resposta diz isso (`modo`).
#
# As VEDAÇÕES das normas da ação vêm todas, à parte (`vedacoes`), achadas
# ou não pela busca: "pagar o vigia" não lembra "gastos com pessoal" para o
# modelo (o trecho fica na posição 271 de 548), e o erro "há base" quando
# a norma veda é o mais grave do método. São poucas (17 no acervo de
# 2026-12-10) e vão inteiras ao classificador.

our $RRF_K       = 60;
our $CANDIDATOS  = 40;    # de cada lista, antes da fusão
our $LIMITE      = 8;

# As normas que valem para a destinação no exercício.
# Devolve [ {id, tipo, numero, ano, ementa, url_oficial, situacao, geral, propria} ]
# (`propria`: ligada à destinação pelo padrão, não só por ser geral).
sub normas_aplicaveis ($class, $dbh, $destinacao, $exercicio) {
  return $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $destinacao, $exercicio, $exercicio, $exercicio, $exercicio);
    SELECT n.id, n.tipo, n.numero, n.ano, n.ementa, n.url_oficial, n.situacao, n.geral,
           EXISTS (SELECT 1 FROM clean.norma_destinacao d
                    WHERE d.norma_id = n.id AND ? LIKE d.padrao
                      AND ? >= d.exercicio_de AND (d.exercicio_ate IS NULL OR ? <= d.exercicio_ate)) AS propria
      FROM clean.norma n
     WHERE ? >= n.vigencia_de AND (n.vigencia_ate IS NULL OR ? <= n.vigencia_ate)
     ORDER BY n.ano, n.numero
    SQL
}

# A fusão por RRF de listas de chaves já ordenadas. Devolve [ [chave, score] ]
# do maior para o menor (o empate fica na ordem da primeira lista).
sub rrf ($class, @listas) {
  my (%s, %primeiro, $i);
  for my $l (@listas) {
    my $pos = 0;
    for my $k (@$l) {
      $pos++;
      $s{$k} += 1 / ($RRF_K + $pos);
      $primeiro{$k} //= $i++;
    }
  }
  return [ map { [ $_, $s{$_} ] } sort { $s{$b} <=> $s{$a} || $primeiro{$a} <=> $primeiro{$b} } keys %s ];
}

# A busca. $q: {texto, destinacao, exercicio, embedding => [..] | undef,
# modelo => 'bge-m3' | undef, limite}.
# Devolve {modo, normas, propria, trechos => [ {norma_id, ordem, dispositivo,
# texto, vedacao, base, norma, url_oficial, situacao, score, pos_texto, pos_vetor} ],
# vedacoes => [ os mesmos campos, sem score ]}.
sub buscar ($class, $dbh, $q) {
  my ($texto, $dest, $ex) = @{$q}{qw(texto destinacao exercicio)};
  die "texto, destinacao e exercicio são obrigatórios\n" unless length($texto // '') && length($dest // '') && $ex;
  my $limite = $q->{limite} // $LIMITE;

  my $normas = $class->normas_aplicaveis($dbh, $dest, $ex);
  my $propria = grep { $_->{propria} } @$normas;
  my @ids = map { $_->{id} } grep { $_->{propria} || $_->{geral} } @$normas;
  my $base = { normas => [ grep { $_->{propria} || $_->{geral} } @$normas ], propria => $propria ? 1 : 0 };
  return { %$base, modo => 'sem_norma', trechos => [], vedacoes => [] } unless @ids;
  my %norma = map { ($_->{id} => $_) } @$normas;
  my $fmt = sub ($l, %extra) {
    my $n = $norma{ $l->{norma_id} };
    +{ %$l, ordem => 0 + $l->{ordem}, vedacao => $l->{vedacao} ? 1 : 0, base => $l->{base} ? 1 : 0,
       norma => sprintf('%s nº %s/%s', $n->{tipo}, $n->{numero}, $n->{ano}),
       url_oficial => $n->{url_oficial}, situacao => $n->{situacao}, propria => $n->{propria} ? 1 : 0, %extra }
  };
  my @vedacoes = map { $fmt->($_) } @{ $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, \@ids) };
    SELECT norma_id, ordem, dispositivo, artigo, texto, vedacao, base
      FROM clean.norma_trecho
     WHERE norma_id = ANY(?) AND vedacao
     ORDER BY norma_id, ordem
    SQL
  $base->{vedacoes} = \@vedacoes;

  # o texto: o OR entre as palavras (a ação é uma frase, não uma consulta
  # booleana); o ts_rank_cd premia o trecho que tem mais delas, e juntas
  my $por_texto = $dbh->selectcol_arrayref(<<~'SQL', undef, $texto, \@ids, $CANDIDATOS);
    WITH q AS (
      -- os lexemas já normalizados da frase, em OR; 'simple' para não
      -- reduzir de novo o que o português já reduziu
      SELECT to_tsquery('simple', coalesce(nullif(array_to_string(
               ARRAY(SELECT quote_literal(l) FROM unnest(tsvector_to_array(to_tsvector('portuguese', ?))) l),
               ' | '), ''), '''xyzzy''')) AS q
    )
    SELECT t.norma_id || '#' || t.ordem
      FROM clean.norma_trecho t, q
     WHERE t.norma_id = ANY(?) AND t.tsv @@ q.q
     ORDER BY ts_rank_cd(t.tsv, q.q) DESC, t.norma_id, t.ordem
     LIMIT ?
    SQL

  my ($por_vetor, $modo) = ([], 'texto');
  if ($q->{embedding} && @{ $q->{embedding} } && $q->{modelo}) {
    my $v = '[' . join(',', @{ $q->{embedding} }) . ']';
    $por_vetor = $dbh->selectcol_arrayref(<<~'SQL', undef, \@ids, $q->{modelo}, $v, $CANDIDATOS);
      SELECT t.norma_id || '#' || t.ordem
        FROM clean.norma_trecho t
       WHERE t.norma_id = ANY(?) AND t.embedding_modelo = ?
       ORDER BY t.embedding <=> ?::vector, t.norma_id, t.ordem
       LIMIT ?
      SQL
    $modo = @$por_vetor ? 'hibrido' : 'texto_sem_vetores';
  }

  my %pos_t = map { ($por_texto->[$_] => $_ + 1) } 0 .. $#$por_texto;
  my %pos_v = map { ($por_vetor->[$_] => $_ + 1) } 0 .. $#$por_vetor;
  my @top = @{ $class->rrf($por_texto, $por_vetor) };
  splice @top, $limite if @top > $limite;
  return { %$base, modo => $modo, trechos => [] } unless @top;

  my %linha = map { ("$_->{norma_id}#$_->{ordem}" => $_) } @{ $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, [ map { $_->[0] } @top ]) };
    SELECT norma_id, ordem, dispositivo, artigo, texto, vedacao, base
      FROM clean.norma_trecho
     WHERE norma_id || '#' || ordem = ANY(?)
    SQL
  my @trechos = map {
    my ($k, $score) = @$_;
    $fmt->($linha{$k}, score => 0 + sprintf('%.6f', $score), pos_texto => $pos_t{$k}, pos_vetor => $pos_v{$k});
  } @top;
  return { %$base, modo => $modo, trechos => \@trechos };
}

1;
