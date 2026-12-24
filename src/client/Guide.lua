local Q = require(game:GetService("ReplicatedStorage").DuckShared.Village)
local G = require(game:GetService("ReplicatedStorage").DuckShared.Getaway)
local Guide = {}
local groups = {cats={"cats",Q.cats}, wind={"wheels",Q.wheels}, mess={"walks",Q.walks}}

function Guide.count(state, id)
    local group = groups[id]
    if not group then return "" end
    local n = 0
    for _ in pairs(state[group[1]]) do n = n+1 end
    return "   "..n.."/"..#group[2]
end

function Guide.next(state, index)
    for i=1,#Q.jobs do
        local j = (index+i-1)%#Q.jobs+1
        local id = Q.jobs[j].id
        if not state.done[id] and (id~="drive" or state.coop)
            and (id~="crown" or Q.ready(state)) then return j end
    end
    return #Q.jobs
end

function Guide.route(state, index, pos, held)
    local job = Q.jobs[index]
    if state.finished then return nil,"The whole flock is crowned!" end
    if job.id=="crown" then
        if not Q.ready(state) then return Q.crown,"Finish the other pranks first." end
        return Q.crown,job.hint
    end
    if job.id=="drive" then
        if not state.coop then return nil,"Bring a friend to unlock the getaway." end
        if held then return nil,"Drop your loot before the getaway." end
        if state.open and pos.Z<38 and (pos.X<22 or pos.X>40 or pos.Z<26) then
            return G.front,"Head around to the cottage door on the road side."
        end
        if state.keys and pos.Z<38 then return G.front,"Take the keys out through the front door." end
        if state.keys then return state.car,"Use the car to board. The first duck steers, the second works the pedals." end
        if state.open and pos.Z>39 then return G.front,"Head through the green doorway to steal the keys." end
        if state.open then return G.key,"The door is open! Grab the car keys from the table." end
        local pad = Q.distance(pos,G.pads[1])<Q.distance(pos,G.pads[2]) and 1 or 2
        if state.padA and not G.close(pos,G.pads[1],2.25) then pad=2 end
        if state.padB and not G.close(pos,G.pads[2],2.25) then pad=1 end
        return G.pads[pad],job.hint
    end
    local group = groups[job.id]
    if group then
        local best, distance
        for i, point in ipairs(group[2]) do
            local d = Q.distance(pos,point)
            if not state[group[1]][tostring(i)] and (not best or d<distance) then
                best, distance = point,d
            end
        end
        return best,job.hint
    end
    local station = Q.stations[job.id]
    if held and station.accepts[held] then
        return station.pos,"Take the "..Q.items[held].label:lower().." to the "..station.label:lower().."."
    end
    if job.id=="rescue" then
        if held then return station.pos,"Drop what you're holding before pecking the latch." end
        if Q.distance(pos,station.pos)<9 then
            return station.pos,"Use your beak three times. Quack near the butcher to distract him."
        end
        return station.pos,job.hint
    end
    if held then return nil,"Drop the "..Q.items[held].label:lower().." first. "..job.hint end
    local preferred = job.id=="pink" and "berry" or "carrot"
    for _, id in ipairs({preferred,"beet"}) do
        local item = state.items[id]
        if not item.owner and not item.used then return item.pos,job.hint end
    end
    return station.pos,"A friend has the goods! Distract the butcher with a quack."
end

function Guide.verb(state,pos,held)
    local action = G.action(state,pos)
    if not held and action then return action=="keys" and "Steal" or "Board" end
    local id = Q.near(state,pos,held)
    if held then return id and Q.stations[id].verb or "Drop" end
    if id=="latch" then return "Peck "..state.pecks.."/3" end
    if id then return "Grab" end
    return "Use"
end

return Guide
