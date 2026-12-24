-- Run from the project root with Lua 5.3+ or texlua. No Roblox services required.
local Vec = {}
Vec.__index = Vec
local function v(x,y,z) return setmetatable({X=x,Y=y,Z=z},Vec) end
function Vec:Lerp(b,t) return v(self.X+(b.X-self.X)*t,self.Y+(b.Y-self.Y)*t,self.Z+(b.Z-self.Z)*t) end
Vector3 = {new=v}
math.clamp = math.clamp or function(n,a,b) return math.max(a,math.min(n,b)) end
local shared = {Village="src.shared.Village",Getaway="src.shared.Getaway"}
game = {GetService=function() return {DuckShared=shared} end}
script = {Parent={Seller="src.server.Seller",Drive="src.server.Drive"}}
local Round = require("src.server.Round")
local Q, G = require(shared.Village), require(shared.Getaway)
local Guide = require("src.client.Guide")
local n = 0
local function test(name,fn)
    fn()
    n = n+1
    print("ok "..n.." - "..name)
end

test("solo checklist, alternative ingredients, title gating and restart",function()
    local r = Round.new(0)
    r:act(1,Q.crown,"quack",1)
    assert(not r.state.finished)
    for i,p in ipairs(Q.cats) do r:act(1,p,"quack",2+i) end
    for i,p in ipairs(Q.walks) do r:act(1,p,"poo",6+i*5) end
    for i,p in ipairs(Q.wheels) do r:act(1,p,"dash",22+i*4) end
    assert(r.state.score==3)
    assert(r:act(1,Q.items.beet.home,"use",31)=="grab")
    assert(r:act(1,Q.stations.pink.pos,"use",32)=="deliver")
    assert(r:act(1,Q.items.carrot.home,"use",33)=="grab")
    assert(r:act(1,Q.stations.mail.pos,"use",34)=="deliver")
    r:act(1,Q.items.key.home,"use",35)
    r:act(1,Q.stations.rescue.pos,"use",36)
    assert(r.state.freed==36 and not Q.ready(r.state))
    assert(r:act(1,Q.items.phone.home,"use",37)=="grab")
    assert(r:act(1,v(-20,1.5,-9),"use",38)=="throw")
    r:step({},39,0.1)
    local p=Q.milkRun(r.state,40)
    r:act(1,p,"quack",40)
    r:act(1,Q.items.apple.home,"use",41)
    r:act(1,Q.stations.picnic.pos,"use",42)
    r:act(1,Q.items.cabbage.home,"use",43)
    r:act(1,Q.stations.picnic.pos,"use",44)
    r:act(1,Q.pumpkin,"use",45)
    r:step({},47,0.1)
    assert(Q.ready(r.state))
    assert(Q.jobs[Guide.next(r.state,6)].id=="crown")
    r:act(1,Q.crown,"quack",48)
    assert(r.state.score==11 and r.state.restart==72)
    r:act(1,Q.crown,"quack",49)
    assert(r.state.score==11 and r.state.restart==72)
    assert(Round.new(72).state.score==0)
end)

test("butcher guards latch, quack and three alternating pecks free ducks",function()
    local r = Round.new(0)
    local barn = Q.stations.rescue.pos
    r.keeper.pos = v(0,0,-17)
    r:act(1,barn,"use",10)
    assert(r.state.pecks==0)
    r:act(1,barn,"quack",11)
    r:act(2,barn,"use",11.2)
    r:act(2,barn,"use",11.3)
    assert(r.state.pecks==1)
    r:act(1,barn,"use",11.6)
    r:act(2,barn,"use",12)
    assert(r.state.done.rescue and r.state.score==1)
end)

test("simultaneous pickup, leave, drop timeout and reset",function()
    local r=Round.new(0)
    local pos=Q.items.key.home
    r:act(1,pos,"use",1)
    r:act(2,pos,"use",1)
    assert(Q.holding(r.state,1)=="key" and not Q.holding(r.state,2))
    r:leave(1)
    assert(r:act(2,pos,"use",2)=="grab")
    r:act(2,Q.spawn,"use",3)
    assert(r.state.items.key.pos.Z==Q.spawn.Z)
    r:step({},22,0.1)
    assert(r.state.items.key.pos==pos and not Q.holding(r.state,2))
end)

