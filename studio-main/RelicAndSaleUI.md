# 고대 유물 도감과 자원 판매

본 맵에 FirstHUD, ShopFront, MineSimple14와 PlotA의 유물 전시대를 설치한 뒤 편집 모드에서 다음 순서로 적용한다.

1. `ApplySaleThumbnails.luau`로 판매창의 지반 아이콘을 등록한다.
2. `ApplyTerrainIconLink.luau`로 가방과 획득 알림에 같은 아이콘을 연결한다.
3. `ApplyAncientRelicBook.luau`로 유물 메뉴와 가방의 도감 버튼을 연결하고 전시대에서 미리보기 메시를 복사한다. 유물 모델을 교체하면 이 단계도 다시 실행한다.

`tests/CheckSaleThumbnails.luau`, `tests/CheckAncientRelicBook.luau`와 `tests/CheckRelicSales.luau`는 분리 테스트다. 마지막 테스트는 임시 프로필과 가상 저장소에서 판매창과 가방 아이콘, 직접 회수한 파라오의 무덤의 판매 보너스, 부지 방문 중 효과와 복귀 후 상태, 중복 판매 방지를 확인한다.

실제 플레이에서는 모서리의 유물 메뉴와 가방의 고대 유물 도감이 같은 화면을 여는지, 모바일에서 카드가 잘 읽히는지, 이미지와 모델이 정상 로드되는지 확인한다.
