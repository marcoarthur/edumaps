package EduMaps::Model::Diretrizes::Rede;
use Mojo::Base -strict, -signatures;
use utf8;
use Text::CSV;
use Mojo::JSON ();
use EduMaps::Model::Diretrizes::Consulta;
use EduMaps::Model::Diretrizes::Versao;
use EduMaps::Model::PddePrestacao;

# #842 (épico #837, peça 5; DN-07): na visão da rede, as ações PDDE das
# escolas com vedação apontada ou sem base encontrada, por escola e por
# programa, antes do prazo da prestação de contas.
#
# O escopo é o que a rede já lê: as escolas dos vínculos ativos e as ações
# PDDE dos planos delas (não arquivados, não canceladas) no exercício, pelo
# prazo ou pela execução, o mesmo critério do relatório da prestação de
# contas (#841). A rede só lê: nada é consultado aqui.

our $AVISO = 'Trechos indicados por um método automático (%s). Não é parecer: a decisão e o motivo são da escola.';
our @CATEGORIAS = qw(vedacao_seguida vedacao_sem_decisao sem_base nao_consultada);
my %SINALIZADA = (vedacao_seguida => 1, vedacao_sem_decisao => 1, sem_base => 1);

# o programa da destinação consultada ("PDDE QUALIDADE / Escola e Comunidade 2025")
sub programa ($class, $destinacao) {
  return 'Sem programa' unless defined $destinacao && length $destinacao;
  my ($p) = split m{\s*/\s*}, $destinacao, 2;
  return $EduMaps::Model::PddePrestacao::ROTULO_PROGRAMA{ uc $p } // $p;
}

