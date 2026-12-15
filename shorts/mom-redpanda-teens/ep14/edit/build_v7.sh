#!/bin/bash
# EP14 v7 (no more credits): v6 montage, background-locked segments (stab_seg.py), lines placed inside their speaker's shot
set -e
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips
P=/tmp/claude-0/-home-user-premium-site-start/97d492d7-790d-5860-9320-c6a75f8c3b47/scratchpad/tts-venv/bin/python
$P stab_seg.py $C/clip_A.mp4 tmp/sA.mp4 0 0.625 600 0 720 300
$P stab_seg.py $C/clip_B2.mp4 tmp/sB1.mp4 2.0 3.4 0 0 720 220
$P stab_seg.py $C/clip_C.mp4 tmp/sC.mp4 0 5.05 250 0 720 160
# close-ups follow the face so the enlarged head doesn't wobble
$P track_crop.py $C/clip_B2.mp4 tmp/tB2.mp4 5.2 6.4 190 180 240 428 380 480 480 560
VF0="scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p"
ffmpeg -v error -y -i tmp/sA.mp4 -filter_complex "[0:v]$VF0,split=3[f1][r][f2];[r]reverse[rv];[f1][rv][f2]concat=n=3:v=1[o]" -map "[o]" -an tmp/kA.mp4
# blush (B2) -> mascara close-up (B2, hides pink handle) -> lipstick close-up (B, hides cheek patch) -> finished face (B2)
ffmpeg -v error -y -i tmp/sB1.mp4 -i tmp/tB2.mp4 -i $C/clip_B.mp4 -i $C/clip_B2.mp4 -filter_complex \
"[0:v]$VF0[b1];[1:v]$VF0[b2];[2:v]trim=6.5:7.6,setpts=PTS-STARTPTS,crop=260:462:290:300,$VF0[b3];[3:v]trim=7.45:8.04,setpts=PTS-STARTPTS,$VF0[b4];[b1][b2][b3][b4]concat=n=4:v=1[o]" -map "[o]" -an tmp/kB.mp4
# daughter beside mom looks as tall as mom after 2.45s, so show only mom from there
ffmpeg -v error -y -i tmp/sC.mp4 -filter_complex "[0:v]split[a][b];[a]trim=0:2.45,setpts=PTS-STARTPTS,$VF0[c1];[b]trim=2.45,setpts=PTS-STARTPTS,crop=380:676:0:30,$VF0[c2];[c1][c2]concat=n=2:v=1[o]" -map "[o]" -an tmp/kC.mp4
ffmpeg -v error -y -i tmp/kA.mp4 -i tmp/kB.mp4 -i tmp/kC.mp4 -filter_complex "[0][1][2]concat=n=3:v=1[v]" -map "[v]" tmp/kbase.mp4
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/kbase.mp4)
BAD=( "v0920|0|1.0" "v0925m|1.0|1.9" "w0933|1.9|3.33" "w0941|3.33|4.53" "w0949|4.53|5.63" "w0955|5.63|6.27" "v0956|6.27|99" )
CAPS=( "엄마는 준비 끝~|0.35|1.9" "엄마 빨리! 늦겠어!!|7.3|8.72" "(.......)|8.95|99" )
IN="-i tmp/kbase.mp4"; FC="[0:v]null[v0]"; k=0
for b in "${BAD[@]}"; do IFS='|' read n s e <<<"$b"; k=$((k+1)); IN+=" -i overlays/$n.png"
  FC+=";[v$((k-1))][$k:v]overlay=50:90:enable='between(t,$s,$e)'[v$k]"; done
VF=""; i=0
for c in "${CAPS[@]}"; do IFS='|' read t s e <<<"$c"; i=$((i+1)); printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=72:borderw=7:bordercolor=black@0.9:shadowcolor=black@0.5:shadowy=4:x=(w-text_w)/2:y=h*0.62:enable='between(t,$s,$e)',"; done
FC+=";[v$k]${VF%,}[out]"
ffmpeg -v error -y $IN -filter_complex "$FC" -map "[out]" -c:v libx264 -crf 18 -pix_fmt yuv420p tmp/kv.mp4
ffmpeg -v error -y -i ../audio/m1.wav -i ../audio/d1.wav -filter_complex \
"[0]atempo=1.1,adelay=200|200[a];[1]atempo=1.15,adelay=7210|7210[b];[a][b]amix=2:normalize=0,apad[o]" -map "[o]" -t $DUR tmp/mix.wav
ffmpeg -v error -y -i tmp/kv.mp4 -i tmp/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k ../final/ep14_v7.mp4
echo built $DUR
