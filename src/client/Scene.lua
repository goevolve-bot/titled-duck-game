-- Shared state determines every lasting change. Late joiners see the same escape and village.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("DuckShared")
local Q, S = require(Shared:WaitForChild("Village")), require(Shared:WaitForChild("Shapes"))
local G = require(Shared:WaitForChild("Getaway"))
local Market = require(script.Parent:WaitForChild("Market"))
local Car = require(script.Parent:WaitForChild("Car"))
local A = require(script.Parent:WaitForChild("Actors"))
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local part, ball, disc, model = S.part, S.ball, S.disc, S.model
local Scene = {}
Scene.__index = Scene
local gold, cream, ink = "FFCC5F", "FFF4D7", "304153"

local function label(parent, pos, text, range)
    local anchor = part(parent,"Label",V(0.1,0.1,0.1),pos,ink)
    anchor.Transparency = 1
    return A.tag(anchor,text,0,cream,range or 22)
end

local function pinwheel(parent, pos)
    local m = model(parent,"Pinwheel")
    for i, col in ipairs({"EA8282","92CEC8","FFF4D7","FFD37A"}) do
        local frame = rot(0,0,i*math.pi/2)
        part(m,"Sail",V(0.88,1.63,0.12),frame*CF(0.34,0.81,0),col)
    end
    ball(m,"Hub",V(0.55,0.55,0.55),V(0,0,0.16),gold)
    m.WorldPivot = CF()
    return {model=m, pos=pos+V(0,4.4,0.25), tag=label(parent,pos+V(0,7,0),"Dash",23)}
end

local function gate(parent, s)
    local m = model(parent,"Sliding door")
    for j=-2,2 do
        part(m,"Slat",V(0.4,7.8,0.38),V(j,4,0),"F0AB84")
    end
    for _, y in ipairs({0.5,3.4,7.6}) do
        part(m,"Crossbar",V(5,0.51,0.49),V(0,y,0),cream)
    end
    if s==1 then
        part(m,"Lock",V(1.4,1.28,0.64),V(-2.5,3.4,0.34),gold)
        ball(m,"Keyhole",V(0.45,0.62,0.28),V(-2.5,3.4,0.61),ink)
    end
    m.WorldPivot = CF()
    return m
end

function Scene.new()
    local root = model(workspace,"Village life")
    local self = setmetatable({root=root, cats={}, wheels={}, walks={}, loot={}, flock={}, gates={},
        ducks={}, butcherPos=Q.patrol[1], goal=Q.patrol[1], distracted=0, facing=rot(0,math.pi,0)},Scene)
    self.car = Car.new(root)
    self.market = Market.new(root)
    self.confetti = {}
    local colors = {"FFB049","FE788D","7FDAD2","AA98D6","FAEABE"}
    for i=1,42 do
        local bit = part(nil,"Confetti",V(0.16,0.4,0.08),V(0,0,0),colors[1+i%5])
        self.confetti[i]=bit
    end
    self.butcher, self.name = A.butcher(root)
    for i, pos in ipairs(Q.cats) do
        local m, tag = A.cat(root,pos,i)
        self.cats[i] = {model=m, tag=tag}
    end
    for i, pos in ipairs(Q.wheels) do self.wheels[i] = pinwheel(root,pos) end
    for i, pos in ipairs(Q.walks) do self.walks[i] = label(root,pos+V(0,1,0),"Poo here",18) end
    for id, info in pairs(Q.items) do
        local m = A.loot(root,id)
        self.loot[id] = {model=m, tag=A.tag(m:FindFirstChildWhichIsA("BasePart"),info.label,1.5,cream,20)}
    end
    for i=1,3 do self.flock[i] = A.duck(root,i,true) end
    for _, side in ipairs({-1,1}) do self.gates[side] = gate(root,side) end
    self.latch = label(root,V(0,5.4,-25),"Barn latch",29)
    self.crown = label(root,Q.crown+V(0,2.4,0),"Coronation",20)
    self.mail = label(root,Q.stations.mail.pos+V(0,5.6,0),"Postbox",20)
    local p = Q.stations.pink.pos
    self.water = {disc(root,"Pool",7.65,0.1,p+V(0,1.3,0),"72D4E4"),
        disc(root,"Pool",2.9,0.1,p+V(0,3.65,0),"72D4E4"),
        ball(root,"Jet",V(0.5,2.55,0.5),p+V(0,4.3,0),"72D4E4")}
    for i=1,8 do
        local a = i*math.pi/4
        table.insert(self.water,ball(root,"Spray",V(0.29,2.4,0.29),
            CF(p)*rot(0,a,0)*CF(0,2.43,1.52)*rot(-0.33,0,0),"72D4E4"))
    end
    self.marker = model(root,"Trail")
    for _,s in ipairs({-1,1}) do
        part(self.marker,"Arrow",V(0.43,0.19,1.24),CF(s*0.34,0,0)*rot(0,s*0.73,0),gold)
    end
    self.marker.WorldPivot = CF()
    return self
