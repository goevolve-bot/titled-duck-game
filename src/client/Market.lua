-- Timelines use server time, including for ducks joining halfway through a prank.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("DuckShared")
local Q = require(Shared:WaitForChild("Village"))
local S = require(Shared:WaitForChild("Shapes"))
local A = require(script.Parent:WaitForChild("Actors"))
local part, ball, disc, model = S.part,S.ball,S.disc,S.model
local V, CF, rot = Vector3.new,CFrame.new,CFrame.Angles
local cream, ink, red = "FFFBEB","303C53","E86B58"
local Fair = require(script.Parent:WaitForChild("Fair"))
local Market = {}
Market.__index = Market

local function villager(parent,seller)
    local m = model(parent,seller and "Pip the greengrocer" or "Daisy the milk courier")
    local cloth = seller and "528E69" or "73A8D4"
    local skin = seller and "BB7753" or "F2BC91"
    local hair = seller and "583C33" or "A35434"
    for _,s in ipairs({-1,1}) do
        ball(m,"Boot",V(0.84,1.47,1.11),V(0.51*s,0.78,-0.17),ink)
        ball(m,"Sleeve",V(0.75,1.43,0.82),CF(1.07*s,2.96,0)*rot(0,0,s*0.43),cream)
        ball(m,"Hand",V(0.72,0.71,0.76),V(1.34*s,2.48,-0.4),skin)
    end
    ball(m,"Apron",V(2.4,2.86,1.94),V(0,2.44,0),cloth)
    part(m,"Pocket",V(1.18,0.68,0.13),V(0,2.45,-0.94),cream)
    ball(m,"Hair",V(2.32,2.21,2.22),V(0,4.58,0.22),hair)
    if not seller then ball(m,"Bun",V(1.29,1.38,1.28),V(0,5.22,1.04),hair) end
    local head = ball(m,"Head",V(2.22,2.18,2.13),V(0,4.41,-0.12),skin)
    for _,s in ipairs({-1,1}) do
        ball(m,"Eye",V(0.21,0.29,0.21),V(0.44*s,4.5,-1.10),ink)
        ball(m,"Cheek",V(0.35,0.19,0.24),V(0.69*s,4.24,-0.91),"E68274")
    end
    ball(m,"Smile",V(0.43,0.15,0.19),V(0,4.04,-1.12),hair)
    disc(m,"Brim",seller and 3.4 or 2.58,0.19,V(0,5.27,0),seller and "E4B368" or cloth)
    disc(m,"Hat",2.14,0.67,V(0,5.58,0),seller and "F4CE85" or cream)
    disc(m,"Ribbon",2.2,0.23,V(0,5.47,0),cloth)
    m.WorldPivot=CF()
    return m,A.tag(head,"",2.25,cream,28)
end

local function bottle(parent)
    local m=model(parent,"Milk bottle")
    disc(m,"Glass",0.94,1.15,V(0,0,0),"E6F5FA")
    disc(m,"Label",0.97,0.53,V(0,0,0),"699DDA")
    ball(m,"Shoulder",V(0.92,0.73,0.92),V(0,0.53,0),cream)
    disc(m,"Neck",0.46,0.61,V(0,0.91,0),cream)
    disc(m,"Cap",0.55,0.19,V(0,1.21,0),red)
    m.WorldPivot=CF()
    return m
end

local function shopper(root)
    local m,tag=villager(root,false)
    m.Name="Ivy the shopper"
    for _,piece in ipairs(m:GetDescendants()) do
        if piece.Name=="Apron" or piece.Name=="Ribbon" then piece.Color=S.color("CF83B1") end
    end
    disc(m,"Shopping basket",1.36,0.94,V(-1.43,1.77,-0.56),"CA854D")
    return m,tag
end

function Market.new(root)
    local pos=Q.sellerRoute[1]
    local self=setmetatable({root=root,goal=pos,pos=pos,distracted=0,facing=rot(0,math.pi,0),
        goods={},cans={},shards={},drops={}},Market)
    self.seller,self.sellerText=villager(root,true)
    self.courier,self.milkText=villager(root,false)
    self.fair=Fair.new(root,shopper(root))
    self.bottle=bottle(root)
    self.puddle=ball(nil,"Spilled milk",V(4,0.12,3),V(0,0,0),cream)
    self.splash=part(nil,"Splash",V(0.1,0.1,0.1),V(0,0,0),cream)
    self.splash.Transparency=1
    A.tag(self.splash,"SPLOOSH!",2.8,"ADF5FF",34)
    for i=1,12 do
        local col = i==1 and red or "B5DEE9"
        self.shards[i]=part(nil,"Bottle fragment",V(0.25,0.13,0.5),V(0,0,0),col)
        self.drops[i]=ball(nil,"Water drop",V(0.32,0.65,0.32),V(0,0,0),i%2==0 and cream or "70DDEA")
    end
    local basket=part(root,"Basket label",V(0.1,0.1,0.1),Q.stations.picnic.pos,ink)
    basket.Transparency=1
    self.basketText=A.tag(basket,"Picnic basket",3.85,cream,21)
    self.pumpkin=model(root,"Pumpkin")
    for i=1,10 do
        ball(self.pumpkin,"Rib",V(1.08,1.99,1.11),rot(0,i*math.pi/5,0)*CF(0,0,0.6),"FA893D")
    end
    local stalk=disc(self.pumpkin,"Stalk",0.43,0.64,V(0,1.02,0),"638148")
    self.pumpkinText=A.tag(stalk,"Roll me!",1.18,cream,21)
    self.pumpkin.WorldPivot=CF()
    for row=0,2 do
        for j=0,2-row do
            local center=Q.tins+V(0,0.69+row*1.3,(j-1+row*0.5)*1.25)
            local m=model(root,"Tin")
            disc(m,"Rim",1.23,1.26,V(0,0,0),"D6DFDB")
            disc(m,"Label",1.26,0.95,V(0,0,0),row==1 and "4B9AA7" or red)
            disc(m,"Band",1.29,0.28,V(0,0,0),cream)
            m.WorldPivot=CF()
            table.insert(self.cans,{model=m,center=center})
        end
    end
    return self
