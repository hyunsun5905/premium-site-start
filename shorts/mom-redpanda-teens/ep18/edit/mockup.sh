#!/bin/bash
# EP18 free mockup: stills + real singing/whistle audio + badges/captions (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf; S=../assets
shot(){ Z="1+0.0006*on"; [ $2 = A ] && Z=1  # wide shot stays full so the son's room isn't cut
  ffmpeg -v error -y -loop 1 -framerate 30 -t $3 -i $S/frame_$2.png -vf "scale=2160:3840:flags=lanczos,zoompan=z='$Z':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,setsar=1,format=yuv420p" -c:v libx264 -crf 18 tmp/m$1.mp4; }
SH=( "A 0 3.0" "B 3.0 2.4" "C 5.4 1.08" "A 6.48 3.72" "B 10.2 1.2" "C 11.4 1.4" "B 12.8 1.8" "C 14.6 1.4" "A 16.0 4.8" )
L=""; i=0; for s in "${SH[@]}"; do read f t d <<<"$s"; i=$((i+1)); shot $i $f $d; L+=" -i tmp/m$i.mp4"; done
ffmpeg -v error -y $L -filter_complex "concat=n=$i:v=1[v]" -map "[v]" -c:v libx264 -crf 18 -pix_fmt yuv420p tmp/mbase.mp4
BAD=( "t_night|0|3.0|90" "song1|0|3.0|255" "x2|4.3|6.48|90" "slow|6.48|9.94|90" "song2|10.2|12.8|90" "x2|10.2|12.8|255" "song3|12.8|16.0|90" )
CAPS=( "너희… 공부하는 거 맞지?|16.3|18.4" "(.......)|18.8|20.8" )
IN="-i tmp/mbase.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e y <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:$y:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/mcap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/mcap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -i tmp/mock_audio.wav -filter_complex "$FC" -map "[out]" -map $((k+1)):a -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest ep18_mockup.mp4
