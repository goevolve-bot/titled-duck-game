-- Shared layout and player-facing interaction rules for the cottage and lane.
local V = Vector3.new
local G = {
    pads = {V(26,0,41),V(36,0,41)}, key = V(31,0,31),
    front = V(31,0,38), start = V(40,0,51),
    gates = {V(10,0,61),V(-20,0,51),V(-51,0,61)},
    roles = {"steer","pedals"},
}

function G.close(a,b,r)
    return math.abs(a.X-b.X)<=r and math.abs(a.Z-b.Z)<=r
end

function G.role(state,uid)
    for _,role in ipairs(G.roles) do
        if state[role]==uid then return role end
    end
end

function G.frame(p,angle)
    return CFrame.new(p)*CFrame.Angles(0,math.pi/2+angle,0)
end

function G.seat(role)
    if role=="steer" then return CFrame.new(-1.06,1.45,0.13) end
    return CFrame.new(1.06,1.02,-0.56)
end

function G.action(state, pos)
    if not state.coop or state.done.drive or state.finished then return end
    if state.open and not state.keys and G.close(pos,G.key,3.6) then return "keys" end
    if state.keys and G.close(pos,state.car,6) then
        if not state.steer then return "steer" end
        if not state.pedals then return "pedals" end
    end
end

return G
