# 채굴장 업그레이드 상점

플레이스 101836088541822의 Studio 편집본에서 사용한 육각형 강화 트리입니다. 부지 A~D의 Upgrade Shop 안에 있는 UpgradeEngineer에게 다가가 E를 누르면 열립니다. 육각형을 선택하면 해당 경로로 이동합니다. 선택된 금색 테두리 칸을 다시 누르거나 강화 버튼을 누르면 서버에 구매를 요청합니다.

![전체 보기](HexView.png)
![이동 속도 선택](HexFocus.png)

## 같은 버전의 채굴장에 이식

이 폴더는 별도 ShopFront를 사용하는 프로젝트의 소스 스냅샷입니다. 기존 ApplyMineHUD.luau만 실행한 기본 맵과는 구성이 다릅니다. 사본에서 기존 소스와 비교하고 아래 인스턴스의 Source에 변경 사항을 반영하세요. 기존 자식 모듈, 이미지, 속성을 유지합니다.

| 파일 | Studio 경로 |
| --- | --- |
| FirstHUD.luau | StarterPlayer.StarterPlayerScripts.FirstHUD |
| ShopFront.luau | StarterPlayer.StarterPlayerScripts.FirstHUD.ShopFront |
| ToolCatalog.luau | ReplicatedStorage.ToolCatalog |
| HUDData.luau | ServerScriptService.HUDData |
| HUDService.luau | ServerScriptService.HUDService |
| SiteController.luau | ServerScriptService.SiteController |

기존 4갈래 강화 버전이 설치되어 있다면 FirstHUD와 ShopFront만 업데이트합니다. 처음 설치할 경우 6개 파일을 함께 반영합니다. 각 부지의 Upgrade Shop > UpgradeEngineer > HumanoidRootPart가 필요합니다.

채굴 속도와 지상 복귀 대기 시간은 도구 상점의 기존 강화를 공유합니다. 이동 속도와 일반 장비 채굴 반경은 단계당 5%씩 최대 25%까지 증가합니다.

Studio에서 상점 열기, 경로 선택, 전체 보기 복귀를 확인했습니다. 다음 단계로 화면이 이동하는 동작은 로컬 예시 데이터로 확인했습니다. 실제 결제와 재접속 저장은 미검증입니다.
