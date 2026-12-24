-- Run from the project root with Lua 5.3+ or texlua. No Roblox services required.
local Vec = {}
Vec.__index = Vec
local function v(x,y,z) return setmetatable({X=x,Y=y,Z=z},Vec) end
function Vec:Lerp(b,t) return v(self.X+(b.X-self.X)*t,self.Y+(b.Y-self.Y)*t,self.Z+(b.Z-self.Z)*t) end
Vector3 = {new=v}
math.atan2 = math.atan2 or math.atan
math.clamp = math.clamp or function(n,a,b) return math.max(a,math.min(n,b)) end
local shared = {Village="src.shared.Village",Getaway="src.shared.Getaway"}
game = {GetService=function() return {DuckShared=shared} end}
script = {Parent={Guide="src.client.Guide",Pranks="src.server.Pranks",Seller="src.server.Seller",Drive="src.server.Drive"}}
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
    local s=Q.scales
    r:step({v(s.X,3.47,s.Z)},53,0.1)
    r:step({v(s.X,3,s.Z)},53.1,0.1)
    r:act(1,Q.items.hours.home,"use",54)
    r:act(1,Q.stations.hide.pos,"use",55)
    r:act(1,Q.items.closed.home,"use",56)
    r:act(1,Q.stations.closing.pos,"use",57)
    r:act(1,Q.jamJar,"use",58)
    for i=0,Q.printGoal do
        r:step({v(Q.jamPool.X-i*2.8,1.5,Q.jamPool.Z)},59+i*0.25,0.2)
    end
    assert(r.state.done.jam and r.state.done.scales and r.state.done.closing)

    assert(Q.ready(r.state))
    assert(Q.jobs[Guide.next(r.state,6)].id=="crown")
    r:act(1,Q.crown,"quack",64)
    assert(r.state.score==14 and r.state.restart==88)
    r:act(1,Q.crown,"quack",65)
    assert(r.state.score==14 and r.state.restart==88)
    assert(Round.new(88).state.score==0)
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
    assert(r.state.open and Q.total(r.state)==16)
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
    assert(Q.total(r.state)==14)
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
    assert(Q.jobs[Guide.next(s,1,-1)].id=="jam")
    s.coop=true
    assert(Q.jobs[Guide.next(s,1,-1)].id=="drive")
end)

test("scale needs a new landing on the pan during a sale",function()
    local r=Round.new(0)
    local a,p=v(-35,3.45,-13),v(-35,3.0,-13)
    r:step({a},1,0.05)
    r:step({p},1.1,0.05)
    r:step({p},5,0.05)
    assert(not r.state.done.scales)
    r:step({a},5.2,0.05)
    r:step({v(-31,3,-13)},5.3,0.05)
    assert(not r.state.done.scales)
    r:step({a},6,0.05)
    r:step({p},6.1,0.05)
    assert(r.state.weighedAt==6.1 and r.state.score==1)
end)

test("CLOSED needs a vacant post and two ducks can carry separate signs",function()
    local r=Round.new(0)
    local post=Q.stations.closing.pos
    assert(r:act(2,Q.items.closed.home,"use",1)=="grab")
    assert(Guide.verb(r.state,post,"closed",2)=="Drop")
    assert(r:act(1,post,"use",2)=="grab")
    assert(Q.holding(r.state,1)=="hours")
    assert(not Q.near(r.state,post,"closed"))
    assert(r:act(1,Q.stations.hide.pos,"use",3)=="deliver")
    assert(r.state.hiddenHours and r.state.score==0)
    assert(Guide.verb(r.state,post,"closed",2)=="Hang")
    r:act(2,post,"use",4)
    assert(r.state.done.closing and r.state.score==1)
    assert(not r.state.done.hide and not Q.holding(r.state,2))
    local nextRound=Round.new(100)
    assert(not nextRound.state.hiddenHours and not nextRound.state.items.hours.used)
end)

