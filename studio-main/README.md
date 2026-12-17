# Dig to the Core 본 맵

### 부지 유물 효과

HUD와 굴착 스크립트, 달리기 및 상점을 설치한 뒤 [ApplyRelicIntegration](ApplyRelicIntegration.luau)을 실행합니다. 이 단계는 SiteController 이동 속도와 선택 모듈 ShopFront의 판매 견적·장비 수치·용량 표시에 적용됩니다. 기존 가방에서 부지 유물 효과를 열 수 있습니다.

각 유물이 배치된 64스터드 구간의 399번 셀에 직접 회수 상태 3이 저장되면 효과가 활성화됩니다. 자동 보상 상태 2는 직접 회수할 때까지 제외합니다. 효과는 현재 부지의 저장 기록을 기준으로 계산하며 개인 가방과 코인은 각자 유지합니다. 파라오의 무덤과 메갈로돈을 함께 전시하면 시추 판매액에 총 30%를 더하고 정수 단위로 나눕니다. [CheckRelicBenefits](tests/CheckRelicBenefits.luau)로 저장 복원과 부지 전환을 검사할 수 있습니다.

### 부지 냉각기와 자동 판매

새 맵에는 [ApplyPlotCoolers.luau](ApplyPlotCoolers.luau)로 부지별 냉각기와 회전 팬을 설치한 뒤 HUD와 굴착 스크립트를 적용합니다. 냉각기 1단계는 기본 제공되며 소유자가 기기 앞에서 E를 1초간 누르면 본인 코인으로 강화합니다. 2~5단계 비용은 25K, 8M, 3B, 8T입니다. 열기 증가와 용암·외핵 접촉 중 과열 피해가 각각 10%, 25%, 40%, 55%, 70% 줄어듭니다. 방문자는 현재 부지의 냉각 효과를 받습니다.

시추기의 2초 간격 자동 판매는 수동 가방과 별개입니다. 직전 판매액의 초당 환산액과 깊이는 시추기 조작 안내에 표시합니다. 참여자는 실제 부지와 호스트가 모두 일치해야 하며 나머지 코인은 UserId 순으로 돌아가며 받습니다. [CheckPlotFacilities](tests/CheckPlotFacilities.luau)는 임시 프로필에서 정산과 냉각 단계를 검사합니다.

### 수직 시추기 8단계 설치

편집 모드에서 `ApplyMineHUD.luau`를 실행하고 네 부지에 시추기 받침이 있는지 확인합니다. 처음 설치할 때는 `ServerStorage.Basic_Iron`으로 `ApplyVerticalExcavators.luau`를 먼저 실행해 받침을 만듭니다. `ServerStorage.DTC_ExcavatorsXL` 폴더의 수직 모델을 유지한 상태에서 [ApplyRigUpgrades.luau](ApplyRigUpgrades.luau), `ApplyMineDigging.luau` 순으로 실행합니다.

편집 모드에서는 8단계 중앙 배치를 미리 보여줍니다. 플레이 중 부지를 선택하면 소유자가 저장한 단계와 깊이를 불러옵니다. 도구 상점 세 번째 탭에서 유료 업그레이드를 확정하면 시추 깊이만 0으로 돌아갑니다. 받침 옆에서 E로 다시 가동합니다.

