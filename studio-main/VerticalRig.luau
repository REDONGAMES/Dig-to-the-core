--!strict
-- Prototype for a 150 x 150 plot. Call after the server accepts a purchase.
-- The saved state belongs to the vertical rig, never the player's dig record.
local Rig = {}
Rig.widths = table.freeze({16, 32, 48, 64, 80, 96, 112, 128})
export type State = {level: number, depth: number}
export type Cut = {x: number, z: number, width: number, top: number, bottom: number}

function Rig.new(): State
    return {level = 0, depth = 0}
end

function Rig.upgrade(state: State, expectedLevel: number): boolean
    if state.level ~= expectedLevel or not Rig.widths[state.level + 1] then return false end
    state.level += 1
    state.depth = 0
    return true
end

-- Supply DigSite.Position.X/Z. The outward corner is mirrored on each plot.
function Rig.footprint(level: number, cx: number, cz: number): (number, number, number)
    local width = assert(Rig.widths[level], "Rig has no cutting head at this level")
    local offset = (Rig.widths[#Rig.widths] - width) / 2
    return cx + math.sign(cx) * offset, cz + math.sign(cz) * offset, width
end

-- A queued job must present the level at dispatch. A stale job cannot move
-- the upgraded rig. The cutter reads actual remaining terrain, including
-- partially excavated layers. Already empty cells must yield no rewards.
function Rig.step(state: State, level: number, cx: number, cz: number, maxDepth: number,
    cut: (Cut) -> boolean): boolean
    if level ~= state.level or level == 0 or state.depth >= maxDepth then return false end
    local x, z, width = Rig.footprint(level, cx, cz)
    local top = state.depth
    local bottom = math.min(top + 4, maxDepth)
    if not cut({x=x, z=z, width=width, top=top, bottom=bottom}) then return false end
    if state.level ~= level or state.depth ~= top then return false end
    state.depth = bottom
    return true
end
return table.freeze(Rig)
