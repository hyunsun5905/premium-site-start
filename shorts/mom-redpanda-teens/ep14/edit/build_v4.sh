#!/bin/bash
# EP14 v4: clean start of Kling A looped, new Kling B2 from 2.0s (skips glitter essence), Kling C 0-2.45 + mom-only punch-in
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
ffmpeg -v error -y -t 0.62 -i $C/clip_A.mp4 -filter_complex "[0:v]$VF0,split=3[f1][r][f2];[r]reverse[rv];[f1][rv][f2]concat=n=3:v=1[o]" -map "[o]" -an tmp/kA.mp4
ffmpeg -v error -y -ss 2.0 -i $C/clip_B2.mp4 -vf "$VF0" -an tmp/kB.mp4
# daughter beside mom looks as tall as mom after 2.45s, so show only mom from there
ffmpeg -v error -y -i $C/clip_C.mp4 -filter_complex "[0:v]split[a][b];[a]trim=0:2.45,setpts=PTS-STARTPTS,$VF0[c1];[b]trim=2.45,setpts=PTS-STARTPTS,crop=380:676:0:30,$VF0[c2];[c1][c2]concat=n=2:v=1[o]" -map "[o]" -an tmp/kC.mp4
ffmpeg -v error -y -i tmp/kA.mp4 -i tmp/kB.mp4 -i tmp/kC.mp4 -filter_complex "[0][1][2]concat=n=3:v=1[v]" -map "[v]" tmp/kbase.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/kbase.mp4)
BAD=( "v0920|0|1.2" "v0925m|1.2|1.86" "v0925|1.86|2.56" "v0937|2.56|5.06" "v0943|5.06|6.86" "v0949|6.86|7.9" "v0956|7.9|99" )
CAPS=( "토요일 오전|0|1.2" "엄마는 준비 끝~|1.2|2.95" "엄마 빨리! 늦겠어!!|8.85|10.35" "(.......)|10.6|99" )
IN="-i tmp/kbase.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 18 -pix_fmt yuv420p tmp/kv.mp4
ffmpeg -v error -y -i tmp/kv.mp4 -i ../audio/m1.wav -i ../audio/d1.wav -filter_complex \
"[1]adelay=1040|1040[a];[2]atempo=1.15,adelay=8780|8780[b];[a][b]amix=2:normalize=0,apad[o]" \
-map 0:v -map "[o]" -c:v copy -c:a aac -b:a 192k -t $DUR ../final/ep14_v4.mp4
echo built $DUR
