# 로비에서 채굴장으로 이동하기

| 항목 | 로비 | 채굴장 |
| --- | --- | --- |
| Place ID | 85006610134536 | 101836088541822 |
| Universe ID | 10786765218 | 10785962084 |
| Team Create 저장 버전 | 20 | 26 |
| 적용 스크립트 | [ApplyLobbyTravel.luau](../studio-lobby/ApplyLobbyTravel.luau) | [ApplyMineArrival.luau](../studio-main/ApplyMineArrival.luau) |
| 배경 음악 | [Plaza Express](../studio-lobby/audio/Plaza_Express.ogg) · 3분 | [Sunrail](../studio-main/audio/Sunrail.ogg) · 5분 20초 |
| Roblox 오디오 ID | 126287597408414 | 133730264955113 |
| 기본 볼륨 | 23% | 20% |

두 음원은 redongames 개인 계정에 등록했다. Sunrail은 채굴장 경험에만 추가 사용 권한을 부여했다. 두 장소 모두 Roblox에 등록한 음원을 반복 재생한다. 로비의 배경 음악과 환경음은 설정에서 따로 조절할 수 있다.

## 플레이 흐름

1. 로비의 빠른 입장 또는 서버 선택 터널에서 **채굴장으로 출발**을 누른다. 서버 선택은 현재 공개 서버 자동 배정으로 동작한다.
2. 드릴 탑승 연출이 끝나면 음악이 작아지고 연결 안내가 뜬다. 목적지는 로비 서버에서 채굴장 Place ID로 고정했다. 연결에 실패하면 카메라, 캐릭터 이동과 원래 음량을 복구한다.
3. 채굴장에 도착하면 기존 부지 선택 화면에서 빈 부지를 고른다. 부지를 선택한 뒤에도 Sunrail은 이어서 재생된다.

두 경험은 소유자가 달라서 로비의 **제삼자 텔레포트 허용**이 켜져 있어야 한다. 비공개 테스트 계정은 두 경험 모두 입장 권한이 필요하다.

[Roblox의 그룹 이동 제한](https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/TeleportService.yaml) 때문에 파티원은 한 명씩 이동한다. 채굴장 서버가 출발 경험과 장소를 검사하고 같은 출발 번호를 가진 파티를 한 서버로 모은다. 파티 전용 입장이거나 자리가 부족하면 채굴장 쪽에서 서버를 예약한다. 서버 정보는 MemoryStore에 180초간 유지하고 예약 코드는 클라이언트로 보내지 않는다. 파티 합류에 실패하면 안내 후 현재 채굴장의 부지를 고를 수 있다.

## 복원과 검증

위 Team Create 버전에는 두 변경이 이미 들어 있다. Git의 기존 로컬 맵 파일과 독립 탑승 체험은 보관용이다. 이전 편집본에서 복원할 때만 다음 순서로 진행한다.

1. 채굴장 Studio 편집 모드에서 ApplyMineArrival.luau를 실행한다.
2. 로비 버전 19의 Aurum_server, Aurum_client, DrillDescent가 있는 상태에서 ApplyLobbyTravel.luau를 실행한다. 두 파일은 실행 전 대상 Place와 Universe를 검사한다.
3. Studio 플레이에서 양쪽 음원과 부지 선택, 로비의 이동 실패 복구를 확인한다. [Studio 테스트는 같은 경험 내 이동만 지원한다](https://create.roblox.com/docs/projects/teleport#test-teleports-in-studio). 실제 이동은 게시된 두 장소에 접근할 수 있는 계정으로 Roblox 앱에서 확인한다.
