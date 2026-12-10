package EduMaps::Model::Diretrizes::Avaliacao;
use Mojo::Base -strict, -signatures;
use utf8;
use YAML::XS ();

# #839: o gate do método diretrizes-v1. Lê o conjunto de avaliação
# (data_pipeline/normas/avaliacao-diretrizes-v1.yml), pontua as respostas e
# escreve o relatório que vai para o método.
#
# As medidas:
#   * o acerto do estado, por estado esperado;
#   * o acerto do dispositivo: o estado certo E um dos dispositivos
#     esperados entre os citados (no nao_encontrei, só o estado);
#   * o ERRO GRAVE, à parte: a norma veda e a resposta diz "há base";
#   * a vedação falsa: a norma autoriza e a resposta diz "há vedação" (mais
#     barato: manda conferir, não autoriza o que é proibido).

our @ESTADOS = qw(ha_base ha_vedacao nao_encontrei);
our %NOME = (ha_base => 'há base', ha_vedacao => 'há vedação', nao_encontrei => 'não encontrei');

sub ler ($class, $arquivo) {
  my $y = YAML::XS::LoadFile($arquivo);
  die "$arquivo: sem versao\n" unless ($y->{versao} // '') =~ /^avaliacao-diretrizes-v\d+$/;
  my %id;
  for my $a (@{ $y->{acoes} // [] }) {
    die "$arquivo: ação sem id\n" unless $a->{id};
    die "$arquivo: id repetido: $a->{id}\n" if $id{ $a->{id} }++;
    my $g = $y->{grupos}{ $a->{grupo} // '' } or die "$arquivo: $a->{id}: grupo desconhecido\n";
    $a->{destinacao} //= $g->{destinacao};
    $a->{exercicio}  //= $g->{exercicio};
    die "$arquivo: $a->{id}: estado inválido\n" unless grep { $_ eq ($a->{estado} // '') } @ESTADOS;
    die "$arquivo: $a->{id}: sem dispositivo esperado\n" if $a->{estado} ne 'nao_encontrei' && !@{ $a->{dispositivos} // [] };
  }
  return $y;
}

# Uma resposta contra a esperada: {estado_ok, dispositivo_ok, grave, vedacao_falsa}
sub pontuar_uma ($class, $esperado, $r) {
  my $estado = $r->{estado} // 'erro';
  my $estado_ok = $estado eq $esperado->{estado} ? 1 : 0;
  my %cit = map { ("$_->{norma_id}|$_->{dispositivo}" => 1) } @{ $r->{citados} // [] };
  my $disp_ok = $estado_ok && ($esperado->{estado} eq 'nao_encontrei' || grep { $cit{$_} } @{ $esperado->{dispositivos} }) ? 1 : 0;
  return {
    estado_ok => $estado_ok, dispositivo_ok => $disp_ok,
    grave => ($esperado->{estado} eq 'ha_vedacao' && $estado eq 'ha_base') ? 1 : 0,
    vedacao_falsa => ($esperado->{estado} eq 'ha_base' && $estado eq 'ha_vedacao') ? 1 : 0,
  };
}

# O resumo de [ [esperado, resposta] ]
sub resumo ($class, $pares) {
  my %por = map { ($_ => { n => 0, estado_ok => 0, dispositivo_ok => 0 }) } @ESTADOS;
  my %t = (n => 0, estado_ok => 0, dispositivo_ok => 0, grave => 0, vedacao_falsa => 0, erros => 0);
  my %matriz;
  for my $p (@$pares) {
    my ($e, $r) = @$p;
    my $s = $class->pontuar_uma($e, $r);
    my $b = $por{ $e->{estado} };
    $b->{n}++; $t{n}++;
    $b->{$_} += $s->{$_}, $t{$_} += $s->{$_} for qw(estado_ok dispositivo_ok);
    $t{$_} += $s->{$_} for qw(grave vedacao_falsa);
    $t{erros}++ if ($r->{estado} // 'erro') eq 'erro';
    $matriz{ $e->{estado} }{ $r->{estado} // 'erro' }++;
  }
  return { total => \%t, por_estado => \%por, matriz => \%matriz };
}

sub _pct ($a, $b) { return $b ? sprintf('%.0f%%', 100 * $a / $b) : '—' }

# O relatório em markdown
sub relatorio ($class, $conj, $pares, $meta) {
  my $s = $class->resumo($pares);
  my $t = $s->{total};
  my @l = (
    "# A avaliação do método `$meta->{versao}` ($conj->{versao})",
    '',
    "Rodada de $meta->{data}: $t->{n} ações escritas à mão (não há ações reais do PDDE no banco), o modelo `$meta->{modelo}` e o embedding `$meta->{embedding}`. Gerado por `backend/script/diretrizes/avaliar.pl`, com temperatura 0 e semente fixa (duas rodadas idênticas).",
    '',
    '## O resumo',
    '',
    '| Medida | Resultado |',
    '|---|---|',
    "| Estado certo | $t->{estado_ok} de $t->{n} (" . _pct($t->{estado_ok}, $t->{n}) . ') |',
    "| Estado e dispositivo certos | $t->{dispositivo_ok} de $t->{n} (" . _pct($t->{dispositivo_ok}, $t->{n}) . ') |',
    "| **Erro grave** (a norma veda, a resposta diz \"há base\") | **$t->{grave}** de $s->{por_estado}{ha_vedacao}{n} vedações |",
    "| Vedação falsa (a norma autoriza, a resposta diz \"há vedação\") | $t->{vedacao_falsa} de $s->{por_estado}{ha_base}{n} |",
    ($t->{erros} ? ("| Sem resposta (erro do serviço) | $t->{erros} |") : ()),
    '',
    '## Por estado esperado',
    '',
    '| Esperado | Ações | Estado certo | Estado e dispositivo |',
    '|---|---|---|---|',
    (map { my $b = $s->{por_estado}{$_};
           "| $NOME{$_} | $b->{n} | $b->{estado_ok} (" . _pct($b->{estado_ok}, $b->{n}) . ") | $b->{dispositivo_ok} (" . _pct($b->{dispositivo_ok}, $b->{n}) . ') |' } @ESTADOS),
    '',
    '## A matriz (linhas: esperado; colunas: a resposta)',
    '',
    '| | ' . join(' | ', map { $NOME{$_} } @ESTADOS, ) . ' |',
    '|---|---|---|---|',
    (map { my $e = $_; "| $NOME{$e} | " . join(' | ', map { $s->{matriz}{$e}{$_} // 0 } @ESTADOS) . ' |' } @ESTADOS),
    '',
    '## Ação por ação',
    '',
    '| Id | Ação | Esperado | Resposta | Citou | Regra |',
    '|---|---|---|---|---|---|',
  );
  for my $p (@$pares) {
    my ($e, $r) = @$p;
    my $sc = $class->pontuar_uma($e, $r);
    my $marca = $sc->{grave} ? ' ⚠️ grave' : ($sc->{dispositivo_ok} ? ' ✓' : ($sc->{estado_ok} ? ' (dispositivo)' : ' ✗'));
    my $cit = join('; ', map { my $n = $_->{norma} =~ s/^Resolução CD\/FNDE //r; "$n, $_->{dispositivo}" } @{ $r->{citados} // [] }) || '—';
    my $acao = $e->{acao} =~ s/\|/\\|/gr;
    push @l, sprintf('| %s | %s | %s | %s%s | %s | %s |', $e->{id}, $acao, $NOME{ $e->{estado} },
      ($NOME{ $r->{estado} // '' } // ($r->{erro} ? "erro: $r->{erro}" : 'erro')), $marca, $cit, $r->{regra} // $r->{motivo} // '');
  }
  return join("\n", @l) . "\n";
}

1;
