#!/bin/bash
set -e
A="$1"; OUT="$2"; X=1.5; FPS=30
F=/usr/share/fonts/opentype/inter/InterDisplay-Medium.otf
FI=/usr/share/fonts/opentype/inter/InterDisplay-MediumItalic.otf
# name start end
SEGS=("cover 0 16" "s1 16 40" "s2 40 82" "s3 82 158" "s4 158 194" "cover 194 207.3")
i=0
for s in "${SEGS[@]}"; do
  set -- $s; img=$1; st=$2; en=$3
  d=$(python3 -c "print($en-$st+($X if $i<5 else 0))")
  n=$(python3 -c "print(int($d*$FPS)+1)")
  dir=$(( i % 2 ))
  if [ $dir = 0 ]; then Z="1.0+0.12*on/$n"; else Z="1.12-0.12*on/$n"; fi
  if [ "$img" = cover ]; then
    BASE="[0:v]scale=1920:1920,crop=1920:1080,boxblur=30:3,eq=brightness=-0.25[b];[1:v]scale=640:640[c];[b][c]overlay=(W-w)/2:100,scale=3840:2160,zoompan=z='$Z':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=$n:s=1920x1080:fps=$FPS"
    if [ $i = 0 ]; then
      TXT="drawtext=fontfile=$F:textfile=lyrics/t.txt:fontsize=64:fontcolor=white:x=(w-tw)/2:y=780:alpha='min(1,max(0,(t-2)/2))':shadowcolor=black@0.7:shadowx=2:shadowy=2,drawtext=fontfile=$FI:textfile=lyrics/st.txt:fontsize=30:fontcolor=0xF7D6EE:x=(w-tw)/2:y=865:alpha='min(1,max(0,(t-3)/2))'"
    else
      TXT="drawtext=fontfile=$F:textfile=lyrics/t.txt:fontsize=64:fontcolor=white:x=(w-tw)/2:y=780:shadowcolor=black@0.7:shadowx=2:shadowy=2,drawtext=fontfile=$FI:textfile=lyrics/st.txt:fontsize=30:fontcolor=0xF7D6EE:x=(w-tw)/2:y=865,fade=t=out:st=$(python3 -c "print($d-3)"):d=3"
    fi
    IN="-loop 1 -i scenes/cover.png -loop 1 -i scenes/cover.png"
  else
    k=${img#s}
    BASE="[0:v]scale=3840:2160,zoompan=z='$Z':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=$n:s=1920x1080:fps=$FPS"
    TXT="drawbox=y=ih-300:w=iw:h=300:color=black@0.45:t=fill,drawtext=fontfile=$F:textfile=lyrics/p$k.txt:fontsize=44:line_spacing=14:fontcolor=white:x=(w-tw)/2:y=h-280:alpha='min(1,max(0,(t-2)/1.5))':shadowcolor=black@0.8:shadowx=2:shadowy=2,drawtext=fontfile=$FI:textfile=lyrics/e$k.txt:fontsize=32:line_spacing=10:fontcolor=0xF7D6EE:x=(w-tw)/2:y=h-140:alpha='min(1,max(0,(t-3)/1.5))'"
    IN="-loop 1 -i scenes/$img.png"
    if [ -f clips/a$k.mp4 ]; then
      if [ ! -f pp$k.mp4 ]; then
        ffmpeg -y -loglevel error -i clips/a$k.mp4 -filter_complex "[0:v]scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080,fps=$FPS,split[f][r0];[r0]reverse[r];[f][r]concat=n=2:v=1[v]" -map "[v]" -an -c:v libx264 -preset veryfast -crf 16 pp$k.mp4
      fi
      IN="-stream_loop -1 -i pp$k.mp4"
      BASE="[0:v]setpts=PTS-STARTPTS"
    fi
  fi
  ffmpeg -y -loglevel error $IN -filter_complex "$BASE,$TXT,format=yuv420p[v]" -map "[v]" -t $d -r $FPS -c:v libx264 -preset veryfast -crf 18 seg$i.mp4
  echo "seg$i done ($img, ${d}s)"
  i=$((i+1))
done
# xfade chain
FC=""; prev="[0:v]"; off=0
STARTS=(0 16 40 82 158 194)
for j in 1 2 3 4 5; do
  o=${STARTS[$j]}
  FC+="$prev[$j:v]xfade=transition=fade:duration=$X:offset=$o[x$j];"; prev="[x$j]"
done
ffmpeg -y -loglevel error -stats -i seg0.mp4 -i seg1.mp4 -i seg2.mp4 -i seg3.mp4 -i seg4.mp4 -i seg5.mp4 -i "$A" \
 -filter_complex "${FC%;}" -map "[x5]" -map 6:a -c:v libx264 -preset veryfast -crf 19 -c:a aac -b:a 192k -shortest -movflags +faststart "$OUT"
