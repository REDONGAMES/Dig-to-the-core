-- Play solo in Studio before selecting a plot. Client-only display snapshots.
assert(game.RunService:IsStudio() and game.RunService:IsClient())
local p=game.Players.LocalPlayer
assert(not p:GetAttribute("Site"))
local raw=assert(p:GetAttribute("HUD16State"))
local h=game.HttpService
local d=h:JSONDecode(raw)
local a={}
local function check()
 local bar=p.PlayerGui:FindFirstChild("ToolSlots",true)
 local slots,labels={},{}
 if bar then for _,s in bar:GetChildren() do if s.Name:match("^Slot%d+$") then table.insert(slots,s.Name) end end end
 for _,v in p.PlayerGui:GetDescendants() do if v:IsA("TextLabel") and (v.Text:match("^%d+ / ") or v:FindFirstAncestor("OrePickup")) then table.insert(labels,v.Text) end end
 table.insert(a,{slots=#slots,labels=table.concat(labels,",")})
end
local ok,msg=pcall(function()
 d.Tools={active="Spade",slots={"Spade"},levels={Spade=1}}
 d.Ores={Grade0=1}
 p:SetAttribute("HUD16State",h:JSONEncode(d))
 p:SetAttribute("Site","PlotA")
 task.wait(.35)
 check()
 d.Tools={active="Pick",slots={"Spade","Pick","Drill","Pulse"},levels={Spade=1,Pick=1,Drill=1,Pulse=1}}
 d.Ores.Grade0+=1
 p:SetAttribute("HUD16State",h:JSONEncode(d))
 task.wait(.3)
 check()
 d.Ores.Quartz=1
 p:SetAttribute("HUD16State",h:JSONEncode(d))
 task.wait(.3)
 check()
end)
p:SetAttribute("Site",nil)
p:SetAttribute("HUD16State",raw)
assert(ok,msg)
assert(a[1].slots==1 and a[1].labels:find("1 / ",1,true))
assert(a[2].slots==4 and a[2].labels:find("2 / ",1,true))
assert(a[3].slots==4 and a[3].labels:find("3 / ",1,true))
return a
