# 시작 화면

로비(85006610134536)와 채굴장(101836088541822)에서 공통으로 사용하는 시작 화면이다. 기존 Studio 편집본에 적용되어 있다.

1. Studio를 연 상태에서 이 폴더의 InstallStudioStartup.ps1을 실행하면 해당 버전의 content 폴더에 이미지와 효과음이 설치된다. 다른 PC나 Studio 버전에서도 한 번 실행한다.
2. 양쪽 ReplicatedFirst에 DTCStartup이라는 LocalScript를 두고 DTCStartup.client.luau를 적용한다. 기존 인스턴스가 있으면 소스만 교체한다.
3. 로비 ServerScriptService에만 DTCJoinOrigin이라는 Script로 DTCJoinOrigin.server.luau를 적용한다.

로비 최초 입장에서는 검은 배경에서 양쪽 날개를 하나의 조명으로 비추고 RED ON을 물들인다. 채굴장 및 채굴장에서 돌아오는 로비에서는 인트로를 생략한다. 두 곳 모두 로딩 중 드릴 효과음을 재생하고 암전 후 맵을 표시한다. 진행률은 연출용이며 준비 전에는 94%에서 대기한다. 채굴장에서는 로딩 중 기본 배낭을 숨긴다.

공개 전에는 각 경험의 이미지 사용 권한을 확인한다. 특히 채굴장은 소유자가 다르다. Studio 로컬 오디오는 플레이어에게 배포되지 않는다. 오디오 등록 후 로비 DTCStartup의 IntroAudioId와 양쪽 DTCStartup의 DrillAudioId 문자열 속성에 허용된 rbxassetid:// 형식의 값을 지정한다. Studio의 Alloy 파일에는 마지막 모서리 보정이 포함되어 있다. 등록된 대체 이미지에는 그 보정이 빠져 있다.
