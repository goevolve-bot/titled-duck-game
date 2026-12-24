local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
local channel = storage:WaitForChild("DuckChannel")
local shared = storage:WaitForChild("DuckShared")
local Q = require(shared:WaitForChild("Village"))
local player = Players.LocalPlayer
local Scene = require(script.Parent:WaitForChild("Scene"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local scene = Scene.new()
local hud = Hud.new(function(verb) channel:FireServer(verb) end)
local cooldown = {dash=Q.restTime, quack=0.85, poo=Q.pooCooldown}
local V = Vector3.new

channel.OnClientEvent:Connect(function(kind, a, b, c)
    if kind=="state" then
        scene:update(a)
        hud:update(a)
    elseif kind=="car" and scene.state then
        scene.state.car, scene.state.angle, scene.state.pedal = a,b,c
    elseif kind=="trolley" and scene.state then
        scene.state.cart.x=a
    elseif kind=="seller" then
        scene.market.goal, scene.market.target, scene.market.distracted = a,b,c
    elseif kind=="keeper" then
        scene.goal, scene.target, scene.distracted = a, b, c
    elseif kind=="effect" then
        scene:effect(a,b,c)
        if a==player.UserId and cooldown[b] then hud.ready[b] = c+cooldown[b] end
    elseif kind=="notice" then
        hud:notice(a)
    end
end)
channel:FireServer("sync")

Players.PlayerRemoving:Connect(function(other) scene:player(other,nil) end)
local focus, waypoint
local obscured, refreshAt = {}, 0
local function follow(camera,pos,root,dt,now)
    local riding = hud.controls.role
    local target = riding and scene.car.pos+V(-7,1,0) or V(pos.X,1.25,pos.Z-2)
    if not focus or (focus-target).Magnitude>25 then focus=target end
    focus = focus:Lerp(target,1-math.exp(-11*dt))
    camera.CameraType = Enum.CameraType.Scriptable
    camera.FieldOfView = camera.ViewportSize.X < camera.ViewportSize.Y and 62 or 48
    camera.CFrame = CFrame.lookAt(focus+(riding and V(29,32,0) or V(0,28,27)),focus)
    camera.Focus = CFrame.new(focus)
    if now >= refreshAt then
        refreshAt = now+0.08
        for _,p in ipairs(obscured) do p.LocalTransparencyModifier = 0 end
        obscured = camera:GetPartsObscuringTarget({pos,pos+V(0,1,0)},{scene.root,player.Character})
        for _,p in ipairs(obscured) do p.LocalTransparencyModifier = 0.78 end
        waypoint = hud:tick(now,pos,root)
    end
end

RunService:BindToRenderStep("ButtercupCamera",Enum.RenderPriority.Camera.Value+1,function(dt)
    if not scene.state then return end
    local now = workspace:GetServerTimeNow()
    hud.controls:tick(now)
    scene.car:draw(scene.state,now,dt)
    local pos,localRoot
    for _,other in ipairs(Players:GetPlayers()) do
        local character = other.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        scene:player(other,root,now,dt)
        if other==player and root then pos,localRoot = root.Position,root end
    end
    if pos and workspace.CurrentCamera then follow(workspace.CurrentCamera,pos,localRoot,dt,now) else hud.bubble.Enabled=false end
    scene:draw(now,dt,pos,waypoint)
end)
