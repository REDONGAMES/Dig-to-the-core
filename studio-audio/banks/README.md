# Dig to the Core 효과음 뱅크 검증 기록

2026-12-17 · 원본 확인 리비전 `ccfe5de7a26d92ceda81854e78a84a0d0e79ca84`

## 빌드

이 디렉터리에서 Python 3.12 이상으로 `python build.py OUTPUT_DIR`를 실행한다. Preview 파일은 읽지 않는다. 두 index.csv에서 원본을 찾고 WAV 폴더 목록과 일대일로 대조한다. 같은 파일 크기의 경우 색인 순서를 유지하며 큰 파일부터 가장 짧은 뱅크에 배정한다. 출력 WAV는 소스에서 재생성 가능하며 manifest.json에 SHA-256과 프레임 수, 바이트 수를 기록했다.

- impact-01 240개와 sfx-02-11 751개, 총 991개. 이름 중복 없음.
- 10개 모두 48 kHz 모노 24비트 PCM. 최장 116.583초 미만, 최대 16,787,891바이트.
- regions.csv는 0부터 세며 시작 프레임 포함, 끝 프레임 제외. 각 클립 양쪽 3,840프레임씩 무음. 991개 구간의 PCM과 무음을 출력 WAV에서 다시 읽어 바이트 단위로 확인했다.
- 원본 프레임 수를 유지하려면 다른 음원으로 대체하거나 변환하지 않는다.

## Roblox 상태

REDONGAMES 그룹 584250858의 Studio 인벤토리에서 DTC_SFX_20261217 검색 결과 0건. 첫 WAV는 Studio MCP의 업로드 디렉터리 제한으로 전송 전 거부됐다. 생성 0개, 비용 0, 심사 및 Use 권한 부여 대기. assets.json의 null은 미등록이다. 재시도 전 그룹 소유와 이름별 중복을 다시 확인한다. 기존 에셋이 있으면 동일 뱅크인지 확인 후 재사용한다.

두 맵에서 `python render.py check.luau --check`로 만든 코드를 Studio MCP로 실행했다. 각 StarterPlayerScripts.DTCGameplayEffects 복사본을 현재 소스 기준으로 변환한 뒤 Luau 컴파일과 AudioPlayer.PlaybackRegion, LoopRegion 991쌍 설정 및 읽기 검증을 통과했다. 채굴장은 플레이 서버, 로비는 편집 모드에서 검사했다. 리스너 위치, 감쇠, 볼륨, 발생 조건은 기존 소스를 유지한다.

실제 적용은 보류했다. 그룹 소유, 심사 승인, Universe 10785962084 및 10786765218의 Use 권한을 각각 확인한 뒤 assets.json에 실제 ID 문자열, approved, use 목록을 기록한다. `python render.py apply.luau`는 이 값이 누락되면 중단된다. 생성된 스크립트를 본 맵 101836088541822와 로비 85006610134536의 편집 모드에서 실행한다. 로컬 OGG가 없는 환경에서 단발음의 시작과 끝, 루프 경계, 거리 감쇠와 볼륨, Roblox 인코딩 후 타이밍을 검증해야 한다. 게임은 게시하지 않았다.
