assert(game.PlaceId==101836088541822 and not game:GetService("RunService"):IsRunning())
local s=game.StarterPlayer.StarterPlayerScripts.FirstHUD
local e=game:GetService("ScriptEditorService")
local raw=e:GetEditorSource(s)
local src=raw:gsub("\r\n","\n")
if src:find("barTop=originalTop",1,true) then return "Already applied" end
local changed,n=src:gsub(" local y=wide and 65 or compact and 68 or 82\n local zoom=wide",[[ local originalTop=wide and 65 or compact and 68 or 82
 local y=1 -- canvas is already inside CoreUISafeInsets
 local zoom=wide]])
assert(n==1)
changed,n=changed:gsub(" barTop=y%+%(wide and 1 or [34]%)%*step"," barTop=originalTop+(wide and 1 or 3)*step")
assert(n==1)
local count=changed:find('{"펫","유물","로비","상점","설정"}',1,true) and 5 or 4
for _,v in {{1,81,82,13},{.71,58,68,6},{.6,46,65,6}} do
 local rows=v[1]==.6 and 1 or count-1
 local origin=v[3]+(v[1]==.6 and 1 or 3)*v[2]+78*v[1]+v[4]
 assert(1+rows*v[2]+78*v[1]<origin)
end
e:UpdateSourceAsync(s,function(old) assert(old==raw) return changed end)
return {count,e:GetEditorSource(s):find('barTop=originalTop',1,true)~=nil}
