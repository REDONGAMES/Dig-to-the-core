# 시작 화면

로비(85006610134536)와 채굴장(101836088541822)에서 공통으로 사용하는 시작 화면이다. 기존 Studio 편집본에 적용되어 있다.

1. 시작 화면 이미지는 Roblox에 등록한 이미지 7개를 사용한다. 로컬 이미지 설치가 필요 없다. Studio에서 로컬 효과음이 필요할 때만 InstallStudioStartup.ps1을 실행한다.
2. 양쪽 ReplicatedFirst에 DTCStartup이라는 LocalScript를 두고 DTCStartup.client.luau를 적용한다. 기존 인스턴스가 있으면 소스만 교체한다.
3. 로비 ServerScriptService에만 DTCJoinOrigin이라는 Script로 DTCJoinOrigin.server.luau를 적용한다.

Studio에서는 로비에서만 로고를 표시하고 채굴장에서는 바로 로딩 화면을 표시한다. 공개 게임은 로비 최초 입장에서만 검은 배경에서 양쪽 날개를 하나의 조명으로 비추고 RED ON을 물들인다. 채굴장 및 채굴장에서 돌아오는 로비에서는 인트로를 생략한다. 두 곳 모두 로딩 중 드릴 효과음을 재생하고 암전 후 맵을 표시한다. 진행률은 연출용이며 준비 전에는 94%에서 대기한다. 채굴장에서는 로딩 중 기본 배낭을 숨긴다.

로비와 채굴장 모두 이미지 7개의 사용 권한을 확인했다. 이미지 교체 시 두 경험에 다시 권한을 부여한다. Studio 로컬 오디오는 플레이어에게 배포되지 않는다. 오디오 등록 후 로비 DTCStartup의 IntroAudioId와 양쪽 DTCStartup의 DrillAudioId 문자열 속성에 허용된 rbxassetid:// 형식의 값을 지정한다.
