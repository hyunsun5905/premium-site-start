---
name: redpanda-shorts
description: 레서판다 엄마 + 수달 아들 + 고양이 딸 가족의 사춘기 육아썰 AI 쇼츠(9:16, 20초 내외)를 새 에피소드로 기획·제작한다. 시나리오 → ChatGPT 이미지 프롬프트 → OpenArt 영상 생성 → 자막·목소리 편집까지. "레서판다 쇼츠", "엄마 쇼츠 새 에피소드", "EP3 만들자" 같은 요청에 사용.
---

# 레서판다 엄마 쇼츠 제작

## 꼭 지킬 것
- 사용자와는 **한국어**로 대화한다.
- **크레딧·토큰·돈이 드는 작업은 실행 전에 반드시 비용을 말하고 확인을 받는다.** (OpenArt 견적은 `openart_model_cost`로 실제 조회)
- 이미지는 사용자가 **ChatGPT에서 무료로** 만든다 → 붙여넣을 프롬프트를 준다. 이미지 안에 글자·숫자·간판 금지.
- 영상은 OpenArt(OPEN_AI 커넥터) **Personal Project → "레서판다 쇼츠"** 폴더에 생성.
- 결과 영상은 OpenArt 업로드(무료)로 cdn 링크를 만들어 준다 (앱에서 mp4 첨부가 재생 안 됨).
- 작업물은 `shorts/mom-redpanda-teens/epN/`에 저장하고 커밋·푸시.

## 캐릭터 (고정)
| 캐릭터 | 외형 | 성격 |
|---|---|---|
| 엄마 (레서판다) | 붉은 갈색 털, 정수리 분홍 볼륨 구르프 집게핀, 베이지 반팔티 + 브라운 츄리닝, 외출 시 검정 선글라스 머리 위 | 혼자 다 해내는 여장부. 깐깐할 땐 깐깐하지만 남매를 정말 사랑하고 귀여워함. 운전·요리·시간 다 때 맞춰 해냄 |
| 아들 (수달, 중2, **첫째·오빠**) | 날씬, 검정 뿔테 안경, 검정 후드티 + 검정 반바지, 흰 헤드셋 | 엄마가 데리러 오면 엄청 좋아함. 해맑음 |
| 딸 (고양이, 중1, **둘째·여동생**, 아들을 "오빠"라 부름) — 목소리는 엄마보다 확실히 높고 가벼운 10대 목소리 | 날씬한 회색 태비, 초록 눈, 앞머리 있는 흑갈색 단발, 흰 바탕 작은 검정 하트 옷 | 엄마한테만 단호하고 느긋함 |

참고 이미지·영상은 git에 넣지 않는다(`shorts/.gitignore`). 캐릭터 시트와 프레임 이미지는 사용자의 ChatGPT 채팅에, 생성 클립은 OpenArt "레서판다 쇼츠" 폴더에 있다. 새 세션에서 필요하면 사용자에게 이미지를 다시 올려 달라고 요청한다.