sub _categoria ($n) {
  return 'nao_consultada' if $n->{situacao} eq 'nao_consultada';
  return 'sem_base' if $n->{situacao} eq 'sem_norma' || ($n->{estado} // '') eq 'nao_encontrei';
  if (($n->{estado} // '') eq 'ha_vedacao') {
    return ($n->{decisao} // '') eq 'seguir_apesar' ? 'vedacao_seguida' : 'vedacao_sem_decisao';
  }
  return 'com_base';
}

# $escolas: [ { cod_inep, nome, ... } ] (rede_escolas); $vinculos: [ { tp_dependencia, co_municipio } ]
sub resumo ($class, $dbh, $escolas, $vinculos, $ano) {
  my %esc = map { ($_->{cod_inep} => $_) } @$escolas;
  my $acoes = !%esc ? [] : $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, [ map { 0 + $_ } keys %esc ], "$ano", "$ano");
    SELECT a.id, a.descricao, p.id AS plano_id, p.titulo AS plano, p.cod_inep
      FROM clean.planos_gestao p
      JOIN clean.planos_objetivos o ON o.plano_id = p.id
      JOIN clean.planos_acoes a     ON a.objetivo_id = o.id
     WHERE p.cod_inep = ANY(?) AND p.arquivado_em IS NULL AND a.situacao <> 'cancelada' AND a.fonte_recurso = 'pdde'
       AND (to_char(a.prazo, 'YYYY') = ? OR to_char(a.executado_em, 'YYYY') = ?)
     ORDER BY p.cod_inep, a.id
    SQL
  my %acao = map { ($_->{id} => $_) } @$acoes;
  my $normas = EduMaps::Model::Diretrizes::Consulta->relatorio($dbh, $acoes);

  my (%linha, @sinalizadas, %tot);
  for my $n (@$normas) {
    my $a = $acao{ $n->{acao_id} };
    my $e = $esc{ $a->{cod_inep} };
    my $cat = _categoria($n);
    my $prog = $n->{situacao} eq 'nao_consultada' ? 'Sem programa' : $class->programa($n->{destinacao});
    my $l = $linha{"$a->{cod_inep}\t$prog"} //= {
      cod_inep => 0 + $a->{cod_inep}, escola => $e->{nome}, programa => $prog,
      acoes => 0, (map { ($_ => 0) } @CATEGORIAS),
    };
    $l->{acoes}++;
    $tot{acoes}++;
    next unless exists $l->{$cat};
    $l->{$cat}++;
    $tot{$cat}++;
    next unless $SINALIZADA{$cat};
    my ($c) = @{ $n->{citados} };
    push @sinalizadas, {
      cod_inep => 0 + $a->{cod_inep}, escola => $e->{nome}, programa => $prog, categoria => $cat,
      acao_id => 0 + $a->{id}, acao => $a->{descricao}, plano_id => 0 + $a->{plano_id}, plano => $a->{plano},
      estado => $n->{estado}, sem_norma => $n->{situacao} eq 'sem_norma' ? Mojo::JSON::true : Mojo::JSON::false,
      decisao => $n->{decisao}, motivo => $n->{motivo}, destinacao => $n->{destinacao},
      versao => $n->{versao}, consultada_em => $n->{consultada_em},
      ($c ? (trecho => { norma => $c->{norma_nome} // $c->{norma}, dispositivo => $c->{dispositivo}, url_oficial => $c->{url_oficial} }) : ()),
    };
  }
  my @linhas = sort { $a->{escola} cmp $b->{escola} || $a->{programa} cmp $b->{programa} } values %linha;
  $_->{alerta} = ($_->{vedacao_seguida} + $_->{vedacao_sem_decisao} + $_->{sem_base}) ? Mojo::JSON::true : Mojo::JSON::false for @linhas;

  return {
    ano => 0 + $ano,
    aviso => sprintf($AVISO, $EduMaps::Model::Diretrizes::Versao::VERSAO),
    prazo_prestacao => $class->_prazo($dbh, $vinculos, $ano),
    n_escolas => scalar(keys %esc),
    totais => { acoes => $tot{acoes} // 0, map { ($_ => $tot{$_} // 0) } @CATEGORIAS },
    linhas => \@linhas,
    acoes => \@sinalizadas,
  };
}

# O prazo da prestação que a rede definiu para o ano (o mais próximo, se a
# conta tem vínculos com prazos diferentes). Sem prazo: undef.
sub _prazo ($class, $dbh, $vinculos, $ano) {
  my %v = map { ("$_->{tp_dependencia}:$_->{co_municipio}" => 1) } @$vinculos;
  return undef unless %v;
  my ($p) = $dbh->selectrow_array(<<~'SQL', undef, 0 + $ano, [ keys %v ]);
    SELECT to_char(min(prazo_prestacao), 'YYYY-MM-DD') FROM clean.rede_pdde_prazos
     WHERE ano = ? AND tp_dependencia || ':' || co_municipio = ANY(?)
    SQL
  return $p;
}

my %ROTULO = (vedacao_seguida => 'vedação apontada, seguiu apesar', vedacao_sem_decisao => 'vedação apontada, sem decisão',
              sem_base => 'sem base encontrada');

sub csv ($class, $r) {
  my $csv = Text::CSV->new({ binary => 1, sep_char => ';', eol => "\r\n" });
  my $out = '';
  my $add = sub (@c) { $csv->combine(@c); $out .= $csv->string };
  $add->("Normas do PDDE nas ações das escolas — exercício $r->{ano}");
  $add->($r->{aviso});
  $add->('Escola', 'INEP', 'Programa', 'Ação', 'Situação', 'Decisão', 'Motivo', 'Norma', 'Dispositivo', 'Link oficial',
         'Versão do método', 'Consulta em');
  for my $a (@{ $r->{acoes} }) {
    my $sit = $ROTULO{ $a->{categoria} };
    $sit .= ' (sem norma vigente para a destinação)' if $a->{sem_norma};
    $add->($a->{escola}, $a->{cod_inep}, $a->{programa}, $a->{acao}, $sit,
           ($a->{decisao} // '') eq 'seguir_apesar' ? 'seguiu apesar' : ($a->{decisao} // '') eq 'confirmada' ? 'confirmou' : 'sem decisão',
           $a->{motivo} // '', $a->{trecho} ? ($a->{trecho}{norma} // '', $a->{trecho}{dispositivo} // '', $a->{trecho}{url_oficial} // '') : ('', '', ''),
           $a->{versao} // '', $a->{consultada_em} // '');
  }
  return $out;
}

1;
