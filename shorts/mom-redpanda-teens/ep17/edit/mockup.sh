#!/bin/bash
# free still preview: badges, rings, hang-up beep, captions, voices (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
seg(){ ffmpeg -v error -y -framerate 30 -loop 1 -t $3 -i ../assets/$2 -vf "scale=1080:1920:flags=lanczos,zoompan=z='1+0.0008*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,setsar=1,format=yuv420p" -t $3 tmp/$1.mp4; }
seg s1 frame_A.png 5; seg s2 frame_B.png 3.6; seg s3 frame_C1.png 2.7; seg s4 frame_B.png 1.8
seg s5 frame_B.png 2.6; seg s6 frame_C2.png 2.6; seg s7 frame_B.png 2.0; seg s8 frame_C2.png 1.6; seg s9 frame_B.png 1.6
L=""; for i in 1 2 3 4 5 6 7 8 9; do L+=" -i tmp/s$i.mp4"; done
ffmpeg -v error -y $L -filter_complex "[0:v][1:v][2:v][3:v][4:v][5:v][6:v][7:v][8:v]concat=n=9:v=1[v]" -map "[v]" -c:v libx264 -crf 20 -pix_fmt yuv420p tmp/base.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/base.mp4)
BAD=( "t_vac|0|2.6" "t_office|5|6.0" "call_son|6.0|7.2" "t_10min|13.1|14.3" "call_son|14.3|15.0" "call_end|20.9|21.9" )
CAPS=( "학원 늦지 말고 방 치워 놔!|0.3|2.5" "어~|3.0|3.9" "왜?! 무슨 일 있어?!|6.7|8.6" "엄마… 요거트 먹어도 돼?|8.8|11.1" "…어, 먹어|11.5|13.0" "…또 왜|14.6|15.6" "엄마… 이 빵 먹어도 돼?|15.9|18.2" "…방은 치웠어?|18.4|20.2" "(.......)|22.0|$DUR" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 20 -pix_fmt yuv420p tmp/mock_v.mp4
# phone ring (two calls) and a hang-up beep
ring(){ ffmpeg -v error -y -f lavfi -i "sine=f=1046:d=$2" -f lavfi -i "sine=f=1318:d=$2" -filter_complex "[0][1]amix=2,volume='if(lt(mod(t,0.7),0.45),0.45,0)':eval=frame" -ar 44100 tmp/$1.wav; }
ring r1 1.1; ring r2 1.1
ffmpeg -v error -y -f lavfi -i "sine=f=425:d=0.9" -af "volume='if(lt(mod(t,0.3),0.18),0.5,0)':eval=frame" -ar 44100 tmp/beep.wav
A=../audio
ffmpeg -v error -y -f lavfi -i anullsrc=r=44100:cl=mono -i tmp/r1.wav -i tmp/r2.wav -i tmp/beep.wav -i $A/m1.wav -i $A/s1.wav -i $A/m2.wav -i $A/s2.wav -i $A/m3.wav -i $A/m4.wav -i $A/s3.wav -i $A/m5.wav -filter_complex \
"[1]adelay=5600|5600[r1];[2]adelay=13300|13300[r2];[3]adelay=20900|20900[bp];[4]adelay=300|300[a];[5]adelay=3000|3000[b];[6]adelay=6700|6700[c];[7]adelay=8800|8800[d];[8]adelay=11450|11450[e];[9]adelay=14550|14550[f];[10]adelay=15900|15900[g];[11]adelay=18400|18400[h];[0][r1][r2][bp][a][b][c][d][e][f][g][h]amix=12:normalize=0" -t $DUR -ar 44100 tmp/mix.wav
ffmpeg -v error -y -i tmp/mock_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -shortest ../final/ep17_mockup.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep17_mockup.mp4
