#!/bin/bash
# EP14 v3: clean 0-0.62s of Kling A looped (pat-pat), still B, Kling C (0 extra credits)
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
still(){ ffmpeg -v error -y -framerate 30 -loop 1 -t $2 -i ../assets/frame_$1.png -vf "scale=1080:1920:flags=lanczos,zoompan=z='1+0.0009*on':x='iw/2-iw/zoom/2':y='ih/2-ih/zoom/2':d=1:s=1080x1920:fps=30,format=yuv420p" -t $2 tmp/k$1.mp4; }
ffmpeg -v error -y -t 0.62 -i $C/clip_A.mp4 -filter_complex "[0:v]$VF0,split=3[f1][r][f2];[r]reverse[rv];[f1][rv][f2]concat=n=3:v=1[o]" -map "[o]" -an tmp/kA.mp4
still B 8.04
ffmpeg -v error -y -i $C/clip_C.mp4 -vf "$VF0" -an tmp/kC.mp4
ffmpeg -v error -y -i tmp/kA.mp4 -i tmp/kB.mp4 -i tmp/kC.mp4 -filter_complex "[0][1][2]concat=n=3:v=1[v]" -map "[v]" tmp/kbase.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/kbase.mp4)
BAD=( "t0920|0|1.2" "t0925|1.2|4.36" "t0933|4.36|6.66" "t0941|6.66|8.26" "t0949|8.26|9.9" "t0956|9.9|99" )
CAPS=( "스킨 로션 선크림|0|1.2" "엄마는 준비 끝~|1.2|3.0"
       "기초|3.0|4.36" "베이스|4.36|6.66" "볼터치|6.66|8.26" "입술까지|8.26|9.9"
       "엄마 빨리! 늦겠어!!|10.97|12.7" "(.......)|13.2|99" )
IN="-i tmp/kbase.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 18 -pix_fmt yuv420p tmp/kv.mp4
# m1 voice starts 0.16s into its cut; d1 at 0.08s
ffmpeg -v error -y -i tmp/kv.mp4 -i ../audio/m1.wav -i ../audio/d1.wav -filter_complex \
"[1]adelay=1040|1040[a];[2]adelay=10920|10920[b];[a][b]amix=2:normalize=0,apad[o]" \
-map 0:v -map "[o]" -c:v copy -c:a aac -b:a 192k -t $DUR ../final/ep14_v3.mp4
echo built $DUR
