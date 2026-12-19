#!/bin/bash
# EP17 v2: B crop hides keyboard, mom answers "어 먹어" before "방은 치웠어?"; was: EP17 final edit (Veo clips; B1 laptop text patched, B2 eyes recolored)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
cut(){ ffmpeg -v error -y -ss $3 -t $4 -i $C/$2 -vf "${5:+$5,}$VF0" -an -c:v libx264 -crf 14 tmp/$1.mp4; }
ATA="atadenoise=0a=0.08:0b=0.16:1a=0.08:1b=0.16:s=7"  # calms Veo fur/roller-mesh shimmer without ghosting
BC="$ATA,crop=540:960:90:0,scale=1080:1920:flags=lanczos,unsharp=5:5:0.3:5:5:0"   # hide the impossible keyboard deck
BZ="$ATA,crop=480:853:120:70,scale=1080:1920:flags=lanczos,unsharp=5:5:0.35:5:5:0"  # closer cut-in for the repeated answer
cut g1 A.mp4 0 4.7
cut g2 B1_fix.mp4 0 4.4 $BC
cut g3 C1.mp4 0 2.6
cut g4 B1_fix.mp4 5.55 1.95 $BC
cut g5 B2_fix.mp4 0 3.4 $BC
cut g6 C2.mp4 0 2.6
cut g7 B1_fix.mp4 5.55 1.95 $BZ
cut g8 B2_fix.mp4 4.3 1.95 $BC
cut g9 C2.mp4 2.6 2.0
cut g10 B2_fix.mp4 6.25 1.65 $BC
L=""; for i in 1 2 3 4 5 6 7 8 9 10; do L+=" -i tmp/g$i.mp4"; done
ffmpeg -v error -y $L -filter_complex "concat=n=10:v=1[v]" -map "[v]" -c:v libx264 -crf 17 -pix_fmt yuv420p tmp/base.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/base.mp4)
# g1 0 | g2 4.7 | g3 9.1 | g4 11.7 | g5 13.65 | g6 17.05 | g7 19.65 | g8 21.6 | g9 23.55 | g10 25.55
# call badge stacks under the time badge so the two never overlap
BAD=( "t_vac|0|2.6|90" "t_office|4.7|6.8|90" "call_son|5.2|6.8|255" "t_10min|13.65|15.5|90" "call_son|14.05|15.5|255" "call_end|25.25|26.6|90" )
CAPS=( "학원 늦지 말고 방 치워 놔!|0.15|2.3" "어~|2.5|3.5" "왜?! 무슨 일 있어?!|6.85|9.0" "엄마… 요거트 먹어도 돼?|9.45|11.65" "…어, 먹어|11.85|13.6" "…또 왜|16.1|17.0" "엄마… 이 빵 먹어도 돼?|17.4|19.6" "…어, 먹어|19.8|21.55" "…방은 치웠어?|21.75|23.5" "(.......)|25.8|$DUR" )
IN="-i tmp/base.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e y <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:$y:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 16 -pix_fmt yuv420p tmp/final_v.mp4
ring(){ ffmpeg -v error -y -f lavfi -i "sine=f=1046:d=$2" -f lavfi -i "sine=f=1318:d=$2" -filter_complex "[0][1]amix=2,volume='if(lt(mod(t,0.7),0.45),0.45,0)':eval=frame" -ar 44100 tmp/$1.wav; }
ring r1 1.5; ring r2 1.2
ffmpeg -v error -y -f lavfi -i "sine=f=425:d=0.9" -af "volume='if(lt(mod(t,0.3),0.18),0.5,0)':eval=frame" -ar 44100 tmp/beep.wav
A=../audio
ffmpeg -v error -y -i $A/m1.wav -af "atempo=1.12" tmp/m1f.wav
ffmpeg -v error -y -ss 0.6 -i $A/m5.wav tmp/m5t.wav
ffmpeg -v error -y -f lavfi -i anullsrc=r=44100:cl=mono -i tmp/r1.wav -i tmp/r2.wav -i tmp/beep.wav -i tmp/m1f.wav -i $A/s1.wav -i $A/m2.wav -i $A/s2.wav -i $A/m3.wav -i $A/m4.wav -i $A/s3.wav -i $A/m3.wav -i tmp/m5t.wav -filter_complex \
"[1]adelay=5200|5200[r1];[2]adelay=14050|14050[r2];[3]adelay=25300|25300[bp];[4]adelay=150|150[a];[5]adelay=2500|2500[b];[6]adelay=6850|6850[c];[7]adelay=9450|9450[d];[8]adelay=11850|11850[e];[9]adelay=16100|16100[f];[10]adelay=17400|17400[g];[11]adelay=19800|19800[h];[12]adelay=21700|21700[i];[0][r1][r2][bp][a][b][c][d][e][f][g][h][i]amix=13:normalize=0" -t $DUR -ar 44100 tmp/mix.wav
mkdir -p ../final
ffmpeg -v error -y -i tmp/final_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest ../final/ep17_v5.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep17_v5.mp4
