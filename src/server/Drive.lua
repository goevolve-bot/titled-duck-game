-- The server simulates the car. Seat holders submit one directional command at a time.
local G = require(game:GetService("ReplicatedStorage").DuckShared.Getaway)
local V = Vector3.new
local Drive = {}
Drive.__index = Drive

function Drive.new(state)
    state.car, state.angle, state.gate = G.start, 0, 1
    return setmetatable({state=state, speed=0, steer=0, pedals=0, untilAt={}, last={}},Drive)
end

function Drive:leave(uid)
    local role = G.role(self.state,uid)
    if not role then return end
    self.state[role] = nil
    self.speed, self.pedals, self.steer = 0,0,0
    self.untilAt, self.last = {},{}
    return true
end

function Drive:use(uid,pos)
    local state = self.state
    if self:leave(uid) then return "exit" end
    local action = G.action(state,pos)
    if action=="keys" then
        state.keys = true
        return "keys"
    elseif action then
        state[action] = uid
        return action
    end
end

function Drive:input(uid,verb,now)
    local role = G.role(self.state,uid)
    if not role or now-(self.last[role] or -1)<0.025 then return end
    local commands = role=="steer" and {left=1,right=-1,idle=0} or {gas=1,brake=-1,idle=0}
    if commands[verb]==nil then return end
    self[role], self.untilAt[role], self.last[role] = commands[verb], now+0.41, now
end

local function approach(a,b,amount)
    return a+math.clamp(b-a,-amount,amount)
end

function Drive:step(positions,now,dt,connected)
    local state = self.state
    if state.finished or state.done.drive then return end
    local count, a, b = 0,nil,nil
    for uid,pos in pairs(positions) do
        count = count+1
        if G.close(pos,G.pads[1],2.25) then a=uid end
        if G.close(pos,G.pads[2],2.25) then b=uid end
    end
    count = connected or count
    local changed = false
    if state.coop~=(count>=2) then
        state.coop = count>=2
        changed = true
    end
    if not state.open and (a~=state.padA or b~=state.padB) then
        state.padA, state.padB = a,b
        if a and b and a~=b then state.open = true end
        changed = true
    end
    for _,role in ipairs(G.roles) do
        if state[role] and not positions[state[role]] then
            self:leave(state[role])
            changed = true
        end
        if now>(self.untilAt[role] or 0) then self[role]=0 end
    end
    if not state.steer or not state.pedals then return changed end

    local goal = self.pedals>0 and 19 or (self.pedals<0 and -9 or 0)
    local accel = self.pedals<0 and 32 or (self.pedals>0 and 15 or 8)
    self.speed = approach(self.speed,goal,accel*dt)
    -- Spring-centred steering keeps the car facing down the lane.
    state.angle = approach(state.angle,self.steer*0.83,dt*3.4)
    local x = state.car.X-math.cos(state.angle)*self.speed*dt
    local z = state.car.Z+math.sin(state.angle)*self.speed*dt
    local checkpoint = G.gates[state.gate]
    if x<=checkpoint.X then
        if math.abs(z-checkpoint.Z)>4.75 then
            local prev = G.gates[state.gate-1] or G.start
            state.car, self.speed, state.angle = prev,0,0
            return true,"miss"
        end
        state.gate = state.gate+1
        if state.gate>#G.gates then
            state.car, state.angle = V(-55,0,z),0
            self:leave(state.steer)
            self:leave(state.pedals)
            return true,"won"
        end
        changed = true
    end
    state.car = V(math.clamp(x,-56,55),0,math.clamp(z,46,66))
    return changed
end

return Drive
