#!/usr/bin/env perl
# script/e2e_demo.pl
#
# Dados dos vídeos de demonstração (#974, #975; rodada VD). Cria e apaga uma
# escola fictícia, a gestora, o plano de gestão e o que cada demo precisa.
# Nada aqui é de escola ou pessoa real: o INEP tem o prefixo 60 (não há UF
# 60) e o município é o 9997401 da UF "ZZ". O Censo é de 2025 porque o
# painel do gestor lê o Censo de 2025; o banco de fixtures já tem escolas de
# 2025, então o ano mais recente do Censo (global) não muda.
#
# Uso (de backend/, apontando para o banco de fixtures do CI, nunca para o
# banco do produto):
#   perl -Ilib script/e2e_demo.pl seed [<demo>]   # imprime o JSON do seed (com o token)
#   perl -Ilib script/e2e_demo.pl limpar
#
# O <demo> é o nome do arquivo do teste (ex.: mural-pagina-publica); cada um
# acrescenta à base (escola, gestora, plano) o que a sua história precisa.
#
# Só para teste: recusa rodar sem EDUMAPS_FIXTURES=1.
use strict;
use warnings;
use utf8;
use open ':std', ':encoding(UTF-8)';
use FindBin;
use lib "$FindBin::Bin/../lib";
use Mojo::Base -strict, -signatures;
use Test::Mojo;
use Mojo::JSON qw(to_json encode_json);

die "e2e_demo.pl: só roda com EDUMAPS_FIXTURES=1 (o banco de fixtures do CI)\n"
  unless ($ENV{EDUMAPS_FIXTURES} // '') eq '1';

my $INEP   = '60974001';
my $INEP_PARALISADA = '60974090';   # #1081: a escola fictícia paralisada
# #1085: as redes fictícias do ranking (escolas 60974101 a 60974120, em
# cinco municípios fictícios da UF "ZZ", todos de 10 a 20 mil habitantes)
my @RANK_MUN = (
  [9997411, 'Lagoa Clara', 14200], [9997412, 'Pedra Branca do Sul', 11800],
  [9997413, 'Rio das Garças', 18900], [9997414, 'Campo Alegre da Serra', 16300],
  [9997415, 'Porto Novo do Leste', 12500],
);
my @RANK_INEPS = map { sprintf '609741%02d', $_ } 1 .. 20;
# #1088: a escola privada fictícia sem coordenada e as do entorno dela
# (60974121 a 60974126), num município fictício com malha e setores
my @MV_INEPS = map { sprintf '609741%02d', $_ } 21 .. 26;
my $MV_MUN   = 9997421;
# #1117 (demo rede-acumulo): a folha fictícia de Vila Esperança e de um
# município vizinho fictício, com a escola dele
my $ACU_MUN  = 9997431;
my $ACU_INEP = '60974131';
my $MV_SETOR = '9997421000';   # prefixo dos setores fictícios
my $DEP    = 3;                   # municipal
my $MUN    = 9997401;
my $EMAIL  = 'diretora.demo@edumaps.test';
my $REDE   = 'secretaria.demo@edumaps.test';
# #1095 (demo assistente-censo): a diretora fictícia de uma escola real (dados
# públicos), porque o Assistente consulta a base do Docker local, não a de
# fixtures; a escola está nas duas
my $ASSIST       = 'diretora.assistente@edumaps.test';
my $INEP_ASSIST  = '35457197';   # EMEF Profa. Anna dos R. Signorini, Taubaté (SP)
my $SENHA  = 'demo-e2e-974';      # senha de teste, só do banco de fixtures
my $ANO    = 2025;
my $VERSAO = 'demonstração';
my $URL_FORMACAO = 'https://exemplo.test/demo-993';   # #993: as ofertas fictícias do vídeo      # marca a linha fictícia da base das associações (aparece na página)

# O seed cria a gestora e faz o login pela API, no app deste processo: sem o
# limite de tentativas por IP (o backend do demo segue com o limite ligado).
$ENV{EDUMAPS_AUTH_LIMITE_OFF} = 1;

my ($cmd, $demo) = (shift // '', shift // '');
my $t   = Test::Mojo->new('EduMaps');
my $app = $t->app;
$app->log->level('fatal');
my $dbh = $app->schema->storage->dbh;

# CNPJ fictício com os dígitos verificadores certos (a parceria só publica
# com CNPJ válido).
sub cnpj_dv ($base12) {
  my @d = split //, $base12;
  for my $pesos ([5,4,3,2,9,8,7,6,5,4,3,2], [6,5,4,3,2,9,8,7,6,5,4,3,2]) {
    my $s = 0;
    $s += $d[$_] * $pesos->[$_] for 0 .. $#$pesos;
    my $r = $s % 11;
    push @d, $r < 2 ? 0 : 11 - $r;
  }
  return join '', @d;
}
my $CNPJ = cnpj_dv('423189500001');

sub limpar {
  # #1117 (demo rede-acumulo): a folha fictícia e o indício calculado dela
  my @acu = (substr($MUN, 0, 6), substr($ACU_MUN, 0, 6));
  $dbh->do('DELETE FROM clean.remuneracao_municipal WHERE cod_municipio = ANY(?)', {}, \@acu);
  if ($dbh->selectrow_array(q{SELECT to_regclass('clean.folha_acumulo_pessoa')})) {
    $dbh->do('DELETE FROM clean.folha_acumulo_pessoa WHERE cod6 = ANY(?)', {}, \@acu);
    $dbh->do('DELETE FROM analytics.folha_acumulo_rede WHERE cod6 = ANY(?)', {}, \@acu);
  }
  # #1116 (demo rede-equipe): a equipe calculada da folha fictícia
  $dbh->do('DELETE FROM analytics.folha_equipe_escola WHERE cod6 = ANY(?)', {}, \@acu)
    if $dbh->selectrow_array(q{SELECT to_regclass('analytics.folha_equipe_escola')});
  $dbh->do('DELETE FROM analytics.folha_efetivos_rede WHERE cod6 = ANY(?)', {}, \@acu)
    if $dbh->selectrow_array(q{SELECT to_regclass('analytics.folha_efetivos_rede')});
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $ACU_INEP);
  # #1042/#1048 (demo rede-convite-escolas): as escolas fictícias 60974002 a
  # 60974009, as contas convidadas nelas e o e-mail fictício da plataforma
  my @vizinhas = map { sprintf '609740%02d', $_ } 2 .. 9;
  my $conv = $dbh->selectcol_arrayref('SELECT id FROM clean.gestores WHERE cod_inep = ANY(?)', {}, \@vizinhas);
  if (@$conv) {
    $dbh->do('DELETE FROM clean.rede_convites WHERE gestor_id = ANY(?)', {}, $conv);
    $dbh->do('DELETE FROM clean.gestor_confirmacoes WHERE gestor_id = ANY(?)', {}, $conv);
    $dbh->do('DELETE FROM clean.rede_auditoria WHERE gestor_id = ANY(?)', {}, $conv);
    $dbh->do('DELETE FROM clean.gestores WHERE id = ANY(?)', {}, $conv);
  }
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@vizinhas);
  # #1028 (demo escola-entorno): os equipamentos e as vias fictícios do entorno
  $dbh->do('DELETE FROM clean.school_osm_feature WHERE co_entidade = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.school_osm_query WHERE co_entidade = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.osm_feature WHERE osm_id BETWEEN 9974000001 AND 9974000099');
  $dbh->do(q{DELETE FROM clean.osm_query WHERE digest = 'demo-1028'});
  # #1032 (demo rede-canais): o WhatsApp fictício da rede e os envios das escolas
  $dbh->do('DELETE FROM clean.canal_envios WHERE cod_inep = ANY(?::bigint[])', {}, [ $INEP, @vizinhas ]);
  $dbh->do("DELETE FROM clean.$_ WHERE tp_dependencia = ? AND co_municipio = ?", {}, $DEP, $MUN) for qw(rede_whatsapp_modelos rede_whatsapp_contas);
  # #1175 (demo gestor-listas): as listas da escola (o QR, as inscrições e os
  # acessos caem em cascata; os contatos, logo abaixo) e as exclusões
  $dbh->do("DELETE FROM clean.$_ WHERE cod_inep = ?", {}, $INEP) for qw(canal_segmentos canal_listas canal_exclusoes);
  # #1033 (demo autoavaliacao-indique): as autoavaliações da escola e das vizinhas
  my $avs = $dbh->selectcol_arrayref('SELECT id FROM clean.autoavaliacoes WHERE cod_inep = ANY(?::bigint[])', {}, [ $INEP, @vizinhas ]);
  if (@$avs) {
    $dbh->do("DELETE FROM clean.$_ WHERE autoavaliacao_id = ANY(?)", {}, $avs) for qw(autoavaliacao_cores autoavaliacao_prioridades);
    $dbh->do('DELETE FROM clean.autoavaliacoes WHERE id = ANY(?)', {}, $avs);
  }
  # #1030 (demo rede-conferencia-censo): as duas edições da série das escolas
  $dbh->do("DELETE FROM clean.$_ WHERE co_entidade = ANY(?)", {}, [ $INEP, @vizinhas ]) for qw(censo_escolas_serie censo_matriculas_serie);
  $dbh->do(q{DELETE FROM app_config.items WHERE key LIKE 'canais.email.%' AND updated_by = 'e2e-demo'});
  $dbh->do(q{DELETE FROM app_config.items WHERE key LIKE 'canais.inscricao.%' AND updated_by = 'e2e-demo'});   # #1175
  # #1092 (demo rede-relatorios): o LLM local da demo e os jobs dos relatórios
  $dbh->do(q{DELETE FROM app_config.items WHERE key LIKE 'integrations.assistant_censo.%' AND updated_by = 'e2e-demo'});
  $dbh->do(q{DELETE FROM minion_jobs WHERE task IN ('relatorio_gerar', 'chat_ask')})
    if $dbh->selectrow_array(q{SELECT to_regclass('minion_jobs')});
  # os jobs do e-mail que o demo enfileira (o backend do demo não tem worker)
  $dbh->do(q{DELETE FROM minion_jobs WHERE task IN ('rede_convite', 'rede_convite_email') AND state = 'inactive'})
    if $dbh->selectrow_array(q{SELECT to_regclass('minion_jobs')});
  my $ids = $dbh->selectcol_arrayref('SELECT id FROM clean.gestores WHERE email = ANY(?)', {}, [ $EMAIL, $REDE, $ASSIST ]);
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ?', {}, $INEP);
  # #980: as imagens (e os arquivos), os links e as redes sociais da rede
  my $base = $app->config->{upload_dir} // './var/uploads';
  unlink "$base/$_" for @{ $dbh->selectcol_arrayref('SELECT caminho FROM clean.mural_imagens WHERE cod_inep = ?', {}, $INEP) };
  $dbh->do('DELETE FROM clean.mural_imagens WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.mural_identidade WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.mural_rede_redes_sociais WHERE tp_dependencia = ? AND co_municipio = ?', {}, $DEP, $MUN);
  $dbh->do('DELETE FROM clean.mural_rede_galeria WHERE tp_dependencia = ? AND co_municipio = ?', {}, $DEP, $MUN);   # #981
  $dbh->do('DELETE FROM clean.mural_suspensoes WHERE tp_dependencia = ? AND co_municipio = ?', {}, $DEP, $MUN);
  $dbh->do('DELETE FROM clean.mural_periodos_eleitorais WHERE tp_dependencia = ? AND co_municipio = ?', {}, $DEP, $MUN);
  $dbh->do('DELETE FROM clean.rede_pedidos WHERE tp_dependencia = ? AND co_municipio = ?', {}, $DEP, $MUN);   # #1031
  $dbh->do('DELETE FROM clean.reunioes WHERE cod_inep = ?', {}, $INEP);   # #1153 (demo gestor-calendario)
  $dbh->do("DELETE FROM clean.$_ WHERE cod_inep = ?", {}, $INEP) for qw(contatos contato_grupos);   # #1158 (demo gestor-contatos)
  $dbh->do("DELETE FROM clean.$_ WHERE cod_inep = ?", {}, $INEP) for qw(escola_documentos escola_documentos_auditoria);   # #1161 (demo gestor-documentos)
  $dbh->do('DELETE FROM clean.manutencao_necessidades WHERE cod_inep = ?', {}, $INEP);   # #1153 (demo gestor-manutencao)
  $dbh->do("DELETE FROM clean.$_ WHERE cod_inep = ?", {}, $INEP) for qw(inventario_itens inventario_fornecedores inventario_categorias);   # #1155
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.gestor_pesquisas WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.relacoes WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.relacoes_entidades WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.pdde_fnde_repasse WHERE codigo_inep = ?', {}, $INEP);
  # #1060: o dinheiro fictício do município (repasses, execução e o PDDE no FNDE)
  $dbh->do('DELETE FROM clean.transferencia_educ WHERE codigo_ibge = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.pdde_uex WHERE codigo_ibge = ?', {}, "$MUN");   # #1075
  $dbh->do('DELETE FROM analytics.pdde_escola_mes WHERE codigo_inep = ?', {}, $INEP);   # #1077
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, "$MUN");   # a FK dos repasses
  $dbh->do('DELETE FROM clean.siconfi_execucao_educacao WHERE ente = ?', {}, "$MUN");
  $dbh->do('DELETE FROM clean.pdde_fnde_prestacao WHERE codigo_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.associacoes WHERE versao = ?', {}, $VERSAO);
  $dbh->do('DELETE FROM clean.escolas WHERE codigo_inep = ?', {}, $INEP);   # #989: o ponto da escola
  if (@$ids) {
    $dbh->do('DELETE FROM clean.mural_auditoria WHERE gestor_id = ANY(?)', {}, $ids);
    $dbh->do('DELETE FROM clean.rede_auditoria WHERE gestor_id = ANY(?)', {}, $ids);
    $dbh->do('DELETE FROM clean.gestores WHERE id = ANY(?)', {}, $ids);
  }
  # #1179: a área de influência e o entorno do demo gestor-influencia
  $dbh->do('DELETE FROM clean.escola_influencia WHERE co_entidade = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.escola_entorno_socioeconomico WHERE co_entidade = ?', {}, $INEP)
    if $dbh->selectrow_array(q{SELECT to_regclass('clean.escola_entorno_socioeconomico')});
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = ?', {}, $INEP, $ANO);
  # #1081 (demo escola-fora-de-funcionamento): a escola fictícia paralisada
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ?', {}, $INEP_PARALISADA);
  # #1088: o mercado da escola sem coordenada
  $dbh->do("DELETE FROM clean.$_ WHERE co_entidade = ANY(?)", {}, \@MV_INEPS) for qw(censo_matriculas censo_escolas);
  $dbh->do('DELETE FROM clean.censo2022_setor WHERE codigo_setor LIKE ?', {}, "$MV_SETOR%");
  $dbh->do('DELETE FROM clean.malha_setor_censitario WHERE codigo_setor LIKE ?', {}, "$MV_SETOR%");
  $dbh->do('DELETE FROM clean.malha_municipio WHERE codigo_ibge = ?', {}, "$MV_MUN");
  # #1085: as redes fictícias do ranking
  $dbh->do('DELETE FROM clean.ideb_notas_escolas WHERE id_escola = ANY(?)', {}, \@RANK_INEPS);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@RANK_INEPS);
  $dbh->do('DELETE FROM clean.populacao_municipal WHERE codigo_ibge = ANY(?)', {}, [ map { "$_->[0]" } @RANK_MUN ]);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ?', {}, $INEP_PARALISADA);
  # #992: os gestores da escola e das vizinhas fictícias da rede
  my @viz = map { sprintf '609740%02d', $_ } 50 .. 74;
  $dbh->do('DELETE FROM clean.censo_gestor WHERE co_entidade = ANY(?)', {}, [ $INEP, @viz ]);
  # #993: as ofertas fictícias do vídeo e a formação que a rede cadastra nele
  $dbh->do('DELETE FROM clean.formacoes_gestao WHERE url LIKE ? OR co_municipio = ?', {}, "$URL_FORMACAO/%", $MUN);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ANY(?)', {}, \@viz);
}

