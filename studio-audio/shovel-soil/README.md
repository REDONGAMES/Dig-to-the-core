# 모든 채굴 도구의 흙 타격음

채굴장 플레이스 101836088541822에서 본인이 흙(Soil)을 타격하면 도구 28종 모두 DTC_DrillSoil.ogg를 재생한다. 빠른 연속 타격에서는 약 0.205초 간격으로 강세를 두고 중간 타격은 작게 재생한다. 돌과 광석은 기존 효과음을 유지한다.

## Studio 설치

1. 실행 중인 Roblox Studio 버전의 content/sounds/DTCEffects 폴더에 DTC_DrillSoil.ogg와 DTC_Sak.ogg를 복사한다. Studio 업데이트로 설치 경로가 바뀌면 다시 복사한다.
2. 채굴장 StarterPlayer/StarterPlayerScripts/DTCGameplayEffects의 소스를 동봉한 LocalScript와 비교해 반영한다. 같은 스크립트를 두 번 실행하지 않는다.
3. Studio를 다시 시작하고 삽, 곡괭이, 드릴로 흙과 돌을 각각 타격해 확인한다.

## 배포

Roblox에서 체험에 사용 권한이 있는 DTC_DrillSoil 음원의 숫자 ID를 DTCGameplayEffects의 DrillSoilAudioId 속성에 지정한다. 기본 음원이 로드되지 않았을 때 사용할 DTC_Sak 음원의 ID는 SakAudioId 속성에 지정한다. GitHub에 파일을 올려도 Roblox에 음원이 등록되지는 않는다.

DTC_DrillSoil.wav는 공통 타격음 원본이다. DTC_Sak_Soil_ASMR.wav는 대체 음원 DTC_Sak.ogg의 원본이며 DTC_Sak_Soil.wav는 이전 버전이다.

## 돌 타격음

균열암·화강암·심부화강암(Stone)을 직접 타격하면 모든 도구에서 0.25초짜리 소리 6종을 순환 재생한다. 빠른 연타에서는 음량을 낮춘다. 다른 지층의 효과음은 그대로 유지한다.

- Studio에서는 이 폴더의 DTC_Stone_ASMR_01.ogg부터 DTC_Stone_ASMR_06.ogg까지 6개를 기존 흙 효과음과 같은 content/sounds/DTCEffects 폴더에 복사한다. WAV는 편집용 원본이다.
- 채굴장 StarterPlayer/StarterPlayerScripts/DTCGameplayEffects에 이 폴더의 최신 LocalScript를 반영한다. 기존 스크립트를 중복 설치하지 않는다.
- 배포 시에는 Roblox에서 체험에 허용된 각 음원의 숫자 ID를 LocalScript의 StoneAudioId1부터 StoneAudioId6까지 순서대로 지정한다.


## 채굴장 Studio 테스트

Roblox Studio를 열고 이 폴더의 `InstallMiningSounds.ps1`을 실행하면 흙, 돌, 상부 맨틀에 사용하는 OGG 파일 14개를 설치하고 원본과 비교한다. Studio 업데이트로 버전 폴더가 바뀌면 다시 실행한다.

상부 맨틀 전용 음원 ID가 없는 경우 Studio에서는 `impact-01/OGG/Upper`의 Hit 5개와 Light 1개를 순환한다. 전용 음원은 `UpperAudioId1`부터 `UpperAudioId6`까지 지정하며 각 ID가 로컬 파일보다 우선한다. 로컬 파일은 게시 서버에 업로드되지 않는다.

본 맵의 TextChatService 속성에서 ChatVersion을 TextChatService로 설정한다. Studio에서 기본 채널 RBXGeneral과 채굴 효과음 18개 인스턴스의 로드를 확인한다. 흙 드릴 음원 한 개는 연속 재생을 위해 5개 인스턴스가 공유한다.
