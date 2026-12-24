-- Domain logic has no event connections or wall clock. Times are monotonic seconds.
local Q = require(game:GetService("ReplicatedStorage").DuckShared.Village)
local Seller = require(script.Parent.Seller)
local Pranks = require(script.Parent.Pranks)
local Drive = require(script.Parent.Drive)
local Round = {}
Round.__index = Round
local V = Vector3.new

local function fresh(id)
    return {pos = Q.items[id].home}
end

function Round.new(now)
    local items = {}
    for id in pairs(Q.items) do items[id] = fresh(id) end
    local round = setmetatable({
        state = {items=items, picnic={}, done={}, cats={}, wheels={}, walks={}, messes={}, pecks=0, score=0, started=now},
        seller = Seller.new(),
        keeper = {pos=Q.patrol[1], nextStop=2, distractedUntil=0, target=nil},
        timers = {}, dirty = true,
    }, Round)
    round.drive = Drive.new(round.state)
    round.pranks = Pranks.new(round.state)
    return round
end

function Round:finish(id, now)
    local state = self.state
    if state.done[id] then return end
    state.done[id] = true
    state.score = state.score + 1
    if id == "rescue" then state.freed = now end
    if id == "crown" then
        state.finished = now
        state.restart = now + 24
    end
    self.dirty = true
end

function Round:mark(group, locations, id, pos, radius, now)
    local complete = true
    for i, point in ipairs(locations) do
        local key = tostring(i)
        if not group[key] and Q.distance(point, pos) <= radius then
            group[key] = true
            self.dirty = true
        end
        if not group[key] then complete = false end
    end
    if complete then self:finish(id, now) end
end

function Round:leave(uid)
    if self.pranks:leave(uid) then self.dirty=true end
    if self.drive:leave(uid) then self.dirty = true end
    local held = Q.holding(self.state, uid)
    if held then
        self.state.items[held] = fresh(held)
        self.dirty = true
    end
    if self.keeper.target == uid then self.keeper.target = nil end
    if self.seller.target==uid then self.seller.target=nil end
    self.timers[uid] = nil
end

function Round:act(uid, pos, action, now)
    local t = self.timers[uid] or {quack=0, dash=0, poo=0, use=0, fastUntil=0}
    self.timers[uid] = t
    if not t[action] or now < t[action] then return end
    local state, keeper = self.state, self.keeper
    if state.cart.rider==uid and action~="use" then return end
    if action == "quack" then
        t.quack = now + 0.85
        local courier,carrying = Q.milkRun(state,now)
        if carrying and Q.distance(pos,courier)<=Q.voice then
            state.spill = {pos=courier,at=now}
            self.dirty = true
        end
        local distracted = self.seller:distract(state,uid,pos,now)
        self:mark(state.cats, Q.cats, "cats", pos, Q.voice, now)
        if Q.distance(pos, keeper.pos) <= Q.voice + 3 and now >= keeper.distractedUntil + 2 then
            keeper.distractedUntil = now + 2.5
            keeper.target = nil
        end
        if Q.distance(pos, Q.crown) <= 4 then
            if Q.ready(state) then
                self:finish("crown", now)
            elseif not state.finished then
                return "quack", "Finish the other pranks to claim your title."
            end
        end
        if distracted then return "quack","The seller is looking your way!" end
        return "quack"
    elseif action == "poo" then
        t.poo = now + Q.pooCooldown
        local counted, complete = false, true
        for i, point in ipairs(Q.walks) do
            local key = tostring(i)
            if Q.onWalk(pos, point) and not state.walks[key] then
                state.walks[key], counted = true, true
            end
            if not state.walks[key] then complete = false end
        end
        local spots = state.messes
        if #spots >= 24 then table.remove(spots,1) end
        table.insert(spots, {pos=V(pos.X,0.11,pos.Z), expires=now+18})
        self.dirty = true
        if complete then self:finish("mess", now) end
        if counted then return "poo", "A very personal contribution to the village." end
        return "poo"
    elseif action == "dash" then
        t.dash, t.fastUntil = now + Q.restTime, now + Q.sprintTime
        self:mark(state.wheels, Q.wheels, "wind", pos, 6, now)
        if Q.byPumpkin(state,pos) then state.rollAt,self.dirty=now,true end
        return "dash"
    elseif action ~= "use" or state.finished then
        return
    end
    t.use = now + 0.2
    local held = Q.holding(state, uid)
    if not held then
        local trolley,msg = self.pranks:useCart(uid,pos)
        if trolley then
            self.dirty=true
            return trolley,msg
        end
        local event = self.drive:use(uid,pos)
        if event then
            self.dirty = true
            return event
        end
    end
    local near = Q.near(state, pos, held)
    if held then
        local item = state.items[held]
        item.owner = nil
        if held=="phone" and Q.canThrow(pos) then
            -- Remove it from circulation immediately, but award the prank only at impact.
            item.used = true
            state.toss = {uid=uid, start=V(pos.X,pos.Y+0.5,pos.Z), target=Q.riverTarget(pos), at=now}
            self.dirty = true
            return "throw"
        end
        if near=="hide" then
            item.used,state.hiddenHours,self.dirty=true,true,true
            return "deliver","Hours hidden! Get the red CLOSED sign beside the hay."
        end
        if near=="picnic" then
            state.picnic[Q.produce[held]] = held
            -- Replenish this stall so mailing a carrot or dyeing the fountain stays possible.
            state.items[held] = fresh(held)
            if state.picnic.fruit and state.picnic.veg then self:finish("picnic",now) end
            self.dirty = true
            return "deliver"
        end
        if near then
            item.used = true
            self:finish(near, now)
        else
            item.pos = V(pos.X, 0.75, pos.Z)
            item.returnAt = now + 18
        end
        self.dirty = true
        return near and "deliver" or "drop"
    elseif near=="jar" then
        state.jamAt,state.jamBy,self.dirty=now,uid,true
        return "tip","Step in the jam and leave ten sticky footprints on dry land."
    elseif near=="pumpkin" then
        state.rollAt,self.dirty = now,true
        return "roll"
    elseif near == "latch" then
        if now >= keeper.distractedUntil and Q.distance(pos,keeper.pos) <= 19 then
            return nil, "The butcher is watching. Quack nearby or leave a surprise in his path."
        end
        t.use = now + 0.38
        state.pecks = state.pecks + 1
        self.dirty = true
        if state.pecks == 3 then
            self:finish("rescue", now)
            return "deliver"
        end
        return "peck", "Latch loosened  " .. state.pecks .. " / 3"
    elseif near then
        local item = state.items[near]
        item.owner, item.returnAt = uid, nil
        self.dirty = true
        if near=="hours" then return "grab","Hide the hours in the empty crate to your right." end
        if near=="closed" then return "grab","Hang this on the market post once the hours are hidden." end
        if near=="phone" then
            return "grab", "Pear One acquired! Get to the river and press Throw."
        end
        if Q.produce[near] then
            return "grab","Run! Dash across the river or have a friend quack near the seller."
        end
        return "grab", "The butcher wants that back! Quack or dash away."
    end
