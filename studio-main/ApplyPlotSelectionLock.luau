-- Run in the main map in Studio edit mode after the visits and gate installers.
assert(game.PlaceId==101836088541822 and not game.RunService:IsRunning())
local controller=game.ServerScriptService.SiteController
local guard=[==[-- Server owns the root until SiteController has placed the character and confirmed Site.
local function guardSelection(pl)
 local held
 local function sync(ch)
  if not ch then return end
  local root=ch:WaitForChild("HumanoidRootPart",10)
  if not root or pl.Character~=ch or pl.Parent~=players then return end
  if not pl:GetAttribute("Site") then
   if not root.Anchored then
    held=root
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    root.Anchored=true
   end
  elseif held==root then
   held=nil
   root.AssemblyLinearVelocity=Vector3.zero
   root.AssemblyAngularVelocity=Vector3.zero
   root.Anchored=false
  end
 end
 pl.CharacterAdded:Connect(sync)
 pl:GetAttributeChangedSignal("Site"):Connect(function() sync(pl.Character) end)
 if pl.Character then task.spawn(sync,pl.Character) end
end
players.PlayerAdded:Connect(guardSelection)
for _,pl in players:GetPlayers() do guardSelection(pl) end]==]
game:GetService("ScriptEditorService"):UpdateSourceAsync(controller,function(src)
 if src:find("local function guardSelection(pl)",1,true) then return src end
 local _,i=src:find("local players=game.Players",1,true)
 local j=src:find("   local ownedPlot=activeSlot(pl)",1,true)
 assert(i and j and i<j,"Review player setup and plot access loop")
 return src:sub(1,i).."\n"..guard.."\n"..src:sub(i+1,j-1).."   if not pl:GetAttribute(\"Site\") then continue end\n"..src:sub(j)
end)
game.ChangeHistoryService:SetWaypoint("Lock movement until plot selection succeeds")