if ($cmd eq 'limpar') { limpar(); say '{"ok":1}'; exit 0 }
die "uso: e2e_demo.pl seed [<demo>] | limpar\n" unless $cmd eq 'seed';

limpar();
$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento, qt_salas_utilizadas)
           VALUES (?, ?, 'Escola Municipal Ipê Amarelo', ?, ?, 'Vila Esperança', 'ZZ', 1, 8)}, {}, $ANO, $INEP, $DEP, $MUN);

my $ua = $t->ua;
sub api ($metodo, $url, $token, $json = undef) {
  my $tx = $ua->build_tx($metodo => $url => { Authorization => "Bearer $token" } => ($json ? (json => $json) : ()));
  my $r  = $ua->start($tx)->result;
  die "$metodo $url: " . $r->code . ' ' . $r->body . "\n" unless $r->is_success;
  return $r->json;
}
sub login ($email) {
  my $r = $ua->post('/api/gestor/login' => json => { email => $email, senha => $SENHA })->result;
  die 'login: ' . $r->code . "\n" unless $r->is_success;
  return $r->json->{token};
}

my $r = $ua->post('/api/gestor/pesquisas/perfil' => json => { cod_inep => $INEP, nome => 'Diretora Helena', email => $EMAIL, senha => $SENHA })->result;
die 'perfil: ' . $r->code . ' ' . $r->body . "\n" unless $r->is_success;
# #992: o Censo dos gestores da escola (uma diretora, por indicação, com
# pós e sem formação em gestão de 80 h) e de 25 vizinhas fictícias: 12 na
# rede do município e 13 em outro município da mesma UF.
sub censo_gestao {
  my $g = $dbh->prepare(q{INSERT INTO clean.censo_gestor (nu_ano_censo, co_entidade, qt_gest_bas, qt_gest_bas_diretor, qt_gest_bas_espec_gestao,
    qt_gest_bas_espec_nenhum, qt_gest_bas_esco_sup_pos_nenhum, qt_gest_bas_acesso_cargo_indic, qt_gest_bas_acesso_cargo_sel,
    qt_gest_bas_acesso_cargo_eleic) VALUES (?, ?, 1, 1, ?, ?, ?, ?, ?, ?)});
  $g->execute($ANO, $INEP, 0, 1, 0, 1, 0, 0);
  my $e = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
    tp_situacao_funcionamento) VALUES (?, ?, ?, ?, ?, ?, 'ZZ', 1)});
  for my $i (0 .. 24) {
    my $inep = sprintf '609740%02d', 50 + $i;
    my $aqui = $i < 12;
    $e->execute($ANO, $inep, "Escola fictícia $i", $DEP, ($aqui ? $MUN : $MUN + 1), ($aqui ? 'Vila Esperança' : 'Vale Fictício'));
    my $via = $i % 3;   # indicação, seleção, eleição, em rodízio
    $g->execute($ANO, $inep, ($i % 3 == 0 ? 1 : 0), ($i % 4 == 0 ? 1 : 0), ($i % 5 == 0 ? 1 : 0), $via == 0 ? 1 : 0, $via == 1 ? 1 : 0, $via == 2 ? 1 : 0);
  }
}

my $token = login($EMAIL);
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
my %out = (inep => $INEP, escola => 'Escola Municipal Ipê Amarelo', municipio => 'Vila Esperança', token => $token, papel => 'gestor');

# --- a base: o plano de gestão vigente, com uma meta medida e uma ação paga
# com o PDDE. O nome do responsável, o custo e o fornecedor ficam no plano e
# nunca vão ao Mural.
my $m     = $app->model('Gestor');
my $plano = $m->plano_criar($INEP, $gid, { tipo => 'gestao', titulo => 'Plano de gestão 2025', situacao => 'rascunho', alertas_ativos => 0 });
my $pid   = $plano->{id};
my $obj   = $m->objetivo_criar($INEP, $gid, $pid, { titulo => 'Ler com fluência até o 3º ano' });
my $meta  = $m->meta_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id}, descricao => 'Alunos do 2º ano leitores fluentes',
                                                unidade => '%', sentido => 'aumentar', linha_base => 40, alvo => 70 });
$m->medicao_criar($INEP, $gid, $pid, $meta->{id}, { data_ref => '2025-06-30', valor => 52 });
my $acao = $m->acao_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id}, meta_id => $meta->{id},
  descricao => 'Montar o cantinho de leitura no pátio', responsavel => 'Joana Lima', prazo => '2025-09-30',
  custo_previsto => 1200, fonte_recurso => 'pdde', custo_executado => 1150, executado_em => '2025-08-10',
  fornecedor_cnpj => '12345678000190', fornecedor_nome => 'Livraria Exemplo', documento_fiscal => 'NF 123' });
$m->plano_atualizar($INEP, $gid, $pid, { situacao => 'vigente' });
@out{qw(plano_id acao_id meta_id)} = ($pid, $acao->{id}, $meta->{id});

# --- a parceria: uma associação com CNPJ válido (e a área, da base das
# associações) e o contato do responsável, que nunca vai ao Mural.
sub parceria {
  $dbh->do(q{INSERT INTO clean.associacoes (cnpj, razao_social, natureza_juridica, cnae_principal, cnaes, areas, edicao, versao)
             VALUES (?, 'ASSOCIACAO AMIGOS DA LEITURA', '399-9', '9493600', '{9493600}', '{cultura,educacao}', '2025-01', ?)
             ON CONFLICT (cnpj) DO NOTHING}, {}, $CNPJ, $VERSAO);
  my ($ent) = $dbh->selectrow_array(q{INSERT INTO clean.relacoes_entidades (cod_inep, tipo, nome, identificador, responsavel_externo, email, telefone, endereco)
                                      VALUES (?, 'ONG', 'Associação Amigos da Leitura', ?, 'Carlos Pereira', 'carlos@amigosdaleitura.test', '(99) 99999-0000', 'Rua das Flores, 10')
                                      RETURNING id}, {}, $INEP, sprintf('%s.%s.%s/%s-%s', unpack 'A2A3A3A4A2', $CNPJ));
  my ($rel) = $dbh->selectrow_array(q{INSERT INTO clean.relacoes (cod_inep, entidade_id, assunto, finalidade, status, inicio, prazo, descricao)
                                      VALUES (?, ?, 'Contação de histórias no recreio', 'Leitura', 'em_andamento', '2025-03-01', '2025-12-15',
                                              'Falar com o Carlos às terças') RETURNING id}, {}, $INEP, $ent);
  $out{relacao_id} = $rel;
  return $rel;
}