Studio에서 [REDONGAMES 그룹의 본 맵](https://create.roblox.com/dashboard/creations/experiences/10785962084/places/101836088541822/configure)을 열 때 Place ID `101836088541822`와 Universe ID `10785962084`를 확인하세요.

| 위치 | 용도 |
| --- | --- |
| [DigToTheCore_IndustrialMine.rbxl](DigToTheCore_IndustrialMine.rbxl) | 본 맵 Studio 파일 |
| [DigToTheCore_Surface52.rbxlx](DigToTheCore_Surface52.rbxlx) | v0.52 지표 빌드 |
| [assets/maps](assets/maps/) | CORE1 및 Oasis의 Blender 원본, 게이트·펜스·야자수 등 맵 제작 에셋과 기존 Studio 빌드 ZIP |
| [assets/ores](assets/ores/) | 광물 모델의 Blender 원본과 Studio용 GLB |

Oasis ZIP을 열 때는 해당 ZIP의 README와 동봉된 Studio 에셋을 사용하세요. 기존 배포본을 보관하는 ZIP이므로 그 안의 맵 파일과 에셋을 함께 다룹니다.

GitHub 자동 다운로드로 이 폴더도 각 PC에 내려옵니다. 본 맵의 맵 파일과 제작 에셋은 필요할 때 여기서 엽니다. 클라우드 공동 편집본과 로컬 파일의 버전은 Studio와 Git에서 각각 확인하세요.

## 무빙워크 속도와 광장 펫 기기 크기

본 맵의 Studio 편집 모드에서 [설치 명령](ApplyMineWalkwayAndPetGacha.luau)을 실행합니다. 무빙워크 여덟 줄의 운송 속도를 초당 38.5스터드로 설정하고, 광장 펫 기기 세 대를 Oasis57 크기의 70%로 맞춥니다. 기기는 원래 받침 중앙과 현재 방향을 유지합니다. 이전 배치의 기기 방향은 [AlignPetGacha.luau](AlignPetGacha.luau)로 정렬할 수 있습니다. 편집 모드와 플레이 테스트 서버에서 [검사 명령](tests/CheckMineWalkwayAndPetGacha.luau)을 실행합니다. 실제 벨트 속도는 플레이 테스트 서버에서 확인합니다.

## 공동 편집본의 굴착 기능 복원

본 맵의 최신 Core52와 부지 선택 시스템이 있는 상태에서 사용합니다. 위의 기존 맵 파일은 이전 버전입니다. 아래 스크립트는 본 맵 전용입니다.

1. Studio에서 플레이를 중지하고 팀원의 미반영 변경을 먼저 확인합니다. 아래 명령은 같은 이름의 스크립트 소스를 갱신합니다.
2. [ApplyMineHUD.luau](ApplyMineHUD.luau) 전체를 명령창에서 실행합니다. MineScale, HUD16Action, HUD 설정과 데이터, 부지 규칙, 체력 및 진행도 UI를 구성합니다.
3. [ApplyFoundryTools.luau](ApplyFoundryTools.luau)를 실행해 등록된 메시 ID로 `ServerStorage.Foundry24`의 장비 24종을 구성합니다. 이어서 [ApplyMineDigging.luau](ApplyMineDigging.luau)를 실행합니다. DigServer와 그 자식 DepositLayout, DigClient를 적용하고 낙하 제거 높이를 -20,500으로 설정합니다.
4. [ApplyDiscoveryEffects.luau](ApplyDiscoveryEffects.luau)를 실행합니다. 서버가 발굴 보상을 지급한 플레이어에게만 `MineDiscovery` 이벤트를 보내며, 클라이언트에서 광물과 유물의 발견 효과를 구분합니다.
5. Play에서 부지를 선택하고 도구를 장착해 굴착합니다. 최대 굴착 기록은 20,000스터드가 6,400km에 해당하며, 지상에 돌아와도 감소하지 않습니다. 경계에서 암반 벽이 보이고 더 파지지 않는지 확인합니다.

지형과 벽은 플레이 시 생성됩니다. 광물과 유물은 부지별 시드로 배치되며 중앙에도 유물이 생성될 수 있습니다. Studio에서는 API 접근이 허용되면 별도 `_Studio` 저장소를 사용합니다.

### 장비와 굴착

삽은 흙, 곡괭이와 드릴은 암석, 레일건은 액체 철에 효율적입니다. 삽과 곡괭이는 하나씩 클릭하고 드릴과 레일건은 누르고 있는 동안 작동합니다. F는 같은 방식으로 발밑을 팝니다. 상위 장비를 구매하면 같은 계열의 슬롯과 강화 수치를 이어받습니다. 기존 곡괭이와 드릴의 저장 키는 각 계열의 처음 세 단계로 유지됩니다.

일반 채굴은 ToolCatalog의 재질별 타격 횟수와 접촉 면적을 기준으로 복셀의 남은 양을 차감합니다. 실제 제거량만 가방과 저장 기록에 반영합니다. 관리자 전체 굴착과 고정식 시추기는 별도 규칙을 유지합니다. 임시 저장 모드에서 [CheckWorkshop](tests/CheckWorkshop.luau)으로 구매 순서, 단계별 속도와 범위, 슬롯 교체를 검사할 수 있습니다.

### 지층 및 깊이

진행도 기준 깊이는 고정하고, 실제 재질의 경계는 부지 시드에 따라 위아래 최대 150스터드까지 달라집니다. 320~11,520스터드 사이에는 160스터드 구간마다 용암 웅덩이가 하나씩 생성됩니다. 광석과 유물의 배치 난수는 따로 유지합니다. 용암과 외핵의 액체 철은 모두 레일건으로 채집하며, 가방과 판매 목록에는 서로 다른 자원으로 표시됩니다. [CheckMineGeology](tests/CheckMineGeology.luau)에서 시드 재현성과 지층 혼합을 검사합니다.

`MineScale.Layers`에서 경계와 색을 정의합니다. 지형은 4스터드 복셀 단위로 나뉘며 64스터드 생성 구간 안에서도 경계를 구분합니다.

| 지층 | 지표로부터 깊이 (스터드) | 환산 깊이 (km) | 표현 |
| --- | ---: | ---: | --- |
| 지각 | 0–2,500 | 0–800 | 적갈색 흙과 연회색 돌 |
| 상부 맨틀 | 2,500–7,250 | 800–2,320 | 갈색 판암 |
| 하부 맨틀 | 7,250–12,000 | 2,320–3,840 | 짙은 현무암 |
| 외핵 | 12,000–16,000 | 3,840–5,120 | 붉은 주황색 액체 |
| 내핵 | 16,000–20,000 | 5,120–6,400 | 은회색 철을 표현한 Glacier |

재질과 색은 `MineScale.Palette`에서 지정합니다. 지각은 처음 16스터드를 흙으로 채우고 부지 시드와 깊이에 따라 돌의 비율을 높입니다. 맨틀의 두 재질은 중간 깊이인 `MineScale.MantleSplit`을 기준으로 나누며, 각 4스터드 복셀의 중심으로 판정합니다. HUD에서는 기존처럼 네 지층으로 표시합니다.

외핵에는 Terrain의 액체 채널을 사용합니다. 수영 중에도 아래 구간이 생성됩니다. 외핵 주변에서만 해당 플레이어의 물 색과 반사를 조정하며, 벗어나면 원래 설정을 복원합니다. 깊이 표식과 지층 이름, 진행률, 상세창은 모두 서버가 기록한 최대 굴착 깊이(`BestDigDepth`)를 기준으로 표시합니다. 지상으로 돌아와도 기록은 유지됩니다.

## 광석 100종

Studio 편집 모드에서 `ApplyMineHUD.luau`를 먼저 실행해 OreCatalog를 설치한 뒤 `ApplyMineDigging.luau`를 실행합니다. 이름과 최초 등장 깊이는 [광석 목록](assets/ores/Ore100.csv)에 있습니다. 청금석은 기존 저장 키 `Lapis`를 유지합니다.

| 굴착 위치 | 지각 25종 | 상부 맨틀 30종 | 하부 맨틀 25종 | 외핵 10종 | 내핵 10종 |
|---|---:|---:|---:|---:|---:|
| 지각 | 100% | — | — | — | — |
| 상부 맨틀 | 15% | 85% | — | — | — |
| 하부 맨틀 | 15% | 15% | 70% | — | — |
| 외핵 | 2% | 6% | 12% | 80% | — |
| 내핵 | 1% | — | — | 19% | 80% |

지표부터 깊이 300스터드 미만까지는 광석이 생성되지 않습니다. 목록의 최초 등장 깊이가 300 미만인 광석은 300스터드부터 함께 등장합니다. 유물 배치는 유지하며 256–320스터드 구간에는 광석 50개를 배치합니다.

유물을 제외한 광석의 출신 지층별 확률입니다. 같은 지층에서는 해당 깊이까지 해금된 광석 중 최근 해금된 종류가 더 자주 나옵니다.

`ServerStorage.CrystalCabinet100` 아래에 GLB 메시명과 같은 MeshPart 또는 MeshPart를 포함한 Model이 있으면 사용합니다. 없는 종류는 임시 결정으로 표시합니다. 설치 스크립트는 모델을 업로드하지 않습니다.

Studio 플레이 모드에서 서버 명령창으로 [분포 검사](tests/CheckOreDistribution.luau)를 실행하면 시드 4개의 전 구간에서 197,000개의 광석을 검사합니다.
