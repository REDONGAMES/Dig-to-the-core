# Flow 배경 음악

채굴장과 로비의 Studio 테스트용 재생 순서는 19 → 20 → 22 → 23 → 19입니다. 로비의 배경 음악 볼륨과 이동 시 페이드는 같은 Sound에 적용됩니다.

## Studio 설치

1. Roblox Studio를 실행하고 이 폴더의 InstallStudioAudio.ps1을 PowerShell에서 실행합니다. 현재 실행 중인 Studio 버전의 content/sounds/DTCFlow 폴더에 OGG 네 개를 설치합니다. Studio 업데이트 후 설치 경로가 바뀌거나 다른 PC에서 테스트하면 다시 실행하세요.
2. Team Create에 이미 반영된 맵에서는 플레이 테스트만 실행하세요. 기존 맵에서 다시 설치할 때는 MineMusic 또는 Aurum_client를 먼저 설치하고 편집 모드에서 ApplyFlow.luau를 실행하세요.
3. SoundService.DTCFlow의 TrackIndex가 1부터 4까지 진행한 뒤 1로 돌아오는지 확인하세요.

Roblox 오디오 ID 등록 전에는 로컬 파일을 사용할 수 없는 환경에서 기존 배경 음악을 재생합니다. 플레이어용 배포는 각 체험에 허용된 오디오 ID를 ApplyFlow.luau의 remote에 순서대로 지정하고 양쪽 편집본에 다시 적용한 뒤 별도로 게시해야 합니다.

## Samples

Drums from [MuldjordKit](https://freepats.zenvoid.org/Percussion/acoustic-drum-kit.html) by Lars Muldjord, stereo edition by Roberto for FreePats, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Cropped, pitched, equalized and mixed. FreePats Upright Piano KW and Finger Bass YR, and Versilian Studios VSCO 2 CE are CC0. FlameStudios FSS Steel String Guitar via FreePats uses GPLv3 with the composition exception.