end

function Market:update(state)
    self.fair:update(state)
    for category,good in pairs(self.goods) do
        if not state.picnic[category] then good:Destroy() self.goods[category]=nil end
    end
    for category,id in pairs(state.picnic) do
        if not self.goods[category] then
            local m=A.loot(self.root,id)
            m:PivotTo(CF(Q.stations.picnic.pos+V(category=="veg" and -0.84 or 0.84,1.72,0.27)))
            self.goods[category]=m
        end
    end
    self.basketText.Text=state.done.picnic and "Lunch is served!" or "Picnic basket"
end

function Market:drawSeller(now,dt)
    local delta=self.goal-self.pos
    if delta.Magnitude>0.08 then self.facing=CFrame.lookAt(Vector3.zero,delta) end
    self.pos=self.pos:Lerp(self.goal,1-math.exp(-18*dt))
    local wobble=math.sin(now*(self.target and 16 or 8))*0.08
    self.seller:PivotTo(CF(self.pos+V(0,math.abs(wobble),0))*self.facing*rot(0,0,wobble))
    self.sellerText.Text=now<self.distracted and "Over there?!" or (self.target and "My produce!" or "Pip • Seller")
end

function Market:drawMilk(state,now)
    local p,carrying=Q.milkRun(state,now)
    local elapsed=state.spill and now-state.spill.at or -1
    local t=math.clamp(elapsed/Q.spillTime,0,1)
    local jump=math.sin(t*math.pi)
    self.courier:PivotTo(CF(p+V(0,jump*1.28,0))*rot(0,math.pi,jump*0.23))
    self.milkText.Text=elapsed>=0 and (elapsed<1.85 and "CRASH!" or "Oh, crumbs!") or
        (carrying and "Quack now!" or "Daisy • Dairy")
    local start=p+V(1.65,2.51,0.87)
    local target=p+V(2.8,0.19,3.8)
    if carrying or (elapsed>=0 and t<1) then
        self.bottle.Parent=self.root
        self.bottle:PivotTo(CF(start:Lerp(target,t)+V(0,4*t*(1-t),0))*rot(0,0,-t*2.1))
    else self.bottle.Parent=nil end
    if t==1 and not self.spillSettled then
        local f=math.clamp((elapsed-Q.spillTime)/0.55,0,1)
        self.spillSettled=f==1
        self.puddle.Parent=self.root
        self.puddle.CFrame=CF(target)
        self.puddle.Size=V(1+4.3*f,0.12,1+2.4*f)
        for i,shard in ipairs(self.shards) do
            local a,r=i*2.4,(1.35+i%4*0.57)*f
            shard.Parent=self.root
            shard.CFrame=CF(target+V(math.cos(a)*r,5*f*(1-f),math.sin(a)*r))*rot(f*math.pi,a,0)
        end
    elseif t<1 and self.puddle.Parent then
        self.spillSettled=false
        self.puddle.Parent=nil
        for _,shard in ipairs(self.shards) do shard.Parent=nil end
    end
end

function Market:drawPumpkin(state,now)
    local t=state.rollAt and (now-state.rollAt)/Q.rollTime or 0
    if t>=2 and self.tinsSettled then return end
    self.tinsSettled=t>=2
    local u=math.clamp(t,0,1)
    local smash=math.clamp((t-1)*1.4,0,1)
    self.pumpkinText.Text=state.rollAt and "" or "Roll me!"
    self.pumpkin:PivotTo(CF(Q.pumpkin:Lerp(Q.tins,u)+V(-1.37*u+4*smash,1.05,0))*rot(0,0,-8*u-4*smash))
    for i,can in ipairs(self.cans) do
        local finish=Q.tins+V(2+i%3*1.35,0.72,(i%2==0 and 1 or -1)*(1.2+i*0.46))
        local p=can.center:Lerp(finish,smash)+V(0,(7+2*(i%3))*smash*(1-smash),0)
        can.model:PivotTo(CF(p)*rot(smash*math.pi*2.5,i*smash,0))
    end
end

function Market:drawThrow(state,now,phone)
    local toss=state.toss
    local t=toss and (now-toss.at)/Q.throwTime or -1
    if t>=0 and t<1 then
        local p=toss.start:Lerp(toss.target,t)+V(0,18*t*(1-t),0)
        phone.model.Parent=self.root
        phone.tag.Text=""
        phone.model:PivotTo(CF(p)*rot(math.pi*3*t,t*3,t*6))
    end
    if t>=1 and t<2.3 then
        local f=(t-1)/1.3
        self.splash.Parent=self.root
        self.splash.CFrame=CF(toss.target)
        for i,drop in ipairs(self.drops) do
            local a=i*math.pi/6
            local r=f*(2.1+i%3*0.75)
            drop.Parent=self.root
            drop.CFrame=CF(toss.target+V(math.cos(a)*r,(10+i%4*2)*f*(1-f),math.sin(a)*r))
            drop.Transparency=f*f
        end
    elseif self.splash.Parent then
        self.splash.Parent=nil
        for _,drop in ipairs(self.drops) do drop.Parent=nil end
    end
end

return Market
