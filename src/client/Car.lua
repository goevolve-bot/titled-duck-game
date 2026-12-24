local Shared = game:GetService("ReplicatedStorage").DuckShared
local G, S = require(Shared:WaitForChild("Getaway")),require(Shared:WaitForChild("Shapes"))
local A = require(script.Parent:WaitForChild("Actors"))
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local part, ball, model = S.part, S.ball, S.model
local mint, dark, chrome, seat = "66BFAC", "263847", "FAF2D6", "AC5F47"
local Car = {}
Car.__index = Car

local function caption(parent,p,text)
    local anchor = part(parent,"Caption",V(0.1,0.1,0.1),p,chrome)
    anchor.Transparency = 1
    return A.tag(anchor,text,0,"FFF1BB",28)
end

function Car.new(parent)
    local m = model(parent,"Mint convertible")
    local self = setmetatable({model=m,pos=G.start,angle=0,pads={},gates={},lights={},tyres={}},Car)
    local base = part(m,"Chassis",V(5.6,0.92,8.4),V(0,0.94,0),mint)
    part(m,"Footwell",V(4.95,0.15,4.4),V(0,1.42,0.3),dark)
    part(m,"Bonnet",V(5.65,0.88,2.55),V(0,1.78,-2.94),mint)
    part(m,"Boot",V(5.65,0.86,1.45),V(0,1.77,3.5),mint)
    part(m,"Grille",V(2.65,0.74,0.2),V(0,1.64,-4.25),dark)
    for i=-3,3 do
        part(m,"Vent",V(0.1,0.64,0.23),V(i*0.32,1.64,-4.28),chrome)
    end
    for _,s in ipairs({-1,1}) do
        part(m,"Bumper",V(5.84,0.3,0.39),V(0,0.91,s*4.2),chrome)
        part(m,"Door",V(0.34,0.75,4.5),V(s*2.65,1.76,0.5),mint)
        part(m,"Seat",V(2.17,1.56,0.44),V(1.15*s,2.1,1.48),seat)
        ball(m,"Headlight",V(0.94,0.91,0.57),V(1.99*s,1.75,-4.18),"FFE39B")
        self.lights[s] = ball(m,"Tail light",V(0.86,0.64,0.46),V(1.99*s,1.75,4.18),"DB4F56")
        for _,z in ipairs({-2.58,2.58}) do
            local tyre = model(parent,"Wheel")
            table.insert(self.tyres,{model=tyre,side=s,z=z})
            part(tyre,"Tyre",V(0.76,1.95,1.95),V(0,0,0),dark,Enum.PartType.Cylinder)
            part(tyre,"Hubcap",V(0.8,1.16,1.16),V(s*0.03,0,0),chrome,Enum.PartType.Cylinder)
            part(tyre,"Axle",V(0.82,0.61,0.61),V(s*0.07,0,0),mint,Enum.PartType.Cylinder)
            tyre.WorldPivot = CF()
        end
    end
    self.wheel = model(parent,"Steering wheel")
    for i=1,12 do
        part(self.wheel,"Rim",V(0.35,0.11,0.14),rot(0,0,i*math.pi/6)*CF(0,0.54,0),dark)
    end
    part(self.wheel,"Spoke",V(1.11,0.12,0.11),V(0,0,0),dark)
    part(self.wheel,"Spoke",V(0.12,0.53,0.11),V(0,-0.26,0),dark)
    ball(self.wheel,"Horn",V(0.3,0.3,0.22),V(0,0,0),chrome)
    self.wheel.WorldPivot = CF()
    S.sign(m,"DUCK  02",V(2.1,0.73,0.19),CF(0,1.58,4.25),chrome,dark)
    self.sign = A.tag(base,"",4.04,chrome,29)
    self.key = A.loot(parent,"key")
    self.keyText = A.tag(self.key:FindFirstChildWhichIsA("BasePart"),"Car keys",1.65,chrome,18)
    self.parent = parent
    for i,p in ipairs(G.pads) do self.pads[i] = caption(parent,p+V(0,1,0),"") end
    for i,p in ipairs(G.gates) do self.gates[i] = caption(parent,p+V(0,4,0),"") end
    return self
end

function Car:draw(state,now,dt)
    local alpha = 1-math.exp(-19*dt)
    if (self.pos-state.car).Magnitude>8 then self.pos=state.car end
    self.pos = self.pos:Lerp(state.car,alpha)
    self.angle = self.angle+(state.angle-self.angle)*alpha
    self.frame = G.frame(self.pos,self.angle)
    self.model:PivotTo(self.frame)
    self.wheel:PivotTo(self.frame*CF(-1.06,2.51,-1.41)*rot(-0.38,0,self.angle*2))
    for _,tyre in ipairs(self.tyres) do
        local yaw = tyre.z<0 and self.angle*0.59 or 0
        tyre.model:PivotTo(self.frame*CF(2.68*tyre.side,1,tyre.z)*rot(0,yaw,0))
    end
    for _,light in pairs(self.lights) do
        light.Material = state.pedal==-1 and Enum.Material.Neon or Enum.Material.SmoothPlastic
    end
    if state.keys then
        self.key.Parent = nil
    else
        self.key.Parent = self.parent
        self.key:PivotTo(CF(G.key+V(0,2.63,0))*rot(0,now%(2*math.pi),0.2))
        self.keyText.Text = state.open and "Car keys" or ""
    end
    for i,tag in ipairs(self.pads) do
        local occupied = i==1 and state.padA or (i==2 and state.padB)
        tag.Text = state.open and "" or (occupied and "Ready!" or "Stand here")
    end
    for i,tag in ipairs(self.gates) do
        tag.Text = (state.steer and state.pedals and state.gate==i) and (i==3 and "EXIT!" or "Drive here") or ""
    end
    self.sign.Text = state.done.drive and "Got away!" or (not state.coop and "Co-op car"
        or (not state.keys and "Locked" or (state.steer and state.pedals and "" or "Hop in!")))
end

return Car
