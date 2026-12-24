-- Position-dependent pranks are resolved from server samples, including the
-- passenger and pusher. No client can submit a hit, a weight or a footprint.
local Q = require(game:GetService("ReplicatedStorage").DuckShared.Village)
local G = require(game:GetService("ReplicatedStorage").DuckShared.Getaway)
local Pranks = {}
Pranks.__index = Pranks

function Pranks.new(state)
    state.cart={x=Q.cartStart,hits=0}
    state.tracks={}
    return setmetatable({state=state,sticky={},airborne={}},Pranks)
end

function Pranks:leave(uid)
    self.sticky[uid],self.airborne[uid]=nil,nil
    local cart=self.state.cart
    if uid==cart.rider then
        cart.rider,cart.pusher=nil,nil
        return true
    elseif uid==cart.pusher then
        cart.pusher=nil
        return true
    end
end

function Pranks:useCart(uid,pos)
    local action=Q.cartAction(self.state,uid,pos)
    local cart=self.state.cart
    if action=="ride" then
        cart.rider=uid
        self.sticky[uid]=nil
        return action,"Ask a friend to grab the red handle on your left."
    elseif action=="push" then
        cart.pusher=uid
        self.sticky[uid]=nil
        return action,"Walk right through all three fruit stands. Dash for speed!"
    elseif action then
        self:leave(uid)
        return action
    end
end

function Pranks:moveCart(round,positions,now,dt)
    local c=self.state.cart
    if not c.rider then return end
    if not positions[c.rider] or not self.state.coop then
        self:leave(c.rider)
        round.dirty=true
        return
    end
    if not c.pusher then return end
    local p=positions[c.pusher]
    local gap=p and c.x-p.X
    if not p or math.abs(p.Z-Q.cartZ)>3.6 or gap>8 or gap< -3 then
        self:leave(c.pusher)
        round.dirty=true
        return
    end
    -- A short run-up to the handle is allowed. Backing away never drags
    -- the trolley backwards, and a teleport cannot clear the whole course.
    local advance=math.clamp(3.5-gap,0,dt*(Q.dash+2))
    c.x=math.min(c.x+advance,Q.displays[#Q.displays])
    if c.x>=Q.displays[c.hits+1] then
        c.hits=c.hits+1
        c.hitAt=now
        round.dirty=true
        if c.hits==#Q.displays then
            c.rider,c.pusher=nil,nil
            round:finish("trolley",now)
        end
    end
end

function Pranks:footsteps(round,uid,pos,now)
    local state=self.state
    if not state.jamAt or now-state.jamAt<0.5 or state.done.jam then return end
    local sticky=self.sticky[uid]
    if Q.inCanal(pos) or (sticky and now>sticky.untilAt) then
        self.sticky[uid]=nil
        sticky=nil
    end
    if pos.Y>2.25 or pos.Y<0.8 then return end
    if Q.distance(pos,Q.jamPool)<=2.6 then
        self.sticky[uid]={last=pos,untilAt=now+18}
    elseif sticky then
        local d=Q.distance(pos,sticky.last)
        if d<2.1 then return end
        if d>9 then self.sticky[uid]=nil return end
        local heading=math.atan2(-(pos.X-sticky.last.X),-(pos.Z-sticky.last.Z))
        sticky.last=pos
        local tracks=state.tracks
        tracks[#tracks+1]={pos=pos,angle=heading,at=now}
        round.dirty=true
        if #tracks>=Q.printGoal then round:finish("jam",now) end
    end
end

function Pranks:step(round,positions,now,dt)
    self:moveCart(round,positions,now,dt)
    local state=self.state
    local _,buying=Q.shopping(state,now)
    local trayY=1.5+Q.scaleHeight
    for uid,p in pairs(positions) do
        if uid~=state.cart.rider and uid~=state.cart.pusher and not G.role(state,uid) then
            self:footsteps(round,uid,p,now)
            if not state.done.scales then
                -- A stationary duck on the pan has to hop again for a new sale.
                if p.Y>trayY+0.12 and Q.distance(p,Q.scales)<4.5 then
                    self.airborne[uid]=now
                elseif self.airborne[uid] and p.Y<=trayY+0.12 then
                    if buying and now-self.airborne[uid]<0.65 and math.abs(p.Y-trayY)<0.28
                        and Q.distance(p,Q.scales)<2.15 then
                        state.weighedAt=now
                        round:finish("scales",now)
                    end
                    self.airborne[uid]=nil
                end
            end
        end
    end
end

return Pranks
