#!/bin/bash
# Builds filee-test-dvd.iso: title 1 a 15 s warning, title 2 a 3-minute film with English and French audio,
# English DVD subtitles and six chapters. Unprotected.
set -e
mkdir -p work && cd work
ffmpeg -v error -f lavfi -i "testsrc2=size=720x576:rate=25:duration=15" -f lavfi -i "sine=frequency=440:duration=15" \
  -target pal-dvd -aspect 16:9 warning.mpg
ffmpeg -v error -f lavfi -i "testsrc=size=720x576:rate=25:duration=180" \
  -f lavfi -i "sine=frequency=330:duration=180" -f lavfi -i "sine=frequency=550:duration=180" \
  -map 0:v -map 1:a -map 2:a -target pal-dvd -aspect 16:9 film-raw.mpg
printf '1\n00:00:02,000 --> 00:00:20,000\nHello, this is an English subtitle\n\n2\n00:01:00,000 --> 00:01:20,000\nSecond line\n' > en.srt
mkdir -p ~/.spumux && cp /usr/share/fonts/truetype/dejavu/DejaVuSans.ttf ~/.spumux/
spumux -s0 ../spu.xml < film-raw.mpg > film.mpg
VIDEO_FORMAT=PAL dvdauthor -x ../dvd.xml
xorriso -as mkisofs -dvd-video -V FILEE_TEST -o ../filee-test-dvd.iso dvd
ls -la ../filee-test-dvd.iso dvd/VIDEO_TS
