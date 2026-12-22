#!/bin/bash
# EP18 v5: real whistle from recordings; v4b: no speed badges; v4 (만찬가 1.7x longer, 연애의 조건 normal speed longer; reused B/C as punch-ins); was final edit: Veo clips (A1 padlock patched) + real singing/whistle audio + badges/captions
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf; C=../clips
ATA="atadenoise=0a=0.08:0b=0.16:1a=0.08:1b=0.16:s=7"  # calms Veo fur shimmer without ghosting
VF0="$ATA,scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
cut(){ ffmpeg -v error -y -ss $3 -t $4 -i $C/$2 -vf "${5:+$5,}$VF0" -an -c:v libx264 -crf 14 tmp/$1.mp4; }
PI="crop=576:1024:72:40"     # punch-in so reused B/C footage reads as a new angle
cut g1 A1_fix.mp4 0 3.0
cut g2 B.mp4 0 2.2          # B after 2.2s turns to face the camera
cut g3 C.mp4 0.75 2.8
cut g4 A1_fix.mp4 2.4 3.6   # their stop at A1 5.0s = timeline 10.6s
cut g5 B.mp4 1.0 1.2 $PI
cut g6 C.mp4 2.2 1.4 $PI
cut g7 A2.mp4 0 4.0         # they freeze at A2 2.5s = timeline 16.7s
L=""; for i in 1 2 3 4 5 6 7; do L+=" -i tmp/g$i.mp4"; done
ffmpeg -v error -y $L -filter_complex "concat=n=7:v=1[v]" -map "[v]" -c:v libx264 -crf 16 -pix_fmt yuv420p tmp/base.mp4
# g1 0 | g2 3.0 | g3 5.2 | g4 8.0 | g5 11.6 | g6 12.8 | g7 14.2
BAD=( "t_night|0|3.0|90" "song1|0|3.0|255" "song2|11.6|14.2|90" )
CAPS=( "너희… 공부하는 거 맞지?|14.7|16.8" "(.......)|17.0|18.2" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e y <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:$y:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -i tmp/final_audio_v5.wav -filter_complex "$FC" -map "[out]" -map $((k+1)):a -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest ../out/ep18_v5.mp4
