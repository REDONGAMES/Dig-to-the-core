# 코어까지 파기 로비

이 폴더의 편집 대상은 [코어까지 파기_로비](https://www.roblox.com/games/85006610134536)입니다.

| 항목 | 고정값 |
| --- | --- |
| Place ID | 85006610134536 |
| Universe ID | 10786765218 |

## 작업 전 확인

자동화는 lobby.target.json에서 두 ID를 읽고 Studio 편집 세션의 game.PlaceId와 game.GameId를 모두 비교합니다. 수동 작업은 Studio 명령 바에서 CheckLobbyTarget.luau를 먼저 실행합니다. 대상이 다르거나 플레이 테스트 중이면 편집을 중단합니다. 파일 이름만으로 대상을 선택하지 않습니다.

## 로컬 원본과 Roblox 자산

MAIN_LOBBY.rbxl은 로컬 원본입니다. 로컬에서 열 때는 AurumLobby1 폴더와 MAIN_LOBBY-assets 안의 Aurum 폴더들을 Studio의 content 폴더 아래에 둡니다. 기존 배경음과 물소리도 AurumLobby1 안의 로컬 파일을 사용합니다.

MAIN_LOBBY-mesh-assets.json은 원본 파일의 SHA-256, 로컬 메시 경로별 SHA-256과 Roblox 자산 ID를 기록합니다. 같은 메시를 쓰는 여러 경로가 하나의 자산 ID를 공유할 수 있습니다. 버전 18에서 새로 가져온 GLB 메시는 로컬 CFrame에 Y축 180도 회전을 한 번 적용했습니다. 이미 정렬된 Studio 모델에는 다시 적용하지 않습니다.

savedVersion은 Studio의 팀 만들기 저장 버전입니다. 공개 서버 배포는 별도 단계입니다.

## Drill ride audio and canyon scenery

In StarterPlayerScripts.Aurum_client, update the DrillDescent ModuleScript and install RideAudio as its child ModuleScript. Keep the existing stage and camera assets. ApplyNorthSandstone is an optional Edit command for the existing Aurum lobby. It skips an already installed NorthSandstone model.