완성본 링크
- EP1: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep1_voice_v2_1796370752598_a25c49c2.mp4
- EP2: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep2_voice_v6_1796370753222_30a28598.mp4
- EP3: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep3_pretty_words_v5_1796369499835_a9d7f797.mp4
- EP4: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep4_molla_1796438088747_ce13fdae.mp4
- EP5: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep5_birthday_v3_1796446382107_833b059a.mp4
- EP6: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep6_plug_v2_1796516349529_836c6405.mp4
- EP7: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep7_exam_1796630460232_1f48977d.mp4
- EP8: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep8_padding_v6_1796727392973_f65cb0ab.mp4
- EP9: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep9_alaseo_1796730716456_1916e542.mp4
- EP10 「용돈 협상」: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep10_allowance_1796801102590_de296098.mp4
- EP11 「셔틀 5단지」: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep11_shuttle_v2_1796993540577_db1e6ec7.mp4
- EP12 「눈뜬 장님둘」 (최종, Seedance 컷 B): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep12_final_seedance_1797137639456_b6c5c34d.mp4
- EP13 「답장 속도 차이」 (최종): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep13_reply_v6_1797215946282_8d501003.mp4
- EP14 「준비 시간 차이」 (최종 v7, 910 크레딧 중 455 낭비): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep14_prep_v7_1797322323333_46d7f7be.mp4
- EP15 「전화 목소리 차이」 (최종 v3, Kling 560 + PixVerse 컷 B 112): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep15_v3_1797469836218_5849d21b.mp4
- EP16 「체크메이트」 (v1, PixVerse 252): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep16_v1_1797479821650_e37c6da7.mp4
- EP17 「엄마 이거 먹어도 돼?」 (v6, Veo 3.1 lite 640): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep17_v6_1797648657198_a58f9747.mp4
- EP18 「쿵짝 남매」 (v5, Veo 3.1 lite 360, 실제 딸 노래 + 아들 휘파람 녹음, 만찬가 → 연애의 조건): https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep18_v5_1797919094388_1c78cd3b.mp4

## 포맷 공식 (레퍼런스: 곰 사장 고깃집 릴스)
- 실사풍 동물 가족 + 실제 한국 배경, 아이폰 핸드헬드 느낌
- **3컷 이내, 20초 내외**. 대사는 짧게, 문장부호(… ! ~)로 억양 표현, 괄호 지시 금지
- 엄마의 철저함/애정이 아이들의 무심함에 살짝 무너지는 반전 → 마지막 `(.......)` 정적 + 필요 시 카톡/전화 오버레이
- **자막에는 마침표(.)를 쓰지 않는다** (2026-12 사용자 요청). 말줄임표 …, !, ?, ~ 는 유지. 편집 스크립트 `cap()`에서 `.`을 자동 제거한다
- 어색한 설명형 대사는 넣지 않는다. 화면에서 입이 움직이는 구간엔 대사를 채운다
- **모든 캐릭터가 매번 나올 필요 없음.** 2컷·한 장소도 OK. 엄마 시점 몰래 촬영(엄마는 화면 밖) 포맷도 사용

## ⚠️ 목소리 먼저, 영상은 목소리에 맞춰 (EP2 교훈)
EP2는 영상을 먼저 만들고 대사를 끼워 넣어서 입 모양·동작과 목소리가 어긋났다. 앞으로는 반드시:
1. 대본 확정 → 사용자가 Fish Audio로 **목소리를 먼저** 만들어 올림
2. 대사별 길이를 재서 **컷별 타임라인(초 단위)** 을 먼저 짠다 (누가 몇 초에 말하는지)
3. 영상 프롬프트에 그 타임라인을 그대로 넣는다: "0–1.4s: 엄마가 말함(딸은 듣기만), 1.5–2.6s: 딸이 고개 돌려 말함…" — 말하는 캐릭터만 입을 움직이게, 말 없는 구간은 표정·동작만
4. 클립 길이는 대사 총길이 + 여유 0.5–1초로 정한다. 슬로모션·늘리기·멈춤 화면으로 맞추지 않는다
5. 목소리 속도 조절은 1.0–1.1배까지만

## ⚠️ 오류 방지 프롬프트 규칙 (EP1~4 교훈) — 영상 프롬프트에 항상 넣는다
실제로 났던 오류: 고양이 딸에게 안경 생김(EP3), 수달 아들 안경이 사라졌다 생김(EP4 수다 장면), 현관문 색·크기 변형(EP3), 배경 번짐(EP3), 엉뚱한 소품(휴대폰, EP1), 딸이 문 안으로 들어감(EP1).

