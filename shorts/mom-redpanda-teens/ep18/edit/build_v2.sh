#!/bin/bash
# EP18 v2 (songs: 타임캡슐 -> 하얀 그리움); was final edit: Veo clips (A1 padlock patched) + real singing/whistle audio + badges/captions
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf; C=../clips
ATA="atadenoise=0a=0.08:0b=0.16:1a=0.08:1b=0.16:s=7"  # calms Veo fur shimmer without ghosting
VF0="$ATA,scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
cut(){ ffmpeg -v error -y -ss $3 -t $4 -i $C/$2 -vf "$VF0" -an -c:v libx264 -crf 14 tmp/$1.mp4; }
cut g1 A1_fix.mp4 0 3.0
cut g2 B.mp4 0 2.2        # B after 2.2s turns to face the camera
cut g3 C.mp4 0.75 1.4
cut g4 A1_fix.mp4 2.4 3.6  # their stop at A1 5.0s = timeline 9.2s
cut g5 B.mp4 0.6 1.2
cut g6 C.mp4 2.15 1.4
cut g7 A2.mp4 0 4.0        # they freeze at A2 2.5s = timeline 15.3s
L=""; for i in 1 2 3 4 5 6 7; do L+=" -i tmp/g$i.mp4"; done
ffmpeg -v error -y $L -filter_complex "concat=n=7:v=1[v]" -map "[v]" -c:v libx264 -crf 16 -pix_fmt yuv420p tmp/base.mp4
# g1 0 | g2 3.0 | g3 5.2 | g4 6.6 | g5 10.2 | g6 11.4 | g7 12.8
BAD=( "t_night|0|3.0|90" "song1|0|3.0|255" "x2|3.5|6.6|90" "slow|6.6|9.2|90" "song2|10.2|12.8|90" "x2|10.2|12.7|255" )
CAPS=( "너희… 공부하는 거 맞지?|13.35|15.4" "(.......)|15.6|16.8" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e y <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:$y:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -i tmp/final_audio_v2.wav -filter_complex "$FC" -map "[out]" -map $((k+1)):a -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest ../out/ep18_v2.mp4
