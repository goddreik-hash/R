--[[
  Gigi Garden v5.0
  By Theprogzmer3
  Game: Garden Horizons by Dawn Digital
  INSERT = toggle GUI
]]

-- ──────────────────────────────────────────────────────────────────────────────
-- SERVICES
-- ──────────────────────────────────────────────────────────────────────────────
local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local Workspace      = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP             = Players.LocalPlayer
local PGui           = LP:WaitForChild("PlayerGui")
local Char           = LP.Character or LP.CharacterAdded:Wait()
local Root           = Char:WaitForChild("HumanoidRootPart")
local Hum            = Char:WaitForChild("Humanoid")

LP.CharacterAdded:Connect(function(c)
    Char = c
    Root = c:WaitForChild("HumanoidRootPart")
    Hum  = c:WaitForChild("Humanoid")
end)

-- ──────────────────────────────────────────────────────────────────────────────
-- CONFIG / STATE
-- ──────────────────────────────────────────────────────────────────────────────
local CFG = {
    AutoHarvest      = false,
    AutoPlant        = false,
    AutoSell         = false,
    AutoBuySeeds     = false,
    AutoBuyGear      = false,
    AutoQuest        = false,
    InfJump          = false,
    SpeedHack        = false,
    SelectedSeed     = "Carrot Seed",
    SelectedGear     = "Watering Can",
    SpeedVal         = 24,
    HarvestRange     = 60,
    SessionEarnings  = 0,
}

local SEEDS = {
    "Carrot Seed","Corn Seed","Dandelion Seed","Beetroot Seed",
    "Mushroom Seed","Tomato Seed","Potato Seed","Pumpkin Seed",
    "Sunflower Seed","Rose Seed","Cactus Seed","Bamboo Seed",
}
local GEARS = {
    "Watering Can","Trowel","Fertilizer","Pest Spray",
    "Harvest Basket","Pruning Shears","Sprinkler","Soil Bag",
}

-- ──────────────────────────────────────────────────────────────────────────────
-- THEME — NEON PURPLE / LILA
-- ──────────────────────────────────────────────────────────────────────────────
local THEME = {
    BG        = Color3.fromRGB(18, 10, 30),
    Surface   = Color3.fromRGB(30, 15, 50),
    Surface2  = Color3.fromRGB(45, 20, 70),
    Accent    = Color3.fromRGB(190, 60, 255),   -- neon lila
    AccentDim = Color3.fromRGB(120, 30, 180),
    AccentOn  = Color3.fromRGB(60, 220, 100),   -- green when ON
    Text      = Color3.fromRGB(240, 220, 255),
    TextDim   = Color3.fromRGB(170, 140, 210),
    Red       = Color3.fromRGB(230, 75, 75),
    Border    = Color3.fromRGB(130, 40, 200),
    TogOff    = Color3.fromRGB(190, 60, 255),   -- lila when off
    TogOn     = Color3.fromRGB(60, 220, 100),   -- green when on
}

local function tween(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or .18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props):Play()
end

local function corner(parent, r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 8);c.Parent=parent end
local function stroke(parent, col, th) local s=Instance.new("UIStroke");s.Color=col or THEME.Border;s.Thickness=th or 1;s.Parent=parent end
local function pad(parent, t,b,l,r) local p=Instance.new("UIPadding");p.PaddingTop=UDim.new(0,t or 0);p.PaddingBottom=UDim.new(0,b or 0);p.PaddingLeft=UDim.new(0,l or 0);p.PaddingRight=UDim.new(0,r or 0);p.Parent=parent end
local function list(parent, dir, space) local l=Instance.new("UIListLayout");l.FillDirection=dir or Enum.FillDirection.Vertical;l.Padding=UDim.new(0,space or 6);l.SortOrder=Enum.SortOrder.LayoutOrder;l.Parent=parent;return l end

local function autoSize(frame, listLayout)
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        frame.Size = UDim2.new(1, 0, 0, listLayout.AbsoluteContentSize.Y)
    end)
end

-- ── Notification ──────────────────────────────────────────────────────────────
local notifStack = {}
local function Notify(title, msg, ntype)
    local col = ({
        success = THEME.AccentOn,
        warning = Color3.fromRGB(245, 185, 60),
        error   = THEME.Red,
        info    = THEME.Accent,
    })[ntype or "info"]

    for _, f in ipairs(notifStack) do
        tween(f, {Position = UDim2.new(1,-300, f.Position.Y.Scale, f.Position.Y.Offset + 72)})
    end

    local sg = Instance.new("ScreenGui")
    sg.Name = "GGNotif"; sg.ResetOnSpawn = false
    sg.DisplayOrder = 200; sg.IgnoreGuiInset = true
    sg.Parent = PGui

    local f = Instance.new("Frame")
    f.Parent = sg
    f.Size = UDim2.new(0,270,0,62)
    f.Position = UDim2.new(1,20,0,16)
    f.BackgroundColor3 = THEME.Surface
    f.BorderSizePixel = 0
    corner(f,10); stroke(f,col,1.5)

    local bar = Instance.new("Frame")
    bar.Parent = f; bar.Size = UDim2.new(0,3,1,-12)
    bar.Position = UDim2.new(0,0,0,6)
    bar.BackgroundColor3 = col; bar.BorderSizePixel = 0
    corner(bar,4)

    local tl = Instance.new("TextLabel")
    tl.Parent=f; tl.Size=UDim2.new(1,-20,0,22)
    tl.Position=UDim2.new(0,12,0,6); tl.BackgroundTransparency=1
    tl.Font=Enum.Font.GothamBold; tl.TextSize=12; tl.TextColor3=THEME.Text
    tl.Text=title; tl.TextXAlignment=Enum.TextXAlignment.Left

    local ml = Instance.new("TextLabel")
    ml.Parent=f; ml.Size=UDim2.new(1,-20,0,20)
    ml.Position=UDim2.new(0,12,0,30); ml.BackgroundTransparency=1
    ml.Font=Enum.Font.Gotham; ml.TextSize=11; ml.TextColor3=THEME.TextDim
    ml.Text=msg; ml.TextXAlignment=Enum.TextXAlignment.Left; ml.TextWrapped=true

    table.insert(notifStack, f)
    tween(f,{Position=UDim2.new(1,-300,0,16)},.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out)

    task.delay(3.8,function()
        tween(f,{Position=UDim2.new(1,20,0,f.Position.Y.Offset)},.25)
        task.wait(.28); sg:Destroy()
        table.remove(notifStack,table.find(notifStack,f) or 1)
    end)
