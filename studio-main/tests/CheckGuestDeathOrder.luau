-- Studio Edit only. Settle an outstanding guest death on the guest wallet before switching home.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local target=game.ServerScriptService.HUDData
local src=target.Source
local function exercise(s)
 local a=assert(s:find("local function loseBag(pl,s,ch)",1,true))
 local b=assert(s:find("local function openSpot",a,true))
 local c=assert(s:find("function api.ReturnHome(pl)",b,true))
 local d=assert(s:find("function api.Mine(pl)",c,true))
 local code="local profiles,show,sync=... local api={}\n"..s:sub(a,b-1)..s:sub(c,d-1).."\nreturn api"
 local factory=assert(loadstring(code))
 for _,scenario in {"late","early","alive"} do
  local hum={Health=if scenario=="alive" then 100 else 0}
  local ch={FindFirstChildOfClass=function()return hum end}
  local pl={Character=ch,Site="PlotB",GetAttribute=function(self,k)return self[k]end}
  local host={}
  local guest={Coins=125,Ores={Grade0=4},TerrainRemainder={Grade0=12}}
  local home={Coins=300,Ores={Grade0=9},TerrainRemainder={Grade0=49},ReturnSpot={"mine",1,2,3,0}}
  local state={host=host,d=guest,home=home}
  local events=0
  local api=factory({[pl]=state},function()end,function()events+=1 end)
  if scenario=="early" then api.TrackPosition(pl,ch) end
  assert(api.ReturnHome(pl)==host and state.d==home and state.host==nil)
  api.TrackPosition(pl,ch)
  api.TrackPosition(pl,ch)
  assert(home.Ores.Grade0==9 and home.TerrainRemainder.Grade0==49 and home.ReturnSpot,"guest death wiped home bag")
  assert(home.Coins==300 and guest.Coins==125)
  if scenario=="alive" then
   assert(guest.Ores.Grade0==4 and guest.TerrainRemainder.Grade0==12 and events==0)
  else
   assert(guest.Ores.Grade0==0 and next(guest.TerrainRemainder)==nil and events==1)
  end
 end
end
exercise(src)
return "PASS: guest death before and after transfer"
