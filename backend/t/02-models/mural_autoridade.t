use Mojo::Base -strict, -signatures;
use utf8;
use Test::More;
use EduMaps::Model::Mural::Identidade;

# PE-04 (#986): o texto da imagem recusa os cargos de autoridade (promoção
# pessoal, CF art. 37, § 1º), com e sem acento e nos dois gêneros; o órgão passa.
my $M = 'EduMaps::Model::Mural::Identidade';

my @recusa = (
  'Inauguração da quadra com o prefeito João Silva',
  'A PREFEITA corta a fita da biblioteca',
  'O vice-prefeito visita a horta da escola',
  'Visita do secretário de educação à escola',
  'Visita do secretario de educacao à escola',
  'A secretária municipal de educação na formatura',
  'Vereadora entrega os livros novos',
  'Os vereadores na reforma do pátio',
  'Deputado federal na entrega dos uniformes',
  'A deputada na festa junina da escola',
  'O governador inaugura o laboratório',
  'Governadora na feira de ciências',
  'Senador visita a sala de leitura',
  'O presidente da Câmara na entrega da quadra',
  'O presidente da camara na entrega da quadra',
  # #998 (GM-02): as formas que passavam
  'Inauguração com a primeira-dama do município',
  'A primeira dama entrega os brinquedos',
  'Reforma entregue pelo ministro da Educação',
  'A ministra visita a escola',
  'Visita do presidente da República',
  'Quadra reformada com emenda parlamentar do Fulano',
  # #998 (GM-01): a homenagem passa, a pessoa não
  'Visita do Deputado Fulano à Escola Prefeito João',
  'A Escola Prefeito João recebe o governador',
  'O Prefeito João Silva na Escola Estadual',
  'VISITA DO PREFEITO JOÃO À ESCOLA',
  'Escola recebe Deputado Fulano',
);
my @aceita = (
  'Fachada da escola com a quadra coberta ao fundo',
  'Secretaria Municipal de Educação, ao lado da escola',
  'A sala da secretaria, com o balcão de atendimento',
  'A reforma da quadra paga pela prefeitura em 2025',
  'Alunos do 5º ano apresentam a feira de ciências',
  'Biblioteca com estantes novas e mesas redondas',
  'O grêmio estudantil e a presidente do grêmio na horta',
  # #998 (GM-01): o cargo em nome de lugar (2,0% das escolas públicas)
  'Fachada da EMEF Prefeito João Pessoa',
  'Quadra da Escola Estadual Governador Valadares',
  'Praça Prefeito Mário Covas, em frente à escola',
  'Fachada na Avenida Governador Roberto Silveira',
  'Entrada da Escola Deputado Ulysses Guimarães',
  'Biblioteca da EM Vereador José Silva',
  'Pátio da Escola Senador Pompeu',
  'CEI Prefeito Aluizio Lobo, a entrada das crianças',
  'ESCOLA MUNICIPAL SENADOR DINARTE MARIZ',
  'UEF Prefeito Jorge José de Mendonça',
  'Escola Municipal de Ensino Fundamental Vice-Prefeito Antônio Lima',
  'Colégio Estadual Ministro Fulano de Tal, a quadra nova',
  'Rua Vereador Fulano, 120: a entrada da escola',
  'Horta da escola Presidente Vargas',
);
ok $M->autoridade($_), "recusa: $_" for @recusa;
ok !$M->autoridade($_), "aceita: $_" for @aceita;

# #998 (GM-01): o nome da própria escola, como o Censo o escreve, passa.
my $NOME = 'E M E F PREFEITO RAIMUNDO SIQUEIRA';
ok !$M->autoridade('Fachada da Escola Prefeito Raimundo Siqueira', $NOME), 'o nome da escola, por extenso';
ok !$M->autoridade('Fachada da E M E F PREFEITO RAIMUNDO SIQUEIRA', $NOME), 'o nome como no Censo';
ok !$M->autoridade('Fachada da escola Prefeito Raimundo', $NOME), 'o cargo com o nome do homenageado';
ok $M->autoridade('O prefeito visita a Escola Prefeito Raimundo Siqueira', $NOME), 'a pessoa, ao lado do nome, é recusada';
my $NOME2 = 'MARIO COVAS JUNIOR GOVERNADOR EM';
ok !$M->autoridade('A quadra da escola Governador Mário Covas Junior', $NOME2), 'o cargo no fim do nome do Censo';
ok $M->autoridade('O governador na escola', $NOME2), 'o governador, sem o nome, é recusado';

is $M->_alt_erro($recusa[0]), $EduMaps::Model::Mural::Identidade::AUTORIDADE_MSG, 'a mensagem diz a regra';
like $M->_alt_erro($recusa[0]), qr/art\. 37, § 1º.*Descreva o lugar ou a obra/, 'a regra e o que fazer';
is $M->_alt_erro($aceita[1]), undef, 'o órgão passa';

done_testing;
