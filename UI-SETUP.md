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

## 로비와 채굴장 최신 소스 반영

기존 Studio 플레이스에서 아래 소스를 교체한다. 기존 모델과 스크립트의 자식 인스턴스를 유지한다. 전체 맵 파일에는 이후 추가된 스크립트가 빠져 있을 수 있다.

- 두 맵에서 studio-main/mine-ui의 DTCLanguageClient는 StarterPlayerScripts, DTCLanguageBridge는 ServerScriptService, DTCLanguageMenu와 DTCTranslations는 ReplicatedStorage에 둔다.
- 두 맵에서 studio-audio/banks의 DTCAudioEngine과 DTCAudioBanks는 StarterPlayerScripts의 ModuleScript로 둔다. 로비는 studio-lobby의 DTCAudioBanks를 사용한다. DTCScoreEvents와 CoreRebirthUI는 각 맵의 LocalScript를 적용한다.
- 로비의 LobbyInteraction과 DrillDescent는 Aurum_client의 자식 ModuleScript다. 텔레포트 팁은 Aurum_client에서 관리한다.
- 채굴장에서는 studio-main/mine-ui의 HUDData와 HUDService를 기존 upgrade-tree 버전보다 우선한다. FirstHUD의 자식 ModuleScript로 ShopFront, RelicToast, AncientRelicBook을 적용한다. AncientRelicBook 아래 유물 모델 10종을 유지한다.
- 채굴장의 RelicRecoveryPrompt는 StarterPlayerScripts에 둔다. MineSimple14, RelicRecipes, ToolCatalog와 round-dig의 MineScale은 ReplicatedStorage에 둔다. DepositLayout과 Geology는 DigServer의 자식 ModuleScript다.
- 두 맵 모두 편집본을 반영한 뒤 새 플레이 테스트에서 확인한다. 유물은 표면 노출도 70%부터 직접 회수할 수 있다.

## 펫 동행과 뽑기 기계

- 양쪽 맵의 StarterPlayerScripts에 PetCompanions를 LocalScript로 둔다. 채굴장은 studio-main/mine-ui, 로비는 studio-lobby/Collection 소스를 사용한다. 로비의 PetFallback은 PetCompanions 아래 ModuleScript로 둔다.
- 두 맵에서 ReplicatedStorage의 PetModels와 PetMotion을 유지한다. 크기 조절은 동행용 복제본에만 적용한다.
- 채굴장 ServerScriptService의 PetStations와 StarterPlayerScripts의 CounterPrompts를 함께 적용한다. ReplicatedStorage의 MineUITheme, PetProgression, ToolCatalog가 필요하다.
