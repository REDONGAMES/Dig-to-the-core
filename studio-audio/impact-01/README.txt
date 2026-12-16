DIG TO THE CORE   /   01   타격음과 지층 파괴음
2026-12-17  •  48 kHz 모노  •  WAV PCM 24 bit / OGG Vorbis
자체 합성한 단발 효과음 240종. 외부 샘플과 기존 음악은 포함하지 않음.
Preview는 청음 전용. 업로드 대상은 재질 폴더 안 파일만 선택. 두 포맷은 동일한 효과음이므로 한 종류만 사용.

00 흙  /  04 돌  /  08 상부 맨틀  /  12 하부 맨틀  /  16 용암  /  20 외핵  /  24 내핵  /  28 모래
각 4초 구간에서 약타, 보통, 강타, 파괴, 연속 타격 순으로 비교. 마지막 연타에는 도구 접촉음이 섞임.

기준 자료
https://github.com/REDONGAMES/Dig-to-the-core/tree/30f047437f478cba4b762e5b1cb222e2922bd0f7
docs/dig_to_the_core_game_design_v0.56.md §7 / studio-main/ApplyMineDigging.luau
studio-main/tests/CheckCutImpact.luau / CheckStrikeBalance.luau / CheckMiningCracks.luau
제작표 A203~219, A718~732의 지층 타격·균열·잔해 관련 부분. 간격·무음 처리는 재생 로직에 해당.
기존 저장소의 음악, Spray, Coral 및 ApplyDiscoveryEffects의 획득음은 이번 재질 충격과 별도.
실행 중 채굴장에서는 DTCFlow와 기본 캐릭터 소리 확인. 미사용 에셋 보관함 전체는 조사 범위 밖.

적용 제안 • 실제 Studio 변경 없음
1. 코드의 kind가 Soil Stone Upper Lower Lava Liquid Iron 중 하나면 같은 이름의 폴더를 선택. Sand는 향후 모래 굴착용 예비. 지표 조경에는 자동 적용하지 않음.
2. 보통 Hit 5종부터 시작. 약타 Light 3종, 강타 Heavy 3종은 대체 선택. 한 번에 한 종류만 재생. 직전 변주는 제외.
3. broken이면 Break 4종으로 교체. 관통 Through 2종은 깊게 뚫는 경우 선택. 여러 셀이 파괴돼도 Cluster 한 번 또는 대표 재질 한 번. 둘 다 겹치지 않기.
4. Debris 3종은 잔해, Scrape 2종은 표면 저항, Rig 2종은 RigImpact용. 모두 단발. 추가 파티클 위치마다 재생하지 않기.
5. Detail은 First, Branch, Stress 각 5종과 Spark, Partial, Cluster 각 3종. 실제 균열 단계가 바뀔 때만 작은 소리로 섞기. Lava와 Liquid에는 고체 균열 금지.
6. Tool은 Hand, Spoon, Spade, Pick, Drill, Suction, Bucket, Piston 각 3종. 장비 접촉을 덧입히는 소리. 기존 시안과 향후 장비 포함. 모터 지속음은 별도 범위.
7. 재질 기준 1.0에 도구 0.35, 잔해 0.25부터 비교. 연타는 70~100ms 안의 중복을 묶고 원거리 소리는 줄이기. Studio의 110스터드 시각 효과 범위 안에서도 소리는 더 짧게 감쇠 권장.
8. 파일명은 DTC_재질_동작_변주. index.csv에서 한글 설명, 길이, OGG 피크 확인 가능.
