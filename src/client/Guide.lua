local Q = require(game:GetService("ReplicatedStorage").DuckShared.Village)
local G = require(game:GetService("ReplicatedStorage").DuckShared.Getaway)
local Guide = {}
local groups = {cats={"cats",Q.cats}, wind={"wheels",Q.wheels}, mess={"walks",Q.walks}}

function Guide.count(state, id)
    if id=="trolley" then return "   "..state.cart.hits.."/"..#Q.displays end
    if id=="jam" then return "   "..#state.tracks.."/"..Q.printGoal end
    if id=="picnic" then
        return "   "..((state.picnic.fruit and 1 or 0)+(state.picnic.veg and 1 or 0)).."/2"
    end
    local group = groups[id]
    if not group then return "" end
    local n = 0
    for _ in pairs(state[group[1]]) do n = n+1 end
    return "   "..n.."/"..#group[2]
end

function Guide.next(state, index, direction)
    for i=1,#Q.jobs do
        local j = (index+i*(direction or 1)-1)%#Q.jobs+1
        local id = Q.jobs[j].id
        if not state.done[id] and (not Q.jobs[j].coop or state.coop)
            and (id~="crown" or Q.ready(state)) then return j end
    end
    return #Q.jobs
end

function Guide.route(state, index, pos, held, now)
    local job = Q.jobs[index]
    if state.finished then return nil,"The whole flock is crowned!" end
    if job.id=="crown" then
        if not Q.ready(state) then return Q.crown,"Finish the other pranks first." end
        return Q.crown,job.hint
    end
    if job.id=="scales" then
        local _,buying=Q.shopping(state,now or state.started)
        if buying then return Q.scales,"Jump onto the brass pan now! If you're already on it, hop again." end
        return Q.scales,"Wait by the scales until the shopper in pink orders her carrots."
    end
    if job.id=="closing" then
        if held=="hours" then return Q.stations.hide.pos,"Hide the green sign in the empty crate to the right." end
        if held=="closed" then
            if state.hiddenHours then return Q.stations.closing.pos,"Hang CLOSED on the vacant market post." end
            return Q.stations.hide.pos,"A friend can hide the green sign. On your own, drop this one first."
        end
        if held then return nil,"Drop what you're carrying before stealing a sign." end
        local item=state.hiddenHours and state.items.closed or state.items.hours
        if item.owner then
            if not state.hiddenHours and not state.items.closed.owner then
                return state.items.closed.pos,"Your friend has the hours. Fetch the red CLOSED sign by the hay."
            end
            return Q.stations.closing.pos,"A friend has the sign. Meet by the riverside post."
        end
        return item.pos,state.hiddenHours and "Grab the red CLOSED sign by the hay." or job.hint
    end
    if job.id=="jam" then
        if not state.jamAt then return Q.jamJar,job.hint end
        return Q.jamPool,"Step in the jam and walk on dry land. The river washes your feet!"
    end
    if job.id=="trolley" then
        if not state.coop then return nil,"Bring a friend to ride and push the trolley." end
        if held then return nil,"Drop your loot before boarding or pushing." end
        if not state.cart.rider then return Q.cartPoint(state),job.hint end
        if not state.cart.pusher then return Q.cartPoint(state,-3.7),"Use the red handle on the left of the trolley to push." end
        return Q.cartPoint(state),"Push right through three fruit stands."
    end
    if job.id=="milk" then
        if state.spill then return nil,"Watch the bottle!" end
        local p,ready = Q.milkRun(state,now or state.started)
        if ready and Q.distance(p,pos)<=Q.voice then return nil,"Quack now! Daisy is carrying a glass bottle." end
        return p,ready and "Get close to Daisy and quack before she reaches the bakery." or job.hint
    end
    if job.id=="bowling" then
        if state.rollAt then return nil,"Here it comes!" end
        return Q.pumpkin,job.hint
    end
    if job.id=="picnic" then
        local kind = Q.produce[held]
        if kind and not state.picnic[kind] then
            return Q.stations.picnic.pos,"Dodge the seller! Stash your loot in the basket across the river."
        end
        local want = state.picnic.fruit and "vegetable" or (state.picnic.veg and "fruit" or "fruit or vegetable")
        if held then return nil,"Drop your item and grab a "..want.."." end
        local point,distance
        for id,category in pairs(Q.produce) do
            local item=state.items[id]
            if not state.picnic[category] and not item.owner and not item.used then
                local d=Q.distance(pos,item.pos)
                if not point or d<distance then point,distance=item.pos,d end
            end
        end
        if not point then return nil,"Quack near the seller to help your friend escape." end
        return point,"Take a "..want.." from the market. Another duck can lure the seller away with a quack."
    end
    if job.id=="pear" then
        local phone = state.items.phone
        if state.toss then return nil,"Waterproof? Let's find out." end
        if held=="phone" then
            if Q.canThrow(pos) then return nil,"Throw the Pear One into the river!" end
            return Q.riverTarget(pos),"Head to either riverbank or a bridge. Use Throw when you reach the water."
        end
        if phone.owner then return nil,"A friend has the phone. Distract the butcher with a quack!" end
        if held then return nil,"Drop what you're holding to make room for the phone." end
        if phone.returnAt then return phone.pos,"Grab the dropped phone before it returns to the store." end
        return phone.pos,job.hint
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

local cartVerbs={ride="Ride",push="Push",hopoff="Exit",release="Let go"}
function Guide.verb(state,pos,held,uid)
    local cart=Q.cartAction(state,uid,pos)
    if not held and cart then return cartVerbs[cart] end
    if held=="phone" and Q.canThrow(pos) then return "Throw" end
    local action = G.action(state,pos)
    if not held and action then return action=="keys" and "Steal" or "Board" end
    local id = Q.near(state,pos,held)
    if id=="phone" and not state.items.phone.returnAt then return "Steal" end
    if held then return id and Q.stations[id].verb or "Drop" end
    if id=="jar" then return "Tip" end
    if id=="hours" or id=="closed" then return "Take" end
    if id=="pumpkin" then return "Roll" end
    if id=="latch" then return "Peck "..state.pecks.."/3" end
    if id then return "Grab" end
    return "Use"
end

return Guide
