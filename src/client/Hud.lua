local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage").DuckShared
local Q, color = require(Shared.Village), require(Shared.Shapes).color
local G = require(Shared:WaitForChild("Getaway"))
local Controls = require(script.Parent:WaitForChild("Controls"))
local Guide = require(script.Parent:WaitForChild("Guide"))
local Thoughts = require(script.Parent:WaitForChild("Thoughts"))
local Hud = {}
Hud.__index = Hud
local paper, ink, green, gold, faint = "FFF6DE","263F48","367A6B","FFCC67","E9E7D2"
local px = UDim2.fromOffset

local function box(parent, class, pos, size, bg, radius)
    local ui = Instance.new(class)
    ui.BorderSizePixel = 0
    ui.Selectable = false
    ui.Position, ui.Size = pos, size
    if bg then
        ui.BackgroundColor3 = color(bg)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0,radius or 12)
        corner.Parent = ui
    else ui.BackgroundTransparency = 1 end
    ui.Parent = parent
    return ui
end

local function text(parent, str, pos, size, fontSize, fg, bg, button)
    local ui = box(parent,button and "TextButton" or "TextLabel",pos,size,bg,9)
    ui.Font = Enum.Font.GothamBold
    ui.TextSize, ui.Text, ui.TextColor3 = fontSize,str,color(fg)
    return ui
end

local function scaled(parent, w, h, anchor, position)
    local f = box(parent,"Frame",position,px(w,h))
    f.AnchorPoint = anchor
    local scale = Instance.new("UIScale")
    scale.Parent = f
    return f,scale
end

local keys = {
    {"use","Use","E","X",Enum.KeyCode.E,Enum.KeyCode.ButtonX},
    {"quack","Quack","Q","B",Enum.KeyCode.Q,Enum.KeyCode.ButtonB},
    {"dash","Dash","F","RB",Enum.KeyCode.F,Enum.KeyCode.ButtonR1},
    {"poo","Poo","P","Y",Enum.KeyCode.P,Enum.KeyCode.ButtonY},
}

local function thoughtCloud(playerGui)
    local bubble=Instance.new("BillboardGui")
    bubble.Name="DuckThought"
    bubble.ResetOnSpawn=false
    bubble.Size=px(252,108)
    bubble.AlwaysOnTop=true
    bubble.StudsOffsetWorldSpace=Vector3.new(0,5.65,0)
    bubble.Enabled=false
    bubble.Parent=playerGui
    local function puff(x,y,d)
        box(bubble,"Frame",px(x,y),px(d,d),paper,d)
    end
    puff(4,15,60)
    puff(45,5,67)
    puff(106,0,69)
    puff(162,7,64)
    puff(190,17,58)
    box(bubble,"Frame",px(12,16),px(228,64),paper,28)
    puff(81,82,14)
    puff(102,97,8)
    local words=text(bubble,"",px(15,12),px(222,64),14,ink)
    words.TextWrapped=true
    return bubble,words
end

local shortcuts={
    keyboard={use="E",quack="Q",jump="Space",dash="F"},
    pad={use="X",quack="B",jump="A",dash="RB"},
    touch={use="Tap Use",quack="Tap Quack",jump="Jump",dash="Dash"},
}

