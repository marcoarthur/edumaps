package EduMaps::Model::Mural::Imagem;
use Mojo::Base -strict, -signatures;
use utf8;

# #980 (rodada PZ, PZ-04): a conferência da imagem do Mural no servidor, em
# Perl puro (o backend não tem biblioteca de imagem).
#
# O navegador já reduz a foto (até 1600 px, JPEG ou WebP), o que apaga o EXIF.
# O servidor não confia nisso:
#   * o formato pelos bytes (JPEG ou WebP; o nome e o Content-Type não contam);
#   * as dimensões, lidas do próprio arquivo (SOF do JPEG; VP8, VP8L ou VP8X);
#   * os metadados que restarem saem: no JPEG, os segmentos APP1 a APP15 (EXIF
#     com o GPS, XMP, ICC, IPTC) e os comentários; no WebP, os blocos EXIF e
#     XMP (e as marcas deles no VP8X).
# O arquivo publicado é o resultado de limpar(), nunca o enviado.

our $MAX_BYTES = 600 * 1024;
our $MAX_LADO  = 1600;
our $MIN_LADO  = 200;

# { mime, ext, largura, altura } ou { erro }.
sub inspecionar ($class, $b) {
  return { erro => 'Arquivo vazio.' } unless defined $b && length $b;
  if (substr($b, 0, 3) eq "\xFF\xD8\xFF") {
    my ($w, $h) = _jpeg_dim($b);
    return { erro => 'JPEG inválido (sem as dimensões).' } unless $w && $h;
    return { mime => 'image/jpeg', ext => 'jpg', largura => $w, altura => $h };
  }
  if (length $b >= 30 && substr($b, 0, 4) eq 'RIFF' && substr($b, 8, 4) eq 'WEBP') {
    my ($w, $h) = _webp_dim($b);
    return { erro => 'WebP inválido (sem as dimensões).' } unless $w && $h;
    return { mime => 'image/webp', ext => 'webp', largura => $w, altura => $h };
  }
  return { erro => 'O arquivo não é uma imagem JPEG ou WebP.' };
}

# A imagem sem os metadados (os mesmos pixels). undef se não reconhece.
sub limpar ($class, $b) {
  return _jpeg_limpo($b) if substr($b, 0, 3) eq "\xFF\xD8\xFF";
  return _webp_limpo($b) if substr($b, 0, 4) eq 'RIFF' && substr($b, 8, 4) eq 'WEBP';
  return undef;
}

