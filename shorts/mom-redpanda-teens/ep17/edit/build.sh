#!/bin/bash
# EP17 final edit (Veo clips; B1 laptop text patched, B2 eyes recolored)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
cut(){ ffmpeg -v error -y -ss $3 -t $4 -i $C/$2 -vf "$VF0" -an -c:v libx264 -crf 17 tmp/$1.mp4; }
cut g1 A.mp4 0 5.0
cut g2 B1_fix.mp4 0 4.4
cut g3 C1.mp4 0 2.6
cut g4 B1_fix.mp4 5.55 1.95
cut g5 B2_fix.mp4 0 3.4
cut g6 C2.mp4 0 2.6
cut g7 B2_fix.mp4 4.3 1.95
cut g8 C2.mp4 2.6 2.0
cut g9 B2_fix.mp4 6.25 1.75
L=""; for i in 1 2 3 4 5 6 7 8 9; do L+=" -i tmp/g$i.mp4"; done
ffmpeg -v error -y $L -filter_complex "concat=n=9:v=1[v]" -map "[v]" -c:v libx264 -crf 17 -pix_fmt yuv420p tmp/base.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/base.mp4)
# g1 0 | g2 5.0 | g3 9.4 | g4 12.0 | g5 13.95 | g6 17.35 | g7 19.95 | g8 21.9 | g9 23.9
BAD=( "t_vac|0|2.6" "t_office|5.0|6.4" "call_son|5.5|7.1" "t_10min|13.95|15.2" "call_son|14.35|15.8" "call_end|23.45|24.9" )
CAPS=( "학원 늦지 말고 방 치워 놔!|0.15|2.3" "어~|2.5|3.5" "왜?! 무슨 일 있어?!|7.15|9.3" "엄마… 요거트 먹어도 돼?|9.75|11.95" "…어, 먹어|12.15|13.9" "…또 왜|16.4|17.3" "엄마… 이 빵 먹어도 돼?|17.7|19.9" "…방은 치웠어?|20.05|21.85" "(.......)|24.1|$DUR" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 18 -pix_fmt yuv420p tmp/final_v.mp4
ring(){ ffmpeg -v error -y -f lavfi -i "sine=f=1046:d=$2" -f lavfi -i "sine=f=1318:d=$2" -filter_complex "[0][1]amix=2,volume='if(lt(mod(t,0.7),0.45),0.45,0)':eval=frame" -ar 44100 tmp/$1.wav; }
ring r1 1.5; ring r2 1.2
ffmpeg -v error -y -f lavfi -i "sine=f=425:d=0.9" -af "volume='if(lt(mod(t,0.3),0.18),0.5,0)':eval=frame" -ar 44100 tmp/beep.wav
A=../audio
ffmpeg -v error -y -i $A/m1.wav -af "atempo=1.12" tmp/m1f.wav
ffmpeg -v error -y -i $A/m5.wav -af "atempo=1.1" tmp/m5f.wav
ffmpeg -v error -y -f lavfi -i anullsrc=r=44100:cl=mono -i tmp/r1.wav -i tmp/r2.wav -i tmp/beep.wav -i tmp/m1f.wav -i $A/s1.wav -i $A/m2.wav -i $A/s2.wav -i $A/m3.wav -i $A/m4.wav -i $A/s3.wav -i tmp/m5f.wav -filter_complex \
"[1]adelay=5500|5500[r1];[2]adelay=14350|14350[r2];[3]adelay=23450|23450[bp];[4]adelay=150|150[a];[5]adelay=2500|2500[b];[6]adelay=7150|7150[c];[7]adelay=9750|9750[d];[8]adelay=12150|12150[e];[9]adelay=16400|16400[f];[10]adelay=17700|17700[g];[11]adelay=20050|20050[h];[0][r1][r2][bp][a][b][c][d][e][f][g][h]amix=12:normalize=0" -t $DUR -ar 44100 tmp/mix.wav
mkdir -p ../final
ffmpeg -v error -y -i tmp/final_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest ../final/ep17_v1.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep17_v1.mp4
