package ImagemTeste;
use strict;
use warnings;
use Exporter 'import';
our @EXPORT_OK = qw(jpeg_com_gps webp_com_exif);

# #980: imagens mínimas, montadas byte a byte, para os testes do Mural. Não são
# fotos decodificáveis: têm só a estrutura que o servidor confere (o formato,
# as dimensões e os blocos de metadados), com um EXIF de GPS de mentira.

sub _seg { my ($m, $d) = @_; return "\xFF" . chr($m) . pack('n', 2 + length $d) . $d }

sub jpeg_com_gps {
  my ($w, $h, $extra) = @_;
  return "\xFF\xD8"
    . _seg(0xE0, "JFIF\0\x01\x01\0\0\x01\0\x01\0\0")
    . _seg(0xE1, "Exif\0\0GPS -25.4284,-49.2733 latitude longitude")
    . _seg(0xE2, "ICC_PROFILE\0perfil")
    . _seg(0xFE, 'comentario com GPS')
    . _seg(0xDB, "\0" . ("\x01" x 64))
    . _seg(0xC0, pack('C n n C', 8, $h, $w, 3) . "\x01\x22\0\x02\x11\x01\x03\x11\x01")
    . _seg(0xDA, "\x03\x01\0\x02\x11\x03\x11\0\x3F\0")
    . ('dados da imagem ' x 20) . ($extra // '')
    . "\xFF\xD9";
}

sub _chunk { my ($id, $d) = @_; return $id . pack('V', length $d) . $d . (length($d) % 2 ? "\0" : '') }

sub webp_com_exif {
  my ($w, $h) = @_;
  my $x = sub { my $v = shift() - 1; pack('C3', $v & 0xFF, ($v >> 8) & 0xFF, ($v >> 16) & 0xFF) };
  my $corpo = _chunk('VP8X', pack('C', 0x08 | 0x04) . "\0\0\0" . $x->($w) . $x->($h))
    . _chunk('VP8 ', "\x10\x02\x00\x9D\x01\x2A" . pack('vv', $w, $h) . ('quadro' x 10))
    . _chunk('EXIF', 'GPS -25.4284,-49.2733')
    . _chunk('XMP ', '<x:xmpmeta>GPS</x:xmpmeta>');
  return 'RIFF' . pack('V', 4 + length $corpo) . 'WEBP' . $corpo;
}

1;
