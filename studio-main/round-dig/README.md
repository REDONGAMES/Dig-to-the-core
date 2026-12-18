# 채굴장 TAB 목록과 채굴 표시

대상은 채굴장 101836088541822입니다. 기존 Studio 프로젝트에서 스크립트의 Source를 교체하고 하위 인스턴스와 속성은 유지합니다.

| 파일 | Studio 위치 |
| --- | --- |
| DigClient.client.luau | StarterPlayer.StarterPlayerScripts.DigClient |
| DigServer.server.luau | ServerScriptService.DigServer |
| [DTCPlayerStats.server.luau](../DTCPlayerStats.server.luau) | ServerScriptService.DTCPlayerStats |

[업그레이드 상점 버전](../upgrade-tree/README.md)의 ToolCatalog, HUDService, HUDData와 기존 MineScale, MineFacets가 필요합니다. 예전 채굴 설치 스크립트를 다시 실행하면 변경 사항을 덮어쓸 수 있습니다.

- 일반 도구는 타격 면을 기준으로 둥글게 굴착합니다. 자동 시추기와 관리자 전체 굴착은 별도 판정을 유지합니다.
- 1인칭에서는 화면 중앙을 조준합니다. 진행 효과는 현재 노란 윤곽선 안으로 제한하고 도구별 반경 상한과 범위 강화를 반영합니다.
- Roblox 기본 플레이어 목록에 현재 채굴 깊이(km), 환생 횟수, 누적 금액을 표시합니다. 깊이는 지상으로 복귀하면 0으로 돌아갑니다. 로비 전용 백분위 집계는 이 스크립트에 포함되지 않습니다.

## 시추기 1~8단계 설치

채굴맵 편집 모드에서 기존 Core52 부지와 RigGallery, ForgeRigs가 있는 프로젝트를 사용합니다. 기존 스크립트의 자식은 유지하고 위 표의 두 스크립트와 upgrade-tree의 FirstHUD, ShopFront, HUDService, HUDData, ToolCatalog를 함께 반영합니다.

1. ServerStorage에 FleetAssembly와 RigAssembly ModuleScript를 준비하고 같은 이름의 .luau 파일 내용을 적용합니다.
2. REDONGAMES 그룹 메시를 읽을 권한이 있는 계정으로 InstallFleet08.luau를 편집 모드 명령 모음에서 실행합니다. 기존 모델은 ServerStorage.BeforeFleetInstall에 보관합니다. 실행하면 편집용 부지의 시추기는 1단계로 초기화됩니다.
3. 플레이 테스트에서 보유 단계 선택과 단계별 깊이 복원, 8단계 양쪽 통로, 굴착면과 입구 효과를 확인합니다. 상점 강화는 최고 보유 단계를 기준으로 합니다.

설치 스크립트의 메시 목록은 Studio 최종본입니다. 8단계 하부는 기존 Blender 파일에서 양옆으로 14스터드씩 이동한 그룹 모델 131177819110236을 반영했습니다. 채굴 범위는 최대 폭이고 둥근 모서리와 굴곡 때문에 실제 채굴량은 줄어듭니다.
