-- All rigs use local, noncolliding geometry. Local forward is -Z.
local S = require(game:GetService("ReplicatedStorage").DuckShared.Shapes)
local part, ball, disc, model = S.part, S.ball, S.disc, S.model
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local ink, paper, yolk, foot = "26384B", "FFFAE5", "FFC653", "EF883B"
local scarves = {"E65D56","399387","C084CD","527BBC","E689AF","DC9950"}
local Actors = {}

function Actors.tag(base, text, offset, color, range)
    local gui = Instance.new("BillboardGui")
    gui.Name, gui.Adornee = "Caption", base
    gui.Size = UDim2.fromOffset(136,30)
    gui.StudsOffsetWorldSpace = V(0,offset,0)
    gui.MaxDistance, gui.AlwaysOnTop = range or 32, true
    gui.Parent = base
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1,1)
    label.Font = Enum.Font.FredokaOne
    label.Text, label.TextSize = text, 17
    label.TextColor3 = S.color(color or paper)
    label.TextStrokeColor3 = S.color(ink)
    label.TextStrokeTransparency = 0.18
    label.Parent = gui
    return label
end

local function eyes(m, x, y, z, size)
    for _, s in ipairs({-1,1}) do
        local p = V(s*x,y,z)
        ball(m,"Eye",V(size,size*1.2,size),p,ink)
        ball(m,"Sparkle",V(size,size,size)*0.38,p+V(size*0.1,size*0.2,-size*0.37),paper)
    end
end

