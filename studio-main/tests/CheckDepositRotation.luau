-- Run in main Studio Edit after ApplyDepositRotation. No player, terrain or datastore writes.
assert(not game:GetService("RunService"):IsRunning())
local server=game.ServerScriptService
local src=server.DigServer.DepositLayout.Source
assert(src:find("-- DepositGridRotationV1",1,true))
local archive=require(server.MineArchive)
local layout=assert(loadstring(src:gsub("return M%s*$","M.testPose=depositPose return M",1).."\n"))()
local function rotated(p,n)
    local x,z=p.X,p.Z
    for _=1,n do x,z=-z,x end
    return Vector3.new(x,p.Y,z)
end
local function plot(n)
    local p=rotated(Vector3.new(-225,0,-225),n)
    local c=rotated(Vector3.new(-224,0,-224),n)
    return {x=p.X,z=p.Z,cx=c.X,cz=c.Z,turn=n,seed=79820,layouts={}}
end
local relics,checked,extras,shared=0,0,0,0
for _,depth in {0,300,340,2000,4000,6000,8000,10000,12000,14000,15936,16000,16064,18000,19000,19998} do
    local index=math.floor(depth/64)
    local height=math.min(64,20000-index*64)
    local original=plot(0)
    local entries=layout.generate(original,index,height)
    for n=1,3 do
        local m=plot(n)
        local list=layout.generate(m,index,height)
        assert(#list==#entries and layout.generate(m,index,height)==list)
        local extra
        for i,entry in entries do
            local e=list[i]
            assert(e.cell==entry.cell and e.name==entry.name and e.artifact==entry.artifact)
            assert(e.units==entry.units and e.scale==entry.scale)
            assert((rotated(entry.pos,n)-e.pos).Magnitude<.0001)
            local a=entry.box or layout.testPose(original,entry,index)
            local b=e.box or layout.testPose(m,e,index)
            assert((b.Position-e.pos).Magnitude<.0001)
            assert((rotated(a.LookVector,n)-b.LookVector).Magnitude<.0001)
            assert((rotated(a.RightVector,n)-b.RightVector).Magnitude<.0001)
            if e.template then
                assert(e.cell==399 and e.half==entry.half)
                relics+=1
            elseif e.extra then extra=i
            elseif e.name=="SharedGem" then shared+=1 end
            checked+=1
        end
        if extra then
            local e=list[extra]
            local pos=entries[extra].pos
            local save=archive.new(m.seed)
            local x=math.floor((pos.X-original.cx+76)/4)
            local z=math.floor((pos.Z-original.cz+76)/4)
            archive.write(save,x,math.floor(-pos.Y/4),z,0)
            save.turn=n
            m.archive=save
            layout.restore(m,{e},index)
            assert(e.collected and archive.status(save,index,e.cell)==0)
            extras+=1
        end
    end
end
assert(relics==30 and extras>0 and shared>0)
return {checked=checked,relics=relics,extras=extras,shared=shared}
