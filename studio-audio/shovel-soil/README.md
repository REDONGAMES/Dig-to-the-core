# 모든 채굴 도구의 흙 타격음

채굴장 플레이스 101836088541822에서 본인이 흙(Soil)을 타격하면 도구 28종 모두 DTC_DrillSoil.ogg를 재생한다. 빠른 연속 타격에서는 약 0.205초 간격으로 강세를 두고 중간 타격은 작게 재생한다. 돌과 광석은 기존 효과음을 유지한다.

## Studio 설치

1. 실행 중인 Roblox Studio 버전의 content/sounds/DTCEffects 폴더에 DTC_DrillSoil.ogg와 DTC_Sak.ogg를 복사한다. Studio 업데이트로 설치 경로가 바뀌면 다시 복사한다.
2. 채굴장 StarterPlayer/StarterPlayerScripts/DTCGameplayEffects의 소스를 동봉한 LocalScript와 비교해 반영한다. 같은 스크립트를 두 번 실행하지 않는다.
3. Studio를 다시 시작하고 삽, 곡괭이, 드릴로 흙과 돌을 각각 타격해 확인한다.

## 배포

Roblox에서 체험에 사용 권한이 있는 DTC_DrillSoil 음원의 숫자 ID를 DTCGameplayEffects의 DrillSoilAudioId 속성에 지정한다. 기본 음원이 로드되지 않았을 때 사용할 DTC_Sak 음원의 ID는 SakAudioId 속성에 지정한다. GitHub에 파일을 올려도 Roblox에 음원이 등록되지는 않는다.

DTC_DrillSoil.wav는 공통 타격음 원본이다. DTC_Sak_Soil_ASMR.wav는 대체 음원 DTC_Sak.ogg의 원본이며 DTC_Sak_Soil.wav는 이전 버전이다.
