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