end

-- The butcher sticks to the unobstructed lane between the stalls and the water.
function Round:step(positions, now, dt, connected)
    local state, k = self.state, self.keeper
    if state.toss and not state.done.pear and now>=state.toss.at+Q.throwTime then
        self:finish("pear",now)
    end
    if state.spill and not state.done.milk and now>=state.spill.at+Q.spillTime then
        self:finish("milk",now)
    end
    if state.rollAt and not state.done.bowling and now>=state.rollAt+Q.rollTime then
        self:finish("bowling",now)
    end
    if not state.finished then
        if not connected then
            connected=0
            for _ in pairs(positions) do connected=connected+1 end
        end
        if state.coop~=(connected>=2) then
            state.coop,self.dirty=connected>=2,true
        end
    end
    self.pranks:step(self,positions,now,dt)
    local changed, result = self.drive:step(positions,now,dt)
    if changed then self.dirty = true end
    if result=="won" then self:finish("drive",now) end
    if result=="miss" then state.missed = now end
    for id, item in pairs(state.items) do
        if item.returnAt and item.returnAt <= now then
            state.items[id] = fresh(id)
            self.dirty = true
        end
    end
    for i = #state.messes, 1, -1 do
        local spot = state.messes[i]
        if now >= spot.expires then
            table.remove(state.messes,i)
            self.dirty = true
        elseif now >= k.distractedUntil and Q.distance(spot.pos,k.pos) < 2.4 then
            table.remove(state.messes,i)
            k.distractedUntil = now + 4
            self.dirty = true
        end
    end
    local target, nearest = nil, 24
    for uid, pos in pairs(positions) do
        local t = self.timers[uid]
        if t and now < t.fastUntil then
            self:mark(state.wheels, Q.wheels, "wind", pos, 6, now)
            if Q.byPumpkin(state,pos) then state.rollAt,self.dirty=now,true end
        end
        local held = Q.holding(state,uid)
        if pos.Z < -8 and now >= k.distractedUntil and (held=="phone" or held=="key") then
            local d = Q.distance(pos, k.pos)
            if d < nearest then target, nearest = uid, d end
        end
    end
    local shopper = self.seller:step(state,positions,now,dt)
    if shopper then
        local id = Q.holding(state,shopper)
        state.items[id] = fresh(id)
        self.dirty = true
    end
    k.target = target
    if now < k.distractedUntil then return nil,shopper end
    local goal, speed = Q.patrol[k.nextStop], 5
    if target then
        local p = positions[target]
        goal = V(p.X, 0, math.clamp(p.Z, -21, -10))
        speed = 13.5
        if nearest < 2.7 then
            local held = Q.holding(state, target)
            state.items[held] = fresh(held)
            k.distractedUntil, k.target = now + 2, nil
            self.dirty = true
            return target,shopper
        end
    elseif Q.distance(k.pos, goal) < 0.3 then
        k.nextStop = 3 - k.nextStop
    end
    local d = Q.distance(goal, k.pos)
    if d > 0.01 then k.pos = k.pos:Lerp(goal, math.min(1, speed * dt / d)) end
    return nil,shopper
end

return Round
