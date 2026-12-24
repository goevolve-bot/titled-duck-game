-- Hold inputs are refreshed over the network and time out server-side after packet loss.
local Input = game:GetService("UserInputService")
local Controls = {}
Controls.__index = Controls
local steering = {"Left","Right","A","D","left","right"}
local pedals = {"Gas","Brake","W","S","gas","brake"}

function Controls.new(buttons,send)
    local self = setmetatable({held={},nextSend=0,send=send}, Controls)
    for i=2,3 do
        buttons[i].InputBegan:Connect(function(input)
            if self.role and (input.UserInputType==Enum.UserInputType.Touch
                or input.UserInputType==Enum.UserInputType.MouseButton1) then
                self.held[i] = input
            end
        end)
    end
    Input.InputEnded:Connect(function(input)
        for i=2,3 do
            if self.held[i]==input or input.UserInputType==Enum.UserInputType.MouseButton1 then
                self.held[i] = nil
            end
        end
    end)
    Input.WindowFocusReleased:Connect(function() self.held = {} end)
    return self
end

function Controls:setRole(role)
    if self.role==role then return end
    self.role, self.held, self.last, self.nextSend = role,{},nil,0
    self.map = role=="steer" and steering or pedals
end

function Controls:labels(buttons, pad)
    local function prefix(key,gamepad)
        if pad then return gamepad.."  " end
        return Input.TouchEnabled and "" or key.."  "
    end
    buttons[1].Text = prefix("E","X").."Exit"
    buttons[2].Text = prefix(self.map[3],self.role=="steer" and "LS" or "RT")..self.map[1]
    buttons[3].Text = prefix(self.map[4],self.role=="steer" and "LS" or "LT")..self.map[2]
    buttons[4].Visible = false
end

-- Thumbstick movement on foot stays with Roblox. While seated, filter stick
-- drift and read triggers independently so braking wins if both are held.
function Controls.padVerb(role,inputs)
    local gas = false
    for _,input in ipairs(inputs) do
        local key,p=input.KeyCode,input.Position
        if role=="steer" and key==Enum.KeyCode.Thumbstick1 then
            if p.X < -0.25 then return "left" end
            if p.X > 0.25 then return "right" end
        elseif role=="pedals" and p.Z>0.12 then
            if key==Enum.KeyCode.ButtonL2 then return "brake" end
            if key==Enum.KeyCode.ButtonR2 then gas=true end
        end
    end
    return gas and "gas" or "idle"
end

function Controls:tick(now)
    if not self.role then return end
    local function pressed(index,key,button)
        return self.held[index] or Input:IsKeyDown(Enum.KeyCode[key])
            or (Input.GamepadEnabled and Input:IsGamepadButtonDown(Enum.UserInputType.Gamepad1,button))
    end
    local verb = "idle"
    if not Input:GetFocusedTextBox() then
        if pressed(3,self.map[4],Enum.KeyCode.ButtonR1) then verb=self.map[6]
        elseif pressed(2,self.map[3],Enum.KeyCode.ButtonB) then verb=self.map[5]
        elseif Input.GamepadEnabled then
            verb=Controls.padVerb(self.role,Input:GetGamepadState(Enum.UserInputType.Gamepad1))
        end
    end
    if self.last~=verb or now>=self.nextSend then
        self.send(verb)
        self.nextSend, self.last = now+0.12,verb
    end
end

return Controls
