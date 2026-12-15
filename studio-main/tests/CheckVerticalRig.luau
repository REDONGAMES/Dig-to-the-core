-- Run with luau tests/CheckVerticalRig.luau from studio-main.
local Rig = require("../VerticalRig")
for _, cx in {-225,225} do
    for _, cz in {-225,225} do
        local s = Rig.new()
        local function bad() error("Stale or unpurchased rig dispatched a cut") end
        assert(not Rig.step(s,0,cx,cz,20000,bad))
        local prev = math.huge
        local visited = {}
        for i,w in Rig.widths do
            assert(Rig.upgrade(s,i-1) and s.depth==0)
            assert(not Rig.step(s,i-1,cx,cz,20000,bad))
            local x,z,width = Rig.footprint(i,cx,cz)
            local dx,dz = math.abs(x-cx),math.abs(z-cz)
            assert(dx==dz and dx<prev and dx+w/2<=75 and width==w)
            assert((x-cx)*cx>=0 and (z-cz)*cz>=0)
            assert((dx==0)==(i==#Rig.widths))
            prev=dx
            assert(Rig.step(s,i,cx,cz,20000,function(c)
                assert(c.top==0 and c.bottom==4 and c.width==w)
                for a=c.x-w/2,c.x+w/2-1 do
                    for b=c.z-w/2,c.z+w/2-1 do visited[a*1000+b]=true end
                end
                return true
            end))
            local n=0
            for _ in visited do n+=1 end
            assert(n==w*w)
            assert(not Rig.upgrade(s,i-1) and s.depth==4)
            assert(not Rig.step(s,i,cx,cz,20000,function() return false end) and s.depth==4)
            assert(Rig.step(s,i,cx,cz,6,function(c) return c.top==4 and c.bottom==6 end))
            assert(not Rig.step(s,i,cx,cz,6,bad))
        end
        assert(not Rig.upgrade(s,s.level) and s.depth==6)
    end
end
print("4 plots x 8 levels passed")
