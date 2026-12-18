# 로비 수집품과 채굴장 강화 연구소

로비 Place ID는 `85006610134536`, 채굴장은 `101836088541822`입니다. 이번 변경의 기준은 Roblox Team Create에 저장한 로비 버전 98과 채굴장 버전 320입니다. 이 커밋은 관련 소스와 설치 자료를 담고 있습니다. 전체 플레이스 파일과 이전 버전의 `upgrade-tree`는 유지했습니다.

## 로비 인벤토리와 펫

채굴장 저장 기록의 `Ores`, `Pets`, `PetStacks`, `Equipped`, `PetStyles`를 사용합니다. 가방에서 광석을 판매하면 판매 후 남은 수량이 표시됩니다. 미보유 펫은 검은 실루엣으로 보입니다. 장착한 펫은 최대 세 마리까지 따라옵니다. 합성은 채굴장에서 처리합니다.

로비는 기존 `DTCWalletRead`의 읽기 경로와 Studio 전용 저장소 구분을 사용합니다. HTTP 요청 및 기존 `DTC_MINE_READ` 비밀 설정이 필요합니다. 최초 조회가 실패하면 예시 아이템을 지급하지 않고 화면에 조회 상태를 표시합니다. 저장 기록이 없으면 빈 목록을 표시합니다.

로비에서 바꾼 장착 선택은 채굴장으로 이동할 때 전달됩니다. 파티 서버로 다시 이동하는 경우에도 해당 선택을 전달합니다. 채굴장은 출발지, 시간, 사용자, 슬롯 수, 중복, 소유 여부와 외형을 확인한 뒤 본인 프로필에 적용합니다. 로비에서 바로 접속을 종료하면 변경한 선택이 채굴장에 저장되지 않습니다.

### 다른 사본에 반영하기

1. 채굴장의 [HUDData](../studio-main/mine-ui/HUDData.luau)와 [MinePartyArrival](../studio-main/MinePartyArrival.server.luau)에서 장착 요청 수신 및 전달 부분을 기존 서버 스크립트에 반영합니다.
2. 로비의 [CollectionAssets.rbxm](../studio-lobby/Collection/CollectionAssets.rbxm)을 가져옵니다. `ReplicatedStorage` 바로 아래에 `PetModels`, `BagDisplayModels`, `LobbyCollection` RemoteEvent가 각각 한 개씩 있어야 합니다.
3. [Collection 폴더](../studio-lobby/Collection/)의 `PetMotion`, `PetPreview`, `LobbyCollectionUI`를 같은 이름의 ModuleScript로 `ReplicatedStorage`에 둡니다. 기존 `MineUITheme`도 필요합니다. `PetCompanions`는 `StarterPlayerScripts`의 LocalScript입니다.
4. [로비 소스](../studio-lobby/)에서 `DTCWalletRead`와 `Aurum_server`는 ServerScriptService에, `Aurum_client`는 StarterPlayerScripts에 반영합니다. 다른 팀 변경이 있으면 해당 구간만 병합합니다.

## 채굴장 Twin Lab

![Studio 강화 연구소](../studio-main/assets/TwinLab/TwinLab_Studio.jpg)

[플레이 중 주입 장면](../studio-main/assets/TwinLab/TwinLab_Play.jpg) · [실제 강화 창](../studio-main/assets/TwinLab/TwinLab_GameUI.jpg)

- 현재 채굴장에는 이미 설치돼 있습니다. 이전 사본에서는 기존 네 부지와 `Upgrade Shop` 구조를 확인한 다음 [ApplyTwinLab](../studio-main/ApplyTwinLab.luau)을 편집 모드의 Command Bar에서 한 번 실행합니다. UI 버전 검사에서 중지되면 [현재 ShopFront](../studio-main/mine-ui/ShopFront.luau)의 강화 창과 테마 참조를 먼저 비교합니다.
- 설치 스크립트에 기계 생성 코드, `StarterPlayerScripts.TwinLab` LocalScript와 자식 `Motion` ModuleScript가 포함됩니다. 원래 상점과 ShopFront는 `ServerStorage.BeforeTwinLab`에 보관합니다. 기존 프롬프트 위치와 구매 경로를 유지합니다.
- 로봇팔, 코어, 모니터, 곡괭이, 두 부츠, 벨트, 복귀 링과 톱니가 구매와 독립적으로 작동합니다. 가까운 부지에서 부드럽게 재생하고 카메라에서 185스터드 이상 떨어지면 갱신을 멈춥니다. 고정 보호 영역이 캐릭터의 진입을 막고 움직이는 장식에는 물리 충돌을 적용하지 않습니다.
- 복원할 때는 편집 모드에서 설치된 TwinLab LocalScript와 부지별 새 상점을 제거하고 백업의 같은 부지 상점과 ShopFront 소스를 복구합니다. 설치 후 별도로 바꾼 UI는 복구 전에 비교합니다.

### 디자인 원본

[Blender](../studio-main/assets/TwinLab/TwinLab.blend) · [GLB](../studio-main/assets/TwinLab/TwinLab.glb) · [10초 영상](../studio-main/assets/TwinLab/TwinLab.mp4) · [주간](../studio-main/assets/TwinLab/UPGRADES.png) · [주입 장치](../studio-main/assets/TwinLab/Injection.png) · [야간](../studio-main/assets/TwinLab/Night.png)

Blender와 영상은 연출 참고용입니다. Studio에서는 상점의 기존 부품을 활용하고 Luau로 기계를 작동시킵니다. 발이 벨트에 닿을 때의 이동량과 복귀 궤적은 Studio용 Motion에 구현했습니다.

## 검증 기록

- 로비에서 빈 광석 목록, 미해금 실루엣, 장착 펫 추종을 확인했습니다. 격리된 테스트 데이터로 장착과 해제, 외형 전달, 미보유 펫 거절을 확인했습니다.
- 채굴장 플레이 테스트에서 네 부지의 강화 프롬프트와 구매 없이 반복되는 기계 동작을 확인했습니다. PC와 모바일 가로·세로 크기로 강화 창을 생성했습니다.
- [CheckTwinLab](../studio-main/tests/CheckTwinLab.luau)을 편집 모드에서 실행하면 복제한 네 상점에서 9초간 181개 시점을 검사합니다. 최소 간격은 부츠와 벨트 0.0127, 양쪽 부츠 0.2567, 톱니와 간판 0.0895스터드였습니다.
- 실제 재화 차감, 라이브 서버 간 이동 및 재접속 후 저장, 모바일 실기기 검증은 남아 있습니다. Git 푸시와 Roblox 라이브 게시는 별도입니다.
