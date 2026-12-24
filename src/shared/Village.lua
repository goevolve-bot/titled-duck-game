-- Buttercup Brook. X follows the stream. Negative Z is the village high street.
local V = Vector3.new
local Q = {
    quackSound = "", -- After importing assets/quack.wav, put rbxassetid://<id> here.
    reach = 5.5, voice = 10, walk = 12, dash = 22, sprintTime = 1.25, restTime = 3.2,
    pooCooldown = 4, bridges = {-29, 29}, spawn = V(0, 0, 22),
    throwTime = 0.75, riverReach = 12,
    titles = {"Unlicensed Duck", "Local Nuisance", "Baron of Bother", "Count of Crumbs",
        "Duke of Drizzle", "Knight of the Pond", "Prince of Pranks", "Admiral of the Brook",
        "Countess of Cabbage", "Milk Baron", "Viscount of Vegetables",
        "Duchess of Drift", "Monarch of Buttercup"},
    jobs = {
        {id = "rescue", label = "Free the ducks from the barn", hint = "Take the key beside the bakery, or distract the butcher and peck the latch three times."},
        {id = "mess", label = "Poo on three sidewalks", hint = "Poo on the blue paving by the bakery, postbox and fountain."},
        {id = "cats", label = "Wake the three village cats", hint = "Quack beside each sleeping cat. Look for Zzz."},
        {id = "mail", label = "Post a vegetable", hint = "Grab a carrot or a beet and take it to the red postbox."},
        {id = "pink", label = "Turn the fountain pink", hint = "Bring a berry or a beet to the fountain."},
        {id = "wind", label = "Spin both pinwheels", hint = "Dash past each striped pinwheel on the near bank."},
        {id = "pear", label = "Dunk the Pear One", hint = "Steal the new phone from the Pear Store between the produce stall and the barn."},
        {id = "milk", label = "Make the milk bottle smash", hint = "Follow the milk courier near the bakery. Quack when she lifts a bottle."},
        {id = "picnic", label = "Steal fruit and veg", hint = "Sneak a fruit and a vegetable past the seller to the picnic basket across the river."},
        {id = "bowling", label = "Bowl over the tins", hint = "Dash into the big pumpkin or give it a push with Use."},
        {id = "drive", label = "Co-op getaway", hint = "Stand on both porch pads together to break into the cottage."},
        {id = "crown", label = "Claim the crown", hint = "Quack on the gold platform after all the pranks."},
    },
    cats = {V(-47,0,15), V(16,0,-14), V(51,0,33)},
    wheels = {V(-21,0,35), V(40,0,15)},
    walks = {V(36,0,-16), V(48,0,26), V(-39,0,19)},
    produce = {apple="fruit",berry="fruit",carrot="veg",beet="veg",cabbage="veg"},
    sellerRoute = {V(-50,0,-18),V(-32,0,-18)},
    pumpkin = V(-51,0,-13), tins = V(-41,0,-13),
    rollTime = 1.15, spillTime = 0.56,
    stations = {
        picnic = {pos = V(-23,0,15), label = "Picnic basket", verb = "Stash",
            accepts = {carrot=true,beet=true,cabbage=true,apple=true,berry=true}},
        mail = {pos = V(49,0,19), label = "Postbox", verb = "Post it", accepts = {carrot=true, beet=true}},
        pink = {pos = V(-39,0,29), label = "Fountain", verb = "Dye water", accepts = {berry=true, beet=true}},
        rescue = {pos = V(0,0,-26), label = "Barn latch", verb = "Unlock", accepts = {key=true}},
    },
    items = {
        phone = {label = "Pear One", home = V(-20,2.35,-28), reach = 3.8},
        apple = {label = "Apple", home = V(-51,1.9,-23)},
        cabbage = {label = "Cabbage", home = V(-46.5,1.9,-23)},
        carrot = {label = "Carrot", home = V(-42,1.9,-23)},
        beet = {label = "Beet", home = V(-37,1.9,-23)},
        berry = {label = "Berry", home = V(-32,1.9,-23)},
        key = {label = "Brass key", home = V(25,2.1,-23)},
    },
    crown = V(-14,0,-12),
    patrol = {V(-43,0,-17), V(43,0,-17)},
}

function Q.inCanal(pos)
    if math.abs(pos.Z) > 8 then return false end
    for _, x in ipairs(Q.bridges) do
        if math.abs(pos.X - x) < 5 then return false end
    end
    return true
end

-- Both banks, shallow water and the bridges are valid throwing spots.
-- Snap the landing point sideways at a bridge so the phone clears its deck.
function Q.riverTarget(pos)
    local x = math.clamp(pos.X,-59,59)
    for _, bridge in ipairs(Q.bridges) do
        if math.abs(x-bridge)<8 then x = bridge + (x<bridge and -8 or 8) end
    end
    return V(x,0.16,pos.Z<0 and 2.5 or -2.5)
end

function Q.canThrow(pos)
    return math.abs(pos.Z)<=Q.riverReach and math.abs(pos.X)<63
end

function Q.distance(a, b)
    return math.sqrt((a.X-b.X)^2 + (a.Z-b.Z)^2)
end

-- The courier walks a repeating 12-second route. Clients use the same server time
-- as the quack check, so the visible bottle is the opportunity to startle her.
function Q.milkRun(state,now)
    if state.spill then return state.spill.pos,false end
    local t = (now-state.started)%12
    local pickup, delivery = V(50,0,-19),V(35,0,-18)
    if t<2 then return pickup,false end
    if t<7 then return pickup:Lerp(delivery,(t-2)/5),true end
    return delivery:Lerp(pickup,math.clamp((t-8)/4,0,1)),false
end

function Q.byPumpkin(state,pos)
    return not state.rollAt and Q.distance(pos,Q.pumpkin)<4.2
end

function Q.onWalk(pos, center)
    return math.abs(pos.X-center.X) <= 5 and math.abs(pos.Z-center.Z) <= 3.5
end

-- Both sides use the same selection. Clients send only a verb. The server resolves it again.
function Q.near(state, pos, carrying)
    local best, limit
    if carrying then
        for id, station in pairs(Q.stations) do
            local d = Q.distance(station.pos, pos)
            local needed = id~="picnic" or not state.picnic[Q.produce[carrying]]
            if station.accepts[carrying] and needed and not state.done[id] and d <= (limit or Q.reach) then
                best, limit = id, d
            end
        end
        return best
    end
    if Q.byPumpkin(state,pos) then return "pumpkin" end
    if not state.done.rescue and Q.distance(pos,Q.stations.rescue.pos) <= Q.reach then
        return "latch"
    end
    for id, item in pairs(state.items) do
        if not item.owner and not item.used then
            local d = Q.distance(pos, item.pos)
            if d <= (Q.items[id].reach or Q.reach) and (not limit or d < limit or (d==limit and id<best)) then
                best, limit = id, d
            end
        end
    end
    return best
end

function Q.holding(state, uid)
    for id, item in pairs(state.items) do
        if item.owner == uid then return id end
    end
end

function Q.total(state)
    return (state.coop or state.done.drive) and #Q.jobs or #Q.jobs-1
end

function Q.ready(state)
    return state.score == Q.total(state)-1
end

return Q
