#!/usr/bin/env bash
# EP2: join clips A/B/C, burn reference-style captions, add KakaoTalk notification overlay.
set -euo pipefail
cd "$(dirname "$0")"
FONT=../../edit/fonts/Pretendard-ExtraBold.otf
C=../clips; OUT=../final; mkdir -p "$OUT" tmp

norm() { ffmpeg -v error -y -i "$1" -t "$2" \
  -vf "scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,fps=30,format=yuv420p" \
  -af "aresample=48000,aformat=channel_layouts=stereo" -c:v libx264 -crf 18 -preset medium -c:a aac -b:a 192k "$3"; }
norm $C/clip_A.mp4 6 tmp/a.mp4
norm $C/clip_B.mp4 6 tmp/b.mp4
norm $C/clip_C.mp4 7 tmp/c.mp4
ffmpeg -v error -y -i tmp/a.mp4 -i tmp/b.mp4 -i tmp/c.mp4 \
  -filter_complex "[0:v][0:a][1:v][1:a][2:v][2:a]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -c:a aac -b:a 192k tmp/joined.mp4

# start|end|text
CAPS=(
  "0|2|4분 남았다…"
  "2|3.8|엄마 천천히 가~"
  "3.8|6|신호는 지킨다."
  "6|8|4시 59분. 김밥 챙겨, 뛰어!"
  "8|9.5|좀만 더 있다 갈래~"
  "9.5|10.3|가."
  "10.3|12|엄마 나 끝났어~ 어디야?"
  "12|13.2|앞에."
  "13.2|15|엄마 시간 딱 맞췄네!"
  "15|17|엄마는 늘 정확해."
  "17.2|19|(.......)"
)
VF=""; i=0
for cap in "${CAPS[@]}"; do
  IFS='|' read -r s e t <<< "$cap"
  printf '%s' "$t" > tmp/cap$i.txt
  VF+="drawtext=fontfile=$FONT:textfile=tmp/cap$i.txt:fontcolor=white:fontsize=68:borderw=6:bordercolor=black@0.9:shadowcolor=black@0.5:shadowx=0:shadowy=4:x=(w-text_w)/2:y=h*0.55:enable='between(t,$s,$e)',"
  i=$((i+1))
done

# Incoming call overlay (10.3s-12s)
printf '%s' "수신 전화" > tmp/c1.txt
printf '%s' "아들 ♥" > tmp/c2.txt
EC="enable='between(t,10.3,12)'"
VF+="drawbox=x=60:y=170:w=960:h=200:color=0x13131A@0.92:t=fill:$EC,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/c1.txt:fontcolor=0x9C9CA8:fontsize=34:x=100:y=200:$EC,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/c2.txt:fontcolor=0xF5F5F0:fontsize=60:x=100:y=255:$EC,"
VF+="drawbox=x=860:y=225:w=100:h=100:color=0x34C759@1:t=fill:$EC,"

# KakaoTalk-style notification (17.2s-19s)
printf '%s' "카카오톡 · 오후 5:01" > tmp/n1.txt
printf '%s' "딸" > tmp/n2.txt
printf '%s' "엄마 나 오늘 휴강이래ㅎ" > tmp/n3.txt
EN="enable='between(t,17.2,19)'"
VF+="drawbox=x=60:y=170:w=960:h=230:color=0xF5F5F0@0.96:t=fill:$EN,"
VF+="drawbox=x=90:y=200:w=56:h=56:color=0xFEE500@1:t=fill:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n1.txt:fontcolor=0x5A5A66:fontsize=34:x=166:y=210:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n2.txt:fontcolor=0x0A0A0F:fontsize=44:x=90:y=280:$EN,"
VF+="drawtext=fontfile=$FONT:textfile=tmp/n3.txt:fontcolor=0x0A0A0F:fontsize=44:x=90:y=338:$EN"

ffmpeg -v error -y -i tmp/joined.mp4 -vf "$VF" -c:v libx264 -crf 18 -preset slow -c:a copy -movflags +faststart "$OUT/ep2_academy_ride.mp4"
echo "done: $OUT/ep2_academy_ride.mp4"
