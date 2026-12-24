-- Run during Play in the Studio server Command Bar, or via server execute_luau.
-- Set true for a second pass after both ducks have opened the cottage.
local expectOpen = false
local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsServer(), "Use the Studio server during Play")
local world = assert(workspace:FindFirstChild("Buttercup Brook"), "Wait for the village to load")
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {world}
params.RespectCanCollide = true
params.CollisionGroup = "Flock"

local V = Vector3.new
local results, failures = {}, {}
local function check(label, ok, hit)
    local actual = hit and string.format("%s at %.2f, %.2f, %.2f", hit.Instance.Name,
        hit.Position.X, hit.Position.Y, hit.Position.Z) or "clear"
    local message = (ok and "PASS " or "FAIL ") .. label .. " | " .. actual
    results[#results+1] = message
    if not ok then failures[#failures+1] = message end
    print(message)
end

local function floorAt(x, z, name, height)
    local hit = workspace:Raycast(V(x,12,z), V(0,-20,0), params)
    local ok = hit and hit.Instance.Name == name and math.abs(hit.Position.Y-height) < 0.05
    check(string.format("%s at (%g, %g) height %.3f",name,x,z,height),ok,hit)
end

floorAt(0,22,"Embankment",0)
floorAt(-29,0,"Deck",0.195)
floorAt(29,0,"Deck",0.195)
floorAt(0,0,"Canal bed",-0.45)
floorAt(-35,-13,"Brass pan",1.5)

-- Sweep the duck torso through the lane and doorways without moving a player.
local function corridor(label, start, delta, obstacle)
    local hit = workspace:Blockcast(CFrame.new(start), V(1.65,1.5,1.55), delta, params)
    local actual = hit and hit.Instance.Name or nil
    check(label, actual == obstacle, hit)
end
corridor("Trolley lane", V(-27,1.5,-16.5), V(52,0,0))
corridor("Pear Store entrance", V(-20,1.5,-19), V(0,0,-6))
if expectOpen then
    corridor("Unlocked cottage", V(31,1.5,41), V(0,0,-6))
else
    corridor("Locked cottage", V(31,1.5,41), V(0,0,-6), "Front door")
end
assert(#failures == 0, table.concat(failures,"\n"))
return table.concat(results,"\n")
