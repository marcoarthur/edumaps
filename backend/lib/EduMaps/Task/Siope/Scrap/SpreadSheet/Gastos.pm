package EduMaps::Task::Siope::Scrap::SpreadSheet::Gastos;

use Mojo::Base "Mojo::EventEmitter", -signatures, -async_await;
use Mojo::UserAgent;
use Mojo::Util qw(trim);
use Mojo::Exception;
use Spreadsheet::Read;
use Syntax::Keyword::Try;
use IO::All;
use utf8;
use EduMaps::Data::Allowlist;
use EduMaps::Util::Mojibake qw(corrige_texto);

=pod

=encoding UTF-8

=head1 NAME 

EduMaps::Task::Siope::Scrap::SpreadSheet::Gastos - Scrapper para captura dos dados do SIOPE FNDE


=head1 SYNOPSIS

  
  my $api = EduMaps::Task::Siope::Scrap::SpreadSheet::Gastos->new(
    cod_mun => 355091,
    captcha => $ENV{CAPTCHA_SIOPE},
    ano     => 2023
  );

  my $rows = $api->get_and_process;

=head1 DESCRIPTION

O módulo é cliente (ou melhor scrapper) para baixar dados público do site do FNDE de modo a obter
os dados de remuneração dos profissionais vinculados à educação na rede municipal de cada município brasileiro.

É necessário prover o ano, código do município (código antigo do IBGE com 6 dígitos) e o captcha
gerado manualmente para validação humana (gere visitando o site e fazendo uma consulta).

=cut

# endpoint
has base => sub {
  Mojo::URL->new('https://www.fnde.gov.br/siope/consultarRemuneracaoMunicipal.do');
};

has ua => sub { 
  my $ua = Mojo::UserAgent->new;
  $ua->transactor->name(
    'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/141.0.0.0 Safari/537.36'
  );
  $ua->connect_timeout(90);
  $ua->inactivity_timeout(180);
  return $ua;
};

# required fields
has cod_mun => sub { die "Necessito de um codigo de municipio, Ex. 350110" };
has ano     => sub { die "Necessito um ano, Ex. 2023" };
has captcha => sub { die "Necessito o captcha como parametro" };

# processed rows
has _rows   => sub { [] };

# temporarely downloaded xlsx file
has sheet   => sub ($self) { 
  sprintf "/tmp/%s_%s.xlsx", $self->cod_mun, $self->ano;
};

# query parameters
sub _data($self) {
  return {
    acao        => 'excel',
    cod_uf      => substr($self->cod_mun, 0, 2),
    municipios  => $self->cod_mun,
    anos        => $self->ano,
    mes         => 0,
    'g-recaptcha-response' => $self->captcha
  };
}


=head1 METHODS

=head2 get_data_p

     my $file = await $self->get_data_p;

Faz uma requisição HTTP assíncrona para baixar um arquivo Excel com dados de remuneração municipal
do sistema SIOPE/FNDE e salva localmente.

=head3 Descrição

Este método realiza os seguintes passos:

=over 4

=item 1. Configura os parâmetros de consulta na URL base usando os dados fornecidos

=item 2. Executa uma requisição HTTP GET assíncrona para o endpoint do FNDE

=item 3. Valida se a resposta foi bem-sucedida (status HTTP 2xx)

=item 4. Verifica se o content-type indica um arquivo Excel

=item 5. Salva o conteúdo binário em um arquivo local no diretório /tmp/

=item 6. Parseia o conteúdo e retornar um `Array of Arrays` representando os dados da tabela

=back

=head3 Retorno

Retorna um L<Mojo::Promise> que quando resolvido contém:

=over 4

=item C<Str> - Caminho completo do arquivo Excel salvo

=back

=head3 Exceções

=over 4

=item Lança C<Mojo::Exception> com mensagem de erro se:

=over 8

=item * A requisição HTTP falhar

=item * O content-type não indicar um arquivo Excel

=item * Os parâmetros obrigatórios não estiverem definidos

=item * se houver erro ao salvar o arquivo

=back

=back

=head3 Estrutura do Arquivo Salvo

O arquivo é salvo com o nome no formato:

    /tmp/{codigo_municipio}_{ano}.xlsx

Exemplo: C</tmp/350030_2024.xlsx>
=cut

async sub get_data_p($self) {
  $self->base->query( %{$self->_data} );

  # ---- FASE 0: Allowlist validation ----
  my $allowlist = EduMaps::Data::Allowlist->new;
  $allowlist->validate_url($self->base, 'fnde_siope_remuneracao')
    or Mojo::Exception->throw("Allowlist validation failed: " . $allowlist->last_error);
  # --------------------------------------

  my $tx = await $self->ua->get_p( $self->base );

  unless ($tx->result->is_success) {
    my $error = $tx->error;
    my $err_msg = sprintf "❌ Erro de conexão: %s\n", $error->{message} || 'Unknown error';
    Mojo::Exception->throw($err_msg);
  }

  unless ( (my $content = $tx->result->headers->content_type) =~
           m{excel|spreadsheetml|officedocument|application/x-msexcel|octet-stream}i ) {
    Mojo::Exception->throw(
      sprintf("Erro API não retornou um arquivo excel (content-type: %s)", $content)
    );
  }

  my $data = $tx->result->body;

  try {
    io($self->sheet)->binary->print($data);
  } catch($e) {
    Mojo::Exception->throw("Não foi possível salvar o arquivo: $e");
  }

  return $self->sheet;
}

