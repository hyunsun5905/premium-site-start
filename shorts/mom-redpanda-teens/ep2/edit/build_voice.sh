#!/usr/bin/env bash
# EP2 voiced cut: clips A/B/C (+freeze holds), Fish Audio lines timed to scenes, script-matched captions, overlays.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; AU=../audio; OUT=../final; mkdir -p "$OUT" tmp

# clip, source length, slow-down factor (no freeze frames); original AI audio dropped
norm() { ffmpeg -v error -y -t "$2" -i "$1" -f lavfi -t 30 -i anullsrc=r=48000:cl=stereo \
  -vf "setpts=$3*PTS,scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -map 0:v -map 1:a -shortest -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$4"; }
norm $C/clip_A.mp4 4.5 1.0   tmp/a.mp4
norm $C/clip_B.mp4 6.04 1.13 tmp/b.mp4
norm $C/clip_C.mp4 7.04 1.0 tmp/c.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4
TOTAL=$(ffprobe -v error -show_entries format=duration -of csv=p=0 tmp/joined.mp4)

# voice|start|caption-end|caption
LINES=(
  "m1|0.1|1.65|4분… 남았다…"
  "d1|1.7|4.5|엄마~ 천천히 가~"
  "m3|4.6|6.25|4시 59분! 뛰어!"
  "d2|6.3|8.45|아~ 조금만 더 있다 갈래~"
  "m4|8.5|9.15|가!"
  "s1|9.2|11.3|엄마! 나 끝났어~! 어디야?"
  "m5|11.4|12.3|앞에~"
  "s2|12.35|14.9|와! 엄마! 시간 딱 맞췄네!"
  "m6|14.95|16.2|엄마잖아~!"
)
# caption-only lines (voice file pending): start|end|text
CAPONLY=(
)

args=(-i tmp/joined.mp4); fc="[0:a]volume=0[bg];"; mix="[bg]"; VF=""; n=1
for l in "${LINES[@]}"; do
  IFS='|' read -r f s e t <<< "$l"
  ms=$(echo "$s*1000/1" | bc)
  args+=(-i "$AU/$f.wav")
  extra=""; [ "$f" = "s1" ] && extra="highpass=f=300,lowpass=f=3400,"   # phone-call voice
  fc+="[$n:a]${extra}loudnorm=I=-16:TP=-1.5:LRA=7,aresample=48000,adelay=${ms}|${ms}[v$n];"
  mix+="[v$n]"
  printf '%s' "$t" > tmp/cap$n.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$n.txt:fontcolor=white:fontsize=66:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$s,$e)',"
  n=$((n+1))
done
fc+="${mix}amix=inputs=$n:normalize=0:duration=first,alimiter=limit=0.95[a]"

for c in "${CAPONLY[@]}"; do
  IFS='|' read -r s e t <<< "$c"
  printf '%s' "$t" > tmp/capo$s.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/capo$s.txt:fontcolor=white:fontsize=66:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$s,$e)',"
done

# silent punchline caption
printf '%s' "(.......)" > tmp/capend.txt
VF+="drawtext=fontfile=$FONT:textfile=tmp/capend.txt:fontcolor=white:fontsize=66:borderw=6:bordercolor=black@0.9:x=(w-text_w)/2:y=h*0.55:enable='gte(t,16.3)',"

# incoming call overlay
printf '%s' "수신 전화" > tmp/c1.txt; printf '%s' "아들 ♥" > tmp/c2.txt
EC="enable='between(t,9.2,11.3)'"
VF+="drawbox=x=60:y=170:w=960:h=200:color=0x13131A@0.92:t=fill:$EC,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/c1.txt:fontcolor=0x9C9CA8:fontsize=34:x=100:y=200:$EC,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/c2.txt:fontcolor=0xF5F5F0:fontsize=60:x=100:y=255:$EC,"
VF+="drawbox=x=860:y=225:w=100:h=100:color=0x34C759@1:t=fill:$EC,"

# daughter's KakaoTalk
printf '%s' "카카오톡 · 오후 5:01" > tmp/n1.txt; printf '%s' "딸" > tmp/n2.txt; printf '%s' "엄마 나 오늘 휴강이래ㅎ" > tmp/n3.txt
EN="enable='gte(t,16.3)'"
VF+="drawbox=x=60:y=170:w=960:h=230:color=0xF5F5F0@0.96:t=fill:$EN,"
VF+="drawbox=x=90:y=200:w=56:h=56:color=0xFEE500@1:t=fill:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n1.txt:fontcolor=0x5A5A66:fontsize=34:x=166:y=210:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n2.txt:fontcolor=0x0A0A0F:fontsize=44:x=90:y=280:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n3.txt:fontcolor=0x0A0A0F:fontsize=44:x=90:y=338:$EN"

ffmpeg -v error -y "${args[@]}" -filter_complex "$fc;[0:v]${VF}[vout]" -map "[vout]" -map "[a]" \
  -c:v libx264 -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart "$OUT/ep2_academy_ride_voice.mp4"
echo "done: $OUT/ep2_academy_ride_voice.mp4 ($TOTAL s)"
