package EduMaps::Ingestion::Job::NormasPdde;
use Mojo::Base 'EduMaps::Ingestion::Job::Base', -signatures;
use utf8;
use Mojo::File qw(path);
use YAML::XS ();
use Encode qw(decode);

# ============================================================================
# As normas do PDDE (#838, épico #837)
# ============================================================================
#
# O acervo é curado à mão no manifesto data_pipeline/normas/pdde.yml: cada
# norma com a URL oficial do PDF (FNDE, gov.br), o que ela altera e revoga e
# as destinações do PDDE Info que ela rege. O job baixa cada PDF pela
# allowlist (o raw fica preservado), extrai o texto (pdftotext, do
# poppler-utils), recorta por dispositivo e grava em clean.norma,
# clean.norma_trecho e clean.norma_destinacao. No fim, relata as destinações
# do PDDE Info sem norma específica.
#
#   perl ingestion_runner.pl --job=NormasPdde
#   perl ingestion_runner.pl --job=NormasPdde --arg so=res-cd-fnde-15-2021
#   perl ingestion_runner.pl --job=NormasPdde --arg pdf_dir=/caminho   # PDFs já baixados (<id>.pdf)
#   perl ingestion_runner.pl --job=NormasPdde --arg marcas=1            # só as marcas do manifesto (#868), sem PDF

has job_name    => 'NormasPdde';
has description => 'Normas do PDDE (resoluções do CD/FNDE): o texto por dispositivo, a procedência e as destinações (#838)';
has schedule    => 'manual';

use constant { TAB_NORMA => 'clean.norma', TAB_TRECHO => 'clean.norma_trecho', TAB_DEST => 'clean.norma_destinacao' };

sub tabelas ($self, $args = {}) { return (TAB_NORMA, TAB_TRECHO, TAB_DEST) }

sub caminho_manifesto ($class) {
  for my $p ('data_pipeline/normas/pdde.yml', '../data_pipeline/normas/pdde.yml', '../../data_pipeline/normas/pdde.yml') {
    return $p if -f $p;
  }
  die "data_pipeline/normas/pdde.yml não encontrado\n";
}

