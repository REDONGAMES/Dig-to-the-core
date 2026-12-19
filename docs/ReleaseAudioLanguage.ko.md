# 로비와 채굴장 언어 및 사운드 점검

## 두 맵이 공유하는 소스

| 저장소 | Studio 위치 |
| --- | --- |
| `studio-main/mine-ui/DTCTranslations.luau`, `DTCLanguageMenu.luau` | ReplicatedStorage의 같은 이름 ModuleScript |
| `studio-main/mine-ui/DTCLanguageClient.client.luau` | StarterPlayerScripts의 DTCLanguageClient |
| `studio-audio/banks/DTCAudioEngine.luau` | StarterPlayerScripts의 DTCAudioEngine ModuleScript |

DTCAudioBanks는 맵마다 다릅니다. 로비에는 낚시 효과음이 추가로 들어 있습니다. DTCGameplayEffects는 채굴장의 `studio-audio/shovel-soil`과 로비의 `studio-lobby`에서 각각 가져옵니다. DTCScoreEvents는 채굴장의 `studio-main/mine-ui`와 로비의 `studio-lobby`에 있으며 두 맵 모두 ModuleScript로 사용합니다.

전용 음원이 없는 기기에서는 내장 음원을 사용합니다. 스튜디오 전용 OGG와 동일한 사운드로 배포하려면 각 체험에서 사용할 수 있는 승인된 음원 ID와 구간 정보가 필요합니다. 시추기 자동 정산은 화면으로만 알립니다.

## 재검사

두 맵의 편집 모드에서 `studio-main/tests`의 다음 파일을 개별 실행합니다.

- `CheckReleaseTranslations.luau`에서 금액, 단계, 방문 권한, 잠수복, 환생 문구의 언어별 출력 확인
- `CheckLanguageSwitch.luau`에서 한국어 → 영어 → 중국어 간체 → 한국어 전환과 검색어, 프롬프트, 버튼 원문 보존 확인
- `CheckReleaseAudio.luau`에서 효과음 키, 전용 음원 우선순위와 내장 음원 로드 확인
- `CheckAudioMix.luau`에서 실제 출력과 분리한 상태로 음소거, 채널 분리, 중복 재생 제한과 루프 해제 확인

출시 전 Roblox 앱에서는 로비에서 선택한 언어가 채굴장 이동 후에도 유지되는지, 배경음과 효과음 볼륨 조절이 각각 적용되는지 확인합니다. 펫 뽑기 결과음, 일반 채굴 보상음, 잠수복 경고음과 무음 시추기 정산도 함께 점검합니다.
