# 채굴장 HUD 및 상점 UI

PlaceId 101836088541822의 Studio 편집본에서 추출한 클라이언트 스크립트입니다. 같은 버전의 채굴장 사본에서 StarterPlayer → StarterPlayerScripts → FirstHUD의 Source와 그 자식 ModuleScript인 ShopFront의 Source를 각각 교체합니다. 나머지 자식 인스턴스와 속성은 유지하고 새 플레이 테스트를 시작합니다.

기존 upgrade-tree 폴더는 이전 버전입니다. 이 UI는 Studio의 ToolCatalog.toolFee, OreCatalog, HUD16Action의 oresMined 및 gemMined 이벤트와 지형 자원 판매 구역을 사용합니다. 이전 버전 서버에 단독으로 설치하지 마세요.

- HUD 최대 굴착은 최고 기록을 유지합니다. 상세 창의 현재 진행도와 막대는 현재 깊이를 따릅니다.
- 지상 복귀와 타격 속도의 단계는 각 가격표 길이를 사용합니다.
- 광석 아이콘은 가방으로 이동하고 자동 판매 금액은 코인 옆에 표시합니다.

편집본에서 두 스크립트를 컴파일하고 진행도 경계값 및 강화 단계 표시를 분리 테스트했습니다. 재접속 후 실제 거래와 기기별 화면 검증은 별도입니다.

## Matching server and shared modules

Use HUDService (Script) and HUDData (ModuleScript) in ServerScriptService, plus ToolCatalog and OreCatalog (ModuleScripts) in ReplicatedStorage. Keep the existing dependencies and attributes in the Studio project. Use these together with FirstHUD and ShopFront here. The older upgrade-tree files target a different revision.

Run AlignMineShops in Edit after the Ore Exchange has SaleShift4. The command aligns the other stalls to the exchange without moving the sale pad. The rig console uses the CoolerMount attribute on each plot.
