local src=game.StarterPlayer.StarterPlayerScripts.DigClient.Source
assert(loadstring(src))
local start=assert(src:find("local function aimAt(root,mode,point)",1,true))
local stop=assert(src:find("local function activate(mode",start,true))
local compile=assert(loadstring("local workspace,player,mouse,scale,RaycastParams=...\n"..src:sub(start,stop-1).."\nreturn aimAt"))
local scale=require(game.ReplicatedStorage.MineScale:Clone())
local camera={Focus=CFrame.new(0,0,10),CFrame=CFrame.identity,ViewportSize=Vector2.new(800,480)}
local state=Enum.HumanoidStateType.Swimming
local player={Character={FindFirstChildOfClass=function()return {GetState=function()return state end}end}}
local hit
local world={CurrentCamera=camera,Raycast=function()return hit end}
local mouse={Hit={}}
local aimAt=compile(world,player,mouse,scale,{new=function()return {}end})
local root={}
local direction=Vector3.new(3,-4,0).Unit
function camera:ViewportPointToRay() return {Origin=root.Position,Direction=direction} end
for _,depth in {scale.LavaStart+4,scale.Layers[2].bottom+100} do
    root.Position=Vector3.new(0,-depth,0)
    for _,mode in {"touch","mouse","first"} do
        camera.Focus=if mode=="first" then camera.CFrame else CFrame.new(0,0,10)
        local function run()
            return aimAt(root,if mode=="touch" then mode else "mouse",Vector2.new(55,66))
        end
        local near=root.Position+direction*7
        local far=root.Position+direction*80
        local expected=root.Position+direction*5
        hit={Position=near} mouse.Hit=hit
        assert(run()==near)
        hit={Position=far} mouse.Hit=hit
        assert((run()-expected).Magnitude<.01)
        hit=nil
        assert((run()-expected).Magnitude<.01)
        state=Enum.HumanoidStateType.Running
        assert(run()==(if mode=="mouse" then far else nil))
        state=Enum.HumanoidStateType.Swimming
    end
end
root.Position=Vector3.zero
assert(aimAt(root,"touch",Vector2.zero)==nil)
world.CurrentCamera=nil
assert(aimAt(root,"mouse")==nil)
return "PASS: lava and outer core aim, touch/third/first person, dry and missing camera guards"