end

function Scene:update(state)
    self.state = state
    self.market:update(state)
    for i, tag in ipairs(self.walks) do tag.Text = state.walks[tostring(i)] and "" or "Poo here" end
    for i, cat in ipairs(self.cats) do cat.tag.Text = state.cats[tostring(i)] and "Mew!" or "Zzz" end
    for i, w in ipairs(self.wheels) do w.tag.Text = state.wheels[tostring(i)] and "" or "Dash" end
    self.crown.Text = state.finished and "Hooray!" or (Q.ready(state) and "Quack here!" or "Coronation")
    self.mail.Text = state.done.mail and "Special delivery!" or "Postbox"
    self.latch.Text = state.freed and "" or ("Latch   "..state.pecks.." / 3")
    for _, p in ipairs(self.water) do p.Color = S.color(state.done.pink and "FF92B8" or "72D4E4") end
    if self.messes then self.messes:Destroy() end
    self.messes = model(self.root,"Little surprises")
    for _, spot in ipairs(state.messes) do
        local p = spot.pos
        for i=1,3 do
            local d = 1.5-i*0.33
            ball(self.messes,"Poo",V(d,0.43,d),p+V(0.04*i,i*0.24,0),"905C42")
        end
        ball(self.messes,"Tip",V(0.26,0.39,0.3),p+V(0.22,0.94,0),"A36C4D")
    end
end

function Scene:effect(uid, action, now)
    local duck = self.ducks[uid]
    if not duck then return end
    if action=="quack" then
        duck.quack = now+0.58
        if Q.quackSound ~= "" then
            local sound = Instance.new("Sound")
            sound.SoundId = Q.quackSound
            sound.RollOffMaxDistance = 48
            sound.Parent = duck.base
            sound:Play()
            game:GetService("Debris"):AddItem(sound,3)
        end
    elseif action=="dash" then duck.dash = now+Q.sprintTime
    elseif action=="poo" then duck.poo = now+0.8
    else duck.peck = now+0.2 end
end

function Scene:player(player, root, now, dt)
    local uid = player.UserId
    local duck = self.ducks[uid]
    if not root then
        if duck then duck:destroy() self.ducks[uid]=nil end
        return
    end
    if not duck then
        duck = A.duck(self.root,uid,false)
        self.ducks[uid] = duck
    end
    local vel = root.AssemblyLinearVelocity
    local speed = math.min(25,V(vel.X,0,vel.Z).Magnitude)
    local p = root.Position
    local water = Q.inCanal(p) and p.Y < 1.9
    local base = root.CFrame*CF(0,-1.5,0)
    if water then base = base*CF(0,0.06*math.sin(now*5),0) end
    local seat = G.role(self.state,uid)
    if self.state.cart.rider==uid then
        base,speed=CF(self.market.fair.x,1.12,Q.cartZ)*rot(0,-math.pi/2,0),0
    elseif seat and self.car.frame then base,speed = self.car.frame*G.seat(seat),0 end
    duck:draw(base,speed,now,dt,not seat and math.abs(vel.Y)>3,self.state.finished ~= nil)
    if seat then duck:ride(self.car.frame,seat,self.car.angle,self.state.pedal) end
    duck.caption.Text = duck.quack > now and "QUACK!" or ((duck.poo or 0)>now and "Plop!" or
        (player == game:GetService("Players").LocalPlayer and "" or player.DisplayName))
end

