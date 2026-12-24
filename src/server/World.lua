-- Buttercup Brook. Build the static, collidable town once on the server.
local Shared = game:GetService("ReplicatedStorage").DuckShared
local Q = require(Shared.Village)
local G = require(Shared.Getaway)
local S = require(Shared.Shapes)
local part, ball, disc, beam, model = S.part, S.ball, S.disc, S.beam, S.model
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local cream, ink, pine, timber, gold = "FFF2CF", "243F51", "558C76", "AC6243", "FFBC41"
local colors = {"EFA399", "FFD494", "9BD3B0", "ABBCE5", "ECB2CE"}
local turns = {0, math.pi}
local World = {}

local function townHouse(parent, x, z, i)
    local m = model(parent, "Cottage")
    local h = 8 + (i % 2) * 2.5
    local col = colors[(i-1)%5+1]
    local roof = i%3 == 0 and "65829C" or "BD6F61"
    part(m, "Stucco", V(15.8,h,11), V(x,h/2,z), col, nil, true)
    part(m, "Cornice", V(16,h*0.05,11.3), V(x,h-0.15,z), cream)
    for _, sign in ipairs({-1,1}) do
        part(m, "Tiles", V(9.35,0.8,12), CF(x+sign*4,h+2,z)*rot(0,0,-sign*0.48),roof)
        if sign == 1 then
            for j = 1,4 do
                part(m,"Gable", V(16-j*3.85,1.1,11), V(x,h+j-0.5,z),col)
            end
        end
        for level = 1,math.floor(h/5) do
            local y = level*5-1.6
            local p = V(x+sign*4.7,y,z+5.55)
            part(m,"Trim",V(3.6,3.75,0.2),p,cream)
            part(m,"Glass",V(3,3.2,0.2),p+V(0,0,0.15),"45677A")
            part(m,"Sash",V(0.2,3.3,0.15),p+V(0,0,0.31),cream)
            part(m,"Sill",V(4.2,0.35,0.8),p-V(0,1.9,0),cream)
        end
    end
    part(m,"Chimney",V(2,4,2),V(x+4,h+3,z-2),timber)
    part(m,"Chimney cap",V(2.5,0.45,2.5),V(x+4,h+5,z-2),cream)
    part(m,"Door",V(3.7,6.2,0.35),V(x,3.1,z+5.55),ink)
    ball(m,"Knocker",V(0.45,0.45,0.45),V(x+1.2,3,z+5.78),gold)
end

local function tree(parent, x, z, i)
    local m = model(parent,"Topiary")
    local p = V(x,0,z)
    local leaf = ({"88BF86","A4CD7F","7AB897"})[i%3+1]
    disc(m,"Planter",4.6,1,p+V(0,0.5,0),"E6B98A",true)
    disc(m,"Soil",4,0.15,p+V(0,1,0),"875343")
    disc(m,"Trunk",1.35,6,p+V(0,3.5,0),timber,true)
    ball(m,"Canopy",V(7,7,6),p+V(0,8,0),leaf)
    ball(m,"Canopy",V(5,6,4.8),p+V(-1.5,10,0),leaf)
    ball(m,"Canopy",V(5,5,4),p+V(2.1,7.8,1),"A3D183")
    for k = 1,4 do
        ball(m,"Orange",V(0.82,0.82,0.82),p+V(math.cos(k*3.8)*2,7+k*0.7,2.35),gold)
    end
end

local function bridge(parent, x)
    local m = model(parent,"Footbridge")
    part(m,"Deck",V(10,0.65,16.3),V(x,-0.13,0),timber,nil,true)
    for i = -6,6 do
        part(m,"Plank",V(10,0.1,1.18),V(x,0.21,i*1.24),i%2 == 0 and "E4A972" or "D79560")
    end
    for _, side in ipairs({-4.9,4.9}) do
        for z = -8,8,4 do
            part(m,"Post",V(0.5,3.4,0.5),V(x+side,1.4,z),cream)
            ball(m,"Finial",V(0.66,0.66,0.66),V(x+side,3.2,z),gold)
        end
        part(m,"Rail",V(0.42,0.45,16),V(x+side,2.55,0),pine,nil,true)
    end
end

