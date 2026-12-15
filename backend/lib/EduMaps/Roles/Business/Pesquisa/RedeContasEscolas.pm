package EduMaps::Roles::Business::Pesquisa::RedeContasEscolas;
use Mojo::Base -role, -signatures;
use utf8;
use Mojo::JSON ();

# #897 (PL-01) e #898 (PL-02): as contas de gestor das escolas da rede.
#
# Qualquer pessoa cria a conta de gestor de uma escola pelo INEP. Quando a
# escola é de uma rede que tem conta de rede (um vínculo ativo bate a
# dependência e o município da linha mais recente dela no Censo), a conta
# precisa ser CONFIRMADA pela rede para ver o que é só da escola e da rede: a
# faixa do IDEB esperado (D5 revista) e os apontes do assessor. A rede também
# pode convidar a diretora: a conta nasce confirmada, sem senha, com um link de
# uso único (o mesmo convite da conta de rede, clean.rede_convites).
#
# Escola fora de rede com conta de rede: nada muda (exigida = 0).

requires qw(schema _row _rows _rd_falha _rd_auditar _rd_convite_novo rede_escola rede_escolas);

our %ROTULO_SITUACAO = (
  confirmada       => 'confirmada pela rede',
  a_confirmar      => 'a confirmar',
  convite_pendente => 'convidada (link ainda não usado)',
  recusada         => 'recusada pela rede',
  sem_conta        => 'sem conta',
);