local pageRows=8
function Hud:page(number)
    local total=math.ceil(#Q.jobs/pageRows)
    self.pageNumber=(number-1)%total+1
    self.pageButton.Text="Page "..self.pageNumber.."/"..total.."   ›"
    for i,row in ipairs(self.rows) do
        row.Visible=math.ceil(i/pageRows)==self.pageNumber
    end
end

function Hud.new(transmit)
    local self = setmetatable({index=1,expires=0,rows={},buttons={},ready={}},Hud)
    self.thoughts=Thoughts.new()
    local function send(verb)
        if self.state and self.state.cart.rider==Players.LocalPlayer.UserId and verb~="use" then return end
        self.thoughts:attempt(verb,workspace:GetServerTimeNow())
        transmit(verb)
    end
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "TitledDuckGame",false,5
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    self.gui = gui
    self.bubble,self.words=thoughtCloud(gui.Parent)
    local panelHeight = 150 + pageRows*38
    local panel, pScale = scaled(gui,302,panelHeight,Vector2.new(0,0),px(13,10))
    local header = text(panel,"",px(0,0),px(302,68),17,paper,ink,true)
    local brand = text(header,"Titled Duck Game",px(14,6),px(206,28),23,paper)
    brand.Font,brand.TextXAlignment = Enum.Font.FredokaOne,Enum.TextXAlignment.Left
    self.title = text(header,"Unlicensed Duck",px(15,34),px(210,24),15,gold)
    self.title.TextXAlignment = Enum.TextXAlignment.Left
    self.score = text(header,"",px(222,12),px(68,44),19,ink,gold)
    local sheet = box(panel,"Frame",px(0,74),px(302,panelHeight-75),paper)
    self.sheet = sheet
    local caption = text(sheet,"FLOCK CHECKLIST",px(14,7),px(165,24),13,green)
    caption.TextXAlignment = Enum.TextXAlignment.Left
    self.toggleHint = text(sheet,"T   hide",px(190,7),px(98,24),13,ink,nil,true)
    local function toggle()
        sheet.Visible = not sheet.Visible
        if self.guide then self.guide.Visible = not (gui.AbsoluteSize.X<590 and sheet.Visible) end
    end
    header.Activated:Connect(toggle)
    self.toggleHint.Activated:Connect(toggle)
    for i, job in ipairs(Q.jobs) do
        local row = text(sheet,"",px(7,35+((i-1)%pageRows)*38),px(288,35),14,ink,faint,true)
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.Activated:Connect(function()
            if self.state and not self.state.done[job.id] then
                self.index = i
                self:refresh()
                self.expires = 0
                if self.compact then sheet.Visible = false self.guide.Visible = true end
            end
        end)
        self.rows[i] = row
    end
    self.pageButton=text(sheet,"",px(7,35+pageRows*38),px(288,29),14,paper,green,true)
    self.pageButton.Activated:Connect(function() self:page(self.pageNumber+1) end)
    self:page(1)
    local guide,gScale = scaled(gui,455,76,Vector2.new(0.5,0),UDim2.new(0.5,0,0,10))
    self.guide = guide
    local card = box(guide,"TextButton",px(0,0),px(455,76),ink)
    card.Text = ""
    self.mission = text(card,"Buttercup Brook",px(10,4),px(435,25),17,gold)
    self.hint = text(card,"Follow the yellow arrow.",px(14,29),px(427,43),15,paper)
    self.hint.TextWrapped = true
    local function cycle(direction)
        if not self.state then return end
        self.index = Guide.next(self.state,self.index,direction)
        self:refresh()
        self.expires = 0
    end
    card.Activated:Connect(function() cycle(1) end)
    local bar,bScale = scaled(gui,504,64,Vector2.new(0.5,1),UDim2.new(0.5,0,1,-14))
    for i,k in ipairs(keys) do
        local btn = text(bar,k[2],px(126*(i-1),0),px(119,57),17,ink,i==1 and gold or paper,true)
        btn.Activated:Connect(function() if not self.controls.role or i==1 then send(k[1]) end end)
        self.buttons[i] = btn
    end

    self.controls = Controls.new(self.buttons,transmit)
    local function layout()
        local size = gui.AbsoluteSize
        local compact = size.X<940 or size.Y<535 or Input.TouchEnabled
        if self.compact~=compact then sheet.Visible = not compact end
        self.compact = compact
        guide.Visible = not (size.X<590 and sheet.Visible)
        local ps = math.clamp(math.min(size.X/925,(size.Y-20)/panelHeight),0.48,1)
        pScale.Scale = ps
        if compact and size.X<590 then
            gScale.Scale = math.clamp((size.X-24)/455,0.54,0.9)
            guide.Position = UDim2.new(0.5,0,0,18+68*ps)
        else
            gScale.Scale = math.clamp((size.X-302*ps-50)/455,0.62,1)
            guide.Position = UDim2.new(0.5,151*ps,0,10)
        end
        if Input.TouchEnabled then
            bar.Size, bar.AnchorPoint = px(212,127), Vector2.new(1,1)
            bar.Position = UDim2.new(1,-12,1,-105)
            bScale.Scale = math.clamp(size.Y/560,0.7,1)
            for i,btn in ipairs(self.buttons) do
                btn.Size = px(101,58)
                btn.Position = px((i-1)%2*107,math.floor((i-1)/2)*64)
            end
        else
            bScale.Scale = math.min(1,(size.X-18)/504)
        end
        self.toggleHint.Text = Input.TouchEnabled and "Hide" or "T   hide"
    end
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    Input.InputBegan:Connect(function(input,handled)
        if handled then return end
        local key = input.KeyCode
        if key==Enum.KeyCode.T or key==Enum.KeyCode.DPadUp then toggle() end
        if key==Enum.KeyCode.DPadDown then sheet.Visible=true self:page(self.pageNumber+1) guide.Visible=gui.AbsoluteSize.X>=590 end
        if key==Enum.KeyCode.DPadLeft then cycle(-1) end
        if key==Enum.KeyCode.DPadRight then cycle(1) end
        if key==Enum.KeyCode.R or key==Enum.KeyCode.ButtonL1 then cycle(1) end
        for _,k in ipairs(keys) do
            if (key==k[5] or key==k[6]) and (not self.controls.role or k[1]=="use") then send(k[1]) end
        end
    end)
    return self
end

function Hud:notice(msg, seconds)
    self.message = msg
    self.expires = workspace:GetServerTimeNow()+(seconds or 2.4)
end

function Hud:refresh()
    local state = self.state
    if self.lastSelection~=self.index then
        self:page(math.ceil(self.index/pageRows))
        self.lastSelection=self.index
    end
    self.title.Text = Q.titles[state.finished and #Q.titles or state.score+1]
    self.score.Text = state.score.." / "..Q.total(state)
    for i,job in ipairs(Q.jobs) do
        local done, chosen = state.done[job.id],i==self.index
        self.rows[i].Text = "   "..(done and "✓  " or (chosen and "›   " or "    "))..job.label..Guide.count(state,job.id)
        if job.coop and not done and not state.coop then
            self.rows[i].Text="    "..job.label.."   ·   2 ducks"
        end
        self.rows[i].TextColor3 = color(done and green or ink)
        self.rows[i].BackgroundColor3 = color(done and "D8E8C8" or (chosen and gold or faint))
    end
end

function Hud:update(state)
    local old = self.state
    if not old or old.started~=state.started then
        self.index, self.ready = 1, {}
        self:notice(Input.GamepadEnabled and "D-pad left/right picks a prank. D-pad up toggles the checklist." or
            "Welcome to Buttercup Brook! Pick a prank or follow the yellow arrow.",4)
    elseif state.score>old.score then
        self:notice("New title earned!  "..Q.titles[state.finished and #Q.titles or state.score+1])
    end
    if old and state.missed and old.missed~=state.missed then self:notice("Missed the gate! Back to the last checkpoint.") end
    if old and not old.open and state.open then self:notice("The cottage is open! Steal the keys from the table.") end
    if old and not old.keys and state.keys then self:notice("Keys stolen! Both ducks can board the mint car.") end
    self.controls:setRole(G.role(state,Players.LocalPlayer.UserId))
    self.buttons[4].Visible = not self.controls.role
    self.state = state
    local uid=Players.LocalPlayer.UserId
    local held=Q.holding(state,uid)
    local focus
    if held and (not old or Q.holding(old,uid)~=held) then
        focus=({phone="pear",hours="closing",closed="closing"})[held]
    end
    if state.cart.rider==uid or state.cart.pusher==uid then focus="trolley" end
    if state.jamAt and old and not old.jamAt and state.jamBy==uid then focus="jam" end
    if focus then
        for i,job in ipairs(Q.jobs) do if job.id==focus then self.index=i break end end
    end
    if state.done[Q.jobs[self.index].id] or Q.ready(state)
        or (self.index==#Q.jobs and old and not old.coop and state.coop) then
        self.index = Guide.next(state,self.index)
    end
    self:refresh()
end

function Hud:tick(now, pos,root)
    local state = self.state
    local held = Q.holding(state,Players.LocalPlayer.UserId)
    local point,hint = Guide.route(state,self.index,pos,held,now)
    local uid=Players.LocalPlayer.UserId
    local verb = Guide.verb(state,pos,held,uid)
    local pad = Input:GetLastInputType()==Enum.UserInputType.Gamepad1
    local buttons=pad and shortcuts.pad or (Input.TouchEnabled and shortcuts.touch or shortcuts.keyboard)
    local msg=self.thoughts:tick(state,uid,pos,self.index,now,buttons)
    self.bubble.Adornee=root
    self.bubble.Enabled=msg~=nil and not Input:GetFocusedTextBox() and not (self.compact and self.sheet.Visible)
    self.words.Text=msg or ""
    self.toggleHint.Text = pad and "D-pad ↑" or (Input.TouchEnabled and "Hide" or "T   hide")
    for i,k in ipairs(keys) do
        local left = (self.ready[k[1]] or 0)-now
        local name = i==1 and verb or k[2]
        local prefix = pad and k[4].."  " or (Input.TouchEnabled and "" or k[3].."  ")
        self.buttons[i].Visible = i==1 or state.cart.rider~=uid
        self.buttons[i].Text = left>0 and string.format("%.1fs",left) or prefix..name
        self.buttons[i].BackgroundColor3 = color(left>0 and "AAC2BC" or (i==1 and gold or paper))
    end
    local role = self.controls.role
    if role then
        self.controls:labels(self.buttons,pad)
        local driver = role=="steer"
        self.mission.Text = (driver and "You steer" or "You work the pedals").."   /   Gate "..state.gate.." of 3"
        if not state.steer or not state.pedals then
            self.hint.Text = "Waiting for a second duck to board. Use Exit to hop out."
        elseif now<self.expires and state.missed and now-state.missed<2.4 then
            self.hint.Text = self.message
        else
            self.hint.Text = driver and (pad and "Steer with the left stick. Line up with the striped gates." or
                "Hold Left or Right to line up with the striped gates.") or
                "Hold Gas to go. Brake before turns. Keep braking to reverse."
        end
        return nil
    end
    if state.cart.rider==uid or state.cart.pusher==uid then
        self.mission.Text="Runaway trolley   /   "..state.cart.hits.." of "..#Q.displays
        self.hint.Text=state.cart.pusher==uid and "Walk right down the lane or dash. Use Let go to stop pushing." or
            (state.cart.pusher and "Hold on! Use Exit to jump out." or "A friend can push from the red handle on the left.")
        return nil
    end
    local title = Q.jobs[self.index].label
    if pad and not held then title=title.."    ‹ D-pad ›" end
    if state.finished then
        title = "Long live the flock!"
        hint = "New round in "..math.max(0,math.ceil(state.restart-now)).." seconds"
    else
        if held and held~="phone" then title = title.."   /   "..Q.items[held].label end
        if now < self.expires then hint = self.message end
    end
    self.mission.Text, self.hint.Text = title,hint
    return point
end

return Hud
