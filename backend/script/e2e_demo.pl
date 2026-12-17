#!/usr/bin/env perl
# script/e2e_demo.pl
#
# Dados dos vídeos de demonstração (#974, rodada VD). Cria e apaga uma escola
# fictícia, a gestora e o plano de gestão que o demo do Playwright percorre.
# Nada aqui é de escola ou pessoa real: o INEP tem o prefixo 60 (não há UF
# 60) e o município é o 9997401 da UF "ZZ". O Censo é de 2025 porque o
# painel do gestor lê o Censo de 2025; o banco de fixtures já tem escolas de
# 2025, então o ano mais recente do Censo (global) não muda.
#
# Uso (de backend/, apontando para o banco de fixtures do CI, nunca para o
# banco do produto):
#   perl -Ilib script/e2e_demo.pl seed     # imprime o JSON do seed (com o token)
#   perl -Ilib script/e2e_demo.pl limpar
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
use Mojo::JSON qw(to_json);

die "e2e_demo.pl: só roda com EDUMAPS_FIXTURES=1 (o banco de fixtures do CI)\n"
  unless ($ENV{EDUMAPS_FIXTURES} // '') eq '1';

my $INEP   = '60974001';
my $EMAIL  = 'diretora.demo@edumaps.test';
my $SENHA  = 'demo-e2e-974';     # senha de teste, só do banco de fixtures
my $ANO    = 2025;

my $cmd = shift // '';
my $t   = Test::Mojo->new('EduMaps');
my $app = $t->app;
$app->log->level('fatal');
my $dbh = $app->schema->storage->dbh;

sub limpar {
  $dbh->do('DELETE FROM clean.mural_entradas WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.planos_gestao WHERE cod_inep = ?', {}, $INEP);
  $dbh->do('DELETE FROM clean.gestores WHERE email = ?', {}, $EMAIL);
  $dbh->do('DELETE FROM clean.censo_escolas WHERE co_entidade = ? AND nu_ano_censo = ?', {}, $INEP, $ANO);
}

if ($cmd eq 'limpar') { limpar(); say '{"ok":1}'; exit 0 }
die "uso: e2e_demo.pl seed|limpar\n" unless $cmd eq 'seed';

limpar();
$dbh->do(q{INSERT INTO clean.censo_escolas (nu_ano_censo, co_entidade, no_entidade, tp_dependencia, co_municipio, no_municipio, sg_uf, tp_situacao_funcionamento, qt_salas_utilizadas)
           VALUES (?, ?, 'Escola Municipal Ipê Amarelo', 3, 9997401, 'Vila Esperança', 'ZZ', 1, 8)}, {}, $ANO, $INEP);

my $ua = $t->ua;
my $r = $ua->post('/api/gestor/pesquisas/perfil' => json => { cod_inep => $INEP, nome => 'Diretora Helena', email => $EMAIL, senha => $SENHA })->result;
die 'perfil: ' . $r->code . ' ' . $r->body . "\n" unless $r->is_success;
$r = $ua->post('/api/gestor/login' => json => { email => $EMAIL, senha => $SENHA })->result;
die 'login: ' . $r->code . "\n" unless $r->is_success;
my $token = $r->json->{token};
my ($gid) = $dbh->selectrow_array('SELECT id FROM clean.gestores WHERE email = ?', {}, $EMAIL);

my $m     = $app->model('Gestor');
my $plano = $m->plano_criar($INEP, $gid, { tipo => 'gestao', titulo => 'Plano de gestão 2025', situacao => 'rascunho', alertas_ativos => 0 });
my $pid   = $plano->{id};
my $obj   = $m->objetivo_criar($INEP, $gid, $pid, { titulo => 'Ler com fluência até o 3º ano' });
my $meta  = $m->meta_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id}, descricao => 'Alunos do 2º ano leitores fluentes',
                                                unidade => '%', sentido => 'aumentar', linha_base => 40, alvo => 70 });
$m->medicao_criar($INEP, $gid, $pid, $meta->{id}, { data_ref => '2025-06-30', valor => 52 });
# O nome do responsável, o custo e o fornecedor ficam no plano e nunca vão ao
# Mural: o demo mostra isso na prévia.
my $acao = $m->acao_criar($INEP, $gid, $pid, { objetivo_id => $obj->{id}, meta_id => $meta->{id},
  descricao => 'Montar o cantinho de leitura no pátio', responsavel => 'Joana Lima', prazo => '2025-09-30',
  custo_previsto => 1200, fonte_recurso => 'pdde', custo_executado => 1150, executado_em => '2025-08-10',
  fornecedor_cnpj => '12345678000190', fornecedor_nome => 'Livraria Exemplo', documento_fiscal => 'NF 123' });
$m->plano_atualizar($INEP, $gid, $pid, { situacao => 'vigente' });

say to_json({ inep => $INEP, escola => 'Escola Municipal Ipê Amarelo', municipio => 'Vila Esperança',
                  token => $token, plano_id => $pid, acao_id => $acao->{id}, meta_id => $meta->{id} });
