-- Studio server. Use an isolated archive and unparented models.
assert(game.RunService:IsStudio())
local d=require(game.ServerScriptService.DigServer.DepositLayout)
local archive=require(game.ServerScriptService.MineArchive)
local out={}
for seed=1,12 do
 local m={seed=seed*53421,x=-225,z=-225,layouts={},deposits=Instance.new("Folder"),archive=archive.new(seed*53421)}
 for k=1,10 do
  local i=math.floor(math.min(2000*k,19000)/64)
  local list=d.generate(m,i)
  d.restore(m,list,i)
  local e=list[#list]
  local cf,s=e.model:GetBoundingBox()
  assert((cf.Position-e.pos).Magnitude<.01 and e.model.Name==e.artifact)
  if seed==1 then out[k]={e.artifact,math.round(s.X),math.round(s.Y),math.round(s.Z)} end
  for j=i-1,i+1 do
   for _,ore in d.generate(m,j) do
    if ore.name=="Relic" then continue end
    local q=cf:PointToObjectSpace(ore.pos):Abs()-s*.5
    assert(math.max(q.X,q.Y,q.Z)>2.49,e.artifact.." overlap "..seed)
   end
  end
  archive.mark(m.archive,i,e.cell,true,true)
  m.layouts[i]=nil
  local nextList=d.generate(m,i)
  d.restore(m,nextList,i)
  local saved=nextList[#nextList]
  assert(saved.collected and not saved.model and saved.pos==e.pos)
 end
 m.deposits:Destroy()
end
return out
