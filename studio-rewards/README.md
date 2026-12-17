# 로비 출석 및 커뮤니티 선물

로비(85006610134536)와 채굴장(101836088541822)에 함께 적용하는 스크립트입니다. 저장소의 기존 플레이스 바이너리는 변경하지 않았습니다.

## 설치

- 로비 ReplicatedStorage에 RewardBook ModuleScript와 RewardAction RemoteEvent를 배치합니다.
- 로비 StarterPlayerScripts의 Aurum_client와 ServerScriptService의 Aurum_server 소스를 studio-lobby 파일로 교체합니다. 기존 하위 인스턴스를 유지합니다. ServerScriptService에 AurumGifts Script를 추가합니다.
- 채굴장 ServerScriptService에 같은 RewardBook ModuleScript를 넣습니다. HUDData는 studio-main/upgrade-tree/HUDData.luau로, MinePartyArrival은 studio-main/MinePartyArrival.server.luau로 교체합니다.
- 채굴장 수신 코드를 먼저 배포한 뒤 로비를 배포합니다.

## 동작

한국 시간 자정 기준 하루 한 번 출석하며 결석해도 진행이 유지됩니다. 7일마다 코인 1,000개, 보석 1개, 코인 3,000개, 보석 2개, 코인 5,000개, 보석 3개, 보석 5개 순서로 반복합니다. REDONGAMES(584250858) 가입 선물은 계정당 한 번 코인 10,000개와 보석 5개, 로비 전용 칭호를 지급합니다.

로비는 AurumGifts1에 수령 이력을 저장합니다. 다음 로비 출발 시 사용자별 누적 수령 정보를 전달합니다. 채굴장은 출처와 사용자 ID를 검사하고 GiftDays와 GiftClub을 기준으로 미반영분만 프로필에 더합니다. 파티 재이동도 이 정보를 전달합니다. 기존 수령분 정산에 영향을 주므로 배포된 RewardBook의 보상표를 변경할 때는 버전을 분리하세요.

Studio 로비는 세션 메모리를 사용합니다. 출석 클릭, 기존 회원 보상과 칭호 해제, 7일 합계와 중복 정산 방지는 테스트했습니다. 실제 서버의 영구 저장, 신규 회원 가입 및 체험 간 이동은 게시 후 별도 확인이 필요합니다.
