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
);
my @aceita = (
  'Fachada da escola com a quadra coberta ao fundo',
  'Secretaria Municipal de Educação, ao lado da escola',
  'A sala da secretaria, com o balcão de atendimento',
  'A reforma da quadra paga pela prefeitura em 2025',
  'Alunos do 5º ano apresentam a feira de ciências',
  'Biblioteca com estantes novas e mesas redondas',
  'O grêmio estudantil e a presidente do grêmio na horta',
);
ok $M->autoridade($_), "recusa: $_" for @recusa;
ok !$M->autoridade($_), "aceita: $_" for @aceita;

is $M->_alt_erro($recusa[0]), $EduMaps::Model::Mural::Identidade::AUTORIDADE_MSG, 'a mensagem diz a regra';
like $M->_alt_erro($recusa[0]), qr/art\. 37, § 1º.*Descreva o lugar ou a obra/, 'a regra e o que fazer';
is $M->_alt_erro($aceita[1]), undef, 'o órgão passa';

done_testing;