local function stall(parent, x, label, col, stock)
    local m = model(parent,label)
    local z = -27
    part(m,"Counter",V(14,1.3,3.2),V(x,0.65,z+3.2),"A96141",nil,true)
    for i=-3,3 do
        part(m,"Slat",V(1.9,1.15,0.15),V(x+2*i,0.6,z+4.8),"D68F58")
        local paint = i%2 == 0 and cream or col
        part(m,"Canvas",V(2,0.42,8.5),CF(x+i*2,6.3,z)*rot(0.17,0,0),paint)
        part(m,"Valance",V(2,0.9,0.32),V(x+i*2,5.25,z+4.1),paint)
        ball(m,"Scallop",V(2,1.1,0.43),V(x+i*2,4.91,z+4.1),paint)
    end
    for _, sx in ipairs({-6.6,6.6}) do
        for _, sz in ipairs({-3.7,3.7}) do
            part(m,"Upright",V(0.33,6,0.33),V(x+sx,3,z+sz),timber)
        end
    end
    S.sign(m,label,V(10,1.8,0.45),CF(x,7.15,z+3.6),ink,cream)
    for i=-5,5 do
        for row=0,1 do
            ball(m,"Stock",V(0.84,0.75,0.86),V(x+i*1.1,1.59,z+2+row*0.78),stock[(i+row)%#stock+1])
        end
    end
end

local function flags(parent, x1, x2, z)
    local m = model(parent,"Bunting")
    local prev
    for i=0,12 do
        local a = i/12
        local p = V(x1+(x2-x1)*a,10-2.6*math.sin(a*math.pi),z)
        if i==0 or i==12 then
            disc(m,"Flagpole",0.29,10,V(p.X,5,z),ink)
            ball(m,"Top",V(0.65,0.65,0.65),p,gold)
        end
        if prev then
            beam(m,"Twine",prev,p,0.08,ink)
            part(m,"Flag",V(0.98,0.98,0.09),CF((prev+p)/2-V(0,0.6,0))*rot(0,0,math.pi/4),colors[i%5+1])
        end
        prev = p
    end
end

local function landmarks(parent)
    local m = model(parent,"Waterworks")
    local p = Q.stations.pink.pos
    disc(m,"Basin",8,1.15,p+V(0,0.575,0),"EBD9B7",true)
    disc(m,"Rim",8.45,0.36,p+V(0,1.1,0),cream)
    disc(m,"Spout",1.2,3,p+V(0,2,0),cream)
    disc(m,"Upper",3,0.55,p+V(0,3.35,0),cream)
    p = Q.stations.mail.pos
    m = model(parent,"Postbox")
    disc(m,"Base",3,0.62,p+V(0,0.31,0),ink,true)
    disc(m,"Red enamel",2.5,3.9,p+V(0,2.25,0),"CF4643",true)
    disc(m,"Cap",3.1,0.35,p+V(0,4.2,0),"AF3543")
    ball(m,"Dome",V(2.9,1.1,2.9),p+V(0,4.3,0),"EE5149")
    for _, angle in ipairs(turns) do
        local f = CF(p)*rot(0,angle,0)
        part(m,"Slot",V(1.7,0.42,0.22),f*CF(0,3,1.22),ink)
        S.sign(m,"POST",V(1.7,0.75,0.25),f*CF(0,2,1.2),cream,ink)
    end
    m = model(parent,"Coronation dais")
    p = Q.crown
    disc(m,"Step",7,0.35,p+V(0,0.175,0),gold,true)
    disc(m,"Velvet",6,0.12,p+V(0,0.41,0),"BD494A")
    disc(m,"Seal",3,0.1,p+V(0,0.5,0),gold)
    for _, pos in ipairs(Q.wheels) do
        disc(parent,"Pinwheel pole",0.28,4.6,pos+V(0,2.3,0),timber)
        disc(parent,"Pinwheel foot",1.55,0.5,pos+V(0,0.25,0),cream)
    end
end

local function farm(parent)
    local m = model(parent, "Butcher's barn")
    local paint, roof = "DD7972", "53697D"
    part(m,"Back",V(20,8.5,11),V(0,4.25,-35.5),paint,nil,true)
    for _, s in ipairs({-1,1}) do
        part(m,"Front",V(5,8.5,4),V(s*7.5,4.25,-28),paint,nil,true)
        for i=0,4 do
            part(m,"Board",V(0.12,8.5,0.22),V(s*(5.25+i),4.25,-26),"BD625F")
        end
        part(m,"Trim",V(0.5,8.75,0.45),V(s*5,4.375,-25.9),cream)
        part(m,"Roof",V(12,0.72,16.8),CF(s*5.15,11,-33.6)*rot(0,0,-s*0.48),roof)
        beam(m,"Fascia",V(s*10.4,8.25,-25.2),V(0,13.7,-25.2),0.48,cream)
    end
    for i=1,3 do
        disc(m,"Hay",3,1.3,V(9.5+i*2.76,0.65,-29+i),"EFC379",true)
    end
    for i=0,5 do
        part(m,"Loft",V(18.2-3.6*i,1,14.8),V(0,8.5+i,-33.6),paint)
    end
    part(m,"Lintel",V(20,0.65,0.7),V(0,8.25,-25.85),cream)
    part(m,"Shade",V(10,8,0.2),V(0,4,-29.85),"603F4F")
    part(m,"Straw",V(10,0.2,4),V(0,0.1,-28),"F5C66B")
    S.sign(m,"BUTCHER'S BARN",V(12,2.15,0.6),CF(0,9.65,-25.75),cream,ink)
    part(m,"Key stand",V(3.5,1.5,3.5),V(25,0.75,-23),timber,nil,true)
    part(m,"Key cushion",V(3.3,0.3,3.3),V(25,1.6,-23),"BD687A")
    do
        local x = -32
        for i=-8,8 do
            part(parent,"Picket",V(0.72,2.7,0.35),V(x+i*2,1.35,39),cream)
        end
        part(parent,"Fence",V(33,0.42,0.45),V(x,1.7,39),cream,nil,true)
    end
    local pond = ball(parent,"Duck pond",V(19,0.42,11),V(0,0,34),"8ED6D4")
    pond.CastShadow = false
    for i=1,9 do
        local a = 2*math.pi*i/9
        local p = V(math.cos(a)*7.5,0.23,34+math.sin(a)*4)
        disc(parent,"Lily pad",1.6,0.09,p,"70AF7B")
        if i%2==0 then ball(parent,"Lily",V(0.8,0.6,0.8),p+V(0,0.23,0),"FFC6CC") end
    end
    for _, center in ipairs(Q.walks) do
        for x = -2,2 do
            for z = -1,1 do
                local col = (x+z)%2 == 0 and "A1BDCE" or "B6CFDA"
                part(parent,"Sidewalk",V(1.94,0.12,2.25),center+V(x*2,0.04,z*2.32),col)
            end
        end
    end
end

-- A cutaway cottage. Only the front door changes collision during the round.
local function cottage(world)
    local m = model(world,"Rosehip Cottage")
    part(m,"Oak floor",V(18,0.18,12),V(31,0.09,32),"E6B58B")
    part(m,"Wallpaper",V(18,7,0.6),V(31,3.5,26),"EDD1B6",nil,true)
    part(m,"Mantel",V(6,3.7,1),V(31,1.85,26.7),cream,nil,true)
    part(m,"Stove",V(3,2.8,0.35),V(31,1.4,27.27),ink)
    part(m,"Mantelpiece",V(6.6,0.35,1.55),V(31,3.89,26.8),timber)
    disc(m,"Rug",9,0.14,V(31,0.21,32),"B47882")
    disc(m,"Rug",8.4,0.12,V(31,0.25,32),"F6D39B")
    disc(m,"Table",3,1.4,V(31,0.94,31),timber,true)
    disc(m,"Tabletop",3.5,0.3,V(31,1.7,31),"C27B52")
    for i,s in ipairs({-1,1}) do
        part(m,"Side wall",V(0.6,7,12),V(31+s*9,3.5,32),"F2B7B0",nil,true)
        part(m,"Facade",V(6.5,5.2,0.6),V(31+s*5.75,2.6,38),"F3B0A4",nil,true)
        part(m,"Window frame",V(3.5,3,0.18),V(31+s*5.75,3,38.36),cream)
        part(m,"Window",V(3,2.5,0.16),V(31+s*5.75,3,38.5),"8EB9CA")
        part(m,"Mullion",V(0.18,2.6,0.16),V(31+s*5.75,3,38.63),cream)
        part(m,"Eaves",V(6.6,0.5,1.12),V(31+s*5.75,5.4,38),"B26758")
        local p = G.pads[i]
        disc(m,"Brass pad",4.6,0.2,p,gold)
        disc(m,"Pressure plate",3.9,0.22,p,pine)
        S.sign(m,"ROSEHIP",V(5,0.99,0.24),CF(31+s*5.75,1,38.46),cream,ink)
    end
    local door = part(m,"Front door",V(5,5.35,0.62),G.front+V(0,2.675,0),pine,nil,true)
    return door
end

local function road(world)
    part(world,"Country lane",V(126,0.1,24),V(0,0,56),"A6A1AA")
    for _,z in ipairs({44,68}) do
        part(world,"Roadside",V(126,0.12,0.45),V(0,0.01,z),cream)
    end
    for i=-10,10 do
        part(world,"Lane divider",V(3.1,0.12,0.27),V(i*6,0.01,56),cream)
    end
    for i,p in ipairs(G.gates) do
        for _, s in ipairs({-1,1}) do
            local x,z = p.X,p.Z+s*5.9
            disc(world,"Gate post",0.43,4.7,V(x,2.35,z),cream)
            for j=0,3 do
                disc(world,"Stripe",0.46,0.47,V(x,0.35+1.1*j,z),"DA7366")
            end
            ball(world,"Finial",V(0.83,0.83,0.83),V(x,4.8,z),gold)
        end
        for n=-5,5 do
            part(world,"Race stripe",V(1.1,0.13,1),V(p.X,0.03,p.Z+n),n%2==0 and ink or cream)
        end
        S.sign(world,i==3 and "EXIT" or tostring(i),V(3.7,1.8,0.35),
            CF(p.X,5.5,p.Z+5.9)*rot(0,math.pi/2,0),ink,cream)
    end
    for i=-5,5 do
        ball(world,"Hedgerow",V(12,5,6),V(i*12,1.5,72),"8CBC76")
    end
end

local function countryside(world)
    -- Continue the pasture beyond the playable hedges, including the driving camera's view.
    local m = model(world,"Pastures")
    part(m,"Farmland",V(520,2,520),V(0,-3.5,0),"ABCC8F")
    for _,side in ipairs({-1,1}) do
        for i=-3,3 do
            ball(m,"Copse",V(32,12+4*(i%3),40),V(side*(90+i%2*6),0,i*26),"91BC83")
        end
        for i=-2,2 do
            local x = side*(15+i*3)
            disc(m,"Stepping stone",2.5,0.12,V(x,0.02,29+i*1.9),"E4D7B1")
        end
        for _,x in ipairs({-53,-18,21,46}) do
            for j=1,4 do
                local p = V(x+j*0.6,0,side*(7+j%2*0.5))
                disc(m,"Reed",0.12,2+j%3*0.5,p+V(0,1,0),"77A362")
                disc(m,"Cattail",0.26,0.8,p+V(0,2+j%3*0.25,0),"996644")
            end
        end
    end
    for _,x in ipairs({-13,12}) do
        local bench = model(m,"Garden bench")
        for k=-1,1 do
            part(bench,"Slat",V(6.2,0.21,0.57),V(x,1.25,23+0.6*k),"D49968")
        end
        for k=1,2 do
            part(bench,"Back",V(6.2,0.51,0.16),V(x,1.35+k*0.6,23.85),"D49968")
        end
        for _,s in ipairs({-1,1}) do
            part(bench,"Leg",V(0.32,1.3,1.7),V(x+s*2.5,0.65,23),pine)
            part(bench,"Support",V(0.32,2.8,0.31),V(x+s*2.5,1.4,24),pine)
        end
    end
    for _, x in ipairs({-47,-31,-5,6,17,45,52}) do
        for j=1,7 do
            local p = V(x+j%4*0.71,0,34+math.sin(j+x)*1.9)
            ball(m,"Clover",V(0.62,0.39,0.65),p+V(0,0.17,0),"8EB771")
            ball(m,"Daisy",V(0.39,0.28,0.42),p+V(0,0.41,0),j%2==1 and cream or gold)
        end
    end
end

-- The shop has a cutaway roof and an open central doorway for the overhead camera.
local function pearStore(parent)
    local m = model(parent,"Pear Store")
    local white, mint, dark = "FFFDF5","AFE4C5","236051"
    local x = Q.items.phone.home.X
    part(m,"Terrazzo",V(16,0.28,11.5),V(x,0,-28),white,nil,true)
    part(m,"Gallery",V(16,8.5,0.5),V(x,4.25,-33.35),mint,nil,true)
    part(m,"Cornice",V(16.6,0.48,1.8),V(x,8.5,-33),white)
    S.sign(m,"PEAR STORE",V(10.2,2.2,0.25),CF(x+1.32,6.58,-33),mint,dark)
    S.pear(m,CF(x-5.14,6.51,-32.89),1.52,dark)
    for _,side in ipairs({-1,1}) do
        local sx = x+side*7.8
        part(m,"Wall",V(0.4,7,11),V(sx,3.5,-28),white,nil,true)
        local pane = part(m,"Display glass",V(4.5,5.8,0.18),V(x+side*5.55,3,-22.65),"9CDAEA",nil,true)
        pane.Transparency = 0.72
        part(m,"Frame",V(4.7,0.27,0.51),V(x+side*5.55,6,-22.65),dark)
        part(m,"Frame",V(0.26,6,0.4),V(x+side*3.28,3,-22.65),dark)
        local p = V(x+side*5.55,0,-26.5)
        part(m,"Podium",V(3,1.6,3.3),p+V(0,0.9,0),mint,nil,true)
        part(m,"Display lid",V(3.2,0.18,3.6),p+V(0,1.73,0),white)
        for i=-1,1 do
            local b = p+V(i*0.86,2.49,0)
            part(m,"Box",V(0.78,1.3,0.5),b,white)
            S.pear(m,CF(b+V(0,0,0.24)),0.44,dark)
        end
    end
    local p = V(x,0,Q.items.phone.home.Z)
    disc(m,"Display base",3.7,1.37,p+V(0,0.82,0),dark,true)
    disc(m,"Birch top",4.35,0.29,p+V(0,1.64,0),"F6D6A2")
    disc(m,"Charging dock",1.7,0.1,p+V(0,1.84,0),white)
    S.sign(m,"PEAR ONE",V(3.1,0.91,0.17),CF(p+V(0,0.91,1.82)),dark,white)
end

local function market(parent)
    local m = model(parent,"Buttercup Market")
    -- The scale must support the invisible duck rig. Its top is exactly scaleHeight.
    disc(m,"Scales base",3.85,1.1,Q.scales+V(0,0.55,0),pine,true)
    disc(m,"Brass pan",4.3,Q.scaleHeight-1.1,Q.scales+V(0,(1.1+Q.scaleHeight)/2,0),gold,true)
    part(m,"Dial stand",V(0.22,3.4,0.21),Q.scales+V(0,1.7,-2.2),pine)
    local post = Q.stations.closing.pos
    part(m,"Market post",V(0.4,3.75,0.42),post+V(0,1.88,-0.5),timber)
    part(m,"Hanger",V(4.4,0.25,0.38),post+V(0,3.65,0),timber)
    local bin = Q.stations.hide.pos
    part(m,"Crate base",V(4.3,0.28,2.55),bin+V(0,0.16,0),timber)
    for _,sign in ipairs({-1,1}) do
        part(m,"Crate end",V(0.22,1.48,2.55),bin+V(sign*2,0.75,0),"BC754A")
        for row=1,3 do
            part(m,"Crate board",V(4,0.36,0.18),bin+V(0,row*0.44,sign*1.18),"DC9858")
        end
    end
    part(m,"Spare sign rack",V(3.8,0.75,1.4),V(17.8,0.37,-22.1),timber)

    stall(m,-37,"ROOTS & CO.","7ABB92",{"FFA542","94C95A","9F4563"})
    stall(m,-51,"ORCHARD","DC8470",{"B74658","98C565","FAD277"})
    stall(m,37,"BUN BAKERY","D98697",{"EDB079","F9CF91"})
    stall(m,51,"DAISY DAIRY","83B2D9",{"F7F6EB","CBE5EC"})
    for i=0,4 do
        local p = V(46+i*2,1.3,-22.94)
        disc(m,"Milk",0.72,1.04,p+V(0,0.52,0),"F9FBF8")
        disc(m,"Neck",0.41,0.46,p+V(0,1.1,0),"F9FBF8")
        disc(m,"Cap",0.47,0.16,p+V(0,1.4,0),"5580B9")
    end
    S.sign(m,"BUTTERCUP MARKET",V(18,2.14,0.52),CF(-43.5,9.54,-28),pine,cream)
    for _, x in ipairs({-52,-35}) do
        part(m,"Signpost",V(0.33,9,0.4),V(x,4.5,-28),timber)
    end
    local p = Q.stations.picnic.pos
    for i=-2,2 do
        for j=-1,1 do
            part(m,"Picnic blanket",V(1.35,0.05,1.35),p+V(i*1.35,0.08,j*1.35),
                (i+j)%2==0 and "F6B1A5" or cream)
        end
    end
    part(m,"Basket",V(3.75,1.3,2.4),p+V(0,0.74,0),"CC9153",nil,true)
    for i=1,3 do
        part(m,"Wicker",V(3.87,0.14,2.53),p+V(0,0.43*i,0),"F1BD76")
    end
    for _,s in ipairs({-1,1}) do
        part(m,"Handle",V(0.14,1.5,0.22),p+V(1.82*s,2.1,0),timber)
    end
    part(m,"Handle",V(3.8,0.15,0.24),p+V(0,2.85,0),timber)
end

function World.build()
    local lighting = game:GetService("Lighting")
    lighting.ClockTime = 14
    lighting.Brightness = 2.2
    lighting.Ambient = S.color("9EABC2")
    lighting.OutdoorAmbient = S.color("B8BCD2")
    lighting.GlobalShadows = true
    local world = model(nil,"Buttercup Brook")
    for _, side in ipairs({-1,1}) do
        part(world,"Embankment",V(128,4,40),V(0,-2,28*side),"BEDB90",nil,true)
        part(world,"Promenade",V(128,0.08,12),V(0,0,15*side),"F5DEB5")
        part(world,"Kerb",V(128,0.26,0.95),V(0,-0.03,8.45*side),cream)
        for i=-15,15 do
            part(world,"Paver",V(3.75,0.08,1.6),V(i*4,0.014,21*side),"DFBD90")
        end
        for i=1,4 do
            tree(world,side*57,({-36,-14,14,34})[i],i)
        end
        bridge(world,side*29)
        for _, z in ipairs({-47,72}) do
            part(world,"Hedge",V(64,4,2),V(side*32,1.9,z),pine,nil,true)
        end
        part(world,"Retaining wall",V(2,5,121),V(side*63,1,12.5),pine,nil,true)
        for i=-3,3 do
            ball(world,"Hills",V(42,25+i%3*7,40),V(i*31,2,side*99),"AED29F")
        end
    end
    part(world,"Canal bed",V(128,3,16),V(0,-1.95,0),"338DA0",nil,true)
    local water = part(world,"Canal",V(128,0.25,16),V(0,0,0),"83D1D7")
    water.Transparency = 0.12
    for i=1,66 do
        part(world,"Glint",V(0.7+i%4*0.5,0.06,0.14),V(i*17%120-60,0.14,i*11%15-7),
            i%3 == 0 and "BDECE4" or "71D8D8")
    end
    for i,x in ipairs({-46,-25,25,46}) do townHouse(world,x,x==-25 and -41 or -39,i) end
    countryside(world)
    farm(world)
    part(world,"Meadow",V(128,4,25),V(0,-2,60.5),"BEDB90",nil,true)
    local door = cottage(world)
    road(world)
    market(world)
    pearStore(world)
    flags(world,-56,-30,-30)
    flags(world,14,56,-30)
    landmarks(world)
    for i=-2,0 do
        local x = i*24
        part(world,"Garden",V(19,0.25,4),V(x,0,43),"75B462")
        for j=-6,6 do
            local p = V(x+j*1.32,0,42+j%3)
            disc(world,"Stem",0.14,1.35,p+V(0,0.65,0),pine)
            ball(world,"Bloom",V(0.92,0.78,0.92),p+V(0,1.35,0),colors[(j+i)%5+1])
        end
    end
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "Duck Landing"
    spawn.Size = V(7,0.2,5)
    spawn.Position = Q.spawn
    spawn.Transparency, spawn.Anchored, spawn.CanCollide = 1, true, false
    spawn.Duration, spawn.Neutral = 0, true
    spawn.Parent = world
    -- The camera can fade any foreground scenery that hides a duck.
    for _, obj in ipairs(world:GetDescendants()) do
        if obj:IsA("BasePart") then obj.CanQuery = true end
    end
    world.Parent = workspace
    return door
end

return World