1. **캐릭터 고정 문장** (매 프롬프트 맨 앞에 등장 캐릭터별로):
   - 아들: "The otter boy wears black thick-rimmed glasses ON HIS FACE IN EVERY SINGLE FRAME; the glasses never disappear, slip off or change. White headphones stay around his neck."
   - 딸: "The cat girl has NO glasses, NO earbuds unless stated; dark brown bob with bangs; green eyes."
   - 딸 목 (EP15 사용자 요청): ChatGPT 이미지·영상 프롬프트에 "Her neck and throat fur is soft cream-white with NO dark stripes." 를 항상 넣는다 (목 줄무늬가 거슬림)
   - 엄마: "Pink volume hair roller stays on top of her head in every frame; brown eyes."
   - **키 고정 (EP14 사용자 요청)**: 딸(중1)은 항상 엄마보다 작다. 둘이 함께 나오면 반드시: "The cat girl is clearly SHORTER than the red panda mom: the top of the girl's head (ears included) only reaches the mom's chin/shoulder level in every frame, even when they stand side by side." ChatGPT 이미지에도 같은 문장. 생성 후 나란히 선 프레임에서 키 검수
2. **손이 얼굴을 가리는 동작 금지**: 안경·얼굴 앞 손짓은 오류 원인. "Hand gestures stay below chin level, never cover or touch the face/glasses." 빠른 손짓 장면은 "gestures moderately" 로 완화
3. **배경 고정 문장**: "LOCKED-OFF STATIC CAMERA. Background (walls, furniture, doors, props, lighting) is frozen and identical to the first frame; nothing morphs, smears or changes color."
4. **움직이는 큰 물체(문 닫힘 등)는 따로 짧은 클립**으로, 직전 프레임을 시작 이미지로 써서 Veo로 생성 ("door keeps exact same color/size")
5. **클립은 8초 이하가 기본.** 10초 이상 원테이크는 캐릭터·소품이 흔들리기 쉬움 → 꼭 필요할 때만
6. **금지 소품 명시**: "no phone, no extra props, no text" 등 장면에 없는 물건을 적어 둔다
7. **동선 명시**: "stays in place / never enters the room / stays outside" 처럼 위치 제약을 쓴다
8. ChatGPT 이미지: 해당 컷에 없는 캐릭터가 섞이지 않게 **그 캐릭터의 시트를 첨부**하고 "고양이 딸이 아니야"처럼 명시
9. **화장품·크림은 바로 흡수** (EP14 교훈, 455크레딧 낭비): Kling은 로션·선크림·파운데이션을 얼굴에 하얀/베이지 덩어리로 남긴다. 프롬프트에 "Every cream, lotion, sunscreen and foundation is rubbed in and absorbs INSTANTLY and invisibly; the fur/skin stays perfectly clean with NO white or beige streaks, blobs or residue in any frame. Blush only as a soft subtle pink tint." 를 넣고, 생성 후 얼굴 crop 0.25초 간격으로 **잔여물 검수**를 반드시 한다 (입 모양만 보고 통과시키지 말 것)
10. **입 모양 검수 → 대사 배치** (EP8 교훈): Kling은 프롬프트 타임라인보다 말하는 구간을 0.5~1초 늦게 만들곤 한다. 생성 후 두 캐릭터 얼굴을 각각 crop해 0.25초 간격으로 나란히 보고(`split → crop → hstack → tile`) **실제로 입이 열린 구간**에 대사를 놓는다. 엄마 대사에 딸 입이 움직이면 안 됨
11. **무료 편집 우회 기술**: 오류 구간(키 변화·옷 뭉개짐)은 ① 같은 클립에서 말하는 캐릭터 쪽으로 확대 컷(punch-in), ② 그 순간 다른 캐릭터 얼굴로 리액션 컷어웨이 해서 가린다. 패딩·외투 입기는 AI가 머리 위로 뒤집어씌우는 경우가 많아 컷어웨이가 효과적. ⚠️ 화면 흔들림(jitter) 효과는 쓰지 않는다 — 사용자가 싫어함 (EP8)
9. 생성 후 **프레임 단위 검수 필수**(얼굴 확대 포함). 오류 구간은 먼저 무료 편집(자르기·엔딩 사진)으로 해결 가능한지 본다

