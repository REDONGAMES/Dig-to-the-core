-- Apply in main Studio Edit after FirstHUD. The server's BestDigDepth is unchanged.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local hud=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local s=hud.Source
local function patch(old,new)
 if s:find(new,1,true) then return end
 local a,b=s:find(old,1,true)
 assert(a and not s:find(old,b+1,true),"FirstHUD changed: "..old)
 s=s:sub(1,a-1)..new..s:sub(b+1)
end
patch([===[text(prog,"최대 굴착"]===],[===[text(prog,"현재 깊이"]===])
patch([===[local percent=math.clamp(best/total,0,1)]===],[===[local percent=math.clamp(currentDepth/total,0,1)]===])
patch([===[local pct=math.clamp(best/total,0,1)]===],[===[local pct=math.clamp(currentDepth/total,0,1)]===])
patch([===[percentText.Name="BestPercent"]===],[===[percentText.Name="CurrentPercent"]===])
patch([===[math.round(best*10000/total)]===],[===[math.round(currentDepth*10000/total)]===])
patch([===[local ratio=text(a,"",184,172,219,27,15,CYAN)
  local remain=text(a,"",184,201,219,26,15)]===],[===[local ratio=text(a,"",184,169,219,25,15,CYAN)
  local remain=text(a,"",184,194,219,23,14)
  local recordLabel=text(a,"",184,221,219,23,14,"FFCF62")
  recordLabel.Name="PlotRecord"]===])
patch([===[ratio.Text="최대 진행도  "..percentText.Text]===],[===[ratio.Text="현재 진행도  "..percentText.Text
   recordLabel.Text="최대 굴착  "..scaleDepth.format(best).." km"]===])
patch([===[local globe=rect(a,23,76,154,154)]===],[===[local globe=rect(a,23,82,154,154)]===])
patch([===[  for _,v in ipairs({{154,DARK},{148,"BF8F49"},{140,DARK},{128,"438C92"},{114,"9B573B"},{100,"D0522C"},{79,"FC742A"},{53,"FFB936"},{31,"FFE078"},{14,"FFF4C2"}}) do
   local n=(154-v[1])/2;dot(globe,n,n,v[1],v[2])
  end]===],[===[  dot(globe,0,0,154,DARK)
  dot(globe,3,3,148,"BF8F49")
  dot(globe,6,6,142,DARK)
  local outer=0
  for i,layer in ipairs(zones) do
   local radius=62*(1-outer/total)
   dot(globe,77-radius,77-radius,radius*2,layer[3])
   outer=layer[1]
  end]===])
patch([===[["진행도"]="굴착 진행도"]===],[===[["진행도"]="굴착 진행도",["깊이"]="굴착 진행도"]===])
if loadstring then local f,err=loadstring(s) assert(f,err) end
if hud.Source~=s then hud.Source=s end
