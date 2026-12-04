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
| 아들 (수달, 중2) | 날씬, 검정 뿔테 안경, 검정 후드티 + 검정 반바지, 흰 헤드셋 | 엄마가 데리러 오면 엄청 좋아함. 해맑음 |
| 딸 (고양이, 중1) — 목소리는 엄마보다 확실히 높고 가벼운 10대 목소리 | 날씬한 회색 태비, 초록 눈, 앞머리 있는 흑갈색 단발, 흰 바탕 작은 검정 하트 옷 | 엄마한테만 단호하고 느긋함 |

참고 이미지·영상은 git에 넣지 않는다(`shorts/.gitignore`). 캐릭터 시트와 프레임 이미지는 사용자의 ChatGPT 채팅에, 생성 클립은 OpenArt "레서판다 쇼츠" 폴더에 있다. 새 세션에서 필요하면 사용자에게 이미지를 다시 올려 달라고 요청한다.

완성본 링크
- EP1: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep1_voice_v2_1796370752598_a25c49c2.mp4
- EP2: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep2_voice_v6_1796370753222_30a28598.mp4
- EP3: https://cdn.openart.ai/openart-uploads/production/2026-12/create-video/ioEezl6fVbztsP5TPZqF/ep3_pretty_words_v5_1796369499835_a9d7f797.mp4

## 포맷 공식 (레퍼런스: 곰 사장 고깃집 릴스)
- 실사풍 동물 가족 + 실제 한국 배경, 아이폰 핸드헬드 느낌
- **3컷 이내, 20초 내외**. 대사는 짧게, 문장부호(… ! ~)로 억양 표현, 괄호 지시 금지
- 엄마의 철저함/애정이 아이들의 무심함에 살짝 무너지는 반전 → 마지막 `(.......)` 정적 + 필요 시 카톡/전화 오버레이
- 어색한 설명형 대사는 넣지 않는다. 화면에서 입이 움직이는 구간엔 대사를 채운다
- **모든 캐릭터가 매번 나올 필요 없음.** 2컷·한 장소도 OK. 엄마 시점 몰래 촬영(엄마는 화면 밖) 포맷도 사용

## 진행 순서
1. **시나리오**: 사용자가 준 설정으로 3컷 비트시트(장면/대사/화자) 작성 → 확인
2. **ChatGPT 프롬프트**: ① 설정 메시지(캐릭터·의상·배경·"글자 없이") + 컷별 세로 9:16 시작 프레임 프롬프트. EP1/EP2 채팅창에 이어서 보내라고 안내
3. **이미지 검수**: 받은 이미지를 `epN/assets/frame_X.webp`로 저장, 캐릭터 일관성·배경 통일 확인, 필요 시 수정 프롬프트 제공
4. **영상 견적 → 확인 → 생성**: 기본 Kling 3 Omni image2video (std, 소리 포함; 5초 175 / 6초 210 / 7초 245 크레딧). Veo 3.1 lite 1080p 대안(6초 180, 8초 240). 이미지는 `openart_upload_sign` + curl PUT로 업로드(무료). 프롬프트는 초 단위 동작 지시 + "No speech, no text, no subtitles"
5. **목소리**: 사용자가 Fish Audio로 캐릭터별 몰아서 만든 mp3를 올림 → faster-whisper(small, `HF_HUB_DISABLE_XET=1`, librosa로 디코딩)로 받아 적고 무음 구간으로 대사별로 잘라 `epN/audio/*.wav` (atempo 1.2)
6. **편집**: `ep2/edit/build_voice.sh`를 복사해 수정 — 클립 길이·슬로우 배율(멈춤 화면 금지), 원본 AI 소리 제거, 대사 타이밍, Pretendard ExtraBold 자막(흰 글씨+검정 외곽선, 화면 55%), 전화/카톡 오버레이
7. **전달**: OpenArt 업로드 링크 + 크레딧 사용 내역 + GitHub 경로

## 환경 메모
- TTS/음성인식 venv: 스크래치패드 `tts-venv` (세션이 바뀌면 재설치: `pip install torch librosa faster-whisper`)
- 네트워크 허용됨: cdn.openart.ai, huggingface.co, us.aws.cdn.hf.co 등
- 폰트: `shorts/mom-redpanda-teens/edit/fonts/Pretendard-ExtraBold.otf`
