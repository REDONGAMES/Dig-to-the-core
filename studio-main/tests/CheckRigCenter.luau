local src=game.ServerScriptService.DigServer.Source
local cut=assert(loadstring("local V=Vector3.new\n"..src:sub(src:find("local function boreMargin",1,true),src:find("local function excavate",1,true)-1).."return boreCoverage"))()
local worst,checks=0,0
for i,spec in ipairs(require(game.ReplicatedStorage.ToolCatalog:Clone()).rigs) do
 for _,name in {"PlotA","PlotB","PlotC","PlotD"} do
 local c=workspace.Core52[name].DigSite.Position
 local x,z=c.X+math.sign(c.X)*spec.offset,c.Z+math.sign(c.Z)*spec.offset
 local h=spec.width*.5
 for k=0,63 do
 local d=math.floor(k*(spec.maxDepth-4)/252)*4
 local region=Region3.new(Vector3.new(x-h,-d-4,z-h),Vector3.new(x+h,-d,z+h)):ExpandToGrid(4)
 local w=cut(region,Vector3.new(x,-d-2,z),h)
 local n,mx,mz=0,0,0
 for a,row in w do for b,val in row do
 local k=math.round(val*(if d==0 then 128 else 255))
 n+=k
 mx+=k*(region.CFrame.X-region.Size.X/2+4*a-2-x)
 mz+=k*(region.CFrame.Z-region.Size.Z/2+4*b-2-z)
 end end
 worst=math.max(worst,math.sqrt(mx*mx+mz*mz)/n)
 checks+=1
 end
 task.wait()
 end
end
assert(checks==2048 and worst<.02,"bore off axis")
return {checks,worst}
