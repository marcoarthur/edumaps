# t/02-models/mural_imagem.t
# #980 (rodada PZ, PZ-04): a conferência da imagem do Mural no servidor, sem
# biblioteca de imagem: o formato pelos bytes, as dimensões e os metadados
# (o GPS do EXIF) fora do arquivo publicado.
use lib qw(t/lib lib);
use Test2::V0;
use ImagemTeste qw(jpeg_com_gps webp_com_exif);
use EduMaps::Model::Mural::Imagem;

my $I = 'EduMaps::Model::Mural::Imagem';

subtest 'JPEG: as dimensões e o EXIF fora' => sub {
  my $b = jpeg_com_gps(1200, 800);
  is $I->inspecionar($b), { mime => 'image/jpeg', ext => 'jpg', largura => 1200, altura => 800 };
  my $c = $I->conferir($b);
  ok !$c->{erro}, 'aceita';
  is [ @{$c}{qw(largura altura mime)} ], [ 1200, 800, 'image/jpeg' ];
  unlike $c->{bytes}, qr/GPS|Exif|ICC_PROFILE|comentario/, 'sem o EXIF, o ICC e o comentário';
  like $c->{bytes}, qr/JFIF/, 'o APP0 fica';
  like $c->{bytes}, qr/dados da imagem/, 'os dados da imagem ficam';
  is substr($c->{bytes}, -2), "\xFF\xD9", 'termina no EOI';
  is $c->{tamanho}, length $c->{bytes};
  is $I->inspecionar($c->{bytes})->{largura}, 1200, 'a limpa continua legível';
};

subtest 'WebP: as dimensões e o EXIF e o XMP fora' => sub {
  my $b = webp_com_exif(1600, 900);
  is $I->inspecionar($b), { mime => 'image/webp', ext => 'webp', largura => 1600, altura => 900 };
  my $c = $I->conferir($b);
  ok !$c->{erro}, 'aceita';
  unlike $c->{bytes}, qr/GPS|EXIF|XMP/, 'sem os blocos de metadados';
  is ord(substr $c->{bytes}, 20, 1) & 0x0C, 0, 'as marcas de EXIF e XMP do VP8X apagadas';
  is unpack('V', substr $c->{bytes}, 4, 4), length($c->{bytes}) - 8, 'o tamanho do RIFF certo';
};

subtest 'recusa' => sub {
  like $I->conferir("GIF89a" . ('x' x 100))->{erro}, qr/não é uma imagem JPEG ou WebP/, 'outro formato';
  like $I->conferir("\x89PNG\r\n\x1a\n" . ('x' x 100))->{erro}, qr/não é uma imagem JPEG ou WebP/, 'PNG';
  like $I->conferir('<svg onload="alert(1)">')->{erro}, qr/não é uma imagem/, 'SVG (script)';
  like $I->conferir(jpeg_com_gps(2400, 1600))->{erro}, qr/1600 pixels/, 'grande demais';
  like $I->conferir(jpeg_com_gps(640, 120))->{erro}, qr/pequena demais/, 'pequena demais';
  like $I->conferir(jpeg_com_gps(800, 600, 'x' x (610 * 1024)))->{erro}, qr/600 KB/, 'passa de 600 KB';
  like $I->conferir("\xFF\xD8\xFF\xE0\x00\x10JFIF")->{erro}, qr/JPEG inválido/, 'JPEG truncado';
  like $I->conferir('')->{erro}, qr/vazio/;
};

done_testing;
