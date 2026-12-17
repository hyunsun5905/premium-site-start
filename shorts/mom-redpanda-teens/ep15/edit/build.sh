#!/bin/bash
# EP15 final edit from the Kling clips (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
E="-c:v libx264 -crf 18 -pix_fmt yuv420p -an"
ffmpeg -v error -y -i ../clips/clip_A.mp4 -t 3.0 -vf "$VF0" $E tmp/vA.mp4
ffmpeg -v error -y -i ../clips/clip_B2.mp4 -vf "$VF0" $E tmp/vB.mp4
ffmpeg -v error -y -i ../clips/clip_C.mp4 -t 4.0 -vf "$VF0" $E tmp/vC1.mp4
# mom-only punch-in for the silent ending, ping-pong because she barely moves
ffmpeg -v error -y -ss 3.9 -i ../clips/clip_C.mp4 -filter_complex "crop=340:604:370:0,split[a][b];[b]reverse[r];[a][r]concat=n=2:v=1,$VF0" $E tmp/vC2.mp4
ffmpeg -v error -y -i tmp/vA.mp4 -i tmp/vB.mp4 -i tmp/vC1.mp4 -i tmp/vC2.mp4 -filter_complex "[0][1][2][3]concat=n=4:v=1[v]" -map "[v]" $E tmp/base.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/base.mp4)
BAD=( "t_mart|0|3" "call_mom|3|5.4" "call_bf|5.4|7.3" "call_bf2|7.3|14.3" )
CAPS=( "딸~ 저녁 뭐 먹고 싶어?|0.5|2.5" "몰라… 아무거나|3.2|4.9" "웅~ 윤아~ 뭐해쪄~?|8.75|11.0" "…왜|14.35|15.04" "(.......)|15.25|$DUR" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 19 -pix_fmt yuv420p tmp/final_v.mp4
# ring while the phone lies face-down (three bursts)
ffmpeg -v error -y -f lavfi -i "sine=f=1046:d=1.6" -f lavfi -i "sine=f=1318:d=1.6" -filter_complex "[0][1]amix=2,volume='if(lt(mod(t,0.7),0.45),0.5,0)':eval=frame,adelay=5500|5500,apad" -t $DUR tmp/ring.wav
ffmpeg -v error -y -i tmp/ring.wav -i ../audio/m1_low.wav -i ../audio/d2.wav -i ../audio/d3.wav -i ../audio/d4.wav -filter_complex \
"[1]adelay=450|450[a];[2]adelay=3100|3100[b];[3]atempo=1.15,adelay=8700|8700[c];[4]adelay=14390|14390[d];[0][a][b][c][d]amix=5:normalize=0,apad" -t $DUR -ar 44100 tmp/mix.wav
ffmpeg -v error -y -i tmp/final_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -shortest ../final/ep15_v2.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep15_v2.mp4
