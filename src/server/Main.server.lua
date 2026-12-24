local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
Players.CharacterAutoLoads = false

local Q = require(storage.DuckShared.Village)
local G = require(storage.DuckShared.Getaway)
local Round = require(script.Parent.Round)
require(script.Parent.Rig)()
local door = require(script.Parent.World).build()

local channel = Instance.new("RemoteEvent")
channel.Name = "DuckChannel"
local function clock() return workspace:GetServerTimeNow() end
local round = Round.new(clock())
local lastInput, lastSync, connected, seated = {}, {}, {}, {}

local function spawn(player, character)
    round:leave(player.UserId)
    if not character:GetAttribute("DuckRig") then
        task.defer(function()
            if player.Parent and player.Character==character then player:LoadCharacterAsync() end
        end)
        return
    end
    local h = character:WaitForChild("Humanoid",10)
    local root = character:WaitForChild("HumanoidRootPart",10)
    if not h or not root or player.Character ~= character then return end
    h.WalkSpeed = Q.walk
    character:PivotTo(CFrame.new(Q.spawn + Vector3.new(player.UserId%5-2,2,0)))
    h.Died:Connect(function()
        if player.Character == character then round:leave(player.UserId) end
    end)
end

local function join(player)
    if connected[player] then return end
    connected[player] = true
    player.CharacterAdded:Connect(function(character) spawn(player,character) end)
    player.CharacterRemoving:Connect(function() seated[player]=nil round:leave(player.UserId) end)
    if player.Character then task.spawn(spawn,player,player.Character) end
end

Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(player)
    round:leave(player.UserId)
    connected[player], lastInput[player], lastSync[player], seated[player] = nil, nil, nil, nil
end)
for _, player in ipairs(Players:GetPlayers()) do join(player) end

local function locate(player)
    local c = player.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if not h or h.Health <= 0 or not root then return end
    local p = root.Position
    if not (math.abs(p.X) < 63 and p.Z > -47 and p.Z < 72 and p.Y > -2 and p.Y < 12) then
        c:PivotTo(CFrame.new(Q.spawn + Vector3.new(0,2,0)))
        root.AssemblyLinearVelocity = Vector3.zero
        return
    end
    return p, h
end

-- No client-provided coordinates, points, item IDs or recipient IDs are used.
channel.OnServerEvent:Connect(function(player, verb)
    local now = clock()
    if verb == "sync" then
        if now - (lastSync[player] or 0) < 1 then return end
        lastSync[player] = now
        channel:FireClient(player, "state", round.state)
        return
    end
    local role = G.role(round.state,player.UserId)
    if role and verb~="use" then
        if type(verb)=="string" then round.drive:input(player.UserId,verb,now) end
        return
    end
    if verb ~= "dash" and verb ~= "quack" and verb ~= "use" and verb ~= "poo" then return end
    if now - (lastInput[player] or 0) < 0.07 then return end
    lastInput[player] = now
    local pos, h = locate(player)
    if not pos then return end
    local event, msg = round:act(player.UserId, pos, verb, now)
    if event == "dash" then h.WalkSpeed = Q.dash end
    if event then channel:FireAllClients("effect",player.UserId,event,now) end
    if msg then channel:FireClient(player,"notice",msg) end
end)
channel.Parent = storage
Players.CharacterAutoLoads = true
-- Studio can put a player in Players before startup finishes.
for _, player in ipairs(Players:GetPlayers()) do
    task.delay(1,function()
        if player.Parent and not player.Character then player:LoadCharacterAsync() end
    end)
end

local elapsed, packetTime = 0, 0
RunService.Heartbeat:Connect(function(dt)
    elapsed = elapsed + dt
    if elapsed < 0.05 then return end
    local now = clock()
    local positions, byId = {}, {}
    local restarting = round.state.restart and now >= round.state.restart
    if restarting then
        round = Round.new(now)
    end
    for _, player in ipairs(Players:GetPlayers()) do
        local p, h = locate(player)
        if p and restarting and p.X>21 and p.X<41 and p.Z>25 and p.Z<39 then
            player.Character:PivotTo(CFrame.new(Q.spawn+Vector3.new(0,2,0)))
            p=Q.spawn
        end
        if p then
            local uid = player.UserId
            positions[uid], byId[uid] = p, player
            local timers = round.timers[uid]
            local speed = timers and now < timers.fastUntil and Q.dash or Q.walk
            if h.WalkSpeed ~= speed then h.WalkSpeed = speed end
        end
    end
    local caught, shopper = round:step(positions,now,math.min(elapsed,0.2),#Players:GetPlayers())
    elapsed = 0
    if shopper then channel:FireClient(byId[shopper],"notice","The seller took it back! Try a dash or a decoy.") end
    if caught then channel:FireClient(byId[caught],"notice","Caught! Your loot went back to the stall.") end
    local state = round.state
    local frame = G.frame(state.car,state.angle)
    for uid, player in pairs(byId) do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local role = G.role(state,uid)
        if state.cart.rider==uid and root then
            seated[player]="trolley"
            root.Anchored=true
            root.CFrame=CFrame.new(Q.cartPoint(state)+Vector3.new(0,2.6,0))*CFrame.Angles(0,-math.pi/2,0)
        elseif role and root then
            seated[player] = role
            root.Anchored = true
            root.CFrame = frame*G.seat(role)*CFrame.new(0,1.5,0)
        elseif seated[player] and root then
            local side = seated[player]=="steer" and -1 or 1
            if seated[player]=="trolley" then
                root.CFrame=CFrame.new(Q.cartPoint(state)+Vector3.new(0,2.1,3.1))
            else
                root.CFrame = frame*CFrame.new(4.7*side,2.1,0)
            end
            seated[player] = nil
            root.AssemblyLinearVelocity = Vector3.zero
            root.Anchored = false
        end
    end
    if round.dirty then
        door.CanCollide = not state.open
        door.Transparency = state.open and 1 or 0
        round.dirty = false
        channel:FireAllClients("state",round.state)
    end
    if now >= packetTime then
        packetTime = now + 0.1
        local k = round.keeper
        channel:FireAllClients("keeper",k.pos,k.target,k.distractedUntil)
        local seller = round.seller
        channel:FireAllClients("seller",seller.pos,seller.target,seller.distractedUntil)
        if state.cart.pusher then channel:FireAllClients("trolley",state.cart.x) end
        if state.steer and state.pedals then
            channel:FireAllClients("car",state.car,state.angle,round.drive.pedals)
        end
    end
end)
