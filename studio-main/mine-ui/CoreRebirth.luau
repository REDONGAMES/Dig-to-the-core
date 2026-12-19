local R={limit=30,depth=20000}
R.ranks={
 {0,"견습 광부","ADC2DA"},{1,"숙련 광부","87E399"},{3,"지하 탐험가","6CEBDC"},
 {5,"광산의 달인","70B9FF"},{10,"코어 헌터","BC95FF"},{15,"지구 정복자","FFAF64"},
 {20,"코어 군주","FF646E"},{25,"초월자","FFD364"},{30,"CORE GOD","FF98E2"}
}
function R.count(n)
 return if type(n)=="number" and n==n then math.clamp(math.floor(n),0,R.limit) else 0
end
function R.rank(n)
 for i=#R.ranks,1,-1 do
  if R.count(n)>=R.ranks[i][1] then return R.ranks[i],R.ranks[i+1],i end
 end
end
function R.bonuses(n)
 n=R.count(n)
 return 1+n*.5,1+n*.2,n*5
end
-- Keep R.depth as the full-depth clear threshold.
function R.goal(n)
 n=math.min(R.count(n),R.limit-1)
 return 16000+100*n+100*math.max(0,n-18)
end
function R.coinGoal(n)
 local k=math.min(R.count(n)+1,R.limit)
 return tostring(k*k).."00000000000000"
end
function R.can(d,expected)
 local n=R.count(d.Rebirth)
 if n>=R.limit then return false,"최고 등급에 도달했어요." end
 if expected~=n then return false,"현재 환생 횟수를 다시 확인해 주세요." end
 local goal=R.goal(n)
 if (d.BestDepth or 0)<goal then return false,("이번 부지에서 %d스터드까지 굴착해 주세요."):format(goal) end
 local cash=require(game.ReplicatedStorage.ToolCatalog).cash
 if cash.less(d.RunCoins or 0,R.coinGoal(n)) then return false,"이번 회차에 코인 "..cash.format(R.coinGoal(n)).."을 획득해 주세요." end
 return true
end
function R.reset(d,fresh)
 for _,key in {"Pets","Equipped","PetStacks","PetStyles","PetRevision","Relics","GiftDays","GiftClub","MinePlaySeconds","LifetimeCoins"} do
  fresh[key]=d[key]
 end
 fresh.Rebirth=R.count(d.Rebirth)+1
 fresh.Clears=d.Clears or 0
 fresh.HighestDepth=math.max(d.HighestDepth or 0,d.BestDepth or 0)
 fresh.RunCoins=0
 fresh.PlotAccess=d.PlotAccess
 fresh.RigLevel=0
 fresh.EquippedRig=0
 fresh.CoolerTier=1
 fresh.TerrainRemainder={}
 fresh.RigStock={}
 return fresh
end
return R