end

-- ──────────────────────────────────────────────────────────────────────────────
-- FLOATING LOGO BUTTON (shown when GUI is closed)
-- ──────────────────────────────────────────────────────────────────────────────
local logoSG = Instance.new("ScreenGui")
logoSG.Name = "GigiGardenLogo"; logoSG.ResetOnSpawn = false
logoSG.DisplayOrder = 99; logoSG.IgnoreGuiInset = true
logoSG.Enabled = false
logoSG.Parent = PGui

local logoBtn = Instance.new("TextButton")
logoBtn.Parent = logoSG
logoBtn.Size = UDim2.new(0,54,0,54)
logoBtn.Position = UDim2.new(0,16,0.5,-27)
logoBtn.BackgroundColor3 = THEME.Accent
logoBtn.Text = "🌸"
logoBtn.Font = Enum.Font.GothamBold
logoBtn.TextSize = 26
logoBtn.TextColor3 = Color3.new(1,1,1)
logoBtn.BorderSizePixel = 0
corner(logoBtn,27)
stroke(logoBtn, Color3.fromRGB(220,100,255), 2)

-- pulse glow on logo
local pulsing = true
task.spawn(function()
    while pulsing do
        tween(logoBtn, {BackgroundColor3 = Color3.fromRGB(220,80,255)}, 0.8, Enum.EasingStyle.Sine)
        task.wait(0.8)
        tween(logoBtn, {BackgroundColor3 = Color3.fromRGB(150,30,210)}, 0.8, Enum.EasingStyle.Sine)
        task.wait(0.8)
    end
end)

