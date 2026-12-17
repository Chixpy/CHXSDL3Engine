# Bundled test fonts

`DejaVuSansCondensed.ttf` is an unmodified copy of the DejaVu Sans Condensed
font (DejaVu fonts, derived from Bitstream Vera and Arev fonts). It is used by
the TTF tests (`TestFontTTF.pas` and `TestFontTTFVisual.pas`) through the copy
in `Tests/bin/Fonts/`, so they do not depend on system fonts or the current
working directory.

See `DejaVu-LICENSE.txt` for the font copyright notices and redistribution
terms.

`font8x8.bmp` is a 128x48 black-and-white 8x8 glyph atlas (16 columns, glyphs
32..127) generated from the `SDL_gfx` font data bundled with SDL3-for-Pascal
(Zlib license, see `../Licenses/SDL3-for-Pascal.txt`). `font8x8_color.bmp` is
the same atlas with each glyph cell colored in a distinct hue, used to test
the color variant and color-key behavior. Both are copied to `Tests/bin/Fonts/`
and used by `TestComponents.pas`, `TestFontBitmapVisual.pas` and the bitmap
headless tests.
