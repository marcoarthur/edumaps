package XlsxFixture;
# #729: monta um .xlsx mínimo (ZIP + XML) para os testes do leitor e do job
# do PDDE Info. Células como inlineStr (texto) ou número; aceita várias abas.
use strict;
use warnings;
use utf8;
use IO::Compress::Zip qw(zip $ZipError);
use Encode qw(encode);

sub _esc { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s }

sub _col { my $n = shift; my $s = ''; $n++; while ($n) { my $r = ($n - 1) % 26; $s = chr(65 + $r) . $s; $n = int(($n - 1) / 26) } $s }

# escrever($arquivo, [ [linha1...], [linha2...] ], [aba2...]) — cada aba é
# um arrayref de linhas; undef pula a célula. Linha índice 0 = linha 1.
sub escrever {
  my ($arquivo, @abas) = @_;
  my %m;
  my $i = 0;
  for my $aba (@abas) {
    $i++;
    my $rows = '';
    for my $r (0 .. $#$aba) {
      my $cells = '';
      my $l = $aba->[$r] // [];
      for my $c (0 .. $#$l) {
        my $v = $l->[$c];
        next unless defined $v;
        my $ref = _col($c) . ($r + 1);
        $cells .= $v =~ /^-?\d+(?:\.\d+)?$/
          ? qq{<c r="$ref"><v>$v</v></c>}
          : qq{<c r="$ref" t="inlineStr"><is><t>} . _esc($v) . q{</t></is></c>};
      }
      $rows .= qq{<row r="} . ($r + 1) . qq{">$cells</row>} if length $cells;
    }
    $m{"xl/worksheets/sheet$i.xml"} = qq{<?xml version="1.0" encoding="UTF-8"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>$rows</sheetData></worksheet>};
  }
  my $first = 1;
  for my $nome (sort keys %m) {
    zip(\encode('UTF-8', $m{$nome}) => $arquivo, Name => $nome, ($first ? () : (Append => 1))) or die "zip: $ZipError";
    $first = 0;
  }
  return $arquivo;
}

1;