## 진행 순서
1. **시나리오**: 사용자가 준 설정으로 3컷 비트시트(장면/대사/화자) 작성 → 확인
2. **ChatGPT 프롬프트**: ① 설정 메시지(캐릭터·의상·배경·"글자 없이") + 컷별 세로 9:16 시작 프레임 프롬프트. EP1/EP2 채팅창에 이어서 보내라고 안내
3. **이미지 검수**: 받은 이미지를 `epN/assets/frame_X.webp`로 저장, 캐릭터 일관성·배경 통일 확인, 필요 시 수정 프롬프트 제공
4. **목소리 받기 → 타임라인 → 영상 견적 → 확인 → 생성** (위 '목소리 먼저' 규칙): 기본 Kling 3 Omni image2video (std, 소리 포함; 5초 175 / 6초 210 / 7초 245 크레딧). Veo 3.1 lite 1080p 대안(6초 180, 8초 240). 이미지는 `openart_upload_sign` + curl PUT로 업로드(무료). 프롬프트는 초 단위 동작 지시 + "No speech, no text, no subtitles"
5. **목소리**: 사용자가 Fish Audio로 캐릭터별 몰아서 만든 mp3를 올림 → faster-whisper(small, `HF_HUB_DISABLE_XET=1`, librosa로 디코딩)로 받아 적고 무음 구간으로 대사별로 잘라 `epN/audio/*.wav` (atempo 1.2)
6. **편집**: `ep2/edit/build_voice.sh`를 복사해 수정 — 클립 길이·슬로우 배율(멈춤 화면 금지), 원본 AI 소리 제거, 대사 타이밍, Pretendard ExtraBold 자막(흰 글씨+검정 외곽선, 화면 55%), 전화/카톡 오버레이
7. **전달**: OpenArt 업로드 링크 + 크레딧 사용 내역 + GitHub 경로

