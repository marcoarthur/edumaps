package EduMaps::Model::Pesquisa;
use Mojo::Base 'EduMaps::Model::Base', -signatures;
use utf8;
use Role::Tiny::With;

with 'EduMaps::Roles::Business::Pesquisa::Gestores';
with 'EduMaps::Roles::Business::Pesquisa::AuthLimite';
with 'EduMaps::Roles::Business::Pesquisa::SenhaRedefinicao';
with 'EduMaps::Roles::Business::Pesquisa::Rede';
with 'EduMaps::Roles::Business::Pesquisa::RedeContasEscolas';   # #897, #898
with 'EduMaps::Roles::Business::Pesquisa::Surveys';
with 'EduMaps::Roles::Business::Pesquisa::Respostas';

1;