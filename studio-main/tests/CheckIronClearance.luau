-- Play Solo client. Simulated voxel walls, without moving the player's character.
local ps=game.Players.LocalPlayer.PlayerScripts
local function module(s,finish,result)
 local m=Instance.new("ModuleScript") m.Parent=ps
 s=s:gsub('local terrain=workspace.Terrain','local terrain=fake'):gsub('Instances={terrain}','Instances={workspace.Terrain}'):gsub('local guard=require.-\n','local guard=(function()\n'..ps.IronClearance.Source:gsub('local terrain=workspace.Terrain','local terrain=fake')..'\nend)()\n',1)
 local pre=[==[local function wetAt(p)
 local x,y,z=p.X+12000,p.Y+14000,p.Z+12000
 if y<0 then return true end
 if x<0 or z<0 then return true end
 if x<20 then return x>=4 or z>=4 or y>=4 end
 if x<40 then return x<20 or x>=28 or z>=8 end
 return x>=44 or z>=4 or y>=8
end
local fake={}
function fake:ReadVoxelChannels(region)
 local size=region.Size/4 local b=region.CFrame.Position-region.Size*.5
 local w,s={},{}
 for i=1,size.X do w[i]={} s[i]={} for j=1,size.Y do w[i][j]={} s[i][j]={} for k=1,size.Z do
 w[i][j][k]=wetAt(b+Vector3.new(i-.5,j-.5,k-.5)*4) and 1 or 0 s[i][j][k]=0
 end end end
 return {LiquidOccupancy=w,SolidOccupancy=s}
end
]==]
 m.Source=pre..s:sub(1,s:find(finish,1,true)-1).."\nreturn "..result
 local v=require(m) return m,v
end
local m,controller=module(ps.IronSurfaceSwim.Source,"local function surfaceInput","controller")
local n,cam=module(ps.MineTerrainCamera.Source,"local function update","{resolve,closeFace,clearFace,reset,protect}")
local root=Instance.new("Part",m) root.Anchored=false
local hum={Health=100,AutoRotate=true,GetState=function() return Enum.HumanoidStateType.Swimming end}
local count,wet,blocked,minimum=0,0,0,100
local function wetAt(p)
 local x,y,z=p.X+12000,p.Y+14000,p.Z+12000
 if y<0 then return true end
 if x<0 or z<0 then return true end
 if x<20 then return x>=4 or z>=4 or y>=4 end
 if x<40 then return x<20 or x>=28 or z>=8 end
 return x>=44 or z>=4 or y>=8
end
local fake={}
function fake:ReadVoxelChannels(region)
 local size=region.Size/4 local b=region.CFrame.Position-region.Size*.5
 local w,s={},{}
 for i=1,size.X do w[i]={} s[i]={} for j=1,size.Y do w[i][j]={} s[i][j]={} for k=1,size.Z do
 w[i][j][k]=wetAt(b+Vector3.new(i-.5,j-.5,k-.5)*4) and 1 or 0 s[i][j][k]=0
 end end end
 return {LiquidOccupancy=w,SolidOccupancy=s}
end
local t=fake local clipped=0
for _,center in {Vector3.new(-11998,-14000,-11998),Vector3.new(-11978,-14000,-11998),Vector3.new(-11958,-14000,-11998)} do
 for i=0,31 do
  local direction=CFrame.Angles(0,math.pi*i/16,0).LookVector
  local step=controller()
  hum.MoveDirection=direction
  root.Position=center-Vector3.yAxis*.34
  step(root,hum,1/60)
  for frame=1,28 do
   hum.Jump=frame%10<5 root.Position+=direction*(if frame%6==0 then 3.9 else .32)+Vector3.yAxis*(if hum.Jump then .72 else -.72)
   step(root,hum,1/60)
   local pos=root.Position
   local look=(direction-Vector3.yAxis*((frame-14)/3)).Unit
   local pivot,eye=cam[1](pos,pos,-look*.5,1/60,true)
   pivot,eye=cam[2](pivot,eye,look,1/60)
   pivot,eye=cam[5](pos,pivot,eye)
   local base=(eye/4):Floor()*4
   local w=t:ReadVoxelChannels(Region3.new(base,base+Vector3.one*4),4,{"LiquidOccupancy"}).LiquidOccupancy[1][1][1]
   if w>0 and eye.Y<base.Y+w*4 then wet+=1 end
   for _,v in {Vector3.xAxis,Vector3.yAxis,Vector3.zAxis} do if wetAt(eye+v*.65) or wetAt(eye-v*.65) then clipped+=1 break end end
   if (pos-center).Magnitude<1 then blocked+=1 end
   minimum=math.min(minimum,eye.Y-pos.Y)
   count+=1
  end
  task.wait() cam[3]() cam[4]()
 end
end
m:Destroy() n:Destroy()
assert(count==2688 and wet==0 and clipped==0 and blocked>0,"Liquid iron clearance regression")
return {frames=count,wet=wet,clipped=clipped,blocked=blocked,minHeight=minimum}