# O manifesto, validado: ids únicos, campos obrigatórios, datas, referências
# de altera/revoga dentro do acervo. Morre com a lista dos problemas.
sub ler_manifesto ($class, $arquivo = undef) {
  $arquivo //= $class->caminho_manifesto;
  my $m = YAML::XS::LoadFile($arquivo);
  my @erros;
  push @erros, 'sem versao' unless ($m->{versao} // '') =~ /^normas-pdde-v\d+$/;
  my @normas = @{ $m->{normas} // [] };
  push @erros, 'sem normas' unless @normas;
  my %id;
  for my $n (@normas) {
    my $q = $n->{id} // '(sem id)';
    push @erros, "id repetido: $q" if $id{$q}++;
    for my $c (qw(id tipo numero ano data_ato orgao ementa url vigencia_de)) {
      push @erros, "$q: sem $c" unless defined $n->{$c} && length $n->{$c};
    }
    push @erros, "$q: data_ato inválida" unless ($n->{data_ato} // '') =~ /^\d{4}-\d{2}-\d{2}$/;
    push @erros, "$q: url não é https://www.gov.br/" unless ($n->{url} // '') =~ m{^https://www\.gov\.br/};
    push @erros, "$q: sem destinações nem geral" unless $n->{geral} || @{ $n->{destinacoes} // [] };
    push @erros, "$q: vigencia_ate antes de vigencia_de" if defined $n->{vigencia_ate} && $n->{vigencia_ate} < ($n->{vigencia_de} // 0);
    push @erros, "$q: base não é lista de dispositivos" if defined $n->{base} && (ref $n->{base} ne 'ARRAY' || grep { ref || !length } @{ $n->{base} });
    push @erros, "$q: consequencia não é lista de dispositivos" if defined $n->{consequencia} && (ref $n->{consequencia} ne 'ARRAY' || grep { ref || !length } @{ $n->{consequencia} });
    push @erros, "$q: ruido não é lista de linhas" if defined $n->{ruido} && (ref $n->{ruido} ne 'ARRAY' || grep { ref || !length } @{ $n->{ruido} });
    $n->{$_} //= [] for qw(altera revoga destinacoes base consequencia ruido);
    $n->{geral} = $n->{geral} ? 1 : 0;
  }
  for my $n (@normas) {
    for my $r (@{ $n->{altera} }, @{ $n->{revoga} }) {
      push @erros, "$n->{id}: referência fora do acervo: $r" unless $id{$r};
    }
  }
  die "manifesto inválido ($arquivo):\n  " . join("\n  ", @erros) . "\n" if @erros;
  return { versao => $m->{versao}, normas => \@normas };
}

# A marca `base` (#840, diretrizes-v2): o trecho cujo dispositivo é um dos
# do manifesto ou fica dentro dele ("Art. 4º" marca "Art. 4º, I" e
# "Art. 4º, § 1º"; "Anexo, 1" marca "Anexo, 1.1.5"), fora as vedações.
# Devolve os itens do manifesto que não acharam trecho (rótulo errado).
sub marcar_base ($class, $trechos, $base) { $class->_marcar($trechos, $base, 'base') }

# A marca `consequencia` (#868): a mesma regra de rótulo; a vedação não conta.
sub marcar_consequencia ($class, $trechos, $itens) { $class->_marcar($trechos, $itens, 'consequencia') }

sub _marcar ($class, $trechos, $itens, $campo) {
  my %achou;
  for my $t (@$trechos) {
    my @p = grep { my $p = $_; $t->{dispositivo} eq $p || index($t->{dispositivo}, "$p,") == 0 || index($t->{dispositivo}, "$p.") == 0 } @$itens;
    $achou{$_}++ for @p;
    $t->{$campo} = (@p && !$t->{vedacao}) ? 1 : 0;
  }
  return [ grep { !$achou{$_} } @$itens ];
}

# --arg marcas=1 (#868): reaplica as marcas do manifesto (base e
# consequência) sobre os trechos já carregados, sem ler o PDF de novo. A
# norma fora do banco fica de fora (avisa); o rótulo sem trecho é erro.
sub reaplicar_marcas ($self, $dbh, $m, $normas) {
  my (@erros, $n_trechos);
  $dbh->begin_work;
  eval {
    for my $n (@$normas) {
      my $tr = $dbh->selectall_arrayref('SELECT ordem, dispositivo, vedacao FROM clean.norma_trecho WHERE norma_id = ? ORDER BY ordem',
        { Slice => {} }, $n->{id});
      unless (@$tr) { $self->log_info("$n->{id}: fora do acervo carregado, sem marcas"); next }
      for my $c ([base => $n->{base}], [consequencia => $n->{consequencia}]) {
        my @sem = @{ $self->_marcar($tr, $c->[1], $c->[0]) };
        push @erros, "$n->{id}: `$c->[0]:` sem trecho: @sem" if @sem;
      }
      my $up = $dbh->prepare('UPDATE clean.norma_trecho SET base = ?, consequencia = ? WHERE norma_id = ? AND ordem = ?');
      $up->execute(($_->{base} ? 1 : 0), ($_->{consequencia} ? 1 : 0), $n->{id}, $_->{ordem}) for @$tr;
      $dbh->do('UPDATE clean.norma SET manifesto_versao = ? WHERE id = ?', undef, $m->{versao}, $n->{id});
      $n_trechos += grep { $_->{base} || $_->{consequencia} } @$tr;
    }
    die join("\n", @erros) . "\n" if @erros;
    $dbh->commit;
    1;
  } or do { my $e = $@; eval { $dbh->rollback }; die "marcas não reaplicadas:\n$e" };
  $self->log_info(sprintf('marcas do %s reaplicadas: %d trechos marcados', $m->{versao}, $n_trechos // 0));
  return $n_trechos // 0;
}

# A situação de cada norma pelo próprio acervo: revogada se outra a revoga,
# alterada se outra a altera. Devolve { id => { situacao, alterada_por, revogada_por } }.
sub situacoes ($class, $normas) {
  my %s = map { ($_->{id} => { situacao => 'vigente', alterada_por => [], revogada_por => [] }) } @$normas;
  for my $n (@$normas) {
    push @{ $s{$_}{alterada_por} }, $n->{id} for @{ $n->{altera} };
    push @{ $s{$_}{revogada_por} }, $n->{id} for @{ $n->{revoga} };
  }
  for my $v (values %s) {
    $v->{situacao} = @{ $v->{revogada_por} } ? 'revogada' : @{ $v->{alterada_por} } ? 'alterada' : 'vigente';
  }
  return \%s;
}

# --- O recorte por dispositivo ---------------------------------------------

my $ORD = qr/(?:º|°|o|ª)?/;
my $RE_ART    = qr/^Art\.?\s*(\d+)\s*$ORD(?:\s*-\s*([A-Z]))?\s*\.?\s*(.*)$/;
my $RE_PAR    = qr/^(?:§\s*(\d+)\s*$ORD(?:\s*-\s*([A-Z]))?|(Par[áa]grafo\s+[úu]nico))\s*[.:\-–—]?\s*(.*)$/i;
my $RE_INC    = qr/^([IVXLC]+)(?:\s*-\s*([A-Z]))?\s*[-–—]\s+(.*)$/;
my $RE_ALI    = qr/^([a-z])\)\s+(.*)$/;
my $RE_ANEXO  = qr/^ANEXO(?:\s+([IVXLC]+|\d+|[ÚU]NICO))?\b/;
my $RE_TITULO = qr/^(?:CAP[ÍI]TULO|SE[ÇC][ÃA]O|Se[çc][ãa]o|T[ÍI]TULO|SUBSE[ÇC][ÃA]O)\s+[IVXLC\d]+/;

# Linhas do PDF que não são da norma: o cabeçalho e o rodapé do DOU e os
# números de página.
my @RUIDO = (
  qr/^DI[ÁA]RIO OFICIAL DA UNI[ÃA]O/i, qr/^Publicado em:/i, qr/^Edi[çc][ãa]o:/i, qr/^Se[çc][ãa]o:\s*\d/i,
  qr/^P[áa]gina:\s*\d/i, qr/^[ÓO]rg[ãa]o:/i, qr/^Este conte[úu]do n[ãa]o substitui/i, qr/^Imprensa Nacional/i,
  qr/^\d{1,3}$/, qr/^P[áa]gina \d+ de \d+$/i, qr/^https?:\/\//,
  # a página do DOU impressa pelo navegador: o título repetido em cada
  # página ("… - DOU - Imprensa Nacional"), a data e a hora da impressão
  # e o contador de páginas ("1/6")
  qr/ - DOU - Imprensa Nacional$/i, qr/^\d{2}\/\d{2}\/\d{4},? \d{2}:\d{2}\b/, qr/^\d+\/\d+$/,
);

# Junta as linhas quebradas pelo PDF num parágrafo por dispositivo e devolve
# os trechos: [{ ordem, dispositivo, artigo, texto }]. O texto de parágrafo,
# inciso e alínea leva o caput do artigo (e o inciso, na alínea) na frente,
# para a busca entender o trecho sozinho. O que vem antes do Art. 1º é a
# ementa ("Preâmbulo"); cada anexo é um trecho só.
sub recortar ($class, $texto, %norma) {
  $texto =~ s/\r//g;
  $texto =~ s/\x{00AD}//g;                 # hífen de quebra invisível
  $texto =~ s/\f/\n/g;
  my @linhas = grep { my $l = $_; !grep { $l =~ $_ } @RUIDO }
               map { s/^\s+|\s+$//gr } split /\n/, $texto;
  @linhas = _so_a_norma(\@linhas, $norma{numero}, $norma{ano}) if $norma{numero} && $norma{ano};
  my (@blocos, $atual);
  my $novo = sub ($tipo, %c) { push @blocos, ($atual = { tipo => $tipo, %c, partes => [] }) };
  $novo->('preambulo');
  my $em_anexo = 0;
  for my $l (@linhas) {
    next unless length $l;
    if ($l =~ $RE_ANEXO && $l !~ /\bdesta Resolu/i && ($l eq uc $l || length $l < 40)) {
      $em_anexo = 1;
      $novo->('anexo', rotulo => 'Anexo' . ($1 ? " $1" : ''));
      push @{ $atual->{partes} }, $l;
      next;
    }
    if (!$em_anexo) {
      if ($l =~ $RE_TITULO) { $novo->('titulo'); next }
      if ($l =~ $RE_ART) {
        my $rot = "Art. $1" . ($1 <= 9 ? 'º' : '') . ($2 ? "-$2" : '');
        $novo->('art', rotulo => $rot);
        push @{ $atual->{partes} }, $3 if length $3;
        next;
      }
      if ($l =~ $RE_PAR) {
        my $rot = $3 ? 'Parágrafo único' : "§ $1" . ($1 <= 9 ? 'º' : '') . ($2 ? "-$2" : '');
        $novo->('par', rotulo => $rot);
        push @{ $atual->{partes} }, $4 if length $4;
        next;
      }
      if ($l =~ $RE_INC && _romano_valido($1)) {
        $novo->('inc', rotulo => $1 . ($2 ? "-$2" : ''));
        push @{ $atual->{partes} }, $3;
        next;
      }
      if ($l =~ $RE_ALI) {
        $novo->('ali', rotulo => $1);
        push @{ $atual->{partes} }, $2;
        next;
      }
      # título em caixa alta entre artigos (ex.: "DAS DISPOSIÇÕES GERAIS")
      if ($l eq uc($l) && $l =~ /\p{Lu}{3}/ && $l !~ /\d/ && $atual->{tipo} ne 'preambulo' && length $l < 80) { $novo->('titulo'); next }
    }
    push @{ $atual->{partes} }, $l;
  }

  my (@trechos, $art, $caput, $par, $par_txt, $inc, $inc_txt);
  for my $b (@blocos) {
    my $txt = _juntar($b->{partes});
    next if $b->{tipo} eq 'titulo';
    if ($b->{tipo} eq 'preambulo') {
      push @trechos, { dispositivo => 'Preâmbulo', artigo => undef, texto => $txt, vedacao => 0 } if length $txt;
      next;
    }
    if ($b->{tipo} eq 'anexo') {
      ($art, $caput, $par, $par_txt, $inc, $inc_txt) = ();
      push @trechos, _itens_do_anexo($b->{rotulo}, $b->{partes}, $txt);
      next;
    }
    if ($b->{tipo} eq 'art') {
      ($art, $caput, $par, $par_txt, $inc, $inc_txt) = ($b->{rotulo}, $txt);
      push @trechos, { dispositivo => $art, artigo => $art, texto => $txt, vedacao => _veda($txt) } if length $txt;
      next;
    }
    next unless $art;                      # dispositivo solto antes do Art. 1º
    next unless length $txt;
    # o inciso depois de um parágrafo é do parágrafo (ex.: "§ 2º É vedada a
    # aplicação … em: I - …"): o rótulo e o contexto são os do parágrafo
    my $pai     = $par ? "$art, $par" : $art;
    my $pai_txt = $par ? "$par. $par_txt" : $caput;
    if ($b->{tipo} eq 'par') {
      ($par, $par_txt, $inc, $inc_txt) = ($b->{rotulo}, $txt);
      push @trechos, { dispositivo => "$art, $par", artigo => $art, texto => _com_contexto($caput, "$par. $txt"), vedacao => _veda($txt) };
    }
    elsif ($b->{tipo} eq 'inc') {
      ($inc, $inc_txt) = ($b->{rotulo}, $txt);
      push @trechos, { dispositivo => "$pai, $inc", artigo => $art, texto => _com_contexto($pai_txt, "$inc - $txt"),
                       vedacao => _veda($txt, $par ? $par_txt : $caput) };
    }
    elsif ($b->{tipo} eq 'ali') {
      my $rot = $inc ? "$pai, $inc, $b->{rotulo}" : "$pai, $b->{rotulo}";
      my $ctx = $inc ? _com_contexto($pai_txt, "$inc - $inc_txt") : $pai_txt;
      push @trechos, { dispositivo => $rot, artigo => $art, texto => _com_contexto($ctx, "$b->{rotulo}) $txt"),
                       vedacao => _veda($txt, $inc ? $inc_txt : (), $par ? $par_txt : $caput) };
    }
  }
  my $i = 0;
  $_->{ordem} = ++$i for @trechos;
  return \@trechos;
}

# O anexo numerado (ex.: "1. ROL EXEMPLIFICATIVO …", "1.1.1. Melhoria de
# tecnologia: a) …", "2.1. Aquisição de arame farpado …") vira um trecho por
# item folha, com o título do anexo e os itens pais na frente: "Anexo, 2.1"
# leva "ROL TAXATIVO DAS PROIBIÇÕES". O anexo inteiro num trecho só (o rol
# de proibições junto do rol de itens permitidos) responde a qualquer
# pergunta e não se cita. Sem itens numerados (tabela de valores,
# formulário), o anexo fica um trecho só, como antes.
my $RE_ITEM = qr/^(\d{1,2}(?:\.\d{1,2}){0,4})\.\s+(\S.*)$/;
sub _itens_do_anexo ($rotulo, $partes, $inteiro) {
  my (@cab, @itens);
  for my $l (@$partes) {
    if ($l =~ $RE_ITEM) { push @itens, { num => $1, partes => [$2] }; next }
    if (@itens) { push @{ $itens[-1]{partes} }, $l } else { push @cab, $l }
  }
  return length $inteiro ? ({ dispositivo => $rotulo, artigo => undef, texto => $inteiro, vedacao => 0 }) : () unless @itens;
  my %texto = map { ($_->{num} => _juntar($_->{partes})) } @itens;
  my $titulo = _juntar(\@cab);
  my @t;
  push @t, { dispositivo => $rotulo, artigo => undef, texto => $titulo, vedacao => 0 } if length $titulo;
  for my $i (0 .. $#itens) {
    my $num = $itens[$i]{num};
    next if $i < $#itens && index($itens[$i + 1]{num}, "$num.") == 0;   # tem filhos: vai como contexto deles
    my @nums = map { join '.', (split /\./, $num)[0 .. $_] } 0 .. (split(/\./, $num) - 2);
    my @pais = map { exists $texto{$_} ? "$_. $texto{$_}" : () } @nums;
    my $ctx = $titulo;
    $ctx = _com_contexto($ctx, $_) for @pais;
    push @t, { dispositivo => "$rotulo, $num", artigo => undef, texto => _com_contexto($ctx, "$num. $texto{$num}"),
               vedacao => _veda($texto{$num}, map { $texto{$_} } grep { exists $texto{$_} } @nums) };
  }
  return @t;
}

# O PDF do DOU pode trazer a página inteira, com outros atos antes e depois
# (a 22/2023 vem com portarias de outros órgãos). Fica do título da norma
# ("RESOLUÇÃO Nº 22, DE 24 DE OUTUBRO DE 2023") até o título do ato seguinte,
# depois do primeiro artigo. Sem o título no texto, fica tudo.
my $RE_ATO = qr/^(?:RESOLU[ÇC][ÃA]O|PORTARIA|DESPACHO|INSTRU[ÇC][ÃA]O NORMATIVA|EDITAL|EXTRATO|DECRETO|DELIBERA[ÇC][ÃA]O|ATO|AVISO|ACÓRDÃO)\b[^a-z]{0,60}N[º°O.]/;
sub _so_a_norma ($linhas, $numero, $ano) {
  my $ini;
  for my $i (0 .. $#$linhas) {
    if ($linhas->[$i] =~ $RE_ATO && $linhas->[$i] =~ /N[º°O.]*\s*0*\Q$numero\E\b/ && $linhas->[$i] =~ /\b\Q$ano\E\b/) { $ini = $i; last }
  }
  return @$linhas unless defined $ini;
  my ($fim, $viu_art) = ($#$linhas, 0);
  for my $i ($ini + 1 .. $#$linhas) {
    $viu_art ||= $linhas->[$i] =~ $RE_ART;
    next if $linhas->[$i] =~ /N[º°O.]*\s*0*\Q$numero\E\b/ && $linhas->[$i] =~ /\b\Q$ano\E\b/;   # o título da própria norma de novo
    if ($viu_art && $linhas->[$i] =~ $RE_ATO) { $fim = $i - 1; last }
  }
  return @{$linhas}[$ini .. $fim];
}

# Os artigos têm de sair em ordem (1º, 2º, 3º…, com o "3º-A" depois do 3º)
# e sem buraco. O PDF do DOU impresso em colunas (a página de jornal) sai do
# pdftotext com o texto embaralhado: melhor recusar a norma do que gravar
# trechos misturados. Devolve a mensagem do problema, ou undef.
sub conferir_ordem ($class, $trechos) {
  my @n = map { /^Art\. (\d+)/ ? 0 + $1 : () } map { $_->{dispositivo} } grep { defined $_->{artigo} && $_->{dispositivo} eq $_->{artigo} } @$trechos;
  return 'nenhum artigo reconhecido' unless @n;
  for my $i (0 .. $#n) {
    my $esperado = $i ? $n[$i - 1] + 1 : 1;
    next if $i && $n[$i] == $n[$i - 1];          # o "Art. 3º-A" depois do 3º
    return "artigos fora de ordem ou com buraco: depois do $n[$i-1] veio o $n[$i]" if $i && $n[$i] != $esperado;
    return "o primeiro artigo é o $n[0]" if !$i && $n[0] != 1;
  }
  return undef;
}

sub _romano_valido ($r) { return $r =~ /^M{0,3}(CM|CD|D?C{0,3})(XC|XL|L?X{0,3})(IX|IV|V?I{0,3})$/ && length $r }

# O texto proíbe? ("É vedada a aplicação …", "sendo vedada …", "ROL
# TAXATIVO DAS PROIBIÇÕES"). Só o texto do próprio dispositivo e o do pai
# direto: o título do anexo ("… E ROL TAXATIVO DAS PROIBIÇÕES") não faz do
# rol de itens permitidos uma vedação.
my $RE_VEDA = qr/\bvedad[oa]s?\b|\bvedaç(?:ão|ões)\b|\bproibid[oa]s?\b|\bproibiç(?:ão|ões)\b/i;
# O nome entre aspas não proíbe ("Fica aprovado o Anexo contendo o 'Rol
# Taxativo das Proibições'" só aprova o anexo).
sub _veda (@textos) {
  return (grep { defined && (s/["“”][^"“”]*["“”]//gr) =~ $RE_VEDA } @textos) ? 1 : 0;
}

sub _com_contexto ($ctx, $txt) { return (defined $ctx && length $ctx) ? "$ctx … $txt" : $txt }

# As linhas de um dispositivo num parágrafo: a palavra partida no fim da
# linha ("recur-" / "sos") volta inteira.
sub _juntar ($partes) {
  my $s = '';
  for my $p (@$partes) {
    if ($s =~ /(\p{L})-$/ && $p =~ /^\p{Ll}/) { $s =~ s/-$//; $s .= $p }
    else { $s .= (length $s ? ' ' : '') . $p }
  }
  $s =~ s/\s+/ /g;
  return $s =~ s/^\s+|\s+$//gr;
}

# --- A carga ------------------------------------------------------------------

# As linhas soltas que não são da norma (#857): o PDF do gov.br da 8/2026
# traz, na margem, o recorte de um aviso ("Con", "Conte", "acessí") que o
# pdftotext põe como linhas próprias no meio dos artigos. O manifesto lista
# as linhas exatas (`ruido:`); só a linha inteira igual sai.
sub sem_ruido ($class, $texto, $ruido = []) {
  return $texto unless @{ $ruido // [] };
  my %r = map { ($_ => 1) } @$ruido;
  return join "\n", grep { my $l = s/^\s+|\s+$//gr; !$r{$l} } split /\n/, $texto, -1;
}

# O texto do PDF (injetável nos testes).
sub extrair_texto ($self, $pdf) {
  open my $fh, '<:raw', $pdf or die "não abriu $pdf: $!\n";
  read $fh, my $cab, 5; close $fh;
  die "$pdf não é PDF (o gov.br devolveu a página? use <link>/\@\@download/file)\n" unless ($cab // '') eq '%PDF-';
  my $out = qx{pdftotext -enc UTF-8 -nopgbrk '$pdf' - 2>/dev/null};
  die "pdftotext falhou em $pdf (o poppler-utils está instalado?)\n" if $? || !length $out;
  return decode('UTF-8', $out);
}

# O PDF da norma: de pdf_dir, se veio, ou baixado pela allowlist.
sub obter_pdf ($self, $n, $args) {
  if (my $dir = $args->{pdf_dir}) {
    my $f = path($dir, "$n->{id}.pdf");
    die "PDF ausente: $f\n" unless -f $f;
    return $self->preservar_raw("$f", $n->{url}, tabelas => [TAB_NORMA, TAB_TRECHO]);
  }
  return $self->download_file($n->{url}, undef, {}, nome => "$n->{id}.pdf", tabelas => [TAB_NORMA, TAB_TRECHO]);
}

sub run ($self, $args = {}) {
  my $m = $self->ler_manifesto($args->{manifesto});
  my @so = $self->arg_lista($args, 'so');
  my %ids = map { ($_->{id} => 1) } @{ $m->{normas} };
  for (@so) { die "norma fora do manifesto: $_\n" unless $ids{$_} }
  my @normas = @so ? grep { my $i = $_->{id}; grep { $_ eq $i } @so } @{ $m->{normas} } : @{ $m->{normas} };
  return $self->reaplicar_marcas($self->app->schema->storage->dbh, $m, \@normas) if $args->{marcas};
  $self->exigir_allowlist($_->{url}) for @normas;
  if ($self->dry_run) { $self->log_info("[DRY-RUN] baixaria $_->{id}: $_->{url}") for @normas; return 0 }

  my $sit = $self->situacoes($m->{normas});
  my $dbh = $self->app->schema->storage->dbh;
  my ($total, @recusadas) = (0);
  for my $n (@normas) {
    my $pdf = $self->obter_pdf($n, $args);
    my ($raw) = grep { $_->{caminho} eq $pdf } @{ $self->raw_manifest };
    my $trechos = $self->recortar($self->sem_ruido($self->extrair_texto($pdf), $n->{ruido}), numero => $n->{numero}, ano => $n->{ano});
    if (my $erro = $self->conferir_ordem($trechos)) {
      # norma recusada: sai do acervo (texto embaralhado não fica nem de uma
      # carga anterior); a carga segue com as outras
      $dbh->do('DELETE FROM clean.norma WHERE id = ?', undef, $n->{id});
      push @recusadas, "$n->{id} ($erro)";
      $self->log_error("$n->{id}: texto recusado: $erro. O PDF é a página de jornal do DOU? Troque a URL pela versão web (in.gov.br).");
      next;
    }
    if (my @sem = (@{ $self->marcar_base($trechos, $n->{base}) }, @{ $self->marcar_consequencia($trechos, $n->{consequencia}) })) {
      # rótulo de `base:` que não acha trecho: a norma não entra (sem a
      # marca, o "há base" dela viraria "não encontrei" sem ninguém ver)
      $dbh->do('DELETE FROM clean.norma WHERE id = ?', undef, $n->{id});
      push @recusadas, "$n->{id} (marca sem trecho: @sem)";
      $self->log_error("$n->{id}: `base:` ou `consequencia:` do manifesto sem trecho: @sem. Confira o rótulo do dispositivo.");
      next;
    }
    $dbh->begin_work;
    eval {
      # o vetor do trecho de texto igual fica (o embedding custa, e no
      # provedor remoto custa dinheiro): só o trecho novo ou mudado volta sem
      my %vetor = map { ($_->[0] => [ $_->[1], $_->[2] ]) } @{ $dbh->selectall_arrayref(
        'SELECT texto, embedding::text, embedding_modelo FROM clean.norma_trecho WHERE norma_id = ? AND embedding IS NOT NULL', undef, $n->{id}) };
      $dbh->do('DELETE FROM clean.norma WHERE id = ?', undef, $n->{id});
      $dbh->do(<<~'SQL', undef,
        INSERT INTO clean.norma (id, tipo, numero, ano, data_ato, orgao, ementa, url_oficial, pagina_oficial, geral,
                                 vigencia_de, vigencia_ate, altera, revoga, arquivo_sha256, lida_em, n_trechos, manifesto_versao)
        VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,now(),?,?)
        SQL
        $n->{id}, $n->{tipo}, $n->{numero}, $n->{ano}, $n->{data_ato}, $n->{orgao}, $n->{ementa}, $n->{url}, $n->{pagina},
        ($n->{geral} ? 1 : 0), $n->{vigencia_de}, $n->{vigencia_ate}, $n->{altera}, $n->{revoga},
        ($raw ? $raw->{sha256} : undef), scalar @$trechos, $m->{versao});
      my $ins = $dbh->prepare(q{INSERT INTO clean.norma_trecho (norma_id, ordem, dispositivo, artigo, texto, vedacao, base, consequencia, embedding, embedding_modelo)
                                VALUES (?,?,?,?,?,?,?,?,?::vector,?)});
      $ins->execute($n->{id}, @{$_}{qw(ordem dispositivo artigo texto)}, ($_->{vedacao} ? 1 : 0), ($_->{base} ? 1 : 0), ($_->{consequencia} ? 1 : 0), @{ $vetor{ $_->{texto} } // [undef, undef] }) for @$trechos;
      my $d = $dbh->prepare('INSERT INTO clean.norma_destinacao (norma_id, padrao, exercicio_de, exercicio_ate) VALUES (?,?,?,?)');
      $d->execute($n->{id}, $_, $n->{vigencia_de}, $n->{vigencia_ate}) for @{ $n->{destinacoes} };
      $dbh->commit;
      1;
    } or do { my $e = $@; eval { $dbh->rollback }; die $e };
    $total += @$trechos;
    $self->log_info(sprintf('%s: %d trechos (%d artigos)', $n->{id}, scalar @$trechos, scalar(grep { ($_->{dispositivo} // '') eq ($_->{artigo} // '') } @$trechos)));
  }
  # a situação vale para o acervo inteiro (uma norma nova pode alterar uma já carregada)
  my $up = $dbh->prepare('UPDATE clean.norma SET situacao = ?, alterada_por = ?, revogada_por = ? WHERE id = ?');
  $up->execute(@{ $sit->{$_} }{qw(situacao alterada_por revogada_por)}, $_) for keys %$sit;

  die sprintf("%d norma(s) recusada(s): %s\n", scalar @recusadas, join('; ', @recusadas)) if @recusadas && @recusadas == @normas;
  $self->log_error(sprintf('normas recusadas (fora da carga): %s', join('; ', @recusadas))) if @recusadas;
  # a carga troca os trechos: o embedding (#839) é refeito à parte
  my ($sem_vetor) = $dbh->selectrow_array('SELECT count(*) FROM clean.norma_trecho WHERE embedding IS NULL');
  $self->log_info("$sem_vetor trechos sem embedding: rode --job=NormasPddeEmbed") if $sem_vetor;
  my $cob = $self->cobertura($dbh);
  $self->log_info(sprintf('cobertura %s: %d de %d destinações com norma; sem norma: %s',
    $cob->{exercicio} // '—', $cob->{com_norma}, $cob->{n}, join('; ', map { "$_->{destinacao} ($_->{escolas} escolas)" } @{ $cob->{sem_norma} }) || 'nenhuma'));
  $self->upsert_metadata(TAB_NORMA, 'data_pipeline/normas/pdde.yml', 'https://www.gov.br/fnde/pt-br/acesso-a-informacao/legislacao', 'Texto oficial (domínio público, Lei 9.610/98 art. 8º, IV)',
    scalar @normas,
    sprintf('Normas do PDDE (%s): %d normas lidas, %d trechos por dispositivo%s. Destinações do PDDE Info %s com norma ligada: %d de %d (#838).',
      $m->{versao}, @normas - @recusadas, $total, (@recusadas ? '; recusadas: ' . join('; ', @recusadas) : ''),
      $cob->{exercicio} // '—', $cob->{com_norma}, $cob->{n}));
  return $total;
}

# As destinações do PDDE Info do último exercício com e sem norma ligada pelo
# padrão da destinação (a norma geral sem padrão vale para todas e não conta).
sub cobertura ($class, $dbh, $exercicio = undef) {
  ($exercicio) = $dbh->selectrow_array('SELECT max(ano) FROM clean.pdde_fnde_repasse') unless defined $exercicio;
  return { exercicio => undef, n => 0, com_norma => 0, sem_norma => [], com => [] } unless $exercicio;
  my $rows = $dbh->selectall_arrayref(<<~'SQL', { Slice => {} }, $exercicio);
    SELECT r.destinacao, count(DISTINCT r.codigo_inep)::int AS escolas,
           array_remove(array_agg(DISTINCT d.norma_id), NULL) AS normas
      FROM clean.pdde_fnde_repasse r
      LEFT JOIN clean.norma_destinacao d
             ON r.destinacao LIKE d.padrao AND r.ano >= d.exercicio_de AND (d.exercicio_ate IS NULL OR r.ano <= d.exercicio_ate)
     WHERE r.ano = ?
     GROUP BY r.destinacao
     ORDER BY escolas DESC, r.destinacao
    SQL
  my @com = grep { @{ $_->{normas} } } @$rows;
  my @sem = grep { !@{ $_->{normas} } } @$rows;
  return { exercicio => 0 + $exercicio, n => scalar @$rows, com_norma => scalar @com, com => \@com, sem_norma => \@sem };
}

1;
