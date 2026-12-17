#!/bin/bash
# EP16 final edit from the PixVerse clips (no credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
E="-c:v libx264 -crf 18 -pix_fmt yuv420p -an"
cut(){ ffmpeg -v error -y -ss $2 -i ../clips/$1 -t $3 -vf "$VF0" $E tmp/$4.mp4; }
ins(){ ffmpeg -v error -y -loop 1 -framerate 30 -t $3 -i overlays/$1 -vf "scale=1080:1920,zoompan=z='1+0.0015*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,setsar=1,format=yuv420p" -t $3 $E tmp/$2.mp4; }
cut clip_A.mp4 0 3.0 a1; ins ins_lock.png i1 1.0; cut clip_A.mp4 3.0 1.1 a2
cut clip_B.mp4 0 3.0 b1; ins ins_chess.png i2 1.0; cut clip_B.mp4 3.0 2.04 b2
cut clip_C.mp4 0 6.4 c
# mom-only punch-in for the silent ending
ffmpeg -v error -y -ss 6.4 -i ../clips/clip_C.mp4 -vf "crop=300:533:400:230,$VF0" $E tmp/c2.mp4
L=""; n=0; for s in a1 i1 a2 b1 i2 b2 c c2; do L+=" -i tmp/$s.mp4"; n=$((n+1)); done
ffmpeg -v error -y $L -filter_complex "$(for i in $(seq 0 $((n-1))); do printf "[$i:v]"; done)concat=n=$n:v=1[v]" -map "[v]" $E tmp/base.mp4
T=0; for s in a1 i1 a2 b1 i2 b2 c; do d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/$s.mp4); echo "$s start $T dur $d"; T=$(python3 -c "print(round($T+$d,3))"); done
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/base.mp4)
CAPS=( "10시 땡~ 잠금 완료~|0.35|2.95" "흐흐… 한 판만 더|5.35|8.1" "너… 폰 잠겼잖아?!|11.2|13.6" "엄마… 체크메이트|14.6|17.3" "(.......)|17.5|$DUR" )
VF="[0:v][1:v]overlay=50:90:enable='between(t,0,3)'"; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+=",drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)'"; done
ffmpeg -v error -y -i tmp/base.mp4 -i overlays/t_night.png -filter_complex "$VF[out]" -map "[out]" -c:v libx264 -crf 19 -pix_fmt yuv420p tmp/final_v.mp4
ffmpeg -v error -y -f lavfi -i anullsrc=r=44100:cl=mono -i ../audio/m1.wav -i ../audio/s1.wav -i ../audio/m2_tight.wav -i ../audio/s2.wav -filter_complex \
"[1]adelay=300|300[a];[2]adelay=5300|5300[b];[3]adelay=11140|11140[c];[4]adelay=14540|14540[d];[0][a][b][c][d]amix=5:normalize=0" -t $DUR -ar 44100 tmp/mix.wav
ffmpeg -v error -y -i tmp/final_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -shortest ../final/ep16_v1.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep16_v1.mp4
