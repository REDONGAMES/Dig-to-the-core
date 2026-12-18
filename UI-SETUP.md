# 채굴장과 로비 UI 적용

기본 설치 스크립트를 실행한 뒤 아래 소스를 적용한다. 같은 위치에 같은 이름의 인스턴스가 있으면 소스만 교체한다. 파일 이름에서 .client.luau, .server.luau 또는 .luau를 제외한 부분이 인스턴스 이름이다.

## 채굴장

- StarterPlayerScripts에 studio-main/DTCMineSettings.luau를 ModuleScript로 둔다. FirstHUD가 이 모듈을 사용한다.
- StarterPlayerScripts에 studio-main의 CounterPrompts, FacilityMenu, PlotCoolerFans를 LocalScript로 둔다.
- ServerScriptService에 studio-main/upgrade-tree/HUDService.luau, studio-main/PlotCooling.server.luau, studio-main/round-dig/DigServer.server.luau를 Script로 둔다. HUDService와 CounterPrompts는 함께 적용한다.
- 채굴장 효과음은 studio-audio/shovel-soil/DTCGameplayEffects.client.luau를 사용한다.

## 로비

StarterPlayerScripts에 studio-lobby의 DTCMineSettings를 ModuleScript로, Aurum_client와 DTCGameplayEffects를 LocalScript로 둔다. 로비용 설정 모듈에는 창을 연결하는 mount 함수가 있다.

## 확인

채굴장에서 도구 상점, 업그레이드, 자원 판매에 각각 접근해 E로 해당 창이 열리는지 확인한다. 시추기와 냉각기의 표시 상태와 전원 동작을 확인한다. 로비에서 설정을 열고 세 음량과 음소거, 재화 표시, 기본값 복원을 확인한다.