## 환경 메모
- TTS/음성인식 venv: 스크래치패드 `tts-venv` (세션이 바뀌면 재설치: `pip install torch librosa faster-whisper`)
- 네트워크 허용됨: cdn.openart.ai, huggingface.co, us.aws.cdn.hf.co 등
- 폰트: `shorts/mom-redpanda-teens/edit/fonts/Pretendard-ExtraBold.otf`
- 목소리 자르기: `ffmpeg -ss 시작 -t 길이 -i voices.wav` 처럼 **-ss를 -i 앞에** (뒤에 두면 afade가 원본 시간 기준으로 걸려 대사가 무음이 됨 → EP8 첫 버전 대사 안 들림). 자른 뒤 volumedetect로 max_volume이 -91dB가 아닌지 확인
- 일어서는 동작은 AI가 캐릭터 키를 키우는 경우가 있음(EP8 딸이 엄마보다 커짐) → 프롬프트에 "she stays shorter than mom (head at mom's shoulder height)" 명시
- Pretendard에 ☐ 글리프 확인 불가 → 체크박스는 drawbox(t=5) 빈 사각형으로 그린다. 리스트 카드는 얼굴을 가리지 않게 화면 아래쪽(몸/소품 위)에 둔다.
- 실사 배경 레퍼런스(버스 내부 등)는 사용자가 실제 사진을 주면 ChatGPT에 같이 첨부 → 공간 일관성이 크게 좋아짐 (EP11). 같은 장소 두 컷은 "첨부 이미지와 같은 방향에서 카메라만 앞으로" 식으로 방향을 고정하고, 반대 방향 구도는 ChatGPT가 자주 뒤집으니 화면 좌/우 위치로 명시한다. 다른 장면의 캐릭터 시트(엄마 등)를 첨부하면 그 캐릭터가 섞여 나옴 → 필요한 시트만 첨부.
- 사람 캐릭터(버스 기사님 등)도 가능: "실제 사람, 50대 한국인 남성…"으로 쓰고 동물 가족과 섞어도 자연스러움.
- ⚠️ EP11 실수: ① 카메라가 버스 뒤쪽을 보는 구도에서 "walks away along the aisle"이라고 써서 내리는 학생이 뒤쪽으로 걸어감 → **카메라 기준으로 출구 방향을 명시**("walks TOWARD the camera and exits past the camera, because the only door is at the front behind the camera"). ② 정류장에서 내리는 장면인데 창밖이 흘러가 버스가 달리는 중이 됨 → **"the bus is completely STOPPED; scenery outside the windows is frozen"** 필수. ③ 생성 전 체크리스트: 출입문 위치·이동 방향·차량 정지/주행·누가 어디로 나가는지를 프레임 이미지 기준으로 한 줄씩 확인하고, 생성 후 창밖 crop 타일로 정지 여부까지 검수.
- 정지 프롬프트를 넣어도 Kling이 창밖을 흘려보낼 수 있음 → 카메라가 고정이면 **첫 프레임의 창밖 영역을 잘라 정지 패치로 overlay**(무료)해서 정지 상태로 만든다 (EP11 `clip_A_fix.mp4`). 시작 이미지의 표정·눈 상태(깨어 있음/잠)가 장면 시작 상태와 맞는지도 이미지 검수 때 반드시 확인.
- 냉장고 속 시점(카메라가 냉장고 안 선반) 같은 "물건 시점" 구도가 잘 먹힘: 코앞 소품이 웃음 포인트를 바로 보여줌 (EP12). 손으로 물건을 하나씩 꺼내는 동작은 오류가 잦으니, 결과물(요리 완성 장면)로 컷을 넘기는 편이 안전.
- **입모양 주의:** Kling은 목소리를 듣지 않고 프롬프트대로 입을 움직임 → 대사보다 입이 길게 움직임. 프롬프트에 대사별 초 구간 + "mouth closed when not speaking" + 말 안 하는 캐릭터 "mouth closed the whole time"을 꼭 넣는다.
- **Seedance 2.0 element2video + 오디오 참조는 립싱크 안 됨 (EP12, 245 크레딧):** 넣은 목소리를 무시하고 대사를 스스로 지어냄. 그래도 영상 자체(병 모양, 자연스러운 동작)는 좋아서 최종에 사용함 → 생성된 영상에서 **누구 입이 언제 움직이는지 얼굴 크롭으로 확인한 뒤, 대사를 그 구간에 맞춰 배치**하고, 다른 캐릭터 입이 벌어진 구간은 화자 펀치인으로 가린다. 버리기 전에 사용자에게 먼저 보여줄 것.
- **소품 연속성:** 컷 사이 같은 물건(바나나우유 병 등)은 모양이 같아야 함. 두 번째 이미지 만들 때 첫 이미지를 같이 첨부하고 "같은 병" 명시.
- 엄마 대사는 비꼬기보다 능청·애정 톤 ("왜 엄마 눈에만 보일까~").
- **문자·카톡 장면 (EP13):** 폰 화면은 이미지에서 뒷면으로, 메시지는 편집에서 PIL 말풍선/알림 PNG로 띄운다 (글자 깨짐 방지). 문자로 답하는 캐릭터는 대사 없이 표정만 → 입모양 문제 없음.
- **같은 사진 하나로 앞뒤 표정이 바뀌는 긴 클립(8초)을 만들고 중간에 다른 컷을 끼워 잘라 쓰면** 장소·옷 연속성이 완벽하고 이미지·크레딧도 아낀다.
- 폰 POV 컷에서 Kling이 화면 안에 작은 알림을 그려 넣으면 그대로 쓴다 (사용자는 화면 위에 뜨는 흰 알림 오버레이를 싫어함, EP13).
- **편집 효과·오버레이가 들어가는 컷은 크레딧 쓰기 전에 무료 목업(정지 이미지+오버레이)을 먼저 보여주고 스타일을 확인받는다.** EP13에서 미리 안 보여줘서 사용자가 105 크레딧을 낭비했다고 느낌.
- 사용자가 "이 영상에 더 이상 크레딧 쓰지 마"라고 하면 그 에피소드는 무료 편집만 한다.