function Actors.duck(parent, uid, small)
    local m = model(parent,small and "Rescued duck" or "Duck")
    local body, head, crown = model(m,"Body"), model(m,"Head"), model(m,"Crown")
    local feather = small and "FFE188" or paper
    local hood = small and "FFDA72" or "277D73"
    local ribbon = scarves[uid%#scarves+1]
    local torso = ball(body,"Plumage",V(1.95,1.62,2.55),V(0,0,0),feather)
    ball(body,"Breast",V(1.6,1.5,1.2),V(0,0.1,-0.68),small and "FFE9A0" or "C37B4F")
    ball(body,"Tail",V(1.16,0.53,1.25),CF(0,0.28,1.04)*rot(-0.35,0,0),feather)
    ball(body,"Scarf",V(1.52,0.45,1.52),V(0,0.58,-0.65),ribbon)
    part(body,"Knot",V(0.5,0.32,0.89),CF(-0.72,0.54,-0.15)*rot(-0.25,-0.4,0),ribbon)
    ball(head,"Hood",V(1.78,1.67,1.7),V(0,0,0),hood)
    ball(head,"Tuft",V(0.42,0.66,0.42),CF(-0.15,0.74,0.12)*rot(-0.58,0,0.22),hood)
    ball(head,"Bill",V(1.18,0.34,0.96),V(0,-0.15,-0.94),yolk)
    for _, s in ipairs({-1,1}) do
        ball(head,"Nostril",V(0.10,0.06,0.14),V(0.22*s,0,-1.06),"B9682F")
        ball(head,"Cheek",V(0.3,0.17,0.26),V(0.65*s,-0.19,-0.52),"F49F8D")
    end
    eyes(head,0.52,0.08,-0.66,0.25)
    disc(crown,"Gold",1.3,0.35,V(0,0,0),yolk)
    for i=1,6 do
        local a = i*math.pi/3
        part(crown,"Point",V(0.46,0.46,0.18),rot(0,a,0)*CF(0,0.17,0.55)*rot(0,0,math.pi/4),yolk)
    end
    ball(crown,"Ruby",V(0.25,0.32,0.18),V(0,0,-0.62),"D95065")
    body.WorldPivot, head.WorldPivot, crown.WorldPivot = CF(), CF(), CF()
    crown.Parent = nil
    local scale = small and 0.61 or 1
    local feet, wings = {}, {}
    if small then body:ScaleTo(scale) head:ScaleTo(scale) end
    local bill = ball(m,"Lower bill",V(1.07,0.22,0.83)*scale,V(0,0,0),foot)
    for _, s in ipairs({-1,1}) do
        feet[s] = ball(m,"Webbed foot",V(0.68,0.24,0.96)*scale,V(0,0,0),foot)
        wings[s] = ball(m,"Wing",V(0.59,1.02,1.74)*scale,V(0,0,0),small and "FBC558" or "E1D7BF")
    end
    local caption = Actors.tag(torso,"",3.1,"FFF3AE")
    local self = {model=m, base=torso, caption=caption, quack=0, dash=0, peck=0, stride=0}
    function self:draw(frame, speed, now, dt, flying, crowned)
        self.stride = self.stride + dt*speed*1.24
        local walk = math.min(1,speed/6)
        local step = math.sin(self.stride)*walk
        local flap = (flying or self.dash > now) and 1 or 0
        local shout = self.quack > now and 1 or 0
        local peck = self.peck > now and 1 or 0
        local bounce = 0.035*math.sin(now*3+uid%20) + math.abs(step)*0.13
        local core = frame*CF(0,(1.02+bounce)*scale,0)*rot(-flap*0.15,0,step*0.095)
        local face = core*CF(0,(1.25+shout*0.13-peck*0.43)*scale,-0.72*scale)
            *rot(shout*0.22-peck*0.54,0,0.055*math.sin(now*2+uid%10))
        body:PivotTo(core)
        head:PivotTo(face)
        bill.CFrame = face*CF(0,(-0.33-shout*0.15)*scale,-0.93*scale)*rot(-shout*0.38,0,0)
        for _, s in ipairs({-1,1}) do
            feet[s].CFrame = frame*CF(s*0.42*scale,(0.14+math.max(0,step*s)*0.26)*scale,
                (step*s*0.41-0.06)*scale)*rot(step*s*0.39,0.22*s,0)
            local angle = flap*(1.15+0.42*math.sin(now*27))
            wings[s].CFrame = core*CF(s*(0.89+0.36*flap)*scale,0.1*scale,0.14*scale)
                *rot(-0.22,0,s*angle)
        end
        if crowned then
            if not crown.Parent then crown.Parent = m end
            crown:PivotTo(face*CF(0,0.92,0))
        elseif crown.Parent then crown.Parent = nil end
        self.beak = face*CF(0,-0.29*scale,-1.62*scale)
    end
    function self:ride(frame,role,angle,pedal)
        if role=="steer" then
            for s,wing in pairs(wings) do
                wing.CFrame = frame*CF(-1.06+s*0.72,2.51+s*angle*0.44,-0.69)*rot(0,s*0.2,-s*0.52)
            end
        else
            for s,leg in pairs(feet) do
                local push = pedal==s and 0.31 or 0
                leg.CFrame = frame*CF(1.06+s*0.39,1.58-push*0.35,-1.01-push)*rot(0.34-push,0,0)
            end
        end
    end
    function self:destroy()
        crown:Destroy()
        m:Destroy()
    end
    return self
end

function Actors.butcher(parent)
    local m = model(parent,"Mr. Brisket")
    local face = "E8AF8A"
    local apron = "7D96B7"
    ball(m,"Shirt",V(2.8,3.3,2.2),V(0,2.75,0),"F3C7AD")
    ball(m,"Apron",V(2.76,2.9,2.26),V(0,2.62,-0.13),apron)
    part(m,"Pocket",V(1.12,0.6,0.1),V(0,2.42,-1.24),"5C7393")
    ball(m,"Head",V(2.34,2.16,2.08),V(0,4.99,0),face)
    eyes(m,0.47,5.1,-0.91,0.22)
    ball(m,"Nose",V(0.45,0.47,0.55),V(0,4.86,-1.02),"E88F76")
    for _, s in ipairs({-1,1}) do
        ball(m,"Moustache",V(0.85,0.32,0.33),CF(0.35*s,4.56,-0.98)*rot(0,0,s*0.2),"68453E")
        part(m,"Brow",V(0.61,0.16,0.21),CF(s*0.5,5.37,-0.92)*rot(0,0,s*0.28),"68453E")
        ball(m,"Sleeve",V(0.85,1.64,0.97),CF(1.3*s,3.21,0)*rot(0,0,0.32*s),paper)
        ball(m,"Hand",V(0.8,0.84,0.8),V(1.59*s,2.45,-0.21),face)
        ball(m,"Boot",V(0.91,1.56,1.24),V(s*0.59,0.8,-0.12),ink)
    end
    local hat = disc(m,"Toque",2.47,0.64,V(0,5.96,0),paper)
    for i=-1,1 do ball(m,"Puff",V(1.53,1.45,2.27),V(i*0.83,6.55,0),paper) end
    m.WorldPivot = CF()
    return m,Actors.tag(hat,"",2,"FFE692",38)
end

function Actors.cat(parent, pos, i)
    local m = model(parent,"Barn cat")
    local col = ({"D58E58","80798A","E9C9A3"})[i]
    ball(m,"Body",V(1.73,1.24,2.12),V(0,0.68,0),col)
    ball(m,"Chest",V(1.14,1.18,1.17),V(0,0.73,-0.58),paper)
    local head = ball(m,"Head",V(1.78,1.6,1.66),V(0,1.46,-0.83),col)
    for _, s in ipairs({-1,1}) do
        part(m,"Ear",V(0.59,0.62,0.32),CF(s*0.53,2.07,-0.77)*rot(0,0,math.pi/4),col)
    end
    ball(m,"Tail",V(0.44,0.48,2.22),CF(0.56,1,1.15)*rot(-0.7,0.6,0),col)
    eyes(m,0.39,1.55,-1.55,0.19)
    ball(m,"Nose",V(0.22,0.15,0.14),V(0,1.35,-1.65),"DF807D")
    m.WorldPivot = CF()
    m:PivotTo(CF(pos)*rot(0,math.pi,0))
    return m, Actors.tag(head,"Zzz",1.64,paper,36)
end

function Actors.loot(parent, id)
    local m = model(parent,id)
    if id=="hours" or id=="closed" then
        local open = id=="hours"
        S.sign(m,open and "OPEN   8 - 6" or "CLOSED",V(3.75,1.37,0.21),CF(),open and "28795E" or "C64C43",paper)
        m.WorldPivot=CF()
        return m
    end
    if id=="phone" then
        part(m,"Lilac case",V(1.07,1.82,0.2),V(0,0,0),"A69FDB")
        part(m,"Bezel",V(1.01,1.76,0.06),V(0,0,0.11),ink)
        part(m,"Screen",V(0.89,1.59,0.06),V(0,0,0.15),"52C39B")
        S.pear(m,CF(0,0,0.17),0.56,paper)
        S.pear(m,CF(0,-0.12,-0.11),0.42,paper)
        for i=1,2 do ball(m,"Lens",V(0.23,0.23,0.14),V(-0.32,1-i*0.28,-0.12),ink) end
    elseif id == "key" then
        for i=1,8 do
            local a = i*math.pi/4
            part(m,"Bow",V(0.32,0.16,0.16),CF(-0.46,0,0)*rot(0,0,a)*CF(0,0.32,0),yolk)
        end
        part(m,"Shaft",V(1.12,0.18,0.18),V(0.36,0,0),yolk)
        for i=1,2 do part(m,"Bit",V(0.16,0.33,0.16),V(0.23+i*0.3,-0.15,0),yolk) end
    elseif id=="cabbage" then
        ball(m,"Heart",V(1.33,1.3,1.36),V(0,0,0),"B7D863")
        for i=1,6 do
            ball(m,"Leaf",V(1.07,1.2,0.45),rot(0,i*math.pi/3,0)*CF(0,-0.14,0.46),"81B75E")
        end
    elseif id=="apple" then
        for _,s in ipairs({-1,1}) do
            ball(m,"Apple",V(1.05,1.38,1.27),V(0.21*s,0,0),"D74F46")
        end
    elseif id == "carrot" then
        for i=0,3 do
            local d = 0.88-i*0.19
            disc(m,"Carrot",d,0.4,V(0,0.46-i*0.34,0),"FA893C")
        end
    else
        ball(m,"Fruit",V(1.28,1.25,1.23),V(0,0,0),id=="beet" and "A34270" or "EF485A")
        if id == "beet" then ball(m,"Root",V(0.34,0.55,0.34),V(0,-0.57,0),"B95275") end
    end
    if id ~= "key" and id ~= "phone" then
        for _,s in ipairs({-1,1}) do
            ball(m,"Leaf",V(0.4,0.84,0.37),CF(0.19*s,0.77,0)*rot(0,0,-s*0.64),"58994F")
        end
    end
    m.WorldPivot = CF()
    return m
end

return Actors