# --- a pesquisa com as famílias: $n respostas (a 10ª vem pelo link, no demo).
sub pesquisa ($n) {
  my ($p, $tk) = $dbh->selectrow_array(q{INSERT INTO clean.gestor_pesquisas (cod_inep, gestor_id, titulo, status)
                                          VALUES (?, ?, 'O que a escola deve priorizar em 2026?', 'publicada') RETURNING id, token}, {}, $INEP, $gid);
  my $perg = sub ($ordem, $texto, $tipo, $ops) {
    $dbh->selectrow_array(q{INSERT INTO clean.gestor_pesquisas_perguntas (pesquisa_id, ordem, texto, tipo, opcoes)
                            VALUES (?, ?, ?, ?, ?::jsonb) RETURNING id}, {}, $p, $ordem, $texto, $tipo, $ops ? encode_json($ops) : undef);
  };
  my $q1 = $perg->(1, 'O horário de entrada está bom para a família?', 'unica',
    [ { id => 'a', label => 'Sim' }, { id => 'b', label => 'Não' }, { id => 'c', label => 'Tanto faz' } ]);
  my $q2 = $perg->(2, 'O que a escola deve melhorar primeiro?', 'multipla',
    [ { id => 'd', label => 'A biblioteca' }, { id => 'e', label => 'O pátio' }, { id => 'f', label => 'A merenda' }, { id => 'g', label => 'A comunicação com as famílias' } ]);
  my $q3 = $perg->(3, 'Sugestões', 'texto', undef);
  for my $i (0 .. $n - 1) {
    my ($rid) = $dbh->selectrow_array(q{INSERT INTO clean.gestor_pesquisas_respostas (pesquisa_id, identificador_dispositivo, respondida_em)
                                        VALUES (?, ?, now() - make_interval(days => ?)) RETURNING id}, {}, $p, "e2e-demo-$i", 1 + $i);
    my $o1 = $i < 7 ? 'a' : $i < 10 ? 'b' : 'c';
    my @o2 = ($i < 8 ? ('d') : (), $i % 3 == 0 ? ('e') : (), $i == 4 ? ('g') : ());
    $dbh->do(q{INSERT INTO clean.gestor_pesquisas_respostas_itens (resposta_id, pergunta_id, opcao_id) VALUES (?, ?, ?)}, {}, $rid, $q1, $o1);
    $dbh->do(q{INSERT INTO clean.gestor_pesquisas_respostas_itens (resposta_id, pergunta_id, opcao_id) VALUES (?, ?, ?)}, {}, $rid, $q2, $_) for @o2;
    $dbh->do(q{INSERT INTO clean.gestor_pesquisas_respostas_itens (resposta_id, pergunta_id, valor_texto) VALUES (?, ?, ?)},
      {}, $rid, $q3, 'Sou a mãe da Ana, do 2º ano: mais livros, por favor.');
  }
  @out{qw(pesquisa_id pesquisa_token)} = ($p, $tk);
  return $p;
}

# --- o PDDE de 2025: as duas parcelas pagas pelo FNDE.
sub repasses {
  my $rep = sub ($dest, $cust, $cap, $data) {
    $dbh->do(q{INSERT INTO clean.pdde_fnde_repasse (ano, codigo_inep, uf, destinacao, programa, pago_custeio, pago_capital, pago_total, data_pagamento)
               VALUES (?, ?, 'ZZ', ?, 'PDDE', ?, ?, ?, ?)}, {}, $ANO, $INEP, $dest, $cust, $cap, $cust + $cap, $data);
  };
  $rep->('PDDE / PDDE Basico - 1 Parcela', 1200, 800, '2025-05-22');
  $rep->('PDDE / PDDE Basico - 2 Parcela', 900, 600, '2025-09-26');
}

my $U = "/api/gestor/$INEP/mural";
sub publicar ($tipo, $id, $campos = undef) {
  api(PUT => "$U/$tipo/$id/campos", $token, $campos) if $campos;
  api(POST => "$U/$tipo/$id/publicar", $token);
}
my %ACAO = (responsavel_cargo => 'Coordenação pedagógica', resumo_publico => 'Um canto com livros e almofadas para ler no recreio.');

