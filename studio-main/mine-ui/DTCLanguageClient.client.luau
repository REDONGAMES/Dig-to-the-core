local p=game.Players.LocalPlayer
local pg=p:WaitForChild("PlayerGui")
local rs=game.ReplicatedStorage
local translate=require(rs:WaitForChild("DTCTranslations"))
local menu=require(rs:WaitForChild("DTCLanguageMenu"))
local lobby=game.PlaceId==85006610134536
local lang=p:GetAttribute("DTCTransferLanguage") or "ko"
local tracked=setmetatable({},{__mode="k"})
local touched=false
local function apply(o,field,r)
 local raw=r.raw
 if not raw then return end
 local v=translate(raw,lang)
 r.last=v
 if o[field]~=v then o[field]=v end
 if field=="Text" and not o:IsA("TextBox") then
  if v~=raw and not o.TextScaled and not o.AutomaticSize.Name:find("X") and o.AutomaticSize~=Enum.AutomaticSize.Y and not o:FindFirstChildWhichIsA("UITextSizeConstraint") then
   local cap=Instance.new("UITextSizeConstraint")
   cap.Name="LanguageFit" cap.MaxTextSize=math.max(1,math.round(o.TextSize)) cap.MinTextSize=1
   cap.Parent=o r.cap=cap r.wrap=o.TextWrapped o.TextScaled=true
  elseif v==raw and r.cap then
   r.cap:Destroy() r.cap=nil o.TextScaled=false o.TextWrapped=r.wrap
  end
 end
end
local function attach(o,field)
 local fields=tracked[o]
 if not fields then fields={} tracked[o]=fields end
 if fields[field] then return end
 local r={}
 fields[field]=r
 local function sync()
  local v=o[field]
  if v==r.last then return end
  if field=="Text" and o:IsA("TextButton") and (v:find("[\234-\237][\128-\191][\128-\191]") or o:GetAttribute("DTCSourceCaption")) then
   -- Sound routing reads the original caption, independent of the selected locale.
   o:SetAttribute("DTCSourceCaption",v~="" and v or nil)
  end
  if not v:find("[\234-\237][\128-\191][\128-\191]") and not r.cap and translate(v,"zh")==v then r.raw=nil r.last=nil return end
  for _,pl in game.Players:GetPlayers() do if v==pl.DisplayName or v==pl.Name then r.raw=nil r.last=nil return end end
  r.raw=v
  apply(o,field,r)
 end
 o:GetPropertyChangedSignal(field):Connect(sync)
 sync()
end
local function inspect(o)
 if o:IsA("Tool") then
  attach(o,"ToolTip")
 elseif o:IsA("ProximityPrompt") then
  o.AutoLocalize=false
  attach(o,"ObjectText") attach(o,"ActionText")
 elseif o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
  if o:FindFirstAncestor("Chat") or o:FindFirstAncestor("ExperienceChat") or o:FindFirstAncestor("TextChatService") or o:FindFirstAncestor("DTCLanguage") or o:FindFirstAncestor("ChooseLanguage") or o:FindFirstAncestor("BubbleChat") then return end
  o.AutoLocalize=false
  attach(o,o:IsA("TextBox") and "PlaceholderText" or "Text")
 end
end
local function change(v)
 if v~="ko" and v~="en" and v~="zh" then return end
 if v==lang then return end
 lang=v
 for o,fields in tracked do if o.Parent then
  for key,r in fields do if r.raw then apply(o,key,r) end end
 end end
end
p:SetAttribute("DTCSelectedLanguage",lang)
p:GetAttributeChangedSignal("DTCSelectedLanguage"):Connect(function()
 touched=true
 change(p:GetAttribute("DTCSelectedLanguage"))
end)
p:GetAttributeChangedSignal("DTCTransferLanguage"):Connect(function()
 if not touched then p:SetAttribute("DTCSelectedLanguage",p:GetAttribute("DTCTransferLanguage")) end
end)
for _,root in {pg,workspace,p:FindFirstChildOfClass("Backpack")} do
 root.DescendantAdded:Connect(inspect)
 task.spawn(function()
  for i,o in root:GetDescendants() do
   inspect(o)
   if i%1800==0 then task.wait() end
  end
 end)
end
p.ChildAdded:Connect(function(child)
 if child:IsA("Backpack") then
  child.DescendantAdded:Connect(inspect)
  for _,o in child:GetChildren() do inspect(o) end
 end
end)
if lobby then
 local boot=pg:FindFirstChild("DTCStartup") or pg:WaitForChild("DTCStartup",3)
 if boot and boot.Parent then repeat task.wait() until not boot.Parent end
 menu.open(true)
end
