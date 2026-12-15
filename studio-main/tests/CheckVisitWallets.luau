-- In a Studio test session, pass an isolated HUDData API with an in-memory store.
return function(api)
 local function player(id)
  local p={UserId=id,Parent=game.Players}
  function p:SetAttribute(k,v) self[k]=v end
  function p:Kick(reason) error(reason) end
  api.load(p)
  return p
 end
 local function state(p) return game.HttpService:JSONDecode(p.HUD16State) end
 local host,a,b=player(-101),player(-102),player(-103)
 assert(api.ChangeCurrency(host,"Coins",81))
 assert(api.ChangeCurrency(a,"Coins",15))
 assert(api.ChangeCurrency(host,"Gems",7))
 assert(api.Visit(a,host) and api.Visit(b,host))
 assert(not api.Visit(host,a))
 assert(state(a).Coins==0 and state(b).Coins==0 and state(a).Gems==7)
 local take,commit=api.BeginDig(a)
 assert(take("Terrain_Soil",16*255)==16*255)
 commit()
 local entry={name=require(game.ReplicatedStorage.OreCatalog).pick(400,Random.new(42))}
 assert(api.Collect(a,entry) and not api.Collect(b,entry))
 assert(not state(b).Ores.Terrain_Soil and not state(host).Ores.Terrain_Soil)
 local payout=api.SellAll(a)
 assert(payout>0 and state(a).Coins==payout and state(b).Coins==0 and state(host).Coins==81)
 assert(api.RecordDig(a,24) and host.BestDigDepth==24 and b.BestDigDepth==24)
 assert(api.ReturnHome(a)==host and state(a).Coins==15 and a.BestDigDepth==0)
 api.ReturnHome(b)
 assert(api.Visit(a,b) and state(a).Coins==0)
 api.ReturnHome(a)
 assert(api.save(host,true) and api.save(a,true) and api.save(b,true))
 host,a,b=player(-101),player(-102),player(-103)
 assert(api.Host(a)==a and state(a).Coins==15)
 assert(api.Visit(a,host) and api.Visit(b,host))
 assert(state(a).Coins==payout and state(host).Coins==81 and state(b).Coins==0)
 return {host=state(host).Coins,guest=state(a).Coins,other=state(b).Coins,depth=host.BestDigDepth}
end