## ⚠️ 생성 전 프롬프트 자가 점검 (EP14 교훈) — 크레딧 쓰기 전에 매번
0. **한 클립에 손 도구 동작은 2~3개까지** (EP14 B2: 8초에 5단계 → 핑크 립스틱 손잡이로 마스카라, 입술은 바르지도 않았는데 갑자기 칠해짐, 블러셔는 줄무늬). 도구마다 "생김새 + 어디서 집는지 + 어디에 대는지 + 끝 상태"를 적고, 시작 이미지에 그 도구가 보여야 한다. 단계가 많으면 클립을 나누고 각 클립의 시작 이미지에 그 도구를 들고 있게 만든다
1. 동작마다 **끝 상태**를 쓴다: 바른 크림은 사라짐, 내려놓은 물건은 그대로, 열린 문은 닫힘 등 현실에서 당연한 결과를 문장으로 적는다
2. 장면별 **예상 실패**를 먼저 적고 금지 문장으로 막는다 (화장·세안: 잔여물 / 음식: 늘어나거나 사라지는 음식 / 휴대폰: 화면 글자 / 손: 손가락 개수)
3. 시작 이미지 속 손에 든 물건과 프롬프트 첫 동작이 맞는지 확인한다 (B 이미지는 블러셔 브러시를 들고 시작 → 첫 동작은 내려놓기)
4. 결과물이 눈에 보여야 하는 변화는 **은은하게** 쓴다 ("soft subtle tint", "slightly smoother")
5. 사용자에게 프롬프트 요점과 위험 요소를 보여 준 뒤 생성한다

## 이야기 논리 점검 (EP15 교훈) — 시나리오·편집 때 매번
- 캐릭터가 **누가 연락했는지 보고 반응**하면, 반응 전에 반드시 화면을 보여준다: 폰을 드는 장면 → PIL로 만든 폰 화면 POV 인서트(`ep15/edit/make_insert.py`, 「전화 왔어요 / 이름」) → 반응. 엎어 둔 폰을 보고 반가워하면 말이 안 된다
- **특정 인물에게 하는 대사는 그 인물을 쳐다보는 구간에** 넣는다 (엄마한테 하는 "…왜"를 전화에 대고 하면 안 됨)
- 반가움·설렘은 표정만으로 약하면 머리 옆 하트 PNG가 떠올랐다 사라지는 효과(0.9초)로 보강
- 귀여움: Kling이 딸을 눈 튀어나오고 이빨 보이는 큰 웃음으로 만들어 사용자가 싫어함 → 영상 프롬프트에 "No big open-mouth grin, no showing teeth, no bulging or oversized eyes; small soft mouth, closed-lip smile" 항상 넣는다
- **저렴한 대안 모델**: PixVerse V6 image2video 720p 8초 112크레딧(Kling 280) — 얼굴 유지·폰 방향 모두 양호, 소리 없음. Vivix W1 720p 8초 40크레딧(미검증, 9:16 지원)

