-- The greengrocer chases stolen produce up to the river. A second duck can lure
-- him away by quacking nearby without carrying produce.
local Q = require(game:GetService("ReplicatedStorage").DuckShared.Village)
local V = Vector3.new
local Seller = {}
Seller.__index = Seller

function Seller.new()
    return setmetatable({pos=Q.sellerRoute[1], nextStop=2, distractedUntil=0},Seller)
end

function Seller:distract(state,uid,pos,now)
    if Q.produce[Q.holding(state,uid)] or Q.distance(pos,self.pos)>15 then return false end
    if now<self.distractedUntil+1 then return false end
    self.target, self.distractedUntil = nil,now+3.8
    self.lure = V(pos.X,0,math.clamp(pos.Z,-21,-10))
    return true
end

function Seller:step(state,positions,now,dt)
    local goal,speed = Q.sellerRoute[self.nextStop],4
    self.target = nil
    if now<self.distractedUntil then
        goal,speed = self.lure,10
    else
        local nearest = 38
        for uid,pos in pairs(positions) do
            if pos.Z < -8 and Q.produce[Q.holding(state,uid)] then
                local d = Q.distance(pos,self.pos)
                if d<nearest then self.target,nearest = uid,d end
            end
        end
        if self.target then
            local p = positions[self.target]
            goal,speed = V(p.X,0,math.clamp(p.Z,-21,-10)),15
            if nearest<2.6 then
                local caught = self.target
                self.target, self.lure, self.distractedUntil = nil,self.pos,now+2
                return caught
            end
        elseif Q.distance(self.pos,goal)<0.3 then
            self.nextStop = 3-self.nextStop
        end
    end
    local d = Q.distance(self.pos,goal)
    if d>0.01 then self.pos = self.pos:Lerp(goal,math.min(1,speed*dt/d)) end
end

return Seller
