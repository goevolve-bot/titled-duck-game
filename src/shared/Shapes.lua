-- Simple building blocks shared by the scenery and animated characters.
local Shapes = {}
local V, CF = Vector3.new, CFrame.new
local colorCache = {}

function Shapes.color(hex)
    if not colorCache[hex] then
        colorCache[hex] = Color3.fromHex(hex)
    end
    return colorCache[hex]
end

function Shapes.model(parent, name)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = parent
    return m
end

-- Positions are either world Vector3s or full CFrames. Only deliberate barriers collide.
function Shapes.part(parent, name, size, pos, hex, shape, solid, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Anchored = true
    p.CanCollide = solid == true
    p.CanTouch = false
    p.CanQuery = p.CanCollide
    p.Material = material or Enum.Material.SmoothPlastic
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Shape = shape or Enum.PartType.Block
    p.Color = Shapes.color(hex)
    p.Size = size
    p.CFrame = typeof(pos) == "CFrame" and pos or CF(pos)
    p.Parent = parent
    return p
end

function Shapes.ball(parent, name, size, pos, hex, solid)
    return Shapes.part(parent, name, size, pos, hex, Enum.PartType.Ball, solid)
end

-- A vertical cylinder. Roblox's cylinder axis is local X.
function Shapes.disc(parent, name, diameter, height, pos, hex, solid)
    local frame = typeof(pos) == "CFrame" and pos or CF(pos)
    return Shapes.part(parent, name, V(height, diameter, diameter),
        frame * CFrame.Angles(0, 0, math.pi / 2), hex, Enum.PartType.Cylinder, solid)
end

function Shapes.beam(parent, name, a, b, width, hex)
    return Shapes.part(parent, name, V(width, width, (b - a).Magnitude),
        CFrame.lookAt((a + b) / 2, b), hex)
end

-- Text is built into the place. No images, fonts or meshes to import.
function Shapes.sign(parent, label, size, frame, background, ink)
    local board = Shapes.part(parent, label, size, frame, background)
    local gui = Instance.new("SurfaceGui")
    gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud = 40
    gui.LightInfluence = 0
    gui.Face = Enum.NormalId.Back
    gui.Parent = board
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(0.9, 0.8)
    text.Position = UDim2.fromScale(0.05, 0.1)
    text.BackgroundTransparency = 1
    text.Font = Enum.Font.FredokaOne
    text.Text = label
    text.TextScaled = true
    text.TextColor3 = Shapes.color(ink)
    text.Parent = gui
    return board
end

-- Original pear mark used on packaging, the storefront and the launch phone.
function Shapes.pear(parent, frame, size, color)
    Shapes.ball(parent,"Pear",V(0.92,0.88,0.24)*size,frame*CF(0,-0.17*size,0),color)
    Shapes.ball(parent,"Pear",V(0.61,0.87,0.23)*size,frame*CF(0,0.12*size,0),color)
    Shapes.ball(parent,"Leaf",V(0.49,0.24,0.14)*size,
        frame*CF(0.21*size,0.66*size,0)*CFrame.Angles(0,0,0.44),color)
end

return Shapes