-- ──────────────────────────────────────────────────────────────────────────────
-- MAIN GUI BUILDER
-- ──────────────────────────────────────────────────────────────────────────────
local function BuildGUI()
    if PGui:FindFirstChild("GigiGardenV5") then PGui:FindFirstChild("GigiGardenV5"):Destroy() end

    logoSG.Enabled = false

    local sg = Instance.new("ScreenGui")
    sg.Name = "GigiGardenV5"; sg.ResetOnSpawn = false
    sg.DisplayOrder = 100; sg.IgnoreGuiInset = true
    sg.Parent = PGui

    -- ── Root Window — mobile friendly small size ───────────────────────────
    local WIN_W = 310
    local WIN_H = 420

    local Win = Instance.new("Frame")
    Win.Name = "Win"; Win.Parent = sg
    Win.BackgroundColor3 = THEME.BG
    Win.Size = UDim2.new(0,WIN_W,0,WIN_H)
    Win.Position = UDim2.new(0.5,-WIN_W/2,0.5,-WIN_H/2)
    Win.BorderSizePixel = 0; Win.ClipsDescendants = false
    corner(Win,14); stroke(Win,THEME.Border,1.8)

    -- glow
    local glow = Instance.new("ImageLabel")
    glow.Parent = Win; glow.Size = UDim2.new(1,60,1,60)
    glow.Position = UDim2.new(0,-30,0,-30)
    glow.BackgroundTransparency = 1
    glow.Image = "rbxassetid://5028857084"
    glow.ImageColor3 = THEME.Accent; glow.ImageTransparency = 0.84
    glow.ZIndex = 0; glow.ScaleType = Enum.ScaleType.Slice

    -- ── Title Bar ─────────────────────────────────────────────────────────────
    local TBar = Instance.new("Frame")
    TBar.Parent = Win; TBar.Size = UDim2.new(1,0,0,44)
    TBar.BackgroundColor3 = THEME.Surface; TBar.BorderSizePixel = 0
    corner(TBar,14)

    local TBarBot = Instance.new("Frame")
    TBarBot.Parent = Win; TBarBot.Size = UDim2.new(1,0,0,14)
    TBarBot.Position = UDim2.new(0,0,0,30)
    TBarBot.BackgroundColor3 = THEME.Surface; TBarBot.BorderSizePixel = 0

    local Logo = Instance.new("TextLabel")
    Logo.Parent = TBar; Logo.Size = UDim2.new(1,-50,0,24)
    Logo.Position = UDim2.new(0,12,0,5); Logo.BackgroundTransparency = 1
    Logo.Font = Enum.Font.GothamBold; Logo.TextSize = 14
    Logo.TextColor3 = THEME.Accent; Logo.TextXAlignment = Enum.TextXAlignment.Left
    Logo.Text = "🌸  Gigi Garden  v5.0"

    local SubLbl = Instance.new("TextLabel")
    SubLbl.Parent = TBar; SubLbl.Size = UDim2.new(1,-50,0,12)
    SubLbl.Position = UDim2.new(0,12,0,28); SubLbl.BackgroundTransparency = 1
    SubLbl.Font = Enum.Font.Gotham; SubLbl.TextSize = 9
    SubLbl.TextColor3 = THEME.TextDim; SubLbl.TextXAlignment = Enum.TextXAlignment.Left
    SubLbl.Text = "by Theprogzmer3  •  Garden Horizons"

    -- Close X button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Parent = TBar; CloseBtn.Size = UDim2.new(0,28,0,28)
    CloseBtn.Position = UDim2.new(1,-34,0.5,-14)
    CloseBtn.BackgroundColor3 = THEME.Red; CloseBtn.Text = "✕"
    CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 13
    CloseBtn.TextColor3 = Color3.new(1,1,1); CloseBtn.BorderSizePixel = 0
    corner(CloseBtn,14)
    CloseBtn.MouseButton1Click:Connect(function()
        tween(Win,{Size=UDim2.new(0,0,0,0),Position=UDim2.new(0.5,0,0.5,0)},.25,Enum.EasingStyle.Quart)
        task.wait(.26)
        sg:Destroy()
        logoSG.Enabled = true
    end)
    -- touch support for close
    CloseBtn.TouchTap:Connect(function()
        tween(Win,{Size=UDim2.new(0,0,0,0),Position=UDim2.new(0.5,0,0.5,0)},.25,Enum.EasingStyle.Quart)
        task.wait(.26)
        sg:Destroy()
        logoSG.Enabled = true
    end)

    -- Drag (touch + mouse)
    local drag,ds,dp = false
    TBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag=true; ds=i.Position; dp=Win.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            Win.Position = UDim2.new(dp.X.Scale, dp.X.Offset+d.X, dp.Y.Scale, dp.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag=false
        end
    end)

    -- ── Tab Bar ───────────────────────────────────────────────────────────────
    local TabBar = Instance.new("ScrollingFrame")
    TabBar.Parent = Win; TabBar.Size = UDim2.new(1,-8,0,32)
    TabBar.Position = UDim2.new(0,4,0,48)
    TabBar.BackgroundTransparency = 1; TabBar.BorderSizePixel = 0
    TabBar.ScrollBarThickness = 0
    TabBar.CanvasSize = UDim2.new(0,0,0,0)
    TabBar.AutomaticCanvasSize = Enum.AutomaticCanvasSize.X
    TabBar.ScrollingDirection = Enum.ScrollingDirection.X
    local tbl = list(TabBar, Enum.FillDirection.Horizontal, 4)
    tbl.HorizontalAlignment = Enum.HorizontalAlignment.Left
    tbl.VerticalAlignment = Enum.VerticalAlignment.Center

    local TabLine = Instance.new("Frame")
    TabLine.Parent = Win; TabLine.Size = UDim2.new(1,-8,0,1.5)
    TabLine.Position = UDim2.new(0,4,0,80)
    TabLine.BackgroundColor3 = THEME.Border; TabLine.BorderSizePixel = 0

    -- ── Content Scroll ────────────────────────────────────────────────────────
    local Scroll = Instance.new("ScrollingFrame")
    Scroll.Parent = Win; Scroll.Size = UDim2.new(1,-12,1,-88)
    Scroll.Position = UDim2.new(0,6,0,83)
    Scroll.BackgroundTransparency = 1; Scroll.BorderSizePixel = 0
    Scroll.ScrollBarThickness = 3
    Scroll.ScrollBarImageColor3 = THEME.Accent
    Scroll.CanvasSize = UDim2.new(0,0,0,0)
    Scroll.AutomaticCanvasSize = Enum.AutomaticCanvasSize.Y

    -- ── Shared UI Components ──────────────────────────────────────────────────

    local function Section(parent, title)
        local f = Instance.new("Frame")
        f.Parent = parent; f.Size = UDim2.new(1,0,0,24)
        f.BackgroundTransparency = 1; f.BorderSizePixel = 0
        local ln = Instance.new("Frame")
        ln.Parent = f; ln.Size = UDim2.new(1,0,0,1)
        ln.Position = UDim2.new(0,0,0.5,-0.5)
        ln.BackgroundColor3 = THEME.Border; ln.BorderSizePixel = 0
        local bg = Instance.new("Frame")
        bg.Parent = f; bg.AutomaticSize = Enum.AutomaticSize.X
        bg.Size = UDim2.new(0,0,1,0); bg.BackgroundColor3 = THEME.BG
        bg.BorderSizePixel = 0; pad(bg,0,0,4,4)
        local lbl = Instance.new("TextLabel")
        lbl.Parent = bg; lbl.Size = UDim2.new(0,0,1,0)
        lbl.AutomaticSize = Enum.AutomaticSize.X
        lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 9; lbl.TextColor3 = THEME.Accent
        lbl.Text = string.upper(title); lbl.TextXAlignment = Enum.TextXAlignment.Left
        return f
    end

    local function Toggle(parent, label, desc, default, cb)
        local row = Instance.new("Frame")
        row.Parent = parent; row.Size = UDim2.new(1,0,0,46)
        row.BackgroundColor3 = THEME.Surface; row.BorderSizePixel = 0
        corner(row,8)

        local lbl = Instance.new("TextLabel")
        lbl.Parent = row; lbl.Size = UDim2.new(1,-60,0,20)
        lbl.Position = UDim2.new(0,10,0,5); lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12
        lbl.TextColor3 = THEME.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = label

        if desc then
            local dl = Instance.new("TextLabel")
            dl.Parent = row; dl.Size = UDim2.new(1,-60,0,14)
            dl.Position = UDim2.new(0,10,0,26); dl.BackgroundTransparency = 1
            dl.Font = Enum.Font.Gotham; dl.TextSize = 9
            dl.TextColor3 = THEME.TextDim; dl.TextXAlignment = Enum.TextXAlignment.Left
            dl.Text = desc
        end

        local track = Instance.new("TextButton")
        track.Parent = row; track.Size = UDim2.new(0,40,0,22)
        track.Position = UDim2.new(1,-48,0.5,-11)
        track.BackgroundColor3 = default and THEME.TogOn or THEME.TogOff
        track.Text = ""; track.BorderSizePixel = 0; corner(track,11)

        local knob = Instance.new("Frame")
        knob.Parent = track; knob.Size = UDim2.new(0,16,0,16)
        knob.Position = default and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
        knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0; corner(knob,8)

        local state = default or false
        local function doToggle()
            state = not state
            tween(track,{BackgroundColor3 = state and THEME.TogOn or THEME.TogOff})
            tween(knob,{Position = state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)})
            cb(state)
        end
        track.MouseButton1Click:Connect(doToggle)
        track.TouchTap:Connect(doToggle)
        return row
    end

    local function Button(parent, label, accent, cb)
        local btn = Instance.new("TextButton")
        btn.Parent = parent; btn.Size = UDim2.new(1,0,0,36)
        btn.BackgroundColor3 = accent or THEME.Surface2
        btn.Text = label; btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12; btn.TextColor3 = accent and Color3.fromRGB(15,15,25) or THEME.Text
        btn.BorderSizePixel = 0; corner(btn,8)
        if not accent then stroke(btn,THEME.Border) end

        btn.MouseEnter:Connect(function()
            tween(btn,{BackgroundColor3 = accent and Color3.fromRGB(220,90,255) or THEME.Surface})
        end)
        btn.MouseLeave:Connect(function()
            tween(btn,{BackgroundColor3 = accent or THEME.Surface2})
        end)
        local function doClick()
            tween(btn,{Size=UDim2.new(0.97,0,0,34)},.06)
            task.wait(.07)
            tween(btn,{Size=UDim2.new(1,0,0,36)},.06)
            cb()
        end
        btn.MouseButton1Click:Connect(doClick)
        btn.TouchTap:Connect(doClick)
        return btn
    end

    local function Slider(parent, label, min, max, default, cb)
        local wrap = Instance.new("Frame")
        wrap.Parent = parent; wrap.Size = UDim2.new(1,0,0,52)
        wrap.BackgroundColor3 = THEME.Surface; wrap.BorderSizePixel = 0; corner(wrap,8)

        local lbl = Instance.new("TextLabel")
        lbl.Parent = wrap; lbl.Size = UDim2.new(1,-50,0,20)
        lbl.Position = UDim2.new(0,10,0,4); lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12
        lbl.TextColor3 = THEME.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = label

        local valLbl = Instance.new("TextLabel")
        valLbl.Parent = wrap; valLbl.Size = UDim2.new(0,44,0,20)
        valLbl.Position = UDim2.new(1,-48,0,4); valLbl.BackgroundTransparency = 1
        valLbl.Font = Enum.Font.GothamBold; valLbl.TextSize = 12
        valLbl.TextColor3 = THEME.Accent; valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.Text = tostring(default)

        local track = Instance.new("Frame")
        track.Parent = wrap; track.Size = UDim2.new(1,-20,0,5)
        track.Position = UDim2.new(0,10,0,36); track.BackgroundColor3 = THEME.Surface2
        track.BorderSizePixel = 0; corner(track,3)

        local fill = Instance.new("Frame")
        fill.Parent = track; fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
        fill.BackgroundColor3 = THEME.Accent; fill.BorderSizePixel = 0; corner(fill,3)

        local knob = Instance.new("TextButton")
        knob.Parent = track; knob.Size = UDim2.new(0,16,0,16)
        knob.AnchorPoint = Vector2.new(0.5,0.5)
        knob.Position = UDim2.new((default-min)/(max-min),0,0.5,0)
        knob.BackgroundColor3 = Color3.new(1,1,1); knob.Text = ""
        knob.BorderSizePixel = 0; corner(knob,8)

        local sliding = false
        knob.MouseButton1Down:Connect(function() sliding = true end)
        knob.TouchLongPress:Connect(function() sliding = true end)
        UserInputService.InputEnded:Connect(function(i)
            if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sliding=false end
        end)
        UserInputService.InputChanged:Connect(function(i)
            if sliding and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
                local rel = (i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
                rel = math.clamp(rel,0,1)
                local val = math.floor(min + rel*(max-min))
                fill.Size = UDim2.new(rel,0,1,0)
                knob.Position = UDim2.new(rel,0,0.5,0)
                valLbl.Text = tostring(val)
                cb(val)
            end
        end)
        return wrap
    end

    local function Dropdown(parent, label, options, default, cb)
        local wrap = Instance.new("Frame")
        wrap.Parent = parent; wrap.Size = UDim2.new(1,0,0,52)
        wrap.BackgroundColor3 = THEME.Surface; wrap.BorderSizePixel = 0
        wrap.ClipsDescendants = false; corner(wrap,8)

        local lbl = Instance.new("TextLabel")
        lbl.Parent = wrap; lbl.Size = UDim2.new(1,-16,0,18)
        lbl.Position = UDim2.new(0,10,0,4); lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 10
        lbl.TextColor3 = THEME.TextDim; lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = label

        local sel = Instance.new("TextButton")
        sel.Parent = wrap; sel.Size = UDim2.new(1,-20,0,24)
        sel.Position = UDim2.new(0,10,0,22); sel.BackgroundColor3 = THEME.Surface2
        sel.Text = (default or options[1]).."  ▾"; sel.Font = Enum.Font.Gotham
        sel.TextSize = 11; sel.TextColor3 = THEME.Text; sel.BorderSizePixel = 0
        corner(sel,6); stroke(sel,THEME.Border,1)

        local popSG = Instance.new("ScreenGui")
        popSG.Name="GGDrop"; popSG.ResetOnSpawn=false
        popSG.DisplayOrder=150; popSG.IgnoreGuiInset=true
        popSG.Enabled=false; popSG.Parent=PGui

        local panel = Instance.new("Frame")
        panel.Parent = popSG; panel.BackgroundColor3 = THEME.Surface2
        panel.BorderSizePixel = 0; corner(panel,6); stroke(panel,THEME.Border)
        local pl = list(panel,nil,2); pad(panel,4,4,4,4)
        autoSize(panel,pl)

        for _,opt in ipairs(options) do
            local ob = Instance.new("TextButton")
            ob.Parent = panel; ob.Size = UDim2.new(1,0,0,26)
            ob.BackgroundTransparency = 1; ob.Text = opt
            ob.Font = Enum.Font.Gotham; ob.TextSize = 11
            ob.TextColor3 = THEME.Text; ob.BorderSizePixel = 0
            corner(ob,5)
            local function hov() tween(ob,{BackgroundColor3=THEME.Accent,BackgroundTransparency=0,TextColor3=Color3.fromRGB(15,15,25)}) end
            local function unHov() tween(ob,{BackgroundTransparency=1,TextColor3=THEME.Text}) end
            ob.MouseEnter:Connect(hov)
            ob.MouseLeave:Connect(unHov)
            local function pick()
                sel.Text = opt.."  ▾"
                popSG.Enabled = false
                cb(opt)
            end
            ob.MouseButton1Click:Connect(pick)
            ob.TouchTap:Connect(pick)
        end

        local open = false
        local function toggleDrop()
            open = not open
            if open then
                local ap = sel.AbsolutePosition; local as = sel.AbsoluteSize
                panel.Position = UDim2.new(0,ap.X,0,ap.Y+as.Y+4)
                panel.Size = UDim2.new(0,as.X,0,math.min(#options*30+8,180))
                popSG.Enabled = true
            else popSG.Enabled = false end
        end
        sel.MouseButton1Click:Connect(toggleDrop)
        sel.TouchTap:Connect(toggleDrop)
        UserInputService.InputBegan:Connect(function(i)
            if (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) and open then
                task.wait(.02); open=false; popSG.Enabled=false
            end
        end)
        return wrap
    end

    local function InfoRow(parent, key, valRef)
        local row = Instance.new("Frame")
        row.Parent = parent; row.Size = UDim2.new(1,0,0,28)
        row.BackgroundColor3 = THEME.Surface; row.BorderSizePixel = 0; corner(row,6)
        local kl = Instance.new("TextLabel")
        kl.Parent=row; kl.Size=UDim2.new(0.55,0,1,0); kl.Position=UDim2.new(0,10,0,0)
        kl.BackgroundTransparency=1; kl.Font=Enum.Font.Gotham; kl.TextSize=11
        kl.TextColor3=THEME.TextDim; kl.TextXAlignment=Enum.TextXAlignment.Left; kl.Text=key
        local vl = Instance.new("TextLabel")
        vl.Parent=row; vl.Size=UDim2.new(0.45,-10,1,0); vl.Position=UDim2.new(0.55,0,0,0)
        vl.BackgroundTransparency=1; vl.Font=Enum.Font.GothamBold; vl.TextSize=11
        vl.TextColor3=THEME.Accent; vl.TextXAlignment=Enum.TextXAlignment.Right; vl.Text=valRef or "—"
        return row, vl
    end

    -- ── Tab System ────────────────────────────────────────────────────────────
    local tabDefs = {
        {icon="🌾", label="Farm"},
        {icon="🛒", label="Shop"},
        {icon="🏃", label="Player"},
        {icon="📊", label="Stats"},
        {icon="📜", label="Credits"},
    }
    local pages = {}
    local activeTab = 1
    local tabBtns = {}

    local function switchTab(idx)
        activeTab = idx
        for i, pg in ipairs(pages) do pg.Visible = (i==idx) end
        for i, btn in ipairs(tabBtns) do
            local on = (i==idx)
            tween(btn,{
                BackgroundColor3 = on and THEME.Accent or Color3.fromRGB(0,0,0),
                BackgroundTransparency = on and 0 or 1,
                TextColor3 = on and Color3.fromRGB(15,15,25) or THEME.TextDim,
            })
        end
    end

    for i, t in ipairs(tabDefs) do
        local btn = Instance.new("TextButton")
        btn.Parent = TabBar; btn.Size = UDim2.new(0,68,0,28)
        btn.BackgroundTransparency = 1; btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold; btn.TextSize = 10
        btn.TextColor3 = THEME.TextDim; btn.Text = t.icon.." "..t.label
        corner(btn,7)
        btn.MouseButton1Click:Connect(function() switchTab(i) end)
        btn.TouchTap:Connect(function() switchTab(i) end)
        tabBtns[i] = btn

        local pg = Instance.new("Frame")
        pg.Parent = Scroll; pg.BackgroundTransparency = 1
        pg.Size = UDim2.new(1,0,0,0); pg.AutomaticSize = Enum.AutomaticSize.Y
        pg.Visible = false
        local pgl = list(pg,nil,6); pad(pg,6,14,2,2)
        pages[i] = pg
    end

    switchTab(1)

    -- ── TAB 1: FARM ───────────────────────────────────────────────────────────
    local P1 = pages[1]

    Section(P1,"Auto Farm")
    Toggle(P1,"🌾  Auto Harvest","Collects all ripe crops near you",false,function(v)
        CFG.AutoHarvest=v; Notify("Auto Harvest",v and "Started" or "Stopped",v and "success" or "warning")
    end)
    Toggle(P1,"🌱  Auto Plant","Plants selected seed in empty plots",false,function(v)
        CFG.AutoPlant=v; Notify("Auto Plant",v and "Started" or "Stopped",v and "success" or "warning")
    end)
    Toggle(P1,"💰  Auto Sell","Sells all harvested crops automatically",false,function(v)
        CFG.AutoSell=v; Notify("Auto Sell",v and "Started" or "Stopped",v and "success" or "warning")
    end)

    Section(P1,"Harvest Settings")
    Slider(P1,"Harvest Range",10,200,60,function(v) CFG.HarvestRange=v end)

    Section(P1,"Manual Actions")
    Button(P1,"⚡  Harvest All Now",THEME.Accent,function()
        local count = 0
        for _, obj in pairs(Workspace:GetDescendants()) do
            if (obj:IsA("BasePart") or obj:IsA("Model")) then
                local nm = obj.Name:lower()
                if nm:find("plant") or nm:find("crop") or nm:find("fruit") or nm:find("harvest") then
                    local cd = obj:FindFirstChildOfClass("ClickDetector") or (obj:IsA("Model") and obj.PrimaryPart and obj.PrimaryPart:FindFirstChildOfClass("ClickDetector"))
                    if cd then pcall(fireclickdetector,cd); count=count+1 end
                    local pp = obj:FindFirstChildOfClass("ProximityPrompt")
                    if pp then pcall(fireproximityprompt,pp); count=count+1 end
                end
            end
        end
        Notify("Harvest","Triggered "..count.." objects","success")
    end)
    Button(P1,"💨  Sell All Now",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm = (obj.Name or ""):lower()
            if nm:find("sell") or nm:find("market") or nm:find("trader") then
                local pp = obj:FindFirstChildOfClass("ProximityPrompt")
                if pp then pcall(fireproximityprompt,pp) end
                local cd = obj:FindFirstChildOfClass("ClickDetector")
                if cd then pcall(fireclickdetector,cd) end
                pcall(function() ReplicatedStorage:FindFirstChild("Remotes",true):FindFirstChild("SellAll"):FireServer() end)
            end
        end
        pcall(function()
            local r = ReplicatedStorage:WaitForChild("Remotes",3)
            if r then
                for _, rem in ipairs(r:GetChildren()) do
                    if rem.Name:lower():find("sell") then pcall(function() rem:FireServer() end) end
                end
            end
        end)
        Notify("Sell","Sell triggered!","success")
    end)
    Button(P1,"🗺️  TP to Sell Area",nil,function()
        local found = false
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm = (obj.Name or ""):lower()
            if (nm:find("sell") or nm:find("market")) and obj:IsA("BasePart") then
                Root.CFrame = CFrame.new(obj.Position + Vector3.new(0,5,0))
                found = true; break
            end
        end
        if not found then Notify("Teleport","Sell area not found","warning")
        else Notify("Teleport","Warped to sell area","success") end
    end)
    Button(P1,"🏡  TP to My Plot",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm = (obj.Name or ""):lower()
            if (nm:find("plot") or nm:find("garden") or nm:find("mygarden")) and obj:IsA("BasePart") then
                Root.CFrame = CFrame.new(obj.Position + Vector3.new(0,5,0)); break
            end
        end
        Notify("Teleport","Warped to plot","success")
    end)

    -- ── TAB 2: SHOP ───────────────────────────────────────────────────────────
    local P2 = pages[2]

    Section(P2,"Seed Shop  (Bill's Seeds)")
    Dropdown(P2,"Select Seed:",SEEDS,"Carrot Seed",function(v) CFG.SelectedSeed=v end)
    Toggle(P2,"🔄  Auto Buy Selected Seed","Buys chosen seed on restock",false,function(v)
        CFG.AutoBuySeeds=v; Notify("Auto Buy Seed",CFG.SelectedSeed..(v and " ON" or " OFF"),v and "success" or "warning")
    end)
    Button(P2,"🛒  Buy ×50 Selected Seed",THEME.Accent,function()
        for i=1,50 do
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                local rem = r:FindFirstChild("BuySeed") or r:FindFirstChild("PurchaseSeed") or r:FindFirstChild("BuyItem")
                if rem then rem:FireServer(CFG.SelectedSeed,1) end
            end)
            task.wait(0.05)
        end
        Notify("Purchased","50× "..CFG.SelectedSeed,"success")
    end)
    Button(P2,"🌐  TP to Seed Shop",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm=(obj.Name or ""):lower()
            if (nm:find("bill") or nm:find("seedshop") or nm:find("seed_shop") or nm:find("shop")) and obj:IsA("BasePart") then
                Root.CFrame = CFrame.new(obj.Position+Vector3.new(0,5,0))
                Notify("Teleport","Warped to Seed Shop","success"); return
            end
        end
        Notify("Teleport","Seed shop not found","warning")
    end)

    Section(P2,"Gear Shop")
    Dropdown(P2,"Select Gear:",GEARS,"Watering Can",function(v) CFG.SelectedGear=v end)
    Toggle(P2,"⚙️  Auto Buy Selected Gear","Buys chosen gear automatically",false,function(v)
        CFG.AutoBuyGear=v; Notify("Auto Buy Gear",CFG.SelectedGear..(v and " ON" or " OFF"),v and "success" or "warning")
    end)
    Button(P2,"🛒  Buy ×10 Selected Gear",nil,function()
        for i=1,10 do
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                local rem = r:FindFirstChild("BuyGear") or r:FindFirstChild("BuyItem")
                if rem then rem:FireServer(CFG.SelectedGear,1) end
            end)
            task.wait(0.08)
        end
        Notify("Purchased","10× "..CFG.SelectedGear,"success")
    end)
    Button(P2,"🌐  TP to Gear Shop",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm=(obj.Name or ""):lower()
            if (nm:find("gear") or nm:find("gearshop")) and obj:IsA("BasePart") then
                Root.CFrame = CFrame.new(obj.Position+Vector3.new(0,5,0))
                Notify("Teleport","Warped to Gear Shop","success"); return
            end
        end
        Notify("Teleport","Gear shop not found","warning")
    end)

    Section(P2,"Quests")
    Toggle(P2,"📋  Auto Claim Quests","Auto-completes & claims quest rewards",false,function(v)
        CFG.AutoQuest=v; Notify("Auto Quest",v and "Enabled" or "Disabled",v and "success" or "warning")
    end)
    Button(P2,"✅  Claim All Quests Now",nil,function()
        pcall(function()
            local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
            for _, rem in ipairs(r:GetChildren()) do
                if rem.Name:lower():find("quest") or rem.Name:lower():find("claim") then
                    pcall(function() rem:FireServer() end)
                end
            end
        end)
        Notify("Quests","Claim all fired!","success")
    end)

    -- ── TAB 3: PLAYER ─────────────────────────────────────────────────────────
    local P3 = pages[3]

    Section(P3,"Movement")
    Toggle(P3,"🚀  Speed Hack","Boosts walk speed",false,function(v)
        CFG.SpeedHack=v
        if not v then Hum.WalkSpeed = 16 end
        Notify("Speed Hack",v and "ON" or "OFF (reset)",v and "success" or "warning")
    end)
    Slider(P3,"Walk Speed",8,100,24,function(v)
        CFG.SpeedVal=v
        if CFG.SpeedHack then Hum.WalkSpeed=v end
    end)
    Toggle(P3,"🦘  Infinite Jump","Hold jump to fly infinitely",false,function(v)
        CFG.InfJump=v; Notify("Infinite Jump",v and "ON" or "OFF",v and "success" or "warning")
    end)

    Section(P3,"Teleports")
    Button(P3,"🌱  TP to Seed Shop",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm=(obj.Name or ""):lower()
            if (nm:find("bill") or nm:find("seedshop") or nm:find("seed")) and obj:IsA("BasePart") then
                Root.CFrame=CFrame.new(obj.Position+Vector3.new(0,5,0)); return end
        end
    end)
    Button(P3,"⚙️  TP to Gear Shop",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm=(obj.Name or ""):lower()
            if nm:find("gear") and obj:IsA("BasePart") then
                Root.CFrame=CFrame.new(obj.Position+Vector3.new(0,5,0)); return end
        end
    end)
    Button(P3,"💰  TP to Market/Sell",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm=(obj.Name or ""):lower()
            if (nm:find("sell") or nm:find("market")) and obj:IsA("BasePart") then
                Root.CFrame=CFrame.new(obj.Position+Vector3.new(0,5,0)); return end
        end
    end)
    Button(P3,"🏡  TP to My Plot",nil,function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            local nm=(obj.Name or ""):lower()
            if nm:find("plot") and obj:IsA("BasePart") then
                Root.CFrame=CFrame.new(obj.Position+Vector3.new(0,5,0)); return end
        end
    end)
    Button(P3,"🌍  TP to Spawn",nil,function()
        local spawn = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn")
        if spawn then Root.CFrame = CFrame.new(spawn.Position + Vector3.new(0,5,0)) end
        Notify("Teleport","Warped to spawn","success")
    end)

    -- ── TAB 4: STATS ──────────────────────────────────────────────────────────
    local P4 = pages[4]
    Section(P4,"Session Stats")

    local _, sesEarnVal = InfoRow(P4,"Session Earnings","0 Shillings")
    local _, harvestVal = InfoRow(P4,"Crops Harvested","0")
    local _, plantsVal  = InfoRow(P4,"Seeds Planted","0")
    local _, timeVal    = InfoRow(P4,"Session Time","0:00")
    local _, speedVal2  = InfoRow(P4,"Walk Speed","16")

    local harvestCount, plantCount = 0, 0
    local sessionStart = os.clock()

    RunService.Heartbeat:Connect(function()
        local elapsed = os.clock() - sessionStart
        local m = math.floor(elapsed/60)
        local s = math.floor(elapsed%60)
        timeVal.Text = string.format("%d:%02d",m,s)
        speedVal2.Text = tostring(math.floor(Hum.WalkSpeed))
    end)

    Section(P4,"Leaderboard (local)")
    Button(P4,"🔄  Reset Session Stats",nil,function()
        CFG.SessionEarnings=0; harvestCount=0; plantCount=0
        sesEarnVal.Text="0 Shillings"; harvestVal.Text="0"; plantsVal.Text="0"
        sessionStart=os.clock()
        Notify("Stats","Session reset","info")
    end)

    -- ── TAB 5: CREDITS ────────────────────────────────────────────────────────
    local P5 = pages[5]
    Section(P5,"About")

    local cbox = Instance.new("Frame")
    cbox.Parent = P5; cbox.Size = UDim2.new(1,0,0,250)
    cbox.BackgroundColor3 = THEME.Surface; cbox.BorderSizePixel = 0; corner(cbox,10)
    pad(cbox,12,12,14,14)
    local ctxt = Instance.new("TextLabel")
    ctxt.Parent = cbox; ctxt.Size = UDim2.new(1,-28,1,-24); ctxt.Position = UDim2.new(0,14,0,12)
    ctxt.BackgroundTransparency = 1; ctxt.Font = Enum.Font.Gotham
    ctxt.TextSize = 11; ctxt.TextColor3 = THEME.Text
    ctxt.TextYAlignment = Enum.TextYAlignment.Top
    ctxt.TextXAlignment = Enum.TextXAlignment.Left
    ctxt.TextWrapped = true
    ctxt.Text = [[🌸  Gigi Garden  v5.0

Owner & Dev:  Theprogzmer3
Game:         Garden Horizons (Dawn Digital)
Released:     February 22, 2026

──────────────────────────────────

FEATURES
  Farm     •  Auto Harvest / Plant / Sell
           •  Harvest range slider
           •  Manual teleport to zones
  Shop     •  Auto Buy Seeds & Gear
           •  50× / 10× bulk buy
           •  Quest auto-claim
  Player   •  Speed hack + slider
           •  Infinite jump
           •  5 teleport buttons
  Stats    •  Live session tracker

──────────────────────────────────

Discord:  Plaza_07.
Roblox:   Theprogzmer3

⚠ Educational / personal use only.
  Test on an alt account first.]]

    -- ── Entrance animation ────────────────────────────────────────────────────
    Win.Size = UDim2.new(0,0,0,0)
    Win.Position = UDim2.new(0.5,0,0.5,0)
    tween(Win,{Size=UDim2.new(0,WIN_W,0,WIN_H),Position=UDim2.new(0.5,-WIN_W/2,0.5,-WIN_H/2)},.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out)

    Notify("Gigi Garden","v5.0 loaded! 🌸",  "success")
    return {harvestVal=harvestVal, plantsVal=plantsVal, sesEarnVal=sesEarnVal, harvestCount=harvestCount, plantCount=plantCount}
end

-- Logo button reopens GUI
logoBtn.MouseButton1Click:Connect(function()
    logoSG.Enabled = false
    BuildGUI()
end)
logoBtn.TouchTap:Connect(function()
    logoSG.Enabled = false
    BuildGUI()
end)

-- ──────────────────────────────────────────────────────────────────────────────
-- AUTOMATION LOOPS
-- ──────────────────────────────────────────────────────────────────────────────

RunService.Heartbeat:Connect(function()
    if CFG.SpeedHack and Hum then Hum.WalkSpeed = CFG.SpeedVal end
end)

UserInputService.JumpRequest:Connect(function()
    if CFG.InfJump and Hum then Hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

task.spawn(function()
    while task.wait(0.6) do
        if CFG.AutoHarvest then
            local rp = Root and Root.Position or Vector3.new(0,0,0)
            for _, obj in pairs(Workspace:GetDescendants()) do
                if (obj:IsA("BasePart") or obj:IsA("Model")) then
                    local nm = (obj.Name or ""):lower()
                    if nm:find("plant") or nm:find("crop") or nm:find("harvest") or nm:find("fruit") then
                        local pos = obj:IsA("Model") and obj:GetPivot().Position or obj.Position
                        if (pos - rp).Magnitude <= CFG.HarvestRange then
                            local cd = obj:FindFirstChildOfClass("ClickDetector")
                                or (obj:IsA("Model") and obj.PrimaryPart and obj.PrimaryPart:FindFirstChildOfClass("ClickDetector"))
                            if cd then pcall(fireclickdetector, cd) end
                            local pp = obj:FindFirstChildOfClass("ProximityPrompt")
                            if pp then pcall(fireproximityprompt, pp) end
                        end
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(1.2) do
        if CFG.AutoPlant then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                for _, rem in ipairs(r:GetDescendants()) do
                    if rem.Name:lower():find("plant") or rem.Name:lower():find("place") then
                        pcall(function() rem:FireServer(CFG.SelectedSeed) end)
                    end
                end
            end)
        end

        if CFG.AutoSell then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                for _, rem in ipairs(r:GetDescendants()) do
                    if rem.Name:lower():find("sell") then
                        pcall(function() rem:FireServer() end)
                    end
                end
            end)
            for _, obj in pairs(Workspace:GetDescendants()) do
                local nm=(obj.Name or ""):lower()
                if nm:find("sell") or nm:find("market") then
                    local cd = obj:FindFirstChildOfClass("ClickDetector")
                    if cd then pcall(fireclickdetector,cd) end
                    local pp = obj:FindFirstChildOfClass("ProximityPrompt")
                    if pp then pcall(fireproximityprompt,pp) end
                end
            end
        end

        if CFG.AutoBuySeeds then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                local rem = r:FindFirstChild("BuySeed",true) or r:FindFirstChild("PurchaseSeed",true) or r:FindFirstChild("BuyItem",true)
                if rem then rem:FireServer(CFG.SelectedSeed, 1) end
            end)
        end

        if CFG.AutoBuyGear then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                local rem = r:FindFirstChild("BuyGear",true) or r:FindFirstChild("BuyItem",true)
                if rem then rem:FireServer(CFG.SelectedGear, 1) end
            end)
        end

        if CFG.AutoQuest then
            pcall(function()
                local r = ReplicatedStorage:FindFirstChild("Remotes",true) or ReplicatedStorage
                for _, rem in ipairs(r:GetDescendants()) do
                    if rem.Name:lower():find("quest") or rem.Name:lower():find("claim") then
                        pcall(function() rem:FireServer() end)
                    end
                end
            end)
        end
    end
end)

-- ──────────────────────────────────────────────────────────────────────────────
-- TOGGLE KEY  (INSERT)
-- ──────────────────────────────────────────────────────────────────────────────
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        local existing = PGui:FindFirstChild("GigiGardenV5")
        if existing then
            existing:Destroy()
            logoSG.Enabled = true
        else
            logoSG.Enabled = false
            BuildGUI()
        end
    end
end)

-- Auto-open on inject
BuildGUI()
print("🌸 Gigi Garden v5.0 by Theprogzmer3 — LOADED  [INSERT to toggle]")
