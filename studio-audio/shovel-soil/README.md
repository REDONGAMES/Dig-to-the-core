# 삽으로 흙을 캘 때 나는 소리

DTC_Sak_Soil.wav 원본을 Studio 재생용 DTC_Sak.ogg로 변환했다. 파일명은 기존 재생 경로와 일치한다.

1. 실행 중인 Roblox Studio 버전의 content/sounds/DTCEffects 폴더에 DTC_Sak.ogg를 복사한다. Studio 업데이트 후 경로가 달라지면 다시 복사한다.
2. 채굴장 StarterPlayer/StarterPlayerScripts/DTCGameplayEffects에 이미 SakAudioId 처리가 있다면 음원만 교체하고 Studio를 다시 시작한다. 동봉한 LocalScript는 해당 시점의 전체 소스다. 기존 스크립트와 중복 실행하지 않는다.
3. 일반 삽, 큰 삽, 강화 삽으로 흙을 타격하면 본인에게만 새 효과음이 재생된다. 돌이나 곡괭이 타격에는 적용하지 않는다.

배포 시에는 Roblox에서 해당 체험에 사용 권한이 있는 음원의 숫자 ID를 DTCGameplayEffects의 SakAudioId 속성에 설정한다.