# A conferência completa: { bytes, mime, ext, largura, altura, tamanho } ou { erro }.
sub conferir ($class, $b) {
  return { erro => 'A imagem passa de 600 KB. O EduMaps reduz a foto antes de enviar; tente de novo pela tela do Mural.' }
    if length($b // '') > $MAX_BYTES;
  my $i = $class->inspecionar($b);
  return $i if $i->{erro};
  my ($lado_max, $lado_min) = ($i->{largura} > $i->{altura} ? @{$i}{qw(largura altura)} : @{$i}{qw(altura largura)});
  return { erro => "A imagem passa de $MAX_LADO pixels no lado maior." } if $lado_max > $MAX_LADO;
  return { erro => "A imagem é pequena demais (menos de $MIN_LADO pixels no lado menor)." } if $lado_min < $MIN_LADO;
  my $limpa = $class->limpar($b) // return { erro => 'Não foi possível ler a imagem.' };
  my $j = $class->inspecionar($limpa);
  return { erro => 'Não foi possível ler a imagem.' } if $j->{erro} || $j->{largura} != $i->{largura} || $j->{altura} != $i->{altura};
  return { %$i, bytes => $limpa, tamanho => length $limpa };
}

# ---------------------------------------------------------------------------
# JPEG: os segmentos até o SOS (o início dos dados da imagem)
# ---------------------------------------------------------------------------

# [ [marcador, bytes do segmento inteiro], ... ] e o resto (do SOS ao fim).
sub _jpeg_segmentos ($b) {
  my ($p, @seg) = (2);
  my $n = length $b;
  while ($p + 4 <= $n) {
    return unless ord(substr $b, $p, 1) == 0xFF;
    my $m = ord substr $b, $p + 1, 1;
    if ($m == 0xFF) { $p++; next }                                  # preenchimento
    if ($m == 0x01 || ($m >= 0xD0 && $m <= 0xD7)) { push @seg, [ $m, substr $b, $p, 2 ]; $p += 2; next }
    return (\@seg, substr $b, $p) if $m == 0xDA || $m == 0xD9;       # SOS ou EOI
    my $len = unpack 'n', substr $b, $p + 2, 2;
    return if $len < 2 || $p + 2 + $len > $n;
    push @seg, [ $m, substr $b, $p, 2 + $len ];
    $p += 2 + $len;
  }
  return;
}

sub _jpeg_dim ($b) {
  my ($seg) = _jpeg_segmentos($b) or return;
  for my $s (@$seg) {
    my $m = $s->[0];
    next unless $m >= 0xC0 && $m <= 0xCF && $m != 0xC4 && $m != 0xC8 && $m != 0xCC;
    return if length $s->[1] < 9;
    my ($h, $w) = unpack 'nn', substr $s->[1], 5, 4;
    return ($w, $h);
  }
  return;
}

# Fica o que a imagem precisa para ser desenhada; saem APP1..APP15 e COM.
sub _jpeg_limpo ($b) {
  my ($seg, $resto) = _jpeg_segmentos($b) or return undef;
  return "\xFF\xD8" . join('', map { $_->[1] } grep { !(($_->[0] >= 0xE1 && $_->[0] <= 0xEF) || $_->[0] == 0xFE) } @$seg) . $resto;
}

# ---------------------------------------------------------------------------
# WebP: os blocos do RIFF
# ---------------------------------------------------------------------------

sub _webp_blocos ($b) {
  my ($riff) = unpack 'V', substr $b, 4, 4;
  my $fim = 8 + $riff;
  $fim = length $b if $fim > length $b;
  my ($p, @bl) = (12);
  while ($p + 8 <= $fim) {
    my ($id, $len) = (substr($b, $p, 4), unpack 'V', substr $b, $p + 4, 4);
    my $tot = 8 + $len + ($len % 2);
    return if $p + 8 + $len > length $b;
    push @bl, [ $id, substr $b, $p, ($p + $tot > length $b ? 8 + $len : $tot) ];
    $p += $tot;
  }
  return \@bl;
}

sub _webp_dim ($b) {
  my $bl = _webp_blocos($b) or return;
  for my $c (@$bl) {
    my ($id, $d) = ($c->[0], substr $c->[1], 8);
    if ($id eq 'VP8X' && length $d >= 10) {
      my @w = unpack 'C3', substr $d, 4, 3;
      my @h = unpack 'C3', substr $d, 7, 3;
      return (1 + ($w[0] | $w[1] << 8 | $w[2] << 16), 1 + ($h[0] | $h[1] << 8 | $h[2] << 16));
    }
    if ($id eq 'VP8 ' && length $d >= 10 && substr($d, 3, 3) eq "\x9D\x01\x2A") {
      my ($w, $h) = unpack 'vv', substr $d, 6, 4;
      return ($w & 0x3FFF, $h & 0x3FFF);
    }
    if ($id eq 'VP8L' && length $d >= 5 && ord(substr $d, 0, 1) == 0x2F) {
      my $v = unpack 'V', substr $d, 1, 4;
      return (1 + ($v & 0x3FFF), 1 + (($v >> 14) & 0x3FFF));
    }
  }
  return;
}

# Saem os blocos EXIF e XMP; no VP8X, as marcas deles (bits 3 e 2).
sub _webp_limpo ($b) {
  my $bl = _webp_blocos($b) or return undef;
  my $corpo = join '', map {
    my ($id, $raw) = @$_;
    if ($id eq 'VP8X') { my $f = ord substr $raw, 8, 1; substr($raw, 8, 1) = chr($f & ~0x0C) }
    $raw;
  } grep { $_->[0] ne 'EXIF' && $_->[0] ne 'XMP ' } @$bl;
  return 'RIFF' . pack('V', 4 + length $corpo) . 'WEBP' . $corpo;
}

1;