test("jam needs real steps, ignores idling and washes off in water",function()
    local r=Round.new(0)
    local dip=v(31,1.55,-19)
    assert(Guide.verb(r.state,Q.jamJar,nil,1)=="Tip")
    assert(r:act(1,Q.jamJar,"use",1)=="tip")
    for i=1,8 do r:step({dip},2+i/10,0.1) end
    assert(#r.state.tracks==0)
    r:step({v(31,1.5,-15)},3,0.1)
    r:step({v(31,1.5,-15)},3.1,0.1)
    assert(#r.state.tracks==1)
    r:step({v(20,1.5,0)},4,0.1)
    r:step({v(31,1.5,-12)},5,0.1)
    assert(#r.state.tracks==1)
    r:step({dip,dip},6,0.1)
    for i=1,8 do
        r:step({v(31-i*3,1.55,-19),v(31+i*3,1.55,-19)},6+i/4,0.1)
    end
    assert(#r.state.tracks==10 and r.state.done.jam and r.state.score==1)
end)

local function board()
    local r=Round.new(0)
    local a,b=Q.cartPoint(r.state),Q.cartPoint(r.state,-3.5)
    assert(not r:act(1,a,"use",0.5))
    r:step({a,b},1,0.1)
    assert(r:act(1,a,"use",2)=="ride")
    assert(not r:act(2,Q.spawn,"use",2))
    assert(r:act(2,b,"use",3)=="push")
    return r
end

test("trolley requires a passenger and continuous pushing through all three stands",function()
    local r=board()
    local c=r.state.cart
    local x=c.x
    for i=1,4 do r:step({Q.cartPoint(r.state),Q.cartPoint(r.state,-3.5)},4+i*0.1,0.1) end
    assert(c.x==x and c.hits==0)
    for i=1,50 do
        r:step({Q.cartPoint(r.state),v(x-3.5+i,1.5,Q.cartZ)},5+i*0.1,0.1)
    end
    assert(c.hits==3 and r.state.done.trolley and r.state.score==1)
    assert(not c.rider and not c.pusher and not Q.cartAction(r.state,1,Q.cartPoint(r.state)))
end)

test("trolley stops on release, runaway input, disconnection or a missing rider",function()
    local r=board()
    local c=r.state.cart
    r:step({Q.cartPoint(r.state),v(55,1.5,Q.cartZ)},4,0.1)
    assert(not c.pusher and c.rider==1 and c.hits==0)
    assert(r:act(3,Q.cartPoint(r.state,-3.5),"use",5)=="push")
    assert(r:act(3,Q.cartPoint(r.state,-3.5),"use",6)=="release")
    assert(r:act(1,Q.cartPoint(r.state),"use",7)=="hopoff")
    r=board()
    r:leave(2)
    r:step({Q.cartPoint(r.state)},4,0.1)
    assert(not r.state.cart.rider and not r.state.cart.pusher and not r.state.coop)
    r=board()
    r:step({[2]=Q.cartPoint(r.state,-3)},4,0.1,2)
    assert(not r.state.cart.rider and not r.state.cart.pusher)
end)

test("co-op count stays consistent after the getaway, a departure and a new join",function()
    local r=Round.new(0)
    local s=r.state
    assert(#Q.titles==#Q.jobs+1 and Q.total(s)==14)
    r:step({Q.spawn,Q.spawn},1,0.1)
    assert(Q.total(s)==16)
    for _,job in ipairs(Q.jobs) do
        if job.id~="crown" and job.id~="trolley" then r:finish(job.id,2) end
    end
    assert(not Q.ready(s))
    r:step({Q.spawn},3,0.1)
    assert(Q.total(s)==15 and Q.ready(s))
    r:step({Q.spawn,Q.spawn},4,0.1)
    assert(not Q.ready(s))
    r:finish("trolley",5)
    assert(Q.ready(s))
end)

local Thoughts=require("src.client.Thoughts")
local keys={use="X",jump="A",quack="B",dash="RB"}
test("a private thought appears after lingering, fades on movement and respects cooldown",function()
    local r=Round.new(0)
    local h=Thoughts.new()
    local function at(t,p) return h:tick(r.state,1,p or Q.spawn,1,t,keys) end
    for i=0,23 do assert(not at(i)) end
    assert(at(24):find("key"))
    assert(not at(25,v(8,1.5,22)))
    for i=26,65 do assert(not at(i)) end
    assert(at(66):find("pecks"))
    r:finish("cats",67)
    assert(not at(67))
end)

test("wandering, retry grace, progress, input-specific hints and independent players",function()
    local r=Round.new(0)
    local a,b=Thoughts.new(),Thoughts.new()
    local barn=Q.stations.rescue.pos
    assert(not a:tick(r.state,1,barn,1,0,keys))
    assert(not b:tick(r.state,2,Q.spawn,1,0,keys))
    for i=1,3 do a:attempt("use",i*0.5) end
    assert(not a:tick(r.state,1,barn,1,2,keys))
    assert(a:tick(r.state,1,barn,1,3,keys):find("X"))
    for i=1,64 do assert(not b:tick(r.state,2,v(i%2*16,1.5,20),1,i,keys)) end
    assert(b:tick(r.state,2,Q.spawn,1,65,keys))
    local h=Thoughts.new()
    h:tick(r.state,1,barn,1,0,keys)
    for i=1,3 do h:attempt("use",i*0.5) end
    r.state.pecks=1
    assert(not h:tick(r.state,1,barn,1,3,keys))
    r.state.finished=4
    for i=4,85 do assert(not h:tick(r.state,1,barn,1,i,keys)) end
end)

print(n.." scenarios passed")
