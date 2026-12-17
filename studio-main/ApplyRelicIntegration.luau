-- Run in Edit after the sprint installer and optional ShopFront installation.
assert(not game.RunService:IsRunning() and game.PlaceId==101836088541822)
local targets={SiteController=game.ServerScriptService.SiteController,ShopFront=game.StarterPlayer.StarterPlayerScripts.FirstHUD:FindFirstChild("ShopFront")}
local editor=game:GetService("ScriptEditorService")
local function patch(name,a,b)
 local target=targets[name]
 if not target then return end
 editor:UpdateSourceAsync(target,function(s)
  if s:find(b,1,true) then return s end
  local i,j=s:find(a,1,true)
  assert(i and not s:find(a,j+1,true),name.." changed")
  return s:sub(1,i-1)..b..s:sub(j+1)
 end)
end
patch("SiteController",[==[ hum.WalkSpeed=base+(boost[player] and 8 or 0)]==],[==[ local mask=player:GetAttribute("PlotRelicMask") or 0
 hum:SetAttribute("MovementRelics",mask)
 hum.WalkSpeed=base*(if bit32.btest(mask,1) then 1.1 else 1)+(boost[player] and 8 or 0)]==])
patch("SiteController",[==[   if riding~=(boost[pl]==true) then]==],[==[   if riding~=(boost[pl]==true) or hum:GetAttribute("MovementRelics")~=(pl:GetAttribute("PlotRelicMask") or 0) then]==])
patch("ShopFront",[==[  local total=ores.quote(d.ores)]==],[==[  local total=shop.saleValue(ores.quote(d.ores),game.Players.LocalPlayer)]==])
patch("ShopFront",[==[  local cap=d.admin and "용량 제한 없음" or shop.bags[d.tier].."칸"..(price and " → "..shop.bags[d.tier+1].."칸" or "")]==],[==[  local cap=d.admin and "용량 제한 없음" or shop.capacity(d.tier,game.Players.LocalPlayer).."칸"..(price and " → "..shop.capacity(d.tier+1,game.Players.LocalPlayer).."칸" or "")]==])
patch("ShopFront",[==[10/shop.interval(id,l)]==],[==[10/shop.interval(id,l,game.Players.LocalPlayer)]==])
patch("ShopFront",[==[shop.power(item,l)*100]==],[==[shop.power(item,l)*shop.effects(game.Players.LocalPlayer).power*100]==])
patch("ShopFront",[==[label(a,"총 "..d.used.."개",30,foot+7,175,25,18,dark,true)]==],[==[label(a,"총 "..d.used.."개"..(shop.effects(game.Players.LocalPlayer).sale>0 and "  ·  +10%" or ""),30,foot+7,175,25,18,dark,true)]==])
game:GetService("ChangeHistoryService"):SetWaypoint("Connect relic movement and shop stats")
