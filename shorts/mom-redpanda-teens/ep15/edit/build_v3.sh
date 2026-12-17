#!/bin/bash
# EP15 v3: hang up -> ring -> phone-screen insert -> happy answer; "…왜" while she glares at mom
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,setsar=1,format=yuv420p"
E="-c:v libx264 -crf 18 -pix_fmt yuv420p -an"
cut(){ ffmpeg -v error -y -ss $2 -i ../clips/$1 -t $3 -vf "$VF0" $E tmp/$4.mp4; }
ffmpeg -v error -y -i ../clips/clip_A.mp4 -t 3.0 -vf "$VF0" $E tmp/vA.mp4
cut clip_B2.mp4 0 2.5 b1
cut clip_B2.mp4 2.5 0.8 b2
cut clip_B2.mp4 3.9 0.55 b3
cut clip_B2.mp4 5.8 2.24 b4
# POV phone screen, slow push-in only
ffmpeg -v error -y -loop 1 -framerate 30 -t 1.1 -i overlays/phone_insert.png -vf "scale=1080:1920,zoompan=z='1+0.0015*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,setsar=1,format=yuv420p" -t 1.1 $E tmp/ins.mp4
cut clip_C.mp4 0 3.1 c1
ffmpeg -v error -y -ss 3.1 -i ../clips/clip_C.mp4 -filter_complex "crop=340:604:370:0,split[a][b];[b]trim=start=1.34,setpts=PTS-STARTPTS,reverse[r];[a][r]concat=n=2:v=1,$VF0" $E tmp/c2.mp4
L=""; n=0; for s in vA b1 b2 b3 ins b4 c1 c2; do L+=" -i tmp/$s.mp4"; n=$((n+1)); done
ffmpeg -v error -y $L -filter_complex "$(for i in $(seq 0 $((n-1))); do printf "[$i:v]"; done)concat=n=$n:v=1[v]" -map "[v]" $E tmp/base.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/base.mp4)
for s in vA b1 b2 b3 ins b4 c1; do printf "%s %s\n" $s $(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/$s.mp4); done
BAD=( "t_mart|0|3" "call_mom|3|4.9" "call_bf2|7.93|11.7" )
CAPS=( "딸~ 저녁 뭐 먹고 싶어?|0.5|2.5" "몰라… 아무거나|3.2|4.9" "웅~ 윤아~ 뭐해쪄~?|8.1|10.13" "…왜|11.9|12.85" "(.......)|13.4|$DUR" )
IN="-i tmp/base.mp4 -loop 1 -i overlays/hearts.png"
# hearts float up and fade as she lights up
FC="[1:v]format=rgba,fade=t=out:st=0.5:d=0.4:alpha=1,trim=duration=0.9,setpts=PTS+7.93/TB[h];[0:v][h]overlay=x=600:y='250-90*(t-7.93)':eof_action=pass[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read nm s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$nm.png"
  FC+=";[v$((k-1))][$((k+1)):v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -t $DUR -c:v libx264 -crf 19 -pix_fmt yuv420p tmp/final_v.mp4
ffmpeg -v error -y -f lavfi -i "sine=f=1046:d=2.3" -f lavfi -i "sine=f=1318:d=2.3" -filter_complex "[0][1]amix=2,volume='if(lt(mod(t,0.7),0.45),0.5,0)':eval=frame,adelay=5600|5600,apad" -t $DUR tmp/ring.wav
ffmpeg -v error -y -i tmp/ring.wav -i ../audio/m1_low.wav -i ../audio/d2.wav -i ../audio/d3.wav -i ../audio/d4.wav -filter_complex \
"[1]adelay=450|450[a];[2]adelay=3100|3100[b];[3]atempo=1.2,adelay=8050|8050[c];[4]adelay=11930|11930[d];[0][a][b][c][d]amix=5:normalize=0,apad" -t $DUR -ar 44100 tmp/mix.wav
ffmpeg -v error -y -i tmp/final_v.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 160k -shortest ../final/ep15_v3.mp4
ffprobe -v error -show_entries stream=codec_type,duration -of csv=p=0 ../final/ep15_v3.mp4