if ($demo eq 'mural-publicar-parceria') {
  parceria();
}
elsif ($demo eq 'relacoes-associacoes') {
  # #989: a escola com localização e quatro associações fictícias em volta
  # (o CNPJ com os dígitos certos, para a parceria ir ao Mural).
  my ($lon, $lat) = (-62.9, 5.1);
  $dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola, geometry) VALUES (?, 'Escola Municipal Ipê Amarelo', ST_SetSRID(ST_MakePoint(?, ?), 4674))},
           {}, $INEP, $lon, $lat);
  my $n = 0;
  for my $a (['ASSOCIACAO CULTURAL DE CAPOEIRA RAIZES DO QUILOMBO', 'Capoeira Raízes do Quilombo', '{cultura,esporte}', 0.004, 'Jardim Primavera'],
             ['ESPORTE CLUBE VILA ESPERANCA', undef, '{esporte}', 0.008, 'Centro'],
             ['INSTITUTO CONTADORES DE HISTORIAS', 'Contadores de Histórias', '{educacao,cultura}', 0.013, 'Vila Nova'],
             ['ASSOCIACAO DE MORADORES E CULTURA DO BAIRRO ALTO', undef, '{cultura}', 0.021, 'Bairro Alto']) {
    $dbh->do(q{INSERT INTO clean.associacoes (cnpj, razao_social, nome_fantasia, natureza_juridica, cnae_principal, cnaes, areas, data_inicio,
                                              bairro, sigla_uf, codigo_ibge, geom, localizacao, edicao, versao)
               VALUES (?, ?, ?, '3999', '9312300', '{9312300}', ?, '2012-05-10', ?, 'ZZ', ?, ST_SetSRID(ST_MakePoint(?, ?), 4674), 'endereco', '2025-01', ?)
               ON CONFLICT (cnpj) DO NOTHING},
             {}, cnpj_dv(sprintf '9890%04d0001', ++$n), $a->[0], $a->[1], $a->[2], $a->[4], $MUN, $lon, $lat + $a->[3], $VERSAO);
  }
}
elsif ($demo eq 'gestor-calendario') {
  # #1153 (rodada DN): o calendário junta os prazos que a escola já tem. Duas
  # ações do plano relativas a hoje (uma atrasada, uma no mês) e a reunião do
  # conselho agendada, gravada direto (sem participantes: nenhum aviso sai).
  my ($atras, $breve, $reuniao) = $dbh->selectrow_array(q{SELECT (current_date - 9)::text, (current_date + 12)::text,
    to_char((current_date + 5) + time '18:30', 'YYYY-MM-DD"T"HH24:MI:SS') || '-03:00'});
  $m->acao_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id}, meta_id => $meta->{id},
    descricao => 'Comprar os livros do cantinho de leitura', responsavel => 'Joana Lima', prazo => $atras, fonte_recurso => 'pdde' });
  $m->acao_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id},
    descricao => 'Formar os professores do 2º ano na roda de leitura', responsavel => 'Coordenação pedagógica', prazo => $breve });
  $dbh->do(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, duracao_min, onde_label, pauta_texto)
             VALUES (?, ?, 'Reunião do conselho escolar', ?::timestamptz, 90, 'Sala de leitura', 'A prestação de contas do PDDE e o cantinho de leitura.')},
           {}, $INEP, $gid, $reuniao);
}
elsif ($demo eq 'gestor-plano') {
  # #1155 (rodada DO): o plano da base, com uma ação atrasada e uma que vence
  # na semana (datas relativas ao dia da gravação).
  my ($atras, $semana) = $dbh->selectrow_array(q{SELECT (current_date - 9)::text, (current_date + 5)::text});
  $m->acao_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id}, meta_id => $meta->{id},
    descricao => 'Comprar os livros do cantinho de leitura', responsavel => 'Joana Lima', prazo => $atras, fonte_recurso => 'pdde' });
  $m->acao_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id},
    descricao => 'Ler com as famílias no sábado letivo', responsavel => 'Coordenação pedagógica', prazo => $semana });
}
elsif ($demo eq 'gestor-contatos') {
  # #1158 (rodada DP): a folha fictícia da escola, de onde a agenda importa os
  # profissionais (nome e cargo, sem contato).
  folha_vila_esperanca();
}
elsif ($demo eq 'pesquisa-resposta') {
  # #1163 (rodada DR): a pesquisa publicada, com 9 respostas; a família responde
  # pelo link público e a diretora vê a resposta somada.
  pesquisa(9);
}
elsif ($demo eq 'gestor-acesso') {
  # #1177 (rodada CG): uma escola fictícia sem gestor, que a diretora acha
  # pelo nome no cadastro (as vizinhas 60974002..09 e as contas delas saem
  # na limpeza).
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
             tp_situacao_funcionamento) VALUES (?, '60974008', 'Escola Municipal Sucupira', 3, ?, 'Vila Esperança', 'ZZ', 1)}, {}, $ANO, $MUN);
}
elsif ($demo eq 'gestor-envios') {
  # #1181 (rodada EV): a lista "Famílias do 5º ano" com 24 inscritos fictícios
  # (e-mails em exemplo.test) e o aviso da semana passada já concluído: 21
  # saíram, 2 falharam, 1 ficou de fora (saiu da lista antes). O vídeo compõe
  # um novo aviso até a prévia, sem disparar.
  $dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, 'Escola Municipal Ipê Amarelo')}, {}, $INEP);
  my $lista = $app->model('Canal')->criar_lista(cod_inep => $INEP, gestor_id => $gid, nome => 'Famílias do 5º ano',
                                                coleta => 'email')->{id};
  my @nomes = ('Ana Ribeiro', 'Bruno Costa', 'Carla Nunes', 'Diego Lima', 'Elisa Rocha', 'Fábio Alves', 'Gabriela Dias',
               'Hugo Martins', 'Isabel Freitas', 'João Pereira', 'Karina Souza', 'Lucas Mendes', 'Marta Gomes', 'Nelson Barros',
               'Olívia Teixeira', 'Paulo Moreira', 'Quésia Araújo', 'Rafael Pinto', 'Sônia Cardoso', 'Tiago Ramos',
               'Úrsula Campos', 'Vítor Farias', 'Wanda Lopes', 'Yara Duarte');
  my (@cont, $i);
  for my $n (@nomes) {
    my ($cid) = $dbh->selectrow_array(q{INSERT INTO clean.contatos (cod_inep, gestor_id, nome, email) VALUES (?, ?, ?, ?) RETURNING id},
      {}, $INEP, $gid, "$n (fictícia)", sprintf('familia%02d@exemplo.test', ++$i));
    $dbh->do(q{INSERT INTO clean.canal_lista_membros (lista_id, contato_id, origem, validado) VALUES (?, ?, 'qrcode', true)}, {}, $lista, $cid);
    push @cont, [$cid, sprintf('familia%02d@exemplo.test', $i)];
  }
  my ($eid) = $dbh->selectrow_array(q{INSERT INTO clean.canal_envios (cod_inep, gestor_id, alvo_tipo, alvo_id, alvo_nome, canal, operacao,
                                        assunto, corpo, status, destinatarios, enviados, falhas, ignorados, iniciado_em, concluido_em, created_at)
                                      VALUES (?, ?, 'lista', ?, 'Famílias do 5º ano', 'email', 'aviso', 'Reunião de pais na sexta, às 18h',
                                        'A reunião de pais do 5º ano é na sexta, às 18h, na sala de leitura.', 'concluido', 24, 21, 2, 1,
                                        now() - interval '7 days', now() - interval '7 days' + interval '4 minutes', now() - interval '7 days 2 hours')
                                      RETURNING id}, {}, $INEP, $gid, $lista);
  my $d = $dbh->prepare(q{INSERT INTO clean.canal_envio_destinatarios (envio_id, contato_id, lista_id, email, email_hash, status, erro, processado_em)
                          VALUES (?, ?, ?, ?, md5(?), ?, ?, now() - interval '7 days' + interval '2 minutes')});
  for my $k (0 .. $#cont) {
    my ($st, $erro) = $k == 4 || $k == 17 ? ('falhou', '550 caixa postal inexistente')
                    : $k == 9            ? ('ignorado_optout', undef)
                    :                      ('enviado', undef);
    $d->execute($eid, $cont[$k][0], $lista, $cont[$k][1], $cont[$k][1], $st, $erro);
  }
  # o e-mail da plataforma fictício (smtp.exemplo.test não existe; o vídeo
  # não dispara), para a página não abrir com "e-mail indisponível"
  $app->model('AppConfig')->config_put("canais.email.$_->[0]", $_->[1], 'e2e-demo')
    for [enabled => 'true'], [smtp_host => 'smtp.exemplo.test'], [from => 'nao-responda@exemplo.test'],
        [public_base_url => 'http://127.0.0.1:4173'];
  $out{lista} = 'Famílias do 5º ano';
}
elsif ($demo eq 'gestor-listas') {
  # #1175 (rodada LQ): o nome da escola, que o cartaz lê do perfil público.
  # A lista, o QR e a inscrição nascem no próprio vídeo.
  $dbh->do(q{INSERT INTO clean.escolas (codigo_inep, escola) VALUES (?, 'Escola Municipal Ipê Amarelo')}, {}, $INEP);
  # as inscrições por QR ligadas, com o endereço do vite preview do demo
  $app->model('AppConfig')->config_put("canais.inscricao.$_->[0]", $_->[1], 'e2e-demo')
    for [enabled => 'true'], [public_base_url => 'http://127.0.0.1:4173'];
}
elsif ($demo eq 'gestor-pesquisas') {
  # #1171 (rodada PQ): a pesquisa publicada com 9 respostas, de 9 dias até
  # ontem; a diretora lê quantos e de quando, e encerra.
  pesquisa(9);
}
elsif ($demo eq 'gestor-reunioes') {
  # #1153 (rodada DN): a reunião do conselho de ontem, ainda agendada, e a
  # próxima. Gravadas direto, sem participantes: nenhum aviso sai.
  my ($ontem, $prox) = $dbh->selectrow_array(q{SELECT
    to_char((current_date - 1) + time '18:30', 'YYYY-MM-DD"T"HH24:MI:SS') || '-03:00',
    to_char((current_date + 20) + time '19:00', 'YYYY-MM-DD"T"HH24:MI:SS') || '-03:00'});
  my $r = $dbh->prepare(q{INSERT INTO clean.reunioes (cod_inep, gestor_id, titulo, quando, duracao_min, onde_label, pauta_texto)
                          VALUES (?, ?, ?, ?::timestamptz, ?, ?, ?) RETURNING id});
  $r->execute($INEP, $gid, 'Reunião do conselho escolar', $ontem, 90, 'Sala de leitura',
    "1. A prestação de contas do PDDE.\n2. O cantinho de leitura: onde montar e quem cuida.");
  ($out{reuniao_id}) = $r->fetchrow_array;
  $r->execute($INEP, $gid, 'Reunião de pais do 2º ano', $prox, 60, 'Pátio', 'A leitura em casa.');
  $r->finish;
}
elsif ($demo eq 'gestor-manutencao' || $demo eq 'gestor-inventario' || $demo eq 'gestor-assessor') {
  # #1153 (rodada DN): o Censo fictício da escola, com tudo o que a lista
  # confere, menos o banheiro acessível, as rampas e a quadra. O inventário
  # (#1155, rodada DO) importa os recursos desse Censo.
  my @tem = qw(in_agua_potavel in_energia_rede_publica in_esgoto_rede_publica in_lixo_servico_coleta in_banheiro in_cozinha
               in_acessibilidade_corrimao in_acessibilidade_sinal_visual in_biblioteca_sala_leitura in_patio_coberto in_area_verde);
  my @falta = qw(in_banheiro_pne in_acessibilidade_rampas in_quadra_esportes in_quadra_esportes_coberta in_quadra_esportes_descoberta
                 in_energia_inexistente in_esgoto_inexistente);
  $dbh->do('UPDATE clean.censo_escolas SET ' . join(', ', (map {"$_ = 1"} @tem), (map {"$_ = 0"} @falta))
         . ' WHERE co_entidade = ? AND nu_ano_censo = ?', {}, $INEP, $ANO);
  # o assessor (#1169, rodada DS) cruza as necessidades essenciais sem fonte com o
  # PDDE recebido no ano
  repasses() if $demo eq 'gestor-assessor';
}
elsif ($demo eq 'gestao-censo') {
  censo_gestao();
}
elsif ($demo eq 'formacao-gestao') {
  # #993: a trilha de formação. O Censo da gestão (o cartão leva à trilha),
  # três ofertas fictícias (duas nacionais e uma da UF, conferida há mais de
  # 6 meses) e a conta da secretaria, que confirma a conta da escola e
  # cadastra a formação da rede no vídeo.
  censo_gestao();
  my $f = $dbh->prepare(q{INSERT INTO clean.formacoes_gestao (nome, ofertante, url, carga_horaria, modalidade, gratuito, sg_uf, fonte, conferido_em)
    VALUES (?, ?, ?, ?, ?, ?, ?, 'Página do curso (exemplo fictício)', ?)});
  $f->execute('Curso de gestão escolar (exemplo)', 'Ofertante nacional fictício', "$URL_FORMACAO/nacional", 80, 'online', 1, undef, '2026-12-01');
  $f->execute('Especialização em gestão escolar (exemplo)', 'Universidade fictícia', "$URL_FORMACAO/especializacao", 360, 'hibrida', 1, undef, '2026-11-20');
  $f->execute('Gestão democrática na UF (exemplo)', 'Escola de governo fictícia', "$URL_FORMACAO/uf", 40, 'presencial', 0, 'ZZ', '2025-03-10');
  my $pm = $app->model('Pesquisa');
  my $c  = $pm->rede_conta_criar(undef, { nome => 'Secretaria de Vila Esperança', email => $REDE, cargo => 'Técnica da secretaria' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, $DEP, $MUN);
  my $rede = login($REDE);
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  api(PUT => "/api/rede/contas-escolas/$gid", $rede, { situacao => 'confirmada' });
  $out{token_rede} = $rede;
}
elsif ($demo eq 'mural-publicar-consulta') {
  pesquisa(9);
}
elsif ($demo eq 'mural-publicar-pdde') {
  repasses();
}
elsif ($demo eq 'escola-fora-de-funcionamento') {
  # #1081 (BU-01): uma escola fictícia que funcionou em 2023 e está paralisada
  # no Censo de 2025, com o IDEB de 2023.
  my $e = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
                          VALUES (?, ?, 'Escola Municipal Sabiá-Laranjeira', ?, ?, 'Vila Esperança', 'ZZ', ?)});
  $e->execute($_->[0], $INEP_PARALISADA, $DEP, $MUN, $_->[1]) for [2023, 1], [$ANO, 2];
  $dbh->do(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, rede, ano, etapa, ideb_observado)
             VALUES (?, 'ZZ', ?, 'Municipal', 2023, 'fundamental_i', 5.1)}, {}, $INEP_PARALISADA, $MUN);
}
elsif ($demo eq 'ranking-rede-estadual') {
  # #1085 (ET-01): a rede estadual de cada município no ranking. Escolas
  # estaduais com o IDEB do ensino médio de 2021 e 2023; Campo Alegre tem
  # também 3 municipais com a etapa (a única rede municipal da lista), e
  # Porto Novo só 2 estaduais (fica de fora pelo mínimo).
  my %mun = map { $_->[0] => $_->[1] } @RANK_MUN;
  my @esc = (
    # mun,     dep, 2023, 2021
    [9997411, 2, 4.8, 4.5], [9997411, 2, 5.0, 4.7], [9997411, 2, 5.2, 5.0], [9997411, 2, 4.6, 4.4],
    [9997412, 2, 3.9, 3.9], [9997412, 2, 4.1, 4.2], [9997412, 2, 4.3, 4.1],
    [9997413, 2, 5.5, 5.0], [9997413, 2, 5.7, 5.1], [9997413, 2, 5.3, 5.0], [9997413, 2, 5.9, 5.4], [9997413, 2, 5.6, 5.2],
    [9997414, 2, 4.4, 4.3], [9997414, 2, 4.6, 4.4], [9997414, 2, 4.2, 4.2],
    [9997414, 3, 4.0, 3.8], [9997414, 3, 3.8, 3.7], [9997414, 3, 4.1, 3.9],
    [9997415, 2, 4.9, 4.6], [9997415, 2, 5.1, 4.8],
  );
  my $c = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
                          VALUES (?, ?, ?, ?, ?, ?, 'ZZ', 1)});
  my $i = $dbh->prepare(q{INSERT INTO clean.ideb_notas_escolas (id_escola, sg_uf, co_municipio, no_municipio, no_escola, rede, ano, etapa, ideb_observado)
                          VALUES (?, 'ZZ', ?, ?, ?, ?, ?, 'ensino_medio', ?)});
  for my $k (0 .. $#esc) {
    my ($m, $dep, $v23, $v21) = @{ $esc[$k] };
    my $inep = $RANK_INEPS[$k];
    my $nome = ($dep == 2 ? 'Escola Estadual ' : 'Escola Municipal ') . "Demonstração $k";
    my $rede = $dep == 2 ? 'Estadual' : 'Municipal';
    $c->execute($ANO, $inep, $nome, $dep, $m, $mun{$m});
    $i->execute($inep, $m, $mun{$m}, $nome, $rede, 2023, $v23);
    $i->execute($inep, $m, $mun{$m}, $nome, $rede, 2021, $v21);
  }
  $dbh->do(q{INSERT INTO clean.populacao_municipal (nome_municipio, populacao_estimada, codigo_ibge) VALUES (?, ?, ?)}, {},
    $_->[1], $_->[2], "$_->[0]") for @RANK_MUN;
}
elsif ($demo eq 'mercado-escola-sem-coordenada') {
  # #1088 (MV-02): Colégio Horizonte (fictício) sem coordenada no Censo, em
  # Serra do Sol (fictícia, UF "ZZ"), com uma unidade irmã (mesmo CNPJ),
  # duas privadas concorrentes e uma municipal no entorno. Um quadrado de
  # 0,1° com uma grade de 4 × 4 setores, longe de qualquer dado real.
  my ($x0, $y0, $p) = (-62.95, 5.05, 0.025);
  $dbh->do(q{INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf, geometry)
             VALUES (?, 'Serra do Sol', 'ZZ', ST_Multi(ST_MakeEnvelope(?, ?, ?, ?, 4674)))}, {}, "$MV_MUN", $x0, $y0, $x0 + 4 * $p, $y0 + 4 * $p);
  my $ms = $dbh->prepare(q{INSERT INTO clean.malha_setor_censitario (codigo_setor, codigo_ibge, geometry) VALUES (?, ?, ST_SetSRID(ST_MakeEnvelope(?, ?, ?, ?), 4674))});
  my $cs = $dbh->prepare(q{INSERT INTO clean.censo2022_setor (codigo_setor, codigo_ibge, pop_total, idade_0_4, idade_5_9, idade_10_14, idade_15_19,
                           rend_media, rend_mediana, rend_resp_count) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)});
  for my $i (0 .. 3) { for my $j (0 .. 3) {
    my $cod = sprintf '%s%02d', $MV_SETOR, $i * 4 + $j;
    my $f = 1 + (($i + $j) % 3);   # densidades diferentes, para a camada ter classes
    $ms->execute($cod, "$MV_MUN", $x0 + $i * $p, $y0 + $j * $p, $x0 + ($i + 1) * $p, $y0 + ($j + 1) * $p);
    $cs->execute($cod, "$MV_MUN", 1500 * $f, 90 * $f, 100 * $f, 105 * $f, 110 * $f, 2200 + 600 * $f, 1800 + 500 * $f, 400 * $f);
  } }
  my $cnpj = cnpj_dv('512345670001');
  my $e = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
    tp_situacao_funcionamento, tp_categoria_escola_privada, nu_cnpj_mantenedora, no_bairro, geometry)
    VALUES (?, ?, ?, ?, ?, 'Serra do Sol', 'ZZ', 1, ?, ?, ?, CASE WHEN ?::float IS NULL THEN NULL ELSE ST_SetSRID(ST_MakePoint(?, ?), 4674) END)});
  my $mt = $dbh->prepare(q{INSERT INTO clean.censo_matriculas (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre, qt_mat_inf_pre, qt_mat_fund_ai, qt_mat_fund_af)
                           VALUES (?, ?, ?, ?, ?, ?, ?)});
  my ($cx, $cy) = ($x0 + 2 * $p, $y0 + 2 * $p);   # o centro, onde o Colégio Horizonte fica
  my @esc = (
    # inep,          nome,                          dep, cat,  cnpj,  bairro,   lon,            lat,           cre, pre, ai,  af
    [$MV_INEPS[0], 'Colégio Horizonte',             4,   1,    $cnpj, 'Centro', undef,          undef,          40, 60, 180, 120],
    [$MV_INEPS[1], 'Colégio Horizonte Unidade Sul', 4,   1,    $cnpj, 'Sul',    $cx - 0.004,    $cy - 0.006,    30, 40, 120,   0],
    [$MV_INEPS[2], 'Escola Particular Aurora',      4,   1,    undef, 'Centro', $cx + 0.003,    $cy + 0.002,    50, 70, 150,  90],
    [$MV_INEPS[3], 'Instituto Educacional Ipê',     4,   2,    undef, 'Norte',  $cx + 0.006,    $cy + 0.007,     0, 30, 200, 160],
    [$MV_INEPS[4], 'Escola Municipal Rio Claro',    3,   undef, undef, 'Centro', $cx - 0.002,   $cy + 0.004,    80, 120, 260, 0],
  );
  for my $x (@esc) {
    my ($inep, $nome, $dep, $cat, $c, $bairro, $lon, $lat, @mat) = @$x;
    $e->execute($ANO, $inep, $nome, $dep, $MV_MUN, $cat, $c, $bairro, $lon, $lon, $lat);
    my $tot = 0; $tot += $_ for @mat;
    $mt->execute($ANO, $inep, $tot, @mat);
  }
}
elsif ($demo eq 'escola-pdde-ano-aberto') {
  # #1077 (GP-01): o PDDE da escola em 2024, 2025 e no ano corrente, este só
  # com a 1ª parcela (a 2ª ainda não chegou à base, carregada hoje até o mês
  # anterior). UEx e CNPJ fictícios.
  my @t = localtime; my ($ano, $mes) = ($t[5] + 1900, $t[4] + 1);
  my $ate = $mes > 1 ? $mes - 1 : 1;
  my $cnpj = '60740100000201';
  my $pem = $dbh->prepare(q{INSERT INTO analytics.pdde_escola_mes (codigo_inep, ano_mes, cnpj_uex, valor, origem, confianca, versao, codigo_ibge)
                            VALUES (?, ?, ?, ?, 'gestor', 'confirmada', 'uex-escola-v1', ?)});
  my $pu = $dbh->prepare(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
                           VALUES (?, 'APM DA ESCOLA MUNICIPAL IPÊ AMARELO (FICTÍCIA)', ?, 'ZZ', '0515', ?, ?, 'cnpj')});
  my $primeira = $ate >= 5 ? 5 : $ate;
  for my $r ([2024, 5, 2000], [2024, 9, 1500], [2025, 5, 2100], [2025, 9, 1600], [$ano, $primeira, 2200]) {
    my ($a, $m, $v) = @$r;
    my $am = sprintf('%04d%02d', $a, $m);
    $pem->execute($INEP, $am, $cnpj, $v, "$MUN");
    $pu->execute($cnpj, "$MUN", $am, $v);
  }
  # a base do ano corrente vai até o mês anterior (outra UEx do município)
  $pu->execute('60740100000202', "$MUN", sprintf('%04d%02d', $ano, $ate), 300) if $ate != $primeira;
  $dbh->do(q{INSERT INTO clean.import_metadata AS im (table_name, source_file, retrieved_at, ultimo_status)
             VALUES ('clean.pdde_uex', 'demo', NOW(), 'ok')
             ON CONFLICT (table_name) DO UPDATE SET retrieved_at = NOW(), ultimo_status = 'ok'});
}
elsif ($demo eq 'mural-contestar-parceria') {
  publicar(parceria => parceria(), { base_legal => 'Termo de colaboração (Lei 13.019/2014)' });
}
elsif ($demo eq 'mural-pagina-publica') {
  repasses();
  publicar(acao => $acao->{id}, \%ACAO);
  publicar(meta => $meta->{id});
  publicar(parceria => parceria(), { base_legal => 'Termo de colaboração (Lei 13.019/2014)' });
  publicar(consulta => pesquisa(12));
  publicar(pdde => $ANO, { nota => 'A 2ª parcela chegou em setembro; o saldo vai para a reforma do pátio.' });
}
elsif ($demo eq 'mural-identidade') {
  publicar(acao => $acao->{id}, \%ACAO);
}
elsif ($demo eq 'mural-galeria') {
  publicar(acao => $acao->{id}, \%ACAO);
}
elsif ($demo eq 'rede-documento-conselho') {
  # #1060 (SV-02): o documento do conselho com o dinheiro de dois anos (2024
  # e 2025, fechados), para o ano de referência escolher; o ano corrente só
  # com os repasses, até o mês anterior (#1067).
  # Tudo fictício, no município 9997401 (UF "ZZ").
  publicar(acao => $acao->{id}, \%ACAO);
  my $pm = $app->model('Pesquisa');
  my $c  = $pm->rede_conta_criar(undef, { nome => 'Secretaria de Vila Esperança', email => $REDE, cargo => 'Técnica da secretaria' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, $DEP, $MUN);
  @out{qw(token papel)} = (login($REDE), 'rede');
  $dbh->do(q{INSERT INTO clean.malha_municipio (codigo_ibge, nome_municipio, sigla_uf) VALUES (?, 'Vila Esperança', 'ZZ')}, {}, "$MUN");
  folha_vila_esperanca();   # #1141: a equipe na folha no documento
  my $tr = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                           VALUES (?, 'Vila Esperança', ?, ?, ?, ?, '2026-12-01')});
  for my $r ([2024, 'FUNDEB', 1_480_000], [2024, 'PNAE', 212_000], [2024, 'PNATE', 64_000],
             [2025, 'FUNDEB', 1_615_000], [2025, 'PNAE', 228_000], [2025, 'PNATE', 71_000]) {
    my ($a, $p, $v) = @$r;
    $tr->execute("$MUN", $p, $v, "$a-12-01", "$a-12-31");   # dezembro: o ano completo (#1067)
  }
  # #1067: o ano corrente com repasse até o mês anterior, carregado hoje: o
  # documento diz "os repasses de <ano> (até <mês>)"
  {
    my @t = localtime; my ($ano, $mes) = ($t[5] + 1900, $t[4] + 1);
    my $ate = $mes > 1 ? $mes - 1 : 1;
    my $tc = $dbh->prepare(q{INSERT INTO clean.transferencia_educ (codigo_ibge, nome_municipio, programa, valor_transferido, data_inicio, data_fim, dt_snapshot)
                             VALUES (?, 'Vila Esperança', ?, ?, ?, (?::date + interval '1 month - 1 day')::date, CURRENT_DATE)});
    for my $r (['FUNDEB', 1_390_000], ['PNAE', 196_000]) {
      my $d = sprintf('%04d-%02d-01', $ano, $ate);
      $tc->execute("$MUN", @$r, $d, $d);
    }
    # #1075: o PDDE das UEx (CNPJs fictícios), em 2025 e no ano corrente: a
    # página pública marca o ano aberto com o mês dos repasses
    my $pu = $dbh->prepare(q{INSERT INTO clean.pdde_uex (cnpj_uex, nome_uex, codigo_ibge, uf, acao, ano_mes, valor, origem_municipio)
                             VALUES (?, ?, ?, 'ZZ', '0515', ?, ?, 'cnpj')});
    $pu->execute('60740100000101', 'APM DA ESCOLA MUNICIPAL (FICTÍCIA)', "$MUN", '202504', 18_000);
    $pu->execute('60740100000102', 'CAIXA ESCOLAR DA ESCOLA ESTADUAL (FICTÍCIA)', "$MUN", '202504', 12_000);
    $pu->execute('60740100000101', 'APM DA ESCOLA MUNICIPAL (FICTÍCIA)', "$MUN", sprintf('%04d%02d', $ano, $ate), 16_500);
  }
  my $ex = $dbh->prepare(q{INSERT INTO clean.siconfi_execucao_educacao (ente, esfera, exercicio, bimestre, subfuncao, nome, dotacao_inicial,
                             dotacao_atualizada, empenhado, liquidado, pago, rp_nao_processados, simplificado, dt_snapshot)
                           VALUES (?, 'M', ?, 6, ?, ?, ?, ?, ?, ?, ?, 0, false, '2026-12-01')});
  for my $r ([2024, 0, 'Educação', 9_000_000, 8_600_000, 8_300_000, 8_100_000], [2024, 361, 'Ensino Fundamental', 6_000_000, 5_900_000, 5_800_000, 5_700_000],
             [2024, 365, 'Educação Infantil', 3_000_000, 2_700_000, 2_500_000, 2_400_000],
             [2025, 0, 'Educação', 9_600_000, 9_100_000, 8_700_000, 8_400_000], [2025, 361, 'Ensino Fundamental', 6_400_000, 6_200_000, 6_000_000, 5_900_000],
             [2025, 365, 'Educação Infantil', 3_200_000, 2_900_000, 2_700_000, 2_500_000]) {
    my ($a, $sf, $nome, $dot, $emp, $liq, $pago) = @$r;
    $ex->execute("$MUN", $a, $sf, $nome, $dot, $dot, $emp, $liq, $pago);
  }
  # o PDDE no FNDE: em 2024 a escola com pendência; em 2025, em dia
  $dbh->do(q{INSERT INTO clean.pdde_fnde_prestacao (ano, programa, codigo_inep, nome_escola, uf, municipio, situacao_uex, suspensao_uex, carregado_em)
             VALUES (?, 'PDDE', ?, 'Escola Municipal Ipê Amarelo', 'ZZ', 'Vila Esperança', ?, false, now())}, {}, @$_)
    for [2024, $INEP, 'Inadimplente'], [2025, $INEP, 'Adimplente'];
}
elsif ($demo eq 'mural-rede') {
  publicar(acao => $acao->{id}, \%ACAO);
  publicar(meta => $meta->{id});
  my $pm = $app->model('Pesquisa');
  my $c  = $pm->rede_conta_criar(undef, { nome => 'Secretaria de Vila Esperança', email => $REDE, cargo => 'Técnica da secretaria' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, $DEP, $MUN);
  @out{qw(token papel token_gestor)} = (login($REDE), 'rede', $token);
  # #1031: a rede confirma a conta da escola e faz dois pedidos: um atrasado,
  # sem resposta, e um respondido (a auditoria mede as duas telas com conteúdo)
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  $pm->rede_conta_escola_decidir($c->{conta}{id}, $gid, 'confirmada');
  for my $p (['Ata da última reunião do conselho escolar', 'A prestação de contas ao conselho do Fundeb pede a ata de cada escola.', 'documento', -3, 0],
             ['Confirmar o número de turmas de 2027', 'Para conferir o Censo antes do Educacenso.', 'confirmacao', 10, 1]) {
    my ($pid) = $dbh->selectrow_array(<<~'SQL', {}, $DEP, $MUN, @$p[0 .. 3], $c->{conta}{id});
      INSERT INTO clean.rede_pedidos (tp_dependencia, co_municipio, titulo, motivo, espera, prazo, prazo_original, criado_por)
      VALUES ($1, $2, $3, $4, $5, current_date + $6::int, current_date + $6::int, $7) RETURNING id
      SQL
    $dbh->do(q{INSERT INTO clean.rede_pedidos_escolas (pedido_id, cod_inep, resposta, respondido_em, respondido_por)
               VALUES (?, ?, ?, CASE WHEN ? THEN now() END, ?)}, {}, $pid, $INEP,
             ($p->[4] ? ('São 14 turmas, como no ano passado.', 1, $gid) : (undef, 0, undef)));
  }
  # #985 (PE-03): as fotos da escola para a fila da rede. Só as linhas (o
  # quadro não abre o arquivo no vídeo): a fachada no ar, a horta fora do ar
  # por um pedido e a quadra já revisada, no ar, com um pedido novo.
  my $img = sub ($papel, $ordem, $alt, %o) {
    my ($id) = $dbh->selectrow_array(<<~'SQL', {}, $INEP, $papel, "demo/$INEP-$ordem.jpg", "demo$ordem", $alt, $ordem, $o{retirada});
      INSERT INTO clean.mural_imagens (cod_inep, papel, caminho, mime, largura, altura, tamanho, sha1, texto_alt, declaracao, ordem,
                                       retirada_em, retirada_por, revisada_em, revisada_pela)
      VALUES ($1, $2, $3, 'image/jpeg', 1200, 800, 90000, $4, $5, 'demonstração', $6,
              CASE WHEN $7::text IS NULL THEN NULL ELSE now() END, $7::text, NULL, NULL)
      RETURNING id
      SQL
    $dbh->do(q{UPDATE clean.mural_imagens SET revisada_em = now() - interval '2 days', revisada_pela = 'escola' WHERE id = ?}, {}, $id)
      if $o{revisada};
    $dbh->do(q{INSERT INTO clean.mural_imagem_pedidos (imagem_id, motivo, origem_hash, criado_em) VALUES (?, ?, 'demo', now() - ?::interval)},
             {}, $id, $o{pedido}, $o{ha}) if $o{pedido};
    return $id;
  };
  $img->(capa => 0, 'Fachada amarela da escola, com o telhado vermelho e os ipês.');
  $img->(galeria => 1, 'Os canteiros da horta da escola, com as placas dos legumes.',
         retirada => 'pedido', pedido => 'Na foto aparece o rosto de uma criança atrás do canteiro.', ha => '5 hours');
  $img->(galeria => 2, 'A quadra coberta da escola, pintada de novo.',
         revisada => 1, pedido => 'Pedi de novo para tirar a foto da quadra.', ha => '1 hour');
}

# A conta da secretaria de Vila Esperança, com o vínculo da rede municipal.
sub rede_conta {
  my $pm = $app->model('Pesquisa');
  my $c  = $pm->rede_conta_criar(undef, { nome => 'Secretaria de Vila Esperança', email => $REDE, cargo => 'Técnica da secretaria' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, $DEP, $MUN);
  @out{qw(token papel token_gestor)} = (login($REDE), 'rede', $token);
  return $c->{conta}{id};
}

if ($demo eq 'rede-roteiro') {
  # #1131 (TG-01): a técnica da secretaria abre o roteiro do painel da rede.
  rede_conta();
}

if ($demo eq 'rede-convite-escolas') {
  # #1042, #1048, #1054: três escolas a convidar e uma com o convite vencido.
  # O e-mail da plataforma é fictício (smtp.exemplo.test não existe) e o
  # backend do demo não tem worker: nenhum e-mail sai.
  my $rede = rede_conta();
  my $ce = $dbh->prepare(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
                             tp_situacao_funcionamento, qt_salas_utilizadas) VALUES (?, ?, ?, ?, ?, 'Vila Esperança', 'ZZ', 1, 6)});
  $ce->execute($ANO, @$_, $DEP, $MUN) for ['60974002', 'Escola Municipal Jatobá'], ['60974003', 'Escola Municipal Aroeira'],
                                           ['60974004', 'Escola Municipal Buriti'];
  my $cfgm = $app->model('AppConfig');
  $cfgm->config_put("canais.email.$_->[0]", $_->[1], 'e2e-demo')
    for [enabled => 'true'], [smtp_host => 'smtp.exemplo.test'], [from => 'nao-responda@exemplo.test'],
        [public_base_url => 'http://127.0.0.1:4173'];
  my $pm = $app->model('Pesquisa');
  my $cv = $pm->rede_escola_convidar($rede, '60974004', { nome => 'Rosa Buriti', email => 'diretora.buriti@exemplo.test', cargo => 'Diretora' });
  $dbh->do(q{UPDATE clean.rede_convites SET expira_em = now() - interval '2 days', email_enviado_em = now() - interval '9 days'
              WHERE gestor_id = ?}, {}, $cv->{conta}{id});
}

