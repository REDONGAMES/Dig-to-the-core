# Studio와 GitHub에서 작업하기

[Dig to the Core](https://create.roblox.com/dashboard/creations/experiences/10785962084/overview)는 REDONGAMES 그룹의 Roblox 체험입니다. Studio에서 이 체험의 시작 플레이스(Place ID 101836088541822)를 열어 작업합니다.

## 다른 PC에서 처음 설정하기

[GitHub 작업 브랜치](https://github.com/REDONGAMES/Dig-to-the-core/tree/codex/common-foundation)를 로컬에 체크아웃합니다. Roblox Studio에서는 REDONGAMES 체험을 편집할 수 있는 계정으로 로그인합니다.

탐색기에서 아래 항목을 우클릭한 뒤 **스크립트 동기화 → 동기화 대상…**을 선택합니다. 폴더 경로는 이 저장소의 루트 기준입니다.

| Studio 탐색기 항목 | 선택할 폴더 | 동기화 파일 |
| --- | --- | --- |
| ServerScriptService | src | src/ServerScriptService/PlotRules.luau, src/ServerScriptService/SiteController.legacy.luau |
| StarterGui → SiteSelect → Choose | src/StarterGui/SiteSelect | src/StarterGui/SiteSelect/Choose.local.luau |

서버 서비스에는 **src**를 선택합니다. Studio가 선택한 위치에 **ServerScriptService** 폴더를 매핑합니다.

## 변경 사항 저장하기

Studio와 로컬 Luau 파일은 Script Sync로 서로 반영됩니다. 스크립트 변경은 Git에서 diff를 확인하고 커밋·푸시합니다. 다른 PC에서 GitHub 변경을 가져오려면 작업 브랜치를 pull합니다. 지형·모델과 체험 상태는 Studio의 클라우드 플레이스에서 관리합니다. [Roblox Script Sync 공식 문서](https://create.roblox.com/docs/scripting/sync)
