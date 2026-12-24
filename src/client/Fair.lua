-- Shared timelines let a late joiner see the same toppled stands, signs and jam.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("DuckShared")
local Q,S = require(Shared:WaitForChild("Village")),require(Shared:WaitForChild("Shapes"))
local A = require(script.Parent:WaitForChild("Actors"))
local V,CF,rot = Vector3.new,CFrame.new,CFrame.Angles
local part,ball,disc,model = S.part,S.ball,S.disc,S.model
local ink,cream,gold,green,jam = "284452","FFFAE5","F6C354","4F9784","B32858"
local Fair = {}
Fair.__index=Fair

local function trolley(parent)
    local m=model(parent,"Market trolley")
    local wire="8EB9B8"
    part(m,"Platform",V(4.2,0.24,2.65),V(0,1,0),green)
    for _,s in ipairs({-1,1}) do
        for _,x in ipairs({-1.46,1.46}) do
            local f=CF(x,0.53,s*1.15)*rot(0,math.pi/2,0)
            part(m,"Wheel",V(0.41,1.04,1.04),f,ink,Enum.PartType.Cylinder)
            part(m,"Cap",V(0.44,0.46,0.46),f,cream,Enum.PartType.Cylinder)
        end
        for i=-3,3 do
            part(m,"Basket",V(0.10,1.39,0.10),V(i*0.67,1.74,s*1.28),wire)
        end
        for i=1,3 do
            local y=1.08+i*0.45
            part(m,"Rim",V(4.2,0.12,0.12),V(0,y,s*1.28),wire)
            part(m,"Rim",V(0.12,0.12,2.6),V(s*2,y,0),wire)
        end
        part(m,"Grip",V(0.16,1.5,0.16),CF(-2.21,2,s*1.22)*rot(0,0,0.36),green)
    end
    local bar=part(m,"Handle",V(0.32,0.32,2.94),V(-2.52,2.69,0),"EA5C45")
    m.WorldPivot=CF()
    return m,A.tag(bar,"",1.75,cream,25)
end

local function display(parent,x,i)
    local col=({"F6AA40","DE6559","9EC965"})[i]
    local p=V(x,0,Q.cartZ)
    local stand=model(parent,"Fruit stand")
    for _,s in ipairs({-1,1}) do
        part(stand,"Leg",V(0.32,1.86,0.32),V(0,0.94,s*1.26),"995B45")
    end
    part(stand,"Box",V(1.92,0.55,3.5),V(0,1.84,0),"E9AE77")
    part(stand,"Stripe",V(1.96,0.18,3.55),V(0,1.88,0),cream)
    stand.WorldPivot=CF()
    local stock={}
    for j=1,6 do
        local home=V(j%2==0 and -0.45 or 0.45,2.46,math.floor((j-1)/2)-1)
        stock[j]={part=ball(parent,"Fruit",V(0.92,0.92,0.92),p+home,col),home=home}
    end
    return {p=p,stock=stock,model=stand}
end

local function tray(self,parent)
    local dial=Q.scales+V(0,3.82,-2.2)
    self.dial=dial
    local face=CF(dial)*rot(math.pi/2,0,0)
    disc(parent,"Rim",3.1,0.38,face,green)
    disc(parent,"Dial",2.72,0.45,face,cream)
    for j=-4,4 do
        part(parent,"Graduation",V(0.09,0.3,0.08),CF(dial)*rot(0,0,j*0.47)*CF(0,1.12,0.25),ink)
    end
    self.needle=part(parent,"Needle",V(0.14,1.2,0.1),dial,"D24441")
    ball(parent,"Hub",V(0.39,0.39,0.31),dial+V(0,0,0.35),ink)
    for j=1,3 do
        local p=Q.scales+V(j*0.43-0.85,1.73,-1.06)
        ball(parent,"Carrot",V(0.42,0.46,1.12),p,"F58B3B")
        ball(parent,"Greens",V(0.48,0.37,0.45),p+V(0,0,-0.53),green)
    end
end

