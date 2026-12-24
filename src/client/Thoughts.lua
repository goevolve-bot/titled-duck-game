-- Private hints. This module samples local movement and the existing replicated
-- round state. No idle times, input history or hint data leave the client.
local Q = require(game:GetService("ReplicatedStorage").DuckShared.Village)
local Guide = require(script.Parent.Guide)
local Thoughts = {}
Thoughts.__index = Thoughts

local function progress(state,uid,index)
    local flags={state.started,state.score,index,#state.tracks,state.cart.hits,state.pecks,
        state.gate,Q.holding(state,uid) or "-",state.picnic.fruit or "-",state.picnic.veg or "-"}
    for _,group in ipairs({state.walks,state.cats,state.wheels}) do
        local count=0
        for _ in pairs(group) do count=count+1 end
        flags[#flags+1]=count
    end
    for _,name in ipairs({"open","keys","hiddenHours","jamAt","toss","rollAt","spill","steer","pedals"}) do
        flags[#flags+1]=state[name] and 1 or 0
    end
    flags[#flags+1]=state.cart.rider or "-"
    flags[#flags+1]=state.cart.pusher or "-"
    for i,value in ipairs(flags) do flags[i]=tostring(value) end
    return table.concat(flags,"/")
end

function Thoughts.new()
    return setmetatable({cooldown=0,attempts=0,shown=0},Thoughts)
end

function Thoughts:attempt(verb,now)
    if not self.anchor then return end
    if self.lastVerb~=verb or now-self.firstTry>7 then
        self.firstTry,self.attempts=now,0
    end
    if self.attempts==0 or now-self.lastTry>=0.3 then
        self.attempts=self.attempts+1
        self.lastVerb,self.lastTry=verb,now
        if self.attempts==3 then self.checkAt=now+1.5 end
    end
end

local function advice(state,uid,pos,index,now,buttons,alternate)
    local held=Q.holding(state,uid)
    local job=Q.jobs[index]
    local id=job.id
    local use,quack,jump,dash=buttons.use,buttons.quack,buttons.jump,buttons.dash
    if state.cart.rider==uid then
        return state.cart.pusher and "I'm the passenger. My friend pushes me through the fruit!" or
            "A friend can push the red handle. "..use.." lets me hop out."
    end
    if state.cart.pusher==uid then return "I can walk right along the stalls. "..dash.." gives me a boost!" end
    if state.steer==uid or state.pedals==uid then
        if not state.steer or not state.pedals then return "I need a second duck in the car. "..use.." gets me out." end
        return state.steer==uid and "I'll line us up with the striped posts." or "I can hold the brake to reverse for another try."
    end
    if held=="hours" then return "That empty wooden crate to the right could hide the hours." end
    if held=="closed" then
        return state.hiddenHours and "I'll hang this where the green hours used to be." or "The green sign has to go first. I can drop this one."
    end
    if held=="phone" then return Q.canThrow(pos) and (use.." for a splash test!") or "Either bridge would make a fine launch pad." end
    if held=="key" then return "This brass key might fit the butcher's barn." end
    if held then
        local station=Q.near(state,pos,held)
        if station then return use.." to "..Q.stations[station].verb:lower().." here." end
        if id=="mail" and Q.stations.mail.accepts[held] then return "The red postbox is across the right bridge." end
        if id=="pink" and Q.stations.pink.accepts[held] then return "The fountain is across the left bridge." end
        if not state.picnic[Q.produce[held]] then return "I could stash this by the west bridge. The seller hates water." end
        return use.." to drop this and free my bill."
    end
    if id=="scales" then
        if Q.distance(pos,Q.scales)>8 then return "The brass scales are across from the carrot stall, by the west bridge." end
        local _,ready=Q.shopping(state,now)
        return ready and (jump.." now! I need to land on the brass pan.") or "I'll wait beside the dial until the shopper stops."
    elseif id=="jam" and state.jamAt then
        return #state.tracks>0 and "More prints! I'll walk away from the jam and avoid water." or "Red puddle first. Then a stroll along the stalls."
    elseif id=="closing" and state.hiddenHours then return "There's a spare CLOSED sign near the hay."
    elseif id=="rescue" then
        if Q.distance(pos,Q.stations.rescue.pos)<9 then return quack.." to distract the butcher. Then "..use.." three times." end
        if alternate then return "No key? Three pecks should loosen that barn latch." end
        return "I saw a brass key to the left of the bakery."
    elseif id=="milk" then return "I'll sneak up on Daisy. "..quack.." when she lifts the bottle!"
    elseif id=="mess" then return "Blue pavement! There's some by the bakery, postbox and fountain."
    elseif id=="wind" then return dash.." beside a pinwheel to make it spin."
    elseif id=="cats" then return "A sleeping cat! "..quack.." near the Zzz marks."
    elseif id=="bowling" then return dash.." into the pumpkin near the orchard stall."
    elseif id=="crown" and not Q.ready(state) then return "I'll pick another unfinished prank on the checklist." end
    local _,hint=Guide.route(state,index,pos,held,now)
    return hint
end

function Thoughts:tick(state,uid,pos,index,now,buttons)
    local key=progress(state,uid,index)
    if key~=self.key or state.finished or (self.lastTick and now-self.lastTick>6) then
        if state.started~=self.round then self.round,self.cooldown=state.started,0 end
        self.key,self.anchor,self.explored,self.advanced=key,pos,now,now
        self.attempts,self.checkAt,self.message,self.shown=0,nil,nil,0
    end
    self.lastTick=now
    if state.finished then return end
    if Q.distance(self.anchor,pos)>=12 then self.anchor,self.explored=pos,now end
    if self.message and (now>=self.hideAt or Q.distance(self.location,pos)>6) then self.message=nil end
    local retry=self.checkAt and now>=self.checkAt
    if retry or (self.checkAt and self.lastTry and now-self.lastTry>7) then
        self.checkAt,self.attempts=nil,0
    end
    if now>=self.cooldown and (retry or now-self.explored>=24 or now-self.advanced>=65) then
        self.message=advice(state,uid,pos,index,now,buttons,self.shown>0)
        self.location,self.hideAt,self.cooldown=pos,now+8,now+42
        self.shown=self.shown+1
    end
    return self.message
end

return Thoughts
