-- Studio Edit smoke test, shared by the lobby and mine. No player data is touched.
local rs=game:GetService("ReplicatedStorage")
local mod=rs.DTCTranslations:Clone()
local tr=require(mod)
mod:Destroy()
local cases={
 {"외핵에서 잠수복을 입으면 열기가 초당 1%씩 내려가요.","1%","1%"},
 {"8단계 · 1988스터드 · 접속 중에만 작동","Tier 8","1988格"},
 {"환생  ·  1위","#1","第1名"},
 {"−96% 강화  ·  1.64T 코인","−96%","1.64T"},
 {"가방 열기  ›","Open bag","打开背包"},
 {"가방이 가득 찼어요","Bag full","背包已满"},
 {"광물 감정사 앞 민트색 원에서 판매하세요","appraiser","鉴定师"},
 {"광물은 표면을 80% 이상 드러내면 캘 수 있어요.","80%","80%"},
 {"유물은 70%만 드러내도 회수할 수 있어요!","70%","70%"},
 {"공동 보석은 금 한 개에 +72, 다이아몬드 한 개에 +540!","72","540"},
 {"설정  ›  부지 권한 관리","Plot access","地块权限"},
 {"자동 저장   /   등록 12명   /   방문 2명","Listed 12","访客 2"},
 {"공개 범위를 화이트리스트(으)로 변경  ·  한 번 더 눌러 확정","Allowlist","白名单"},
 {"@Player_123 삭제  ·  한 번 더 눌러 확정","@Player_123","@Player_123"},
 {"출입 권한이 없어요","denied","权限"},
 {"현재 6단계","Tier 6","第6阶段"},
 {"시추기 8단계 장착 완료 · 시추기 옆에서 다시 시작하세요.","Tier 8","8级"},
 {"일반 삽 Lv.1 · 누르는 동안 채굴","Hold to mine","按住采矿"},
 {"광석 코인 2배 확률 +5% (합산 한도 20%)","20%","20%"},
 {"토끼  ·  현재 15마리 보유","Owned: 15","持有 15"},
 {"레일건 유지","railgun","轨道炮"},
 {"화상 위험","Burn","灼伤"},
 {"가방 Lv.4  ·  530칸으로 늘어났어요.","530 slots","530 格"},
 {"이번 부지에서 20000스터드까지 굴착해 주세요.","20000","20000"},
 {"내 부지로 돌아가면 환생 조건을 확인할 수 있어요.","rebirth","转生"},
 {"공동 보석이 90개 더 필요해요.","90","90"},
 {"30번째 환생 완료   ·   새 칭호 획득","New title","新称号"},
 {"1,250 + ×2","1,250 + ×2","1,250 + ×2"},
}
for _,c in cases do
 assert(tr(c[1],"ko")==c[1],"Korean changed")
 for i,lang in {"en","zh"} do
  local v=tr(c[1],lang)
  assert(not v:find("[\234-\237][\128-\191][\128-\191]") and v:find(c[i+1],1,true),lang.." "..c[1].." => "..v)
 end
end
assert(tr("금님의 부지에 방문할 수 있어요.","en"):find("금",1,true),"Player name translated")
return #cases*3+1
