-- A small invisible R6 chassis keeps Roblox's native keyboard, touch and pad movement.
-- Each client draws the plumage at the chassis feet, independent of avatar bundles.
local PhysicsService = game:GetService("PhysicsService")
local V, CF = Vector3.new, CFrame.new

return function()
    local starter = game:GetService("StarterPlayer")
    starter.LoadCharacterAppearance = false
    PhysicsService:RegisterCollisionGroup("Flock")
    PhysicsService:CollisionGroupSetCollidable("Flock","Flock",false)
    local rig = Instance.new("Model")
    rig.Name = "StarterCharacter"
    rig:SetAttribute("DuckRig",true)

    local function bone(name, size, offset, parent, joint)
        local p = Instance.new("Part")
        p.Name, p.Size, p.CFrame = name, size, CF(offset)
        p.Transparency = 1
        p.CastShadow = false
        p.CanCollide = name == "Torso" or name == "Head"
        p.CollisionGroup = "Flock"
        p.Parent = rig
        if parent then
            local motor = Instance.new("Motor6D")
            motor.Name, motor.Part0, motor.Part1 = joint, parent, p
            motor.C0 = parent.CFrame:ToObjectSpace(p.CFrame)
            motor.Parent = parent
        end
        return p
    end

    local root = bone("HumanoidRootPart",V(1.65,1.5,1.55),V(0,0,0))
    root.RootPriority = 127
    rig.PrimaryPart = root
    local torso = bone("Torso",V(1.65,1.5,1.55),V(0,0,0),root,"RootJoint")
    bone("Head",V(1.1,0.7,1.1),V(0,1.1,0),torso,"Neck")
    for _, side in ipairs({"Left","Right"}) do
        local s = side == "Left" and -1 or 1
        bone(side.." Leg",V(0.6,0.75,0.7),V(s*0.4,-1.125,0),torso,side.." Hip")
        bone(side.." Arm",V(0.4,1,0.65),V(s,0,0),torso,side.." Shoulder")
    end
    local humanoid = Instance.new("Humanoid")
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    humanoid.HipHeight = 0
    humanoid.UseJumpPower = true
    humanoid.JumpPower = 28
    humanoid.Parent = rig
    rig.Parent = starter
end