## 무료 살리기 편집 기술 (EP14) — 크레딧 쓰지 않고 오류 컷을 살릴 때
- 깨끗한 앞부분만 잘라 정방향→역방향→정방향으로 이어 붙여 길이를 확보 (엄마 화장솜 0.62초 → 1.9초)
- 오류(손잡이 색, 얼굴 얼룩)는 **클로즈업 크롭으로 프레임 밖으로** 밀어낸다. 여러 클립에서 깨끗한 동작만 모아 몽타주로 짠다
- 클로즈업은 고개 움직임이 3배로 커져 흔들려 보임 → `edit/track_crop.py`로 **얼굴 패치를 추적해 크롭이 얼굴을 따라가게** 한다 (손이 가리지 않는 코·눈 패치). 추적이 튀면 고정 크롭으로 되돌린다. 흔들림은 프레임 간 phaseCorrelate로 수치 확인
- 키 차이가 깨지는 구간은 키가 작은 캐릭터를 빼고 다른 캐릭터만 펀치인
- **대사는 말하는 사람 장면 안에서 끝나게**(필요하면 atempo 1.1~1.15), 자막도 그 장면 안에만
- 편집 후 반드시 `ffprobe`로 오디오 길이 확인 (EP14 v7 첫 빌드에서 오디오가 0.01초로 깨짐 → 목소리는 wav로 먼저 섞고 mux)

## Fish Audio 대사 목록 형식 (사용자 요청, EP15)
- 대사 목록은 **인물별로 코드블록 하나씩** 준다 (엄마 블록, 딸 블록, 아들 블록). 블록 안에는 대사만 한 줄에 하나씩 넣어 바로 복사·붙여넣기 되게 한다. 감정 지시는 블록 밖에 따로 적는다

## 다시 제안하지 말 것 (사용자가 재미없다고 함)
- 「5분만」(아침 기상), 「엄마 오지 마」(학원 앞 헤어롤 마중), 「어제는 미안해」(용돈 카톡), 「엄마 이거 어디 있어」(목에 건 헤드셋), 「용돈 협상」, 「철벽 포옹」, 「생각보다 잘 봤어」(시험 점수)
- 새 아이디어는 이 목록과 겹치지 않게, 실제 사춘기 일상에서 찾는다.

## Veo 3.1 lite 메모 (EP17)
- image2video 720p 9:16 소리 없음: 4초 80 / 6초 120 / 8초 160 크레딧 (길이는 4·6·8만). 동시에 영상 4개까지만 생성됨 → 5번째는 하나 끝난 뒤 제출
- 얼굴·옷 유지 좋음, 입 움직임 뚜렷함. 대신 **엄마 눈이 초록색으로 바뀌는 경우** 있음 → `ep17/edit/fix_eyes.py`(초록 홍채 고리만 찾아 갈색으로, 무료)로 고침. 생성 후 원본 이미지와 눈 색 비교 필수
- 노트북 뒷면에 **이상한 글자**가 생길 수 있음 → 같은 클립의 깨끗한 프레임 조각을 덮어 가림 (B1_fix)
- 들고 있던 물건이 끝부분에 프레임 밖으로 떨어지거나 사라짐(요거트·빵) → 사라지기 전까지만 사용
- 넓은 컷에서 아들이 "폰만 보기" 지시를 무시하고 엄마를 쳐다볼 수 있음
- **노트북 방향 검수 (EP17 v2 교훈):** 이미지에서 노트북 뒷면이 카메라를 향하는데 키보드도 카메라 쪽에 보이면 말이 안 됨 → 이미지 검수 때 확인. 이미 만들었으면 키보드 위까지 잘라서(펀치인) 가린다
- **대답 논리:** 아들이 "먹어도 돼?" 물으면 엄마는 먼저 허락("…어, 먹어")하고 그다음에 "…방은 치웠어?" — 질문에 엉뚱한 답으로 바로 넘어가지 않기
- **화질 주의 (EP17 v3 교훈):** OpenCV `VideoWriter`(mp4v)로 중간 파일을 만들면 털이 뭉개짐 → 보정한 부분만 알파 레이어로 ffmpeg에 넘겨 원본 위에 overlay(`fix_eyes.py`), 중간 인코딩은 crf 10~14. 펀치인(확대) 컷은 lanczos + `unsharp=5:5:0.6`
- **배지 겹침 금지 (EP17 v4 교훈):** 시간 배지(「10분 뒤」 등)와 「전화 왔어요」 배지가 같은 자리(50,90)에 겹치면 반투명이라 뒤 글자가 비쳐 보임 → 전화 배지는 아래(y=255)에 쌓기
- **반짝임(털·구르퍼 망사 깜빡임) 줄이기 (EP17 v5):** Veo 털은 프레임마다 반짝임 → `atadenoise=0a=0.08:0b=0.16:1a=0.08:1b=0.16:s=7` (움직임 잔상 없음). `tmix`는 눈 깜빡일 때 잔상 생겨서 쓰지 않음. 샤픈은 0.3 이하로 (샤픈이 반짝임을 키움)
- **색 보정은 범위를 좁게 (EP17 v6 교훈):** 초록 눈 보정이 배경의 회녹색 부분까지 갈색으로 칠해 얼룩이 생김 → 두 눈(나란한 한 쌍)을 찾아 그 주변 반지름 30px 안만 보정. 보정 후 원본과의 차이 지도(`changed.png`)로 눈 외에 바뀐 곳이 없는지 반드시 확인. 이미 만든 영상에서 머리 소품(구르퍼 등)을 지우는 건 무료 편집으로 불가

