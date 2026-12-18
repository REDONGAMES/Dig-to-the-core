-- Studio Edit. Apply together with ApplyDepositRotation before playing.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local server=game.ServerScriptService
local archive,dig,hud=server.MineArchive,server.DigServer,server.HUDData
local flow=dig.LavaFlow
local pending={}
local function patch(obj,old,new)
 local s=pending[obj] or obj.Source
 if s:find(new,1,true) then return end
 local a,b=s:find(old,1,true)
 assert(a and not s:find(old,b+1,true),obj.Name.." mismatch "..old)
 pending[obj]=s:sub(1,a-1)..new..s:sub(b+1)
end
patch(archive,[===[function A.write(a,x,y,z,left)]===],[===[-- Keep all compressed pages in the first plot's frame. Only the live view rotates.
function A.bindPlot(a,plot)
 local axis=plot.DigSite.Position-plot.Owner.Position
 local facing=if axis.X<0 then (if axis.Z<0 then 0 else 3) else (if axis.Z<0 then 1 else 2)
 if a.originFacing==nil then a.originFacing=facing end
 a.turn=(facing-a.originFacing)%4
 return a.turn
end
-- Inverse quarter-turn, for offsets around the grid centre.
function A.offset(turn,x,z)
 if turn==1 then return z,-x end
 if turn==2 then return -x,-z end
 if turn==3 then return -z,x end
 return x,z
end
local function cell(a,x,z)
 local t=a.turn
 if t==1 then return z,37-x end
 if t==2 then return 37-x,37-z end
 if t==3 then return 37-z,x end
 return x,z
end
function A.write(a,x,y,z,left)
 x,z=cell(a,x,z)]===])
patch(archive,[===[function A.empty(a,x,y,z)]===],[===[function A.empty(a,x,y,z)
 x,z=cell(a,x,z)]===])
patch(archive,[===[function A.flow(a,x,y,z,left)]===],[===[function A.flow(a,x,y,z,left)
 x,z=cell(a,x,z)]===])
patch(archive,[===[ local offset=((depth/4%16)*38+x)*38
 local pad=(#row-38)/2
 for z=1+pad,38+pad do
  local left=buffer.readu8(b,offset+z-1-pad)
  if buffer.len(b)==wetBytes and buffer.readbits(b,bytes*8+offset+z-1-pad,1)==1 then]===],[===[ local u,v=cell(a,x,0)
 local offset=((depth/4%16)*38+u)*38+v
 local t=a.turn
 local stride=if t==1 then 38 elseif t==2 then -1 elseif t==3 then -38 else 1
 local pad=(#row-38)/2
 for z=1+pad,38+pad do
  local k=offset+(z-1-pad)*stride
  local left=buffer.readu8(b,k)
  if buffer.len(b)==wetBytes and buffer.readbits(b,bytes*8+k,1)==1 then]===])
patch(archive,[===[version=1,seed=a.seed,volume=a.volume]===],[===[version=1,seed=a.seed,originFacing=a.originFacing,volume=a.volume]===])
patch(archive,[===[ a.volume=saved.volume]===],[===[ local facing=saved.originFacing
 if type(facing)=="number" and facing%1==0 and facing>=0 and facing<4 then a.originFacing=facing end
 a.volume=saved.volume]===])
patch(dig,[===[local material=sample(dx,4*z-radius-2)]===],[===[local dz=4*z-radius-2
                    local material=if m.turn==0 then sample(dx,dz) else sample(archive.offset(m.turn,dx,dz))]===])
patch(dig,[===[        m.owner,m.archive,m.ready=nil,nil,false]===],[===[        m.owner,m.archive,m.ready=nil,nil,false
        m.turn=0]===])
patch(dig,[===[    m.owner,m.archive,m.seed=player,data,data.seed]===],[===[    m.owner,m.archive,m.seed=player,data,data.seed
    m.turn=archive.bindPlot(data,m.plot)]===])
patch(dig,[===[prompt.Enabled=active~=nil and depth+4<=maxDepth
]===],[===[prompt.Enabled=active~=nil
]===])
patch(flow,[===[head=1,tail=0,phase=0]===],[===[head=1,tail=0,phase=m.turn or 0]===])
patch(hud,[===[  -- Terrain coordinates do not rotate when moving between plots.
  cf=cf+(delta-pos)]===],[===[  -- Record both position and heading in the saved mine's frame.
  cf=CFrame.Angles(0,(s.mine.turn or 0)*math.pi/2,0)*(cf+(delta-pos))]===])
patch(hud,[===[  target+=Vector3.new(math.round(pad.X/4)*4,0,math.round(pad.Z/4)*4)]===],[===[  target=CFrame.Angles(0,-(s.mine.turn or 0)*math.pi/2,0)*target
  target+=Vector3.new(math.round(pad.X/4)*4,0,math.round(pad.Z/4)*4)]===])
for obj,s in pending do
 if loadstring then local f,err=loadstring(s) assert(f,obj.Name.." "..tostring(err)) end
end
for obj,s in pending do obj.Source=s end
