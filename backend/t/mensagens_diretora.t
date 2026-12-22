use Mojo::Base -strict, -signatures;
use utf8;
use Test2::V0;
use EduMaps::Task::OSM;
use EduMaps::Task::RedeConvite;

# #1049: as mensagens que chegam à diretora, sem servidor nem banco.

subtest 'CV-03: a falha da busca do entorno em palavras' => sub {
  my $mapas = $EduMaps::Task::OSM::FALHA_MAPAS;
  for my $err (
    'Overpass: falha persistente após 3 tentativas: Overpass retornou HTTP 502: Bad Gateway at /opt/edumaps/backend/lib/EduMaps/Services/OSM.pm line 218.',
    "Inactivity timeout at /opt/x.pm line 3.\n",
    'HTTP 504 Gateway Timeout',
  ) {
    is EduMaps::Task::OSM::mensagem_falha($err), $mapas, "a queda do serviço: $err";
  }
  like $mapas, qr/OpenStreetMap.*continuam.*tente de novo mais tarde/, 'a frase diz o que fazer';
  my $outra = EduMaps::Task::OSM::mensagem_falha("escola sem localização at /opt/edumaps/backend/lib/EduMaps/Model/OSM.pm line 40.\n");
  is $outra, 'escola sem localização', 'outra falha: sem o caminho do servidor';
  unlike $outra, qr{/opt/|line \d}, '…nem a linha';
  like EduMaps::Task::OSM::mensagem_falha(' at /x.pm line 1.'), qr/A busca do entorno falhou/, 'vazia: a frase padrão';
};

subtest 'CV-04: o e-mail do convite diz qual secretaria convidou' => sub {
  my %e = (no_entidade => 'EMEF Rede Um', no_municipio => 'Porto Velho', sg_uf => 'RO');
  my $mun = EduMaps::Task::RedeConvite::corpo('Ana', { %e, tp_dependencia => 3 }, 'https://x/convite');
  like $mun, qr/^A secretaria municipal de educação de Porto Velho \(RO\) convidou você .* da escola EMEF Rede Um, Porto Velho \(RO\)\./m, 'rede municipal';
  my $est = EduMaps::Task::RedeConvite::corpo('Ana', { %e, tp_dependencia => 2 }, 'https://x/convite');
  like $est, qr/^A secretaria estadual de educação \(RO\) convidou você/m, 'rede estadual';
  my $sem = EduMaps::Task::RedeConvite::corpo('Ana', undef, 'https://x/convite');
  like $sem, qr/^A secretaria de educação convidou você para usar o EduMaps como gestor\(a\)\.$/m, 'sem a escola: a frase de antes';
};

done_testing;
