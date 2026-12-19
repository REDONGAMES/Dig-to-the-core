-- Isolated Studio Edit check. No real player settings or audio outputs are changed.
local s=game.StarterPlayer.StarterPlayerScripts.DTCLanguageClient.Source
local m=Instance.new("ModuleScript")
m.Source=[[return function()
local p=Instance.new("Folder")
local translate=require(game.ReplicatedStorage.DTCTranslations:Clone())
local lang="ko"
]]..s:sub(s:find("local tracked=",1,true),s:find('p:SetAttribute("DTCSelectedLanguage"',1,true)-1)..[[
local box=Instance.new("Frame")
local function make(kind,field,value)
 local obj=Instance.new(kind)
 obj[field]=value
 obj.Parent=box
 inspect(obj)
 return obj
end
local button=make("TextButton","Text","레일건 유지")
local alert=make("TextLabel","Text","가방이 가득 찼어요")
local input=make("TextBox","PlaceholderText","이름 또는 @사용자 이름 검색")
input.Text="검색한 이름"
local prompt=make("ProximityPrompt","ActionText","유물 회수")
local tool=make("Tool","ToolTip","일반 삽 Lv.1 · 누르는 동안 채굴")
local excluded=Instance.new("Folder") excluded.Name="ExperienceChat" excluded.Parent=box
local chat=Instance.new("TextLabel") chat.Text="가방" chat.Parent=excluded inspect(chat)
for i=1,3 do
 change("en") task.wait()
 assert(button:GetAttribute("DTCSourceCaption")=="레일건 유지","caption")
 assert(prompt.ActionText=="Recover relic",prompt.ActionText)
 assert(tool.ToolTip:find("Hold to mine"),tool.ToolTip)
 assert(input.Text=="검색한 이름" and input.PlaceholderText:find("Search"),"input")
 assert(alert.Text=="Bag full" and alert.TextScaled,alert.Text)
 change("zh") task.wait()
 assert(button.Text=="保留轨道炮",button.Text)
 assert(alert.Text=="背包已满" and #alert:GetChildren()==1,"fit")
 assert(chat.Text=="가방","Chat modified")
 change("ko") task.wait()
 assert(not alert.TextScaled and alert.Text=="가방이 가득 찼어요" and #alert:GetChildren()==0,"restore")
end
change("en") task.wait()
alert.Text="광물 감정사 앞 민트색 원에서 판매하세요"
task.wait() task.wait()
assert(alert.Text:find("mint circle"),alert.Text)
change("ko") task.wait()
assert(alert.Text=="광물 감정사 앞 민트색 원에서 판매하세요","stale")
box:Destroy() p:Destroy()
return "ko/en/zh x3, captions, chat, prompts, input, tooltips, live updates passed" end]]
local ok,fn=pcall(require,m)
if ok then ok,fn=pcall(fn) end
m:Destroy()
assert(ok,tostring(fn))
return fn