if ($demo eq 'rede-pedidos') {
  # #1031, #1029: a rede confirma a conta da escola e já tem um pedido
  # atrasado; o pedido novo nasce no vídeo e a diretora responde.
  my $rede = rede_conta();
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  $app->model('Pesquisa')->rede_conta_escola_decidir($rede, $gid, 'confirmada');
  my ($pid) = $dbh->selectrow_array(<<~'SQL', {}, $DEP, $MUN, $rede);
    INSERT INTO clean.rede_pedidos (tp_dependencia, co_municipio, titulo, motivo, espera, prazo, prazo_original, criado_por)
    VALUES ($1, $2, 'Ata da última reunião do conselho escolar', 'A prestação de contas ao conselho do Fundeb pede a ata de cada escola.',
            'documento', current_date - 3, current_date - 3, $3) RETURNING id
    SQL
  $dbh->do('INSERT INTO clean.rede_pedidos_escolas (pedido_id, cod_inep) VALUES (?, ?)', {}, $pid, $INEP);
}

if ($demo eq 'rede-relatorios') {
  # #1092 (RT-03): a conta da rede gera a EDA do município. O relatório sai do
  # serviço R do Docker local, que lê a base dele: a conta é ligada a dois
  # municípios reais (dados públicos) que também estão no banco de fixtures,
  # para o recorte padrão ter nome. A redação é do Ollama local (nenhum LLM
  # externo); o run.sh sobe o worker da fila analytics para os demos @analytics.
  my $pm = $app->model('Pesquisa');
  my $c  = $pm->rede_conta_criar(undef, { nome => 'Secretaria (demonstração)', email => $REDE, cargo => 'Técnica da secretaria' });
  $pm->rede_convite_aceitar($c->{convite}{token}, $SENHA);
  $pm->rede_vinculo_conceder(undef, $c->{conta}{id}, 3, $_) for 3553807, 3555406;   # Taquarituba e Ubatuba (SP)
  my $cfg = $app->model('AppConfig');
  $cfg->config_put("integrations.assistant_censo.$_->[0]", $_->[1], 'e2e-demo')
    for [provider => 'ollama'], [model => $ENV{DEMO_OLLAMA_MODEL} // 'qwen3.5:9b'],
        [url => $ENV{DEMO_OLLAMA_URL} // 'http://host.docker.internal:11434'];
  @out{qw(token papel)} = (login($REDE), 'rede');
}

if ($demo eq 'assistente-censo') {
  # #1095: a diretora pergunta ao Assistente do Censo pela escola dela. O
  # Assistente responde do serviço R do Docker local (dados públicos reais) e
  # redige com o Ollama local (nenhum LLM externo); o run.sh sobe o worker da
  # fila analytics para os demos @analytics.
  my $r = $ua->post('/api/gestor/pesquisas/perfil' => json => { cod_inep => $INEP_ASSIST, nome => 'Diretora (demonstração)', email => $ASSIST, senha => $SENHA })->result;
  die 'perfil assistente: ' . $r->code . ' ' . $r->body . "\n" unless $r->is_success;
  my $cfg = $app->model('AppConfig');
  $cfg->config_put("integrations.assistant_censo.$_->[0]", $_->[1], 'e2e-demo')
    for [provider => 'ollama'], [model => $ENV{DEMO_OLLAMA_MODEL} // 'qwen3.5:9b'],
        [url => $ENV{DEMO_OLLAMA_URL} // 'http://host.docker.internal:11434'];
  @out{qw(token papel)} = (login($ASSIST), 'gestor');
}

if ($demo eq 'historico-continuar') {
  # #1128/#1129 (rodada HC): duas conversas salvas da Diretora Helena com o
  # Assistente (texto fictício, sem chamar o modelo). A da reunião tem
  # "Matrículas" e "transição" com acento; a busca sem acento acha.
  for my $c (
    [ 'Reunião de pais, março', [ [ user => 'Quantas matrículas de transição para o 6º ano a escola teve?' ],
                                  [ assistant => 'Foram 41 Matrículas no 5º ano, a turma da transição para o 6º ano.' ] ] ],
    [ 'Merenda', [ [ user => 'A escola tem cozinha?' ], [ assistant => 'Sim, a escola declara cozinha no Censo.' ] ] ],
  ) {
    my $r = $ua->post('/api/chat/conversas' => { Authorization => "Bearer $token" } => json => {
      titulo => $c->[0], messages => [ map { { role => $_->[0], content => $_->[1], meta => {} } } @{ $c->[1] } ],
    })->result;
    die 'conversa: ' . $r->code . ' ' . $r->body . "\n" unless $r->is_success;
  }
}

if ($demo eq 'historico-busca-dia') {
  # #1147 (rodada HD): 22 conversas salvas da Diretora Helena sobre matrícula
  # (texto fictício, sem chamar o modelo); duas no dia 10 deste mês, ao meio-dia
  # de Brasília, para o dia e a busca valerem juntos; as outras, hoje.
  my @ids;
  for my $n (1 .. 22) {
    my $r = $ua->post('/api/chat/conversas' => { Authorization => "Bearer $token" } => json => {
      titulo => "Matrícula, consulta $n", messages => [
        { role => 'user', content => "Como ficou a matrícula da turma $n?", meta => {} },
        { role => 'assistant', content => "A turma $n tem matrículas declaradas no Censo.", meta => {} } ],
    })->result;
    die 'conversa: ' . $r->code . ' ' . $r->body . "\n" unless $r->is_success;
    push @ids, $r->json->{id};
  }
  $dbh->do(q{UPDATE clean.chat_conversas SET created_at = (date_trunc('month', now() AT TIME ZONE 'America/Sao_Paulo') + interval '9 days 12 hours')
             AT TIME ZONE 'America/Sao_Paulo' WHERE id = ANY(?)}, {}, [ @ids[0, 1] ]);
}

if ($demo eq 'rede-acumulo') {
  # #1117 (BP-02): a folha fictícia de dezembro de 2025 de Vila Esperança. A
  # mesma pessoa aparece em duas linhas (uma por fonte), como no SIOPE: conta
  # uma vez. Duas pessoas passam de 60 h; duas estão também na folha de
  # Lagoa Serena (fictícia). Os nomes são inventados.
  rede_conta();
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento)
             VALUES (?, ?, 'Escola Municipal Lagoa Serena', 3, ?, 'Lagoa Serena', 'ZZ', 1)}, {}, $ANO, $ACU_INEP, $ACU_MUN);
  my ($c1, $c2) = (substr($MUN, 0, 6), substr($ACU_MUN, 0, 6));
  my $f = $dbh->prepare(q{INSERT INTO clean.remuneracao_municipal
    (ano, mes, cod_municipio, cod_inep, cpf, nome_profissional, categoria, tipo, carga_horaria, situacao, salario_total)
    VALUES (2025, 'Dezembro', ?, ?, ?, ?, ?, 'Profissionais do magistério', ?, ?, 3000)});
  my $doc = 'Docente habilitado em curso de pedagogia';
  my @linhas = (
    [ $c1, $INEP, 'xxx.971.001-xx', 'ANA FICTÍCIA DOS SANTOS', $doc, 40, 'Efetivo' ],
    [ $c1, $INEP, 'xxx.971.001-xx', 'ANA FICTÍCIA DOS SANTOS', $doc, 40, 'Efetivo' ],   # a linha da outra fonte
    [ $c1, $INEP, 'xxx.972.002-xx', 'BRUNO EXEMPLO PEREIRA', $doc, 40, 'Efetivo' ],
    [ $c1, '60974002', 'xxx.972.002-xx', 'BRUNO EXEMPLO PEREIRA', $doc, 30, 'Temporário' ],
    [ $c1, 99999999, 'xxx.973.003-xx', 'CARLA MODELO SOUZA', 'Auxiliar/Assistente Educacional', 40, 'Efetivo' ],
    [ $c1, $INEP, 'xxx.973.003-xx', 'CARLA MODELO SOUZA', $doc, 30, 'Temporário' ],
    [ $c2, $ACU_INEP, 'xxx.973.003-xx', 'CARLA MODELO SOUZA', $doc, 20, 'Temporário' ],
    [ $c1, $INEP, 'xxx.974.004-xx', 'DANIEL TESTE OLIVEIRA', $doc, 20, 'Efetivo' ],
    [ $c2, $ACU_INEP, 'xxx.974.004-xx', 'DANIEL TESTE OLIVEIRA', $doc, 20, 'Efetivo' ],
    map { [ $c1, $INEP, sprintf('xxx.975.%03d-xx', $_), "PROFISSIONAL FICTÍCIO $_", $doc, 40, 'Efetivo' ] } 1 .. 16,
  );
  $f->execute(@$_) for @linhas;
  $dbh->do('SELECT analytics.refresh_folha_acumulo_pedaco(2025, ?)', {}, '9');
}

# #1116 (BP-01): a folha fictícia de dezembro de 2025 de Vila Esperança;
# também no documento para o conselho (#1141).
sub folha_vila_esperanca {
  # #1116 (BP-01): a folha fictícia de dezembro de 2025 de Vila Esperança, em
  # duas escolas. Bruno está nas duas; Fernanda e Gustavo só no total da
  # Secretaria; Ana aparece em duas linhas (uma por fonte) e conta uma vez.
  # Os nomes são inventados.
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
             tp_situacao_funcionamento) VALUES (?, '60974002', 'Escola Municipal Jatobá', ?, ?, 'Vila Esperança', 'ZZ', 1)}, {}, $ANO, $DEP, $MUN);
  my $c1 = substr($MUN, 0, 6);
  my $f = $dbh->prepare(q{INSERT INTO clean.remuneracao_municipal
    (ano, mes, cod_municipio, cod_inep, cpf, nome_profissional, categoria, tipo, carga_horaria, situacao, salario_total)
    VALUES (2025, 'Dezembro', ?, ?, ?, ?, ?, ?, ?, ?, 3000)});
  my $doc = [ 'Docente habilitado em curso de pedagogia', 'Profissionais do magistério' ];
  my $aux = [ 'Auxiliar/Assistente Educacional', 'Outros profissionais da educação' ];
  my $apo = [ 'Profissionais que exercem funções de secretaria escolar, alimentação escolar (merendeiras), multimeios didáticos e infraestrutura',
              'Outros profissionais da educação' ];
  my @l = (
    [ $INEP, 'xxx.981.001-xx', 'ANA FICTÍCIA DOS SANTOS', $doc, 40, 'Efetivo' ],
    [ $INEP, 'xxx.981.001-xx', 'ANA FICTÍCIA DOS SANTOS', $doc, 40, 'Efetivo' ],   # a linha da outra fonte
    [ $INEP, 'xxx.982.002-xx', 'BRUNO EXEMPLO PEREIRA', $doc, 20, 'Temporário' ],
    [ '60974002', 'xxx.982.002-xx', 'BRUNO EXEMPLO PEREIRA', $doc, 20, 'Efetivo' ],
    [ $INEP, 'xxx.983.003-xx', 'CARLA MODELO SOUZA', $aux, 40, 'Efetivo' ],
    [ $INEP, 'xxx.984.004-xx', 'DIEGO TESTE LIMA', $apo, 40, 'Temporário' ],
    [ '60974002', 'xxx.985.005-xx', 'ELISA DEMONSTRAÇÃO ROCHA', $apo, 40, 'Cedido' ],
    [ 99999999, 'xxx.986.006-xx', 'FERNANDA FICTÍCIA ALVES', $apo, 40, 'Comissionado' ],
    [ 99999999, 'xxx.987.007-xx', 'GUSTAVO EXEMPLO MOTA', $apo, 40, 'Efetivo' ],
    (map { [ $INEP, sprintf('xxx.988.%03d-xx', $_), "PROFESSORA FICTÍCIA $_", $doc, 40, $_ <= 2 ? 'Temporário' : 'Efetivo' ] } 1 .. 10),
    (map { [ '60974002', sprintf('xxx.989.%03d-xx', $_), "PROFESSOR FICTÍCIO $_", $doc, 40, 'Efetivo' ] } 1 .. 5),
  );
  $f->execute($c1, $_->[0], $_->[1], $_->[2], @{ $_->[3] }, $_->[4], $_->[5]) for @l;
  $dbh->do('SELECT analytics.refresh_folha_equipe_municipio(2025, ?)', {}, $c1);
  $dbh->do('SELECT analytics.refresh_folha_efetivos_municipio(2025, ?)', {}, $c1);   # #1121
}

