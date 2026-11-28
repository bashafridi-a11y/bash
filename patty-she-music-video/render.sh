#!/bin/bash
# usage: render.sh <audio> <out> [extra ffmpeg input opts e.g. "-ss 60 -t 8"]
A="$1"; OUT="$2"; shift 2
FONT=/usr/share/fonts/opentype/inter/InterDisplay-Medium.otf
[ -f "$FONT" ] || FONT=$(fc-list | grep -m1 -i "inter" | cut -d: -f1)
ffmpeg -y -loglevel error -stats "$@" -i "$A" -loop 1 -framerate 30 -i scenes/cover.png -filter_complex "
[1:v]scale=1920:1920,crop=1920:1080,boxblur=30:3,eq=brightness=-0.25:saturation=1.2,
 zoompan=z='1.0+0.04*sin(on/300)':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=1920x1080:fps=30[bg];
[1:v]scale=620:620,pad=640:640:10:10:color=white@0.15[art];
[0:a]asplit=2[a1][aout];
[a1]showwaves=s=1920x220:mode=cline:rate=30:scale=sqrt:colors=white|white,format=rgba,colorchannelmixer=aa=0.85[wave];
[bg][art]overlay=(W-w)/2:110:shortest=1[v1];
[v1][wave]overlay=0:H-h-10:shortest=1[v2];
[v2]drawtext=fontfile=$FONT:text='patty she':fontsize=54:fontcolor=white:x=(w-tw)/2:y=772:shadowcolor=black@0.6:shadowx=2:shadowy=2,
 drawtext=fontfile=$FONT:text='bashafridi':fontsize=28:fontcolor=0xF7D6EE:x=(w-tw)/2:y=838,format=yuv420p[v]
" -map "[v]" -map "[aout]" -c:v libx264 -preset veryfast -crf 20 -c:a aac -b:a 192k -shortest -movflags +faststart "$OUT"
