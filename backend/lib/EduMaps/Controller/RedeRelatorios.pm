package EduMaps::Controller::RedeRelatorios;
use Mojo::Base 'EduMaps::Controller::GestorRelatorios', -signatures;
use utf8;

# #1092 (RT-03): os relatórios do território pela conta da rede —
# /api/rede/relatorios/... (under gestor#_require_rede). Os mesmos assistentes
# (os de `publico: rede`), os mesmos temas e os mesmos salvos (por conta) do
# gestor, com três diferenças:
#   - não há escola da sessão: o nível `escola` é recusado e a EDA sai sem o
#     capítulo "Minha escola";
#   - o recorte padrão é o município do primeiro vínculo da conta, e a lista
#     dos municípios dos vínculos vem junto (o recorte é livre, como o do
#     gestor: os dados são públicos);
#   - os jobs levam `conta => 'rede'`, e só a conta que gerou os vê.

sub _dono_ok($self)         { 1 }    # o under já exige a conta da rede
sub _cod_inep_sessao($self) { undef }
sub _publico($self)         { 'rede' }
sub _base_url($self)        { '/api/rede/relatorios' }
sub _conta_job($self)       { (conta => 'rede') }

sub recorte_padrao($self) {
  my $vinculos = $self->instantiate_model(model => 'Pesquisa')
    ->rede_vinculos_ativos($self->stash('gestor')->{id});
  my $recorte = $self->model('Gestor')->recorte_padrao_rede($vinculos)
    or return $self->_render_not_found('A conta da rede ainda não tem município vinculado.');
  $self->render(json => $recorte);
}

1;