if ($demo eq 'rede-equipe') {
  rede_conta();
  folha_vila_esperanca();
}

if ($demo eq 'rede-conferencia-censo') {
  # #1030: duas edições do Censo (2024 e 2025) na série. A Ipê Amarelo perde
  # 72 matrículas (23%), a pré-escola e a internet; a Jatobá fica estável.
  my $rede = rede_conta();
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  $app->model('Pesquisa')->rede_conta_escola_decidir($rede, $gid, 'confirmada');
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
             tp_situacao_funcionamento, qt_salas_utilizadas) VALUES (?, '60974002', 'Escola Municipal Jatobá', ?, ?, 'Vila Esperança', 'ZZ', 1, 6)},
           {}, $ANO, $DEP, $MUN);
  my $esc = $dbh->prepare(q{INSERT INTO clean.censo_escolas_serie (nu_ano_censo, co_entidade, tp_situacao_funcionamento, qt_doc_bas, qt_salas_utilizadas,
                              in_agua_potavel, in_energia_inexistente, in_esgoto_inexistente, in_banheiro, in_cozinha, in_alimentacao, in_internet, in_biblioteca)
                            VALUES (?, ?, 1, ?, ?, 1, 0, 0, 1, 1, 1, ?, 1)});
  my $mat = $dbh->prepare(q{INSERT INTO clean.censo_matriculas_serie (nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf_cre, qt_mat_inf_pre, qt_mat_fund_ai, qt_mat_fund_af)
                            VALUES (?, ?, ?, 0, ?, ?, ?)});
  for my $r ([2024, $INEP, 24, 8, 1, 312, 40, 152, 120], [2025, $INEP, 21, 8, 0, 240, 0, 130, 110],
             [2024, '60974002', 14, 6, 1, 180, 30, 150, 0], [2025, '60974002', 14, 6, 1, 176, 28, 148, 0]) {
    my ($a, $i, $doc, $salas, $net, $bas, $pre, $ai, $af) = @$r;
    $esc->execute($a, $i, $doc, $salas, $net);
    $mat->execute($a, $i, $bas, $pre, $ai, $af);
  }
}