# Acesso a cada 10 minutos, no máximo (#898): o login e o uso da sessão.
sub gestor_marcar_acesso ($self, $gestor_id) {
  $self->_rows(
    q{UPDATE clean.gestores SET ultimo_acesso_em = NOW()
       WHERE id = ? AND (ultimo_acesso_em IS NULL OR ultimo_acesso_em < NOW() - interval '10 minutes')},
    ($gestor_id // 0) + 0);
}

# A conta de gestor precisa da confirmação da rede? Devolve
# { exigida, situacao (nao_exigida | a_confirmar | confirmada | recusada), rede }.
sub gestor_confirmacao ($self, $gestor) {
  my $nada = { exigida => Mojo::JSON::false, situacao => 'nao_exigida', rede => undef };
  return $nada unless $gestor && ($gestor->{access_role} // 'gestor') eq 'gestor' && $gestor->{cod_inep};
  my $r = $self->_row(
    q{SELECT u.tp_dependencia, u.no_municipio, u.sg_uf, gc.situacao
        FROM (SELECT DISTINCT ON (co_entidade) co_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf
                FROM clean.censo_escolas WHERE co_entidade = ?
               ORDER BY co_entidade, nu_ano_censo DESC) u
        LEFT JOIN clean.gestor_confirmacoes gc ON gc.gestor_id = ?
       WHERE EXISTS (SELECT 1 FROM clean.rede_vinculos v JOIN clean.gestores rg ON rg.id = v.gestor_id
                      WHERE v.revogado_em IS NULL AND rg.access_role = 'rede'
                        AND v.tp_dependencia = u.tp_dependencia AND v.co_municipio = u.co_municipio)},
    $gestor->{cod_inep} + 0, $gestor->{id} + 0) or return $nada;
  my $dep = $r->{tp_dependencia} == 2 ? 'Rede estadual' : 'Rede municipal';
  return {
    exigida  => Mojo::JSON::true,
    situacao => $r->{situacao} // 'a_confirmar',
    rede     => "$dep · $r->{no_municipio}/$r->{sg_uf}",
  };
}

# As contas de gestor das escolas da rede, por escola, com os totais (#898).
# O e-mail só aparece enquanto a rede precisa decidir (a confirmar).
sub rede_contas_escolas ($self, $rede_id) {
  my $escolas = $self->rede_escolas($rede_id);
  my %esc = map { ($_->{cod_inep} => { %$_, contas => [] }) } @$escolas;
  my $contas = !%esc ? [] : $self->_rows(
    q{SELECT g.id, g.cod_inep, g.nome, g.email, g.cargo, g.senha_hash IS NOT NULL AS senha_definida,
             g.created_at, g.ultimo_acesso_em, gc.situacao, gc.decidido_em,
             EXISTS (SELECT 1 FROM clean.rede_convites c
                      WHERE c.gestor_id = g.id AND c.usado_em IS NULL AND c.invalidado_em IS NULL
                        AND c.expira_em > NOW()) AS convite_valido
        FROM clean.gestores g
        LEFT JOIN clean.gestor_confirmacoes gc ON gc.gestor_id = g.id
       WHERE g.access_role = 'gestor' AND g.cod_inep = ANY(?)
       ORDER BY g.cod_inep, g.created_at, g.id}, [ map { 0 + $_ } keys %esc ]);
  for my $c (@$contas) {
    my $sit = !$c->{senha_definida} ? (($c->{situacao} // '') eq 'recusada' ? 'recusada' : 'convite_pendente')
            : ($c->{situacao} // 'a_confirmar');
    push @{ $esc{ $c->{cod_inep} }{contas} }, {
      id               => 0 + $c->{id},
      nome             => $c->{nome},
      cargo            => $c->{cargo},
      ($sit eq 'a_confirmar' ? (email => $c->{email}) : ()),
      situacao         => $sit,
      rotulo           => $ROTULO_SITUACAO{$sit},
      criada_em        => $c->{created_at},
      decidido_em      => $c->{decidido_em},
      ultimo_acesso_em => $sit eq 'confirmada' ? $c->{ultimo_acesso_em} : undef,
      convite_valido   => $c->{convite_valido} ? Mojo::JSON::true : Mojo::JSON::false,
    };
  }
  # A situação da escola: a melhor das contas (confirmada > a confirmar >
  # convidada > sem conta); conta recusada não conta.
  my %ordem = (confirmada => 1, a_confirmar => 2, convite_pendente => 3);
  my %tot = (escolas => scalar(@$escolas), map { ($_ => 0) } qw(confirmada a_confirmar convite_pendente sem_conta entraram_7d));
  my @out;
  for my $e (sort { $a->{municipio} cmp $b->{municipio} || $a->{nome} cmp $b->{nome} } values %esc) {
    my ($melhor) = sort { $ordem{$a} <=> $ordem{$b} } grep { $ordem{$_} } map { $_->{situacao} } @{ $e->{contas} };
    my $sit = $melhor // 'sem_conta';
    $tot{$sit}++;
    my ($ultimo) = sort { $b cmp $a } grep { defined } map { $_->{ultimo_acesso_em} } @{ $e->{contas} };
    push @out, { %$e, situacao => $sit, rotulo => $ROTULO_SITUACAO{$sit}, ultimo_acesso_em => $ultimo };
  }
  my $sete = $self->_rows(
    q{SELECT count(DISTINCT g.cod_inep) AS n FROM clean.gestores g
        JOIN clean.gestor_confirmacoes gc ON gc.gestor_id = g.id AND gc.situacao = 'confirmada'
       WHERE g.access_role = 'gestor' AND g.cod_inep = ANY(?) AND g.ultimo_acesso_em >= NOW() - interval '7 days'},
    [ map { 0 + $_ } keys %esc ]) if %esc;
  $tot{entraram_7d} = $sete ? 0 + $sete->[0]{n} : 0;
  return { totais => \%tot, escolas => \@out };
}

# A conta de gestor de uma escola da rede, ou 404.
sub _rce_conta_da_rede ($self, $rede_id, $gestor_id) {
  my $g = $self->_row(
    q{SELECT id, cod_inep, nome, email, senha_hash IS NOT NULL AS senha_definida
        FROM clean.gestores WHERE id = ? AND access_role = 'gestor'}, ($gestor_id // 0) + 0);
  $self->_rd_falha(404, 'Conta não encontrada nas escolas da sua rede.')
    unless $g && $self->rede_escola($rede_id, sprintf '%08d', $g->{cod_inep});
  return $g;
}

# Confirma ou recusa a conta de gestor de uma escola da rede (#897).
sub rede_conta_escola_decidir ($self, $rede_id, $gestor_id, $situacao) {
  $self->_rd_falha(400, 'Situação: confirmada ou recusada.')
    unless defined $situacao && $situacao =~ /^(confirmada|recusada)$/;
  my $g = $self->_rce_conta_da_rede($rede_id, $gestor_id);
  $self->schema->storage->txn_do(sub {
    $self->_rows(
      q{INSERT INTO clean.gestor_confirmacoes (gestor_id, situacao, decidido_por, decidido_em)
        VALUES (?, ?, ?, NOW())
        ON CONFLICT (gestor_id) DO UPDATE
           SET situacao = EXCLUDED.situacao, decidido_por = EXCLUDED.decidido_por, decidido_em = NOW()},
      $g->{id} + 0, $situacao, $rede_id + 0);
    $self->_rd_auditar($g->{id} + 0, $rede_id + 0, "escola_conta_$situacao", { cod_inep => 0 + $g->{cod_inep} });
  });
  return { id => 0 + $g->{id}, situacao => $situacao };
}

# Convida a diretora de uma escola da rede (#897): a conta nasce confirmada e
# sem senha; o link (uso único, 7 dias) define a senha.
sub rede_escola_convidar ($self, $rede_id, $cod_inep, $p) {
  $self->rede_escola($rede_id, $cod_inep)
    or $self->_rd_falha(404, 'Escola fora das redes da sua conta.');
  my $email = lc($p->{email} // '');
  $self->_rd_falha(409, 'Este e-mail já tem conta na plataforma.')
    if $self->_row('SELECT 1 FROM clean.gestores WHERE lower(email) = ?', $email);
  my ($id, $convite);
  $self->schema->storage->txn_do(sub {
    my $g = $self->_row(
      q{INSERT INTO clean.gestores (cod_inep, nome, email, cargo, access_role)
        VALUES (?, ?, ?, ?, 'gestor') RETURNING id},
      $cod_inep + 0, $p->{nome}, $email, $p->{cargo});
    $id = $g->{id} + 0;
    $self->_rows(
      q{INSERT INTO clean.gestor_confirmacoes (gestor_id, situacao, decidido_por) VALUES (?, 'confirmada', ?)},
      $id, $rede_id + 0);
    $self->_rd_auditar($id, $rede_id + 0, 'escola_conta_criada', { cod_inep => 0 + $cod_inep, email => $email });
    $convite = $self->_rd_convite_novo($rede_id + 0, $id);
  });
  return { conta => { id => $id, nome => $p->{nome}, cargo => $p->{cargo}, situacao => 'convite_pendente' }, convite => $convite };
}

# Um link novo para a conta convidada que ainda não definiu a senha.
sub rede_escola_convite_novo ($self, $rede_id, $gestor_id) {
  my $g = $self->_rce_conta_da_rede($rede_id, $gestor_id);
  $self->_rd_falha(409, 'Esta conta já definiu a senha: não precisa de convite.') if $g->{senha_definida};
  my $convite;
  $self->schema->storage->txn_do(sub { $convite = $self->_rd_convite_novo($rede_id + 0, $g->{id} + 0) });
  return $convite;
}

1;
