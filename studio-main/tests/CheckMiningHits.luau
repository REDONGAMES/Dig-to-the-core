-- Main place, Studio Edit. Exercise the installed excavation code without writing Terrain.
assert(not game.RunService:IsRunning())
local s=game.ServerScriptService.DigServer.Source
local body=s:sub(assert(s:find("local function roundWeight",1,true)),assert(s:find("-- The rig cuts",1,true))-1)
local run=assert(loadstring([==[
local now=0
local os={clock=function() return now end}
local V=Vector3.new
local HALF,DEPTH=75,20000
local tools=require(game.ReplicatedStorage.ToolCatalog:Clone())
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local resourceBySlot={[1]="Terrain_Soil",[2]="Terrain_Stone"}
local function extend() end
local archive={write=function() end}
local deposits={reveal=function() end}
local paid,block=0,false
local hud={RecordDig=function() end}
function hud.BeginDig()
 if block then return end
 return function(_,ticks) paid+=ticks return ticks end,function() end
end
local bagNotice={}
local terrain={}
local points={}
local function cell(p,ticks,slot)
 points[p]={ticks,slot or 1}
end
function terrain:ReadVoxelChannels(region)
 local origin=region.CFrame.Position-region.Size/2
 local function channel(field)
  local a={}
  for x=1,region.Size.X/4 do
   a[x]={}
   for y=1,region.Size.Y/4 do
    local row={}
    a[x][y]=row
    for z=1,region.Size.Z/4 do
     local v=points[origin+V(x-.5,y-.5,z-.5)*4]
     row[z]=if not v then 0 elseif field==1 then v[1]/255 else v[field] or 0
    end
   end
  end
  return a
 end
 return {SolidOccupancy=channel(1),SolidMaterialIndex=channel(2),LiquidOccupancy=channel(3)}
end
function terrain:WriteVoxelChannels(region,_,cells)
 local origin=region.CFrame.Position-region.Size/2
 for p,v in points do
  local q=(p-origin)/4+V(.5,.5,.5)
  v[1]=math.round(cells.SolidOccupancy[q.X][q.Y][q.Z]*255)
  v[3]=cells.LiquidOccupancy[q.X][q.Y][q.Z]
 end
end
]==]..body..[==[
local mine={x=0,z=0,cx=0,cz=0,wear={},archive={volume=0}}
local user={GetAttribute=function() end}
local guest={GetAttribute=function() end}
local soil,stone=V(-2,-34,2),V(2,-34,2)
local n=Vector3.yAxis
local function cut(pos,who,tool,level,material)
    local hit={Position=pos+n*2,Normal=n,Material=material or scale.Palette.Soil.material}
    return excavate(mine,hit,who,tool,false,nil,level)
end
local cases=0
for id,tool in tools.tools do
    if tool.row~=1 then continue end
    for _,level in {1,5} do
        for slot,key in {"Terrain_Soil","Terrain_Stone"} do
            local hits=tools.hits(tool,key,34,level)
            assert(hits>=2)
            points={} paid=0 mine.wear={}
            cell(soil,255,slot)
            for i=1,hits do
                now+=.15
                local volume,_,progress,wet,broken,kind,point=cut(soil,if i%2==1 then user else guest,tool,level,scale.Palette[key:sub(9)].material)
                assert(not wet and kind==key:sub(9) and point==soil,id)
                assert(math.abs(progress-i/hits)<.00001,id.." progress")
                if i<hits then
                    assert(not broken and volume==0 and paid==0 and points[soil][1]==255)
                    assert(mine.wear[soil] and math.abs(mine.wear[soil].expires-now-3)<.001)
                else
                    assert(broken and volume==64 and points[soil][1]==0 and paid==255 and not mine.wear[soil])
                end
            end
            cases+=1
        end
    end
    local a=tools.hits(tool,"Terrain_Soil",34,1)
    local b=tools.hits(tool,"Terrain_Stone",34,1)
    assert(a<b)
    points={} paid=0 mine.wear={}
    cell(soil,255,1)
    cell(stone,255,2)
    for i=1,b do
        now+=.15
        cut((soil+stone)/2,user,tool,1)
        assert(points[soil][1]==(if i<a then 255 else 0),id.." soil timing")
        assert(points[stone][1]==(if i<b then 255 else 0),id.." rock timing")
    end
    assert(paid==510)
end
assert(cases>0)
points={} paid=0 mine.wear={}
cell(soil,255,1)
local _,_,first=cut(soil,user,tools.tools.Spade,1)
now+=3.01
local _,_,again=cut(soil,guest,tools.tools.Spade,1)
assert(first>0 and again==first and paid==0,"expired damage carried over")
return cases
]==]))
local cases=run()
-- Current effects use impact chips, not the former persistent crack packet.
-- Route the real OnClientEvent branch into spies and avoid writing Workspace.
local client=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
local i=assert(client:find("remote.OnClientEvent:Connect(function(ch,id,interval,point,normal,tint,progress,wet,broken,kind)",1,true))
local j=assert(client:find("if catalog.tools[id].row==4 then",i,true))
local dispatch=assert(loadstring([==[
local workspace={CurrentCamera={CFrame=CFrame.identity}}
local player={Character={}}
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local remote={OnClientEvent={Connect=function(t,fn)t.fire=fn end}}
local cracks,bursts,acks=0,0,0
local function fracture() cracks+=1 end
local function impact() bursts+=1 end
local cutFill={hit=function()acks+=1 end}
]==]..client:sub(i,j-1)..[==[
end)
for _,kind in {"Soil","Stone","Upper","Lower","Iron","Lava","Liquid"} do
    local wet=kind=="Lava" or kind=="Liquid"
    local before=cracks
    remote.OnClientEvent.fire(player.Character,"Spade",.5,Vector3.zero,Vector3.yAxis,Color3.new(),.5,wet,false,kind)
    assert(cracks==before+(if wet then 0 else 1),kind)
end
assert(acks==7 and bursts==7 and cracks==5)
return cracks
]==]))
return {shovelCases=cases,solidEffects=dispatch(),expiry=true,mixed=true,shared=true}