if ($demo eq 'autoavaliacao-indique') {
  # #1033: a Ipê Amarelo tem a autoavaliação de 2025 concluída e registra a
  # do ano no vídeo; quatro vizinhas fictícias (contas confirmadas pela rede)
  # já concluíram a do ano, para o retrato da rede passar do piso de 5.
  require EduMaps::Model::Autoavaliacao;
  my $AA = 'EduMaps::Model::Autoavaliacao';
  my $rede = rede_conta();
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  $app->model('Pesquisa')->rede_conta_escola_decidir($rede, $gid, 'confirmada');
  @out{qw(token papel token_rede)} = ($token, 'gestor', $out{token});   # o vídeo abre com a diretora
  my $ano_atual = $AA->ano_atual($dbh);
  my @cor = qw(verde amarelo vermelho);
  my $cores = sub ($semente) {
    my @c;
    for my $d (1 .. 7) {
      my $n = scalar @{ $AA->catalogo->{dimensoes}[ $d - 1 ]{indicadores} };
      push @c, map { { dimensao => $d, indicador => $_, cor => $cor[ ($d * 3 + $_ + $semente) % 3 ] } } 0 .. $n;
    }
    return \@c;
  };
  my $registrar = sub ($g, $inep, $ano, $semente, %extra) {
    my $c = $cores->($semente);
    if (my $enc = $extra{encaminhar}) {
      my ($l) = grep { $_->{dimensao} == $enc->[0] && $_->{indicador} == $enc->[1] } @$c;
      @$l{qw(cor encaminhar problema)} = ('vermelho', 1, $enc->[2]);
    }
    my ($ok, $err) = $AA->salvar($dbh, $g, $inep, $ano, { realizada_em => "$ano-09-15", coordenacao => 'O Conselho Escolar',
      participantes => { gestao => 2, professores => 12, familias => 18, estudantes => 9 }, cores => $c, prioridades => [] });
    die "autoavaliação $inep/$ano: $err->[1]\n" unless $ok;
    $AA->concluir($dbh, $g, $inep, $ano);
  };
  $registrar->($gid, $INEP, $ano_atual - 1, 0);
  my $n = 0;
  for my $e (['60974002', 'Escola Municipal Jatobá'], ['60974003', 'Escola Municipal Aroeira'], ['60974004', 'Escola Municipal Buriti'],
             ['60974005', 'Escola Municipal Pequi']) {
    $n++;
    $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
               tp_situacao_funcionamento, qt_salas_utilizadas) VALUES (?, ?, ?, ?, ?, 'Vila Esperança', 'ZZ', 1, 6)}, {}, $ANO, @$e, $DEP, $MUN);
    my ($g) = $dbh->selectrow_array(q{INSERT INTO clean.gestores (cod_inep, nome, email, cargo, access_role)
                                      VALUES (?, ?, ?, 'Diretora', 'gestor') RETURNING id}, {}, $e->[0], "Diretora $n", "diretora.aa$n\@edumaps.test");
    $dbh->do(q{INSERT INTO clean.gestor_confirmacoes (gestor_id, situacao, decidido_por) VALUES (?, 'confirmada', ?)}, {}, $g, $rede);
    $registrar->($g, $e->[0], $ano_atual, $n,
      ($n == 2 ? (encaminhar => [7, 1, 'A quadra está sem cobertura e a reforma depende da prefeitura.']) : ()));
  }
}

