# 부지 입구 기준 광산 복원

본 맵 Studio 편집 모드에서 현재 HUD와 DigServer 설치 후 `ApplyDepositRotation.luau`와 `ApplyPlotRotation.luau`를 순서대로 실행한다. 둘을 모두 적용한 뒤 테스트한다. 시설 관리창은 `FacilityMenu.client.luau`와 `PlotCooling.server.luau`를 함께 사용한다. 기존 설치 스크립트나 개별 스냅샷으로 모듈을 덮어쓴 경우 두 패치를 다시 실행한다.

## 저장 호환성

- 저장된 광산에 `originFacing`이 없으면 처음 배정받은 부지의 입구 방향을 기준으로 기록한다. 이전 버전에서 이미 발생한 갱도 어긋남은 자동 보정하지 않는다.
- 기준 부지는 A, B, D, C 순서로 0~3이다. 각 이동에서 원래 기준과 현재 입구의 차이만 적용한다. 광산 페이지를 통째로 다시 쓰지 않는다.
- 지형과 용암은 38×38 격자 중심, 광물과 유물은 원래 시드와 셀 번호를 유지한다. 복귀 위치와 시선은 저장과 복원에서 서로 반대 방향으로 변환한다. 마당과 공용 구역의 복귀 방식은 유지한다.
- 수동 테스트 시 입구에서 왼쪽으로 짧은 갱도를 만든 후 다른 부지로 재입장한다. 왼쪽에 갱도가 남는지, 기존 시추 구멍에 드릴이 맞는지, 돌아온 캐릭터가 같은 방향을 보는지 확인한다.

## 분리 테스트

편집 모드에서 `tests/CheckPlotRotation.luau`, `tests/CheckDepositRotation.luau`, `tests/CheckDeathAndReturn.luau`, `tests/CheckPlotFacilities.luau`를 각각 실행한다.
