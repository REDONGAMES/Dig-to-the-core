# 채굴장 삽과 냉각기 V2

![Studio 모델](StudioPreview.png)

DTC_Foundry_V2.blend에 삽 3종과 냉각기 5단계가 들어 있습니다. [삽 렌더](Shovels.png) · [냉각기 렌더](Coolers.png)

## Studio 설치

1. 채굴장(101836088541822) 편집본을 백업합니다. ServerStorage에 ShovelV2가 있고 PlotCoolers의 각 모델에 FoundryV2가 있으면 이미 설치된 상태입니다.
2. 기존 Foundry 장비와 Core52의 네 부지가 있는 이전 버전에서는 플레이를 중지하고 [ApplyFoundryV2.luau](../../../ApplyFoundryV2.luau) 전체를 Studio 명령창에서 한 번 실행합니다. 모델과 코드가 함께 적용됩니다. 스크립트만 동기화한 경우에도 플레이 전에 모델을 설치해야 합니다.
3. 삽 3종과 냉각기 9개(템플릿 5개, 부지 4개) 설치 메시지를 확인하고 저장합니다.

강화 삽은 T자 손잡이 오른쪽 그립에 맞춥니다. 고열 또는 용암 피해로 사망하면 HUDService가 기존 HUDData의 사망 처리를 즉시 호출해 가방 자원을 비웁니다. 장비와 재화는 유지됩니다.