=head2 get_data

my $file = $self->get_data;

Versão blocked (síncrona) de C<get_data_p>.

=cut

sub get_data($self) {
  my $fname;
  $self->get_data_p
  ->then( sub ($file) { $fname = $file; })
  ->catch( 
    sub ($err) {
      Mojo::Exception->throw("Falha ao obter dados: $err");
    }
  )->wait;

  return $fname;
}

sub _process_sheet($self) {
  # get data from server if not found the sheet file
  $self->get_data unless -f $self->sheet;

  # How to read faster ?
  my @rows    = $self->_read_sheet_fast->@*;
  #my @rows    = $self->_read_sheet->@*;

  # discard the headers
  my $header  = shift @rows;
  # discard last value that is the summation
  pop @rows;

  # make it numeric converting from
  # "     2.455,52" to 2455.52
  @rows = map {
    my $row = $_;

    # trim all columns undef empty
    for (@$row) {
      $_ = trim $_;
      $_ = undef if $_ eq '';
    }

    # convert to numeric the columns for salary
    $_ = $self->_to_num($_) for @$row[11..15];
    $row;
  } @rows;

  # save processed rows
  $self->_rows(\@rows);
  $self;
}

=head2 get_and_process

my $rows = $self->get_and_process;

=head3 Descrição

O método não recebe parâmetros e retorna todas as linhas da planilha capturada.
(sem cabeçalhos e nem linhas totais - (linha inicial e final, respectivamente).

=cut

sub get_and_process($self) { return $self->_process_sheet->_rows; }

sub _to_num($self, $val) {
  $val =~ s/\.//g;
  $val =~ s/,/./g;
  return $val;
}

=head2 cleanup

$self->cleanup;

Remove o arquivo Excel temporário do disco.

=cut

=head2 arquivo

my $info = $self->arquivo;   # { url, sha256, bytes } ou undef

#564: o arquivo baixado, para o registro da carga: a URL consultada (sem o
campo do captcha), o SHA-256 e o tamanho. Sem a planilha no disco, undef.

=cut

sub arquivo($self) {
  return undef unless -f $self->sheet;
  require Digest::SHA;
  my $url = Mojo::URL->new($self->base->to_unsafe_string);
  $url->query->remove('g-recaptcha-response');
  return {
    url    => $url->to_string,
    sha256 => Digest::SHA->new(256)->addfile($self->sheet, 'b')->hexdigest,
    bytes  => -s $self->sheet,
  };
}

sub cleanup($self) {
  if (-f $self->sheet) {
    unlink $self->sheet or warn "Não foi possível remover " . $self->sheet;
  }
  return $self;
}

sub _read_sheet($self) {
  my $sheet   = Spreadsheet::Read->new($self->sheet)->sheet(1);
  my @rows    = $sheet->rows;
  return \@rows;
}

sub _read_sheet_fast($self) {
  my $csv = $self->sheet . ".Planilha.csv";
  my @cmd = ( qw(xlsx2csv_fast -b -s ;), $self->sheet);

  system(@cmd) == 0
    or die "Falha ao executar xlsx2csv";

  my @rows;
  open my $fh, "<:encoding(UTF-8)", $csv or die "Cannot open $csv file: $!";
  while (<$fh>) {
    chomp;
    my @cols = split /;/, $_;
    # #536 (QO-02 da P5): texto codificado duas vezes na fonte (nomes de
    # Cuiabá); letra perdida vira "?".
    @cols = map { corrige_texto($_) } @cols;
    # A categoria (coluna 7) chegou com a letra perdida ("magistï¿½rio",
    # U+FFFD depois de corrige_texto); estas duas palavras têm conserto.
    if (defined $cols[7]) {
      $cols[7] =~ s/magist(?:ï¿½|\x{FFFD})rio/magistério/g;
      $cols[7] =~ s/educa(?:ï¿½|\x{FFFD}){2}o/educação/g;
    }
    # #1026: o mês também ("Marï¿½o"); as consultas leem os três primeiros
    # caracteres, mas a tela e o CSV mostram o nome.
    $_ =~ s/^Mar(?:ï¿½|\x{FFFD})o$/Março/ for grep { defined } @cols;
    # clean field year (e.g. 2023.0) and other integer numbers wrongly put as decimal
    for (@cols) {
      s/\.0$//;
    }
    push @rows, \@cols;
  }
  close $fh;
  unlink $csv;

  return \@rows;
}

sub _progress($self, $data) {
  $self->emit(progress => $data);
}

1;
