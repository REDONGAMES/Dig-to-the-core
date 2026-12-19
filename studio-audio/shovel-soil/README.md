# 채굴장 흙 효과음

플레이스 101836088541822에서 흙을 캘 때 드릴은 DTC_EarthDrill.ogg(184ms), 그 외 도구는 DTC_EarthDig.ogg(274ms)를 사용합니다. 같은 이름의 WAV는 원본입니다. DTC_Sak과 DTC_DrillSoil 파일은 이전 버전입니다.

## Studio

1. 두 Earth 음원을 실행 중인 Studio 버전의 content/sounds/DTCEffects 폴더에 OGG 형식으로 복사합니다. Studio 업데이트로 설치 폴더가 바뀌면 다시 복사합니다.
2. StarterPlayer/StarterPlayerScripts/DTCGameplayEffects에 동봉한 스크립트의 흙 재생 부분만 반영합니다. 기존 스크립트와 중복 실행하지 마세요.
3. 로컬 파일을 확인할 때는 SakAudioId와 DrillSoilAudioId를 비우거나 0으로 설정하고 플레이 테스트를 다시 시작합니다.

## Roblox 배포

체험에서 사용 권한이 있는 음원 ID를 DTCGameplayEffects 속성에 지정합니다. SakAudioId는 DTC_EarthDig, DrillSoilAudioId는 DTC_EarthDrill입니다. GitHub에 푸시해도 Roblox에 자동 등록되지 않습니다.