if ($demo eq 'rede-canais') {
  # #1032: a conta de WhatsApp da rede, fictícia e já verificada (o token não
  # é real e o vídeo não testa a conexão nem envia), os três modelos aprovados
  # e as mensagens cobradas de dois meses, para o gasto por escola.
  my $rede = rede_conta();
  my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  $app->model('Pesquisa')->rede_conta_escola_decidir($rede, $gid, 'confirmada');
  $dbh->do(q{INSERT INTO clean.rede_whatsapp_contas (tp_dependencia, co_municipio, waba_id, phone_number_id, numero_exibicao, token_cifrado,
             app_secret_cifrado, verify_token, ligado, verificado_em, atualizado_por)
             VALUES (?, ?, '100000000000001', '100000000000002', '+55 99 90000-0000', '00', '00', 'demo-verify-1032', true, now() - interval '20 days', ?)},
           {}, $DEP, $MUN, $rede);
  my $m = $dbh->prepare(q{INSERT INTO clean.rede_whatsapp_modelos (tp_dependencia, co_municipio, tipo, nome, idioma, situacao, categoria, parametros, corpo, verificado_em)
                          VALUES (?, ?, ?, ?, 'pt_BR', 'APPROVED', 'UTILITY', 4, ?, now() - interval '20 days')});
  $m->execute($DEP, $MUN, @$_) for
    ['reuniao', 'convocacao_reuniao', 'A {{1}} convida para a reunião: {{2}}, em {{3}}. Para não receber mais: {{4}}'],
    ['pesquisa', 'aviso_pesquisa', 'A {{1}} quer ouvir você: {{2}}. Responda até {{3}}. Para não receber mais: {{4}}'],
    ['prazo', 'lembrete_prazo', 'A {{1}} lembra: {{2}} até {{3}}. Para não receber mais: {{4}}'];
  $dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf,
             tp_situacao_funcionamento, qt_salas_utilizadas) VALUES (?, '60974002', 'Escola Municipal Jatobá', ?, ?, 'Vila Esperança', 'ZZ', 1, 6)},
           {}, $ANO, $DEP, $MUN);
  for my $e ([$INEP, 'reuniao', 'Reunião de pais do 5º ano', 38, '0 days'], [$INEP, 'prazo', 'Matrícula de 2027', 41, '1 month'],
             ['60974002', 'pesquisa', 'Pesquisa sobre a merenda', 25, '0 days']) {
    my ($inep, $tipo, $titulo, $n, $quando) = @$e;
    my ($id) = $dbh->selectrow_array(q{INSERT INTO clean.canal_envios (cod_inep, alvo_tipo, alvo_id, alvo_nome, canal, operacao, assunto, corpo, status,
                                         destinatarios, enviados, concluido_em, modelo_tipo, modelo_campos)
                                       VALUES (?, 'lista', 0, 'Famílias (lista fictícia)', 'whatsapp', 'aviso', ?, '', 'concluido', ?, ?, now() - ?::interval, ?, '[]')
                                       RETURNING id}, {}, $inep, $titulo, $n, $n, $quando, $tipo);
    $dbh->do(q{INSERT INTO clean.canal_envio_destinatarios (envio_id, email_hash, status, processado_em, wa_cobrada, wa_categoria, wa_situacao)
               SELECT ?, 'demo' || g, 'enviado', now() - ?::interval, true, 'utility', 'delivered' FROM generate_series(1, ?) g}, {}, $id, $quando, $n);
  }
}

if ($demo eq 'gestor-influencia') {
  # #1179 (rodada AI): a área de influência já calculada (três círculos em
  # volta da escola) e o entorno do Censo 2022, com números fictícios; o raio
  # de 1 km tem um setor suprimido, para o aviso do sigilo.
  my ($lon, $lat) = (-62.9, 5.1);
  $dbh->do(q{UPDATE clean.censo_escolas SET latitude = ?, longitude = ?, geometry = ST_SetSRID(ST_MakePoint(?, ?), 4674)
             WHERE co_entidade = ? AND nu_ano_censo = ?}, {}, $lat, $lon, $lon, $lat, $INEP, $ANO);
  for my $r (500, 1000, 2000) {
    $dbh->do(q{INSERT INTO clean.escola_influencia (co_entidade, nu_ano_censo, tier, raio_m, geom, computado_em)
               VALUES (?, ?, 'buffer', ?, ST_SetSRID(ST_Buffer(ST_MakePoint(?, ?)::geography, ?)::geometry, 4674), now() - interval '3 days')},
      {}, $INEP, $ANO, $r, $lon, $lat, $r);
  }
  my $e = $dbh->prepare(q{INSERT INTO clean.escola_entorno_socioeconomico (co_entidade, nu_ano_censo, raio_m, n_setores, n_setores_suprimidos,
                            pop_total, densidade_pop_km2, renda_resp_media, pct_analfabeto, pct_agua_sem_rede, pct_esgoto_inadequado,
                            pct_lixo_inadequado, pct_sem_banheiro, cobertura_pct)
                          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)});
  $e->execute($INEP, $ANO, 500,  3, 0, 2140, 2725, 1480, 0.094, 0.21, 0.46, 0.08, 0.02, 1);
  $e->execute($INEP, $ANO, 1000, 9, 1, 7310, 2327, 1620, 0.088, 0.18, 0.41, 0.07, 0.015, 0.91);
  $e->execute($INEP, $ANO, 2000, 24, 1, 19850, 1580, 1790, 0.081, 0.15, 0.37, 0.05, 0.012, 0.96);
}

if ($demo eq 'escola-entorno') {
  # #1028: o entorno já buscado (o vídeo não consulta o Overpass): seis
  # equipamentos e duas vias fictícios em volta da escola, com as vias
  # medidas. Duas vias num raio de 500 m dão a confiabilidade "baixa".
  my ($lon, $lat) = (-62.9, 5.1);
  $dbh->do(q{UPDATE clean.censo_escolas SET latitude = ?, longitude = ?, geometry = ST_SetSRID(ST_MakePoint(?, ?), 4674)
             WHERE co_entidade = ? AND nu_ano_censo = ?}, {}, $lat, $lon, $lon, $lat, $INEP, $ANO);
  my $DIG = 'demo-1028';
  $dbh->do(q{INSERT INTO clean.osm_query (digest, query, city_fid, raw_results) VALUES (?, '/* demo #1028: sem consulta real */', 'demo', NULL)}, {}, $DIG);
  $dbh->do(q{INSERT INTO clean.school_osm_query (co_entidade, nu_ano_censo, raio, profiles, digest, updated_at)
             VALUES (?, ?, 1000, '["transporte","saude","educacao","malha_viaria"]', ?, now() - interval '2 days')}, {}, $INEP, $ANO, $DIG);
  my $id = 9974000000;
  my $f = $dbh->prepare(q{INSERT INTO clean.osm_feature (osm_type, osm_id, tags_key, tags_value, category, geom, properties)
                          VALUES (?, ?, ?, ?, ?, ST_SetSRID(ST_GeomFromText(?), 4674), ?::jsonb)});
  my $l = $dbh->prepare(q{INSERT INTO clean.school_osm_feature (co_entidade, nu_ano_censo, osm_type, osm_id, raio, distance_m, digest)
                          VALUES (?, ?, ?, ?, 1000, ?, ?)});
  my $g = 1 / 110_500;   # graus por metro, perto do equador
  for my $p (['highway', 'bus_stop', 'Ponto da Praça', 120, 40], ['highway', 'bus_stop', 'Ponto do Mercado', -260, 310],
             ['amenity', 'clinic', 'Posto de Saúde Vila Esperança', 420, -380], ['amenity', 'pharmacy', 'Farmácia Central', 180, 220],
             ['amenity', 'library', 'Biblioteca Municipal', -510, -120], ['amenity', 'kindergarten', 'Creche Pequeno Ipê', 650, 560]) {
    my ($k, $v, $nome, $dx, $dy) = @$p;
    $f->execute('node', ++$id, $k, $v, "$k=$v", sprintf('POINT(%.7f %.7f)', $lon + $dx * $g, $lat + $dy * $g), to_json({ name => $nome }));
    $l->execute($INEP, $ANO, 'node', $id, int(sqrt($dx**2 + $dy**2)), $DIG);
  }
  for my $v (['Rua das Flores', -700, 30, 700, 30], ['Avenida Central', 80, -700, 80, 700]) {
    my ($nome, $x1, $y1, $x2, $y2) = @$v;
    $f->execute('way', ++$id, 'highway', 'residential', 'highway=residential',
      sprintf('LINESTRING(%.7f %.7f, %.7f %.7f)', $lon + $x1 * $g, $lat + $y1 * $g, $lon + $x2 * $g, $lat + $y2 * $g), to_json({ name => $nome }));
    $l->execute($INEP, $ANO, 'way', $id, 30, $DIG);
  }
}

say to_json(\%out);