function Scene:draw(now, dt, pos, waypoint)
    local state = self.state
    local delta = self.goal-self.butcherPos
    if delta.Magnitude > 0.09 then
        self.facing = CFrame.lookAt(Vector3.zero,delta)
    end
    self.butcherPos = self.butcherPos:Lerp(self.goal,1-math.exp(-18*dt))
    local dazed = now < self.distracted
    local roll = dazed and math.sin(now*9)*0.24 or 0.05*math.sin(now*11)
    self.butcher:PivotTo(CF(self.butcherPos+V(0,0.09*math.abs(math.sin(now*11)),0))*self.facing*rot(0,0,roll))
    self.name.Text = dazed and "?!?" or (self.target and "Oi! Come back!" or "Butcher")
    for i,w in ipairs(self.wheels) do
        local spin = state.wheels[tostring(i)] and (now*5)%(math.pi*2) or 0.35
        w.model:PivotTo(CF(w.pos)*rot(0,0,spin))
    end
    for i,c in ipairs(self.cats) do
        local awake = state.cats[tostring(i)]
        local p = Q.cats[i]
        local h = awake and math.max(0,math.sin(now*4+i))*0.56 or -0.28
        c.model:PivotTo(CF(p+V(0,h,0))*rot(awake and 0 or -0.35,math.pi+0.23*math.sin(i+now),0))
    end
    for id, obj in pairs(self.loot) do
        local item = state.items[id]
        local owner = item.owner and self.ducks[item.owner]
        if id=="phone" and state.toss and now<state.toss.at+Q.throwTime then
            -- The throw animation owns the phone until impact.
        elseif item.used or (item.owner and not owner) then
            obj.model.Parent = nil
        else
            obj.model.Parent = self.root
            obj.tag.Text = owner and "" or Q.items[id].label
            obj.model:PivotTo(owner and owner.beak or
                (CF(item.pos+V(0,0.41+math.sin(now*3)*0.09,0))*rot(0,math.sin(now)*0.44,0.19)))
        end
    end
    self.market.fair:draw(state,now,dt)
    self.market:drawSeller(now,dt)
    self.market:drawMilk(state,now)
    self.market:drawPumpkin(state,now)
    self.market:drawThrow(state,now,self.loot.phone)
    local elapsed = state.freed and now-state.freed or 0
    for s,door in pairs(self.gates) do
        door:PivotTo(CF(s*(2.5+math.clamp(elapsed*1.5,0,1)*5),0,-25.65))
    end
    for i,duck in ipairs(self.flock) do
        local t = math.clamp((elapsed-0.65-i*0.22)/6.4,0,1)
        local safe = t>=1
        local x = (i-2)*(2.6+t*1.3)+math.sin(now*2+i)*t*0.49
        local z = -27.7+61.7*t+(safe and math.sin(now+i)*1.35 or 0)
        local y = t==0 and 0.2 or (math.abs(z)<8 and -0.22 or 0.08)
        local yaw = math.pi+(safe and (now*0.62+i)%(math.pi*2) or math.sin(now*3+i)*0.15)
        duck:draw(CF(x,y,z)*rot(0,yaw,0),safe and 2 or (t>0 and 10 or 0),now,dt,false,false)
        duck.caption.Text = i==2 and (t>0 and t<1 and "Free!" or "") or ""
    end
    if state.finished and pos then
        for i,bit in ipairs(self.confetti) do
            local t = (now-state.finished+i*0.31)%2.2
            local a = i*2.4+t*0.6
            local r = 1+(i%9)*0.81
            bit.Parent = self.root
            bit.CFrame = CF(pos+V(math.cos(a)*r,10-t*5.5,math.sin(a)*r))*rot(t*5,a,t*8)
        end
    elseif self.confetti[1].Parent then
        for _,bit in ipairs(self.confetti) do bit.Parent=nil end
    end
    if pos and waypoint and Q.distance(pos,waypoint)>4 then
        local dest = V(waypoint.X,pos.Y-1.08,waypoint.Z)
        self.marker.Parent = self.root
        self.marker:PivotTo(CFrame.lookAt(V(pos.X,dest.Y,pos.Z),dest)*CF(0,0,-3.6-0.35*math.sin(now*4)))
    else self.marker.Parent = nil end
end

return Scene
