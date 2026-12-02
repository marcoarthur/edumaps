package EduMaps::Util::Xlsx;
use Mojo::Base -strict, -signatures;
use utf8;
use IO::Uncompress::Unzip qw(unzip $UnzipError);
use Encode qw(decode);

# #729: leitor mínimo de .xlsx (ZIP + XML), sem dependência nova. Lê UMA
# aba (por padrão a primeira, xl/worksheets/sheet1.xml) e os sharedStrings,
# e devolve as linhas como arrayrefs indexadas pela coluna (A=0, B=1, …).
# Não lê fórmulas, estilos nem as outras abas — de propósito: o relatório do
# PDDE Info traz na aba 2 contas bancárias e saldos, que não são carregados.

sub _membro ($arquivo, $nome) {
  my $out;
  unzip($arquivo => \$out, Name => $nome) or return undef;
  return decode('UTF-8', $out);
}

my %ENT = (amp => '&', lt => '<', gt => '>', quot => '"', apos => "'");
sub _texto ($s) {
  $s =~ s/&(amp|lt|gt|quot|apos);/$ENT{$1}/g;
  $s =~ s/&#x([0-9a-fA-F]+);/chr(hex $1)/ge;
  $s =~ s/&#(\d+);/chr($1)/ge;
  return $s;
}

sub _col ($ref) {
  my ($letras) = $ref =~ /^([A-Z]+)/ or return undef;
  my $n = 0;
  $n = $n * 26 + (ord($_) - 64) for split //, $letras;
  return $n - 1;
}

sub _strings ($arquivo) {
  my $xml = _membro($arquivo, 'xl/sharedStrings.xml') // return [];
  my @ss;
  while ($xml =~ m{<si>(.*?)</si>}gs) {
    my $si = $1;
    my $t = '';
    $t .= _texto($1) while $si =~ m{<t(?:\s[^>]*)?>(.*?)</t>}gs;
    push @ss, $t;
  }
  return \@ss;
}

# linhas($arquivo, aba => 1) -> [ [col0, col1, ...], ... ] (linhas vazias no
# meio viram []; a posição da linha no array é o número da linha - 1).
sub linhas ($class, $arquivo, %o) {
  my $aba = $o{aba} // 1;
  my $xml = _membro($arquivo, "xl/worksheets/sheet$aba.xml")
    // die "Xlsx: aba $aba ausente em $arquivo: $UnzipError\n";
  my $ss = _strings($arquivo);
  my @out;
  while ($xml =~ m{<row\b([^>]*?)(?:/>|>(.*?)</row>)}gs) {
    my ($attr, $corpo) = ($1, $2 // '');
    my ($r) = $attr =~ /\br="(\d+)"/;
    my @l;
    while ($corpo =~ m{<c\b([^>]*?)(?:/>|>(.*?)</c>)}gs) {
      my ($ca, $cc) = ($1, $2 // '');
      my ($ref) = $ca =~ /\br="([A-Z]+\d+)"/;
      my ($t)   = $ca =~ /\bt="([^"]+)"/;
      my $i = defined $ref ? _col($ref) : scalar @l;
      my $v;
      if (($t // '') eq 'inlineStr') {
        $v = '';
        $v .= _texto($1) while $cc =~ m{<t(?:\s[^>]*)?>(.*?)</t>}gs;
      }
      elsif ($cc =~ m{<v>(.*?)</v>}s) {
        $v = ($t // '') eq 's' ? $ss->[$1] : _texto($1);
      }
      $l[$i] = $v;
    }
    $out[ (defined $r ? $r : scalar(@out) + 1) - 1 ] = \@l;
  }
  $_ //= [] for @out;
  return \@out;
}

1;