test("poo cooldown, unique sidewalk credit, butcher distraction and cleanup",function()
    local r=Round.new(0)
    r.keeper.pos=Q.walks[1]
    assert(r:act(1,Q.walks[1],"poo",10)=="poo")
    assert(not r:act(1,Q.walks[2],"poo",11))
    r:step({},11,0.1)
    assert(r.keeper.distractedUntil==15)
    r:act(2,Q.walks[1],"poo",12)
    assert(Guide.count(r.state,"mess"):find("1/3"))
    r:step({},35,0.1)
    assert(#r.state.messes==0)
end)

test("butcher confiscates loot, stream gives safe passage",function()
    local r=Round.new(0)
    local p=Q.items.key.home
    r:act(2,p,"use",10)
    r.keeper.pos=v(p.X,0,p.Z+2)
    assert(r:step({[2]=p},11,0.1)==2)
    assert(not Q.holding(r.state,2))
    r:act(2,p,"use",14)
    r:step({[2]=v(p.X,0,0)},15,0.1)
    assert(not r.keeper.target and Q.holding(r.state,2)=="key")
end)

local function carReady()
    local r=Round.new(0)
    r:step({[1]=G.pads[1]},1,0.1)
    assert(not r.state.open)
    r:step({G.pads[1],G.pads[1]},2,0.1)
    assert(not r.state.open)
    r:step({G.pads[1],G.pads[2]},3,0.1)
    assert(r.state.open and Q.total(r.state)==12)
    assert(not r:act(1,G.start,"use",4))
    assert(r:act(2,G.key,"use",5)=="keys")
    assert(r:act(1,G.start,"use",6)=="steer")
    return r
end

test("two pad break-in, seat permissions, brake and disconnection",function()
    local r=carReady()
    local d=r.drive
    d:input(1,"gas",7)
    assert(d.pedals==0)
    r:step({G.start,G.start},7.1,0.1)
    assert(r.state.car==G.start)
    assert(r:act(2,G.start,"use",8)=="pedals")
    d:input(2,"left",8.1)
    d:input(3,"gas",8.1)
    assert(d.steer==0 and d.pedals==0)
    d:input(2,"gas",9)
    r:step({G.start,G.start},9.1,0.1)
    local speed=d.speed
    assert(speed>0)
    d:input(2,"brake",9.2)
    r:step({G.start,G.start},9.3,0.1)
    assert(d.speed<speed)
    r:leave(2)
    assert(d.speed==0 and r.state.pedals==nil)
    r:step({G.start},10,0.1)
    assert(Q.total(r.state)==11)
    assert(r:act(1,G.start,"use",11)=="exit")
end)

test("held gas alone misses the first gate and resets",function()
    local r=carReady()
    r:act(2,G.start,"use",7)
    for i=1,50 do
        local now=8+i/10
        r.drive:input(2,"gas",now)
        r:step({G.start,G.start},now,0.1)
        if r.state.missed then break end
    end
    assert(r.state.missed and r.state.car==G.start and r.state.gate==1)
end)

test("two ducks finish all three gates with separate inputs at multiple tick rates",function()
    for _,dt in ipairs({0.05,0.08,0.1,0.16}) do
        local r=carReady()
        r:act(2,G.start,"use",7)
        for i=1,400 do
            local now=8+i*dt
            local s=r.state
            local gap=G.gates[s.gate].Z-s.car.Z
            local direction=math.abs(gap)<2 and "idle" or (gap>0 and "left" or "right")
            r.drive:input(1,direction,now)
            r.drive:input(2,"gas",now)
            r:step({s.car,s.car},now,dt)
            if s.done.drive then break end
        end
        assert(r.state.done.drive and not r.state.missed and r.state.gate==4)
        assert(not r.state.steer and not r.state.pedals)
        assert(r.state.score==1)
    end
end)

test("drive blocks the co-op crown but never locks out a solo player",function()
    local r=Round.new(0)
    r:step({G.start,G.start},1,0.1)
    for i=1,#Q.jobs-2 do r:finish(Q.jobs[i].id,2) end
    r:act(1,Q.crown,"quack",3)
    assert(not r.state.finished and Q.jobs[Guide.next(r.state,6)].id=="drive")
    r:step({Q.crown},4,0.1)
    r:act(1,Q.crown,"quack",5)
    assert(r.state.finished)
end)
test("co-op requirement survives a respawn gap and controls expire",function()
    local r=carReady()
    r:act(2,G.start,"use",7)
    r.drive:input(1,"left",8)
    r.drive:input(2,"gas",8)
    r:step({G.start,G.start},8.1,0.1,2)
    assert(r.drive.steer==1 and r.drive.pedals==1)
    r:step({G.start,G.start},8.6,0.1,2)
    assert(r.drive.steer==0 and r.drive.pedals==0)
    r:step({G.start},9,0.1,2)
    assert(r.state.coop and not r.state.pedals and r.drive.speed==0)
end)

test("every activity has guidance and a partner can take an empty seat",function()
    local r=carReady()
    local s=r.state
    for i=1,#Q.jobs do
        local _,hint=Guide.route(s,i,Q.spawn)
        assert(type(hint)=="string" and #hint>0)
    end
    r:act(2,G.start,"use",7)
    assert(r:act(1,G.start,"use",8)=="exit")
    assert(r:act(3,G.start,"use",9)=="steer")
    assert(s.steer==3 and s.pedals==2)
end)

test("Pear Store theft, land drop, handoff and delayed river credit",function()
    local r=Round.new(0)
    local phone=Q.items.phone.home
    local land=v(-20,1.5,-17)
    local bank=v(-20,1.5,-11)
    assert(Guide.verb(r.state,phone)=="Steal")
    assert(not r:act(1,bank,"use",1))
    assert(r:act(1,phone,"use",2)=="grab")
    assert(not r:act(2,phone,"use",2.1))
    assert(Guide.verb(r.state,land,"phone")=="Drop")
    assert(r:act(1,land,"use",3)=="drop")
    assert(not r.state.toss and r.state.score==0)
    assert(r:act(2,land,"use",4)=="grab")
    assert(Guide.verb(r.state,bank,"phone")=="Throw")
    assert(r:act(2,bank,"use",5)=="throw")
    assert(Q.inCanal(r.state.toss.target))
    assert(not Q.holding(r.state,2))
    r:leave(2)
    r:step({},5.6,0.1)
    assert(not r.state.done.pear)
    r:step({},5.8,0.1)
    r:step({},9,0.1)
    assert(r.state.done.pear and r.state.score==1)
    assert(not r:act(1,phone,"use",10))
end)

test("throws from either bank and both bridges clear the deck",function()
    for x=-62,62 do
        for _,z in ipairs({-12,-8,0,8,12}) do
            local p=v(x,1.5,z)
            local target=Q.riverTarget(p)
            assert(Q.canThrow(p) and Q.inCanal(target))
            assert(math.abs(target.X)<=59 and math.abs(target.Z)<7)
        end
    end
    assert(not Q.canThrow(Q.stations.pink.pos) and not Q.canThrow(v(0,0,34)))
    local r=Round.new(0)
    r:act(1,Q.items.phone.home,"use",1)
    r:leave(1)
    assert(r.state.items.phone.pos==Q.items.phone.home)
end)

test("milk courier only drops the bottle while carrying it, within earshot",function()
    local r=Round.new(100)
    local s=r.state
    local p,carrying=Q.milkRun(s,101)
    assert(not carrying)
    r:act(1,p,"quack",101)
    r:act(2,Q.spawn,"quack",103)
    assert(not s.spill)
    p,carrying=Q.milkRun(s,104)
    assert(carrying)
    r:act(1,p,"quack",104)
    r:act(2,p,"quack",104.1)
    assert(s.spill.at==104 and not s.done.milk)
    r:step({},105,0.1)
    local _,again=Q.milkRun(s,116)
    assert(s.done.milk and not again and s.score==1)
end)

test("seller pursues produce, follows a decoy and confiscates overdue loot",function()
    local r=Round.new(0)
    local p=v(-41,1.5,-20)
    r:act(1,Q.items.apple.home,"use",1)
    r:step({p,Q.spawn},1.1,0.1)
    assert(r.seller.target==1 and not r.keeper.target)
    r:act(1,p,"quack",2)
    assert(r.seller.target==1)
    local decoy=v(-53,1.5,-17)
    r:act(2,decoy,"quack",2.1)
    local prev=r.seller.pos
    r:step({p,decoy},2.2,0.1)
    assert(not r.seller.target and r.seller.pos.X<prev.X)
    r.seller.pos=p
    r:step({p,decoy},3,0.1)
    assert(Q.holding(r.state,1)=="apple")
    local _,caught=r:step({p,decoy},7,0.1)
    assert(caught==1 and not Q.holding(r.state,1))
    assert(r.state.items.apple.pos==Q.items.apple.home)
end)

test("picnic needs both categories, accepts alternate goods and keeps other jobs solvable",function()
    for _,fruit in ipairs({"berry","apple"}) do
        for _,veg in ipairs({"cabbage","carrot","beet"}) do
            local r=Round.new(0)
            local basket=Q.stations.picnic.pos
            r:act(1,Q.items[fruit].home,"use",1)
            r:act(2,Q.items[veg].home,"use",1)
            r:step({v(-40,1,0),v(-40,1,1)},2,0.1)
            assert(not r.seller.target)
            assert(r:act(1,basket,"use",3)=="deliver")
            assert(not r.state.done.picnic and not Q.near(r.state,basket,"apple"))
            assert(r:act(2,basket,"use",3)=="deliver")
            assert(r.state.done.picnic and r.state.score==1)
            assert(r.state.picnic.fruit==fruit and r.state.picnic.veg==veg)
            assert(r:act(1,Q.items.carrot.home,"use",4)=="grab")
            assert(r:act(1,Q.stations.mail.pos,"use",5)=="deliver")
            assert(r:act(1,Q.items.berry.home,"use",6)=="grab")
            assert(r:act(1,Q.stations.pink.pos,"use",7)=="deliver")
        end
    end
end)

test("pumpkin rolls from a peck or a running dash and scores once at the tins",function()
    for _,method in ipairs({"use","dash"}) do
        local r=Round.new(0)
        assert(Guide.verb(r.state,Q.pumpkin)=="Roll")
        if method=="use" then
            assert(r:act(1,Q.pumpkin,"use",2)=="roll")
        else
            r:act(1,Q.spawn,"dash",1.4)
            r:step({Q.pumpkin},2,0.1)
        end
        r:act(2,Q.pumpkin,"use",2.4)
        assert(r.state.rollAt==2 and not r.state.done.bowling)
        r:step({},3.3,0.1)
        assert(r.state.score==1 and r.state.done.bowling)
    end
end)

test("Xbox steering, trigger priority, drift filtering and reverse objective navigation",function()
    Enum={KeyCode={ButtonR2="RT",ButtonL2="LT",Thumbstick1="LS"}}
    local Controls=require("src.client.Controls")
    local function signal(key,x,z) return {KeyCode=key,Position=v(x,0,z)} end
    local left,right,drift=signal("LS",-0.6,0),signal("LS",0.8,0),signal("LS",-0.1,0)
    local gas,brake=signal("RT",0,0.9),signal("LT",0,0.7)
    assert(Controls.padVerb("steer",{left,gas})=="left")
    assert(Controls.padVerb("steer",{right})=="right")
    assert(Controls.padVerb("steer",{drift,brake})=="idle")
    assert(Controls.padVerb("pedals",{left})=="idle")
    assert(Controls.padVerb("pedals",{gas})=="gas")
    assert(Controls.padVerb("pedals",{gas,brake})=="brake")
    local s=Round.new(0).state
    assert(Q.jobs[Guide.next(s,1,-1)].id=="bowling")
    s.coop=true
    assert(Q.jobs[Guide.next(s,1,-1)].id=="drive")
end)

print(n.." scenarios passed")