## 노래 에피소드 메모 (EP18)
- **녹음 노래 쓰기:** 사용자가 보낸 실제 노래(m4a)를 쓴다. 가사는 적지 않음(저작권). 유튜브 Content ID 주장 가능성 안내. 잡음은 `highpass=150,afftdn=nr=18:nf=-40,loudnorm`
- **휘파람 합성:** 녹음이 없으면 `ep18/edit/make_whistle.py`로 노래 멜로디(pyin)를 한 옥타브 위 사인파로 따라감. 바람(숨) 소리는 0.02 (0.10은 너무 많다고 함). 0.1초 늦게 깔아 "따라오는" 느낌
- **2배속·점점 느리게:** `atempo`(음높이 유지). 감속은 4토막으로 나눠 1.6→1.25→1.0→0.8, 15ms 크로스페이드. 착지 끝을 영상 속 멈춤 프레임에 맞춤
- **화면별 볼륨:** 딸 화면은 노래 1.0/휘파람 0.5, 아들 화면은 0.55/1.0, 복도는 0.8/0.8 (열린 문 너머 느낌)
- **노래 수는 비용과 무관:** 딸·아들 클립은 곡마다 재사용. 곡을 빼면 길이가 줄어 클립을 짧게(4초) 할 수 있어 비용이 준다 (3곡 440 → 2곡 360)
- **프롬프트에 "Camera locked off" 쓰지 말 것:** EP18 A1 복도 바닥에 자물쇠 아이콘이 생김(0~2.2초) → 정지 카메라라 깨끗한 프레임의 바닥 조각을 흐린 가장자리로 덮어 제거(`A1_fix`). 다음부터는 "static camera, no camera movement"로
- **Veo가 후반에 카메라를 쳐다봄:** B(딸) 2.2초 뒤, C(아들) 1초 뒤 정면을 봄 → 앞부분만 잘라 쓰고, 같은 클립의 다른 구간을 두 번째 곡에 재사용
- **배속은 1.7배까지 (EP18 v4 교훈):** 2배속은 무슨 노래인지 못 알아봄 → 1.7배, 빠른 구간은 4초 이상. 두 번째 곡은 배속 없이 한 소절(5초) 통째로. 배속 뱃지(「×2」 「점점 느리게」)는 빼달라고 함 — 곡 이름 뱃지만
- **합성 휘파람은 어색하다고 함:** 실제 녹음을 받기. 딸 노래 녹음에 아들 휘파람이 같이 들어 있으면(1~2kHz 고른 음) 그대로 쓰고 합성은 끔. 녹음 중 다른 목소리(아들 말소리, 저음 115~175Hz)가 섞인 구간은 피해서 자르기
- **영상이 모자랄 때:** 같은 클립을 다른 곡에 재사용할 땐 얼굴 쪽으로 확대(`crop=576:1024:72:40`)해서 다른 앵글처럼