function Fair.new(parent,shopper,caption)
    local self=setmetatable({parent=parent,shopper=shopper,caption=caption,stands={},prints={},x=Q.cartStart},Fair)
    tray(self,parent)
    self.cart,self.cartLabel=trolley(parent)
    for i,x in ipairs(Q.displays) do self.stands[i]=display(parent,x,i) end
    self.bin=A.loot(nil,"hours")
    self.closed=A.loot(nil,"closed")
    local crate=part(parent,"Crate marker",V(0.1,0.1,0.1),Q.stations.hide.pos,cream)
    crate.Transparency=1
    self.crateText=A.tag(crate,"",2.65,cream,20)
    self.jar=model(parent,"Raspberry jam")
    disc(self.jar,"Preserves",1.26,1.45,V(0,0,0),jam)
    disc(self.jar,"Label",1.29,0.66,V(0,0,0),cream)
    disc(self.jar,"Lid",1.36,0.25,V(0,0.83,0),gold)
    local berry=ball(self.jar,"Berry",V(0.46,0.46,0.19),V(0,0,0.62),jam)
    self.jarText=A.tag(berry,"Jam",1.8,cream,19)
    self.jar.WorldPivot=CF()
    self.pool=ball(nil,"Jam puddle",V(5,0.19,4.5),Q.jamPool+V(0,0.11,0),jam)
    for i=1,Q.printGoal do
        local printModel=model(nil,"Webbed footprint")
        ball(printModel,"Heel",V(0.83,0.07,0.86),V(0,0,0),jam)
        for k=-1,1 do
            ball(printModel,"Toe",V(0.3,0.07,0.48),CF(0.33*k,0,-0.31)*rot(0,-k*0.44,0),jam)
        end
        printModel.WorldPivot=CF()
        self.prints[i]=printModel
    end
    return self
end

function Fair:update(state)
    self.closed.Parent=state.done.closing and self.parent or nil
    self.bin.Parent=state.hiddenHours and self.parent or nil
    if state.hiddenHours then self.bin:PivotTo(CF(Q.stations.hide.pos+V(0,1.4,0))*rot(-1.3,0,0)) end
    if state.done.closing then self.closed:PivotTo(CF(Q.items.hours.home)) end
    self.crateText.Text=state.items.hours.owner and "Hide hours" or ""
    self.jarText.Text=state.jamAt and "" or "Jam"
    if self.started~=state.started then
        self.started=state.started
        self.x=state.cart.x
        for _,stand in ipairs(self.stands) do stand.settled=nil end
    end
    for i,m in ipairs(self.prints) do
        local mark=state.tracks[i]
        if mark then
            local p=mark.pos
            m.Parent=self.parent
            m:PivotTo(CF(p.X,0.17,p.Z)*rot(0,mark.angle,0)*CF(i%2==0 and 0.34 or -0.34,0,0))
        else m.Parent=nil end
    end
end

function Fair:draw(state,now,dt)
    local shopper,buying=Q.shopping(state,now)
    local hit=state.weighedAt and now-state.weighedAt or nil
    local surprised=hit and hit<2.2
    local angle=hit and (2+math.sin(hit*18)*math.max(0,1-hit)) or (buying and 0.32 or -1.87)
    self.needle.CFrame=CF(self.dial)*rot(0,0,-angle)*CF(0,0.52,0.37)
    local hop=surprised and math.max(0,math.sin(math.min(hit*5,math.pi))) or 0
    local turn=state.done.closing and not buying and math.pi or -math.pi/2
    self.shopper:PivotTo(CF(shopper+V(0,hop,0))*rot(0,-turn,0))
    self.caption.Text=surprised and "99 kg?!" or (buying and not hit and "Jump on!" or
        (state.done.closing and not buying and "Closed already?" or "Buying carrots"))
    local t=state.jamAt and math.clamp((now-state.jamAt)*2,0,1) or 0
    local from=Q.jamJar+V(0,2.14,-0.72)
    local to=Q.jamPool+V(-1.9,0.8,0)
    self.jar:PivotTo(CF(from:Lerp(to,t)+V(0,4*t*(1-t),0))*rot(0,0,1.57*t))
    self.pool.Parent=t==1 and self.parent or nil
    local c=state.cart
    self.x=self.x+(c.x-self.x)*(1-math.exp(-20*dt))
    self.cart:PivotTo(CF(self.x,0,Q.cartZ))
    self.cartLabel.Text=state.done.trolley and "" or (not state.coop and "Two ducks" or
        (c.pusher and "Keep going!" or (c.rider and "Push here" or "Hop in!")))
    for i,stand in ipairs(self.stands) do
        local smashed=i<=c.hits
        if smashed~=stand.settled then
            local f=smashed and (i==c.hits and math.clamp((now-c.hitAt)/0.94,0,1) or 1) or 0
            stand.model:PivotTo(CF(stand.p+V(1.5*f,0.86*f,0))*rot(0,0,-f*math.pi/2))
            for j,fruit in ipairs(stand.stock) do
                local dest=V(1.5+j*0.65,0.56,(j%2==0 and 1 or -1)*(1+j*0.54))
                fruit.part.CFrame=CF(stand.p+fruit.home:Lerp(dest,f)+V(0,(7+j)*f*(1-f),0))
            end
            if not smashed or f>=1 then stand.settled=smashed end
        end
    end
end

return Fair
