-- ============================================================
-- AUTO REJOIN + ANTI-AFK  |  ANIMATED UI DASHBOARD
-- ============================================================

local Players          = game:GetService("Players")
local GuiService       = game:GetService("GuiService")
local TeleportService  = game:GetService("TeleportService")
local VirtualUser      = game:GetService("VirtualUser")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================
-- 🎨 THEME
-- ============================================================
local Theme = {
    bg        = Color3.fromRGB(22, 24, 34),
    bg2       = Color3.fromRGB(30, 33, 46),
    stroke    = Color3.fromRGB(55, 60, 80),
    accent    = Color3.fromRGB(120, 90, 255),
    accent2   = Color3.fromRGB(0, 200, 255),
    success   = Color3.fromRGB(0, 220, 140),
    danger    = Color3.fromRGB(255, 80, 100),
    warn      = Color3.fromRGB(255, 180, 60),
    text      = Color3.fromRGB(235, 238, 250),
    textDim   = Color3.fromRGB(150, 158, 180),
}
local Font = Enum.Font.GothamMedium
local FontBold = Enum.Font.GothamBold

local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.stroke
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function tween(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- ============================================================
-- 🏗️ MAIN GUI
-- ============================================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AR_AutoUtil"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Root container
local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.new(0, 380, 0, 460)
root.Position = UDim2.new(0, 40, 0, 80)
root.BackgroundColor3 = Theme.bg
root.BorderSizePixel = 0
root.ClipsDescendants = true
root.Parent = screenGui
corner(root, 14)
stroke(root, Theme.stroke, 1, 0.15)

-- Background gradient (subtle)
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Theme.bg),
    ColorSequenceKeypoint.new(1, Theme.bg2),
}
grad.Rotation = 135
grad.Parent = root

-- Drop shadow (fake via a darkened frame behind)
local shadow = Instance.new("Frame")
shadow.Size = UDim2.new(1, 8, 1, 8)
shadow.Position = UDim2.new(0, -4, 0, -4)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = 1 -- start hidden
shadow.BorderSizePixel = 0
shadow.ZIndex = 0
shadow.Parent = root.Parent and root.Parent or screenGui
corner(shadow, 18)
-- (kept simple; visible shadow via stroke is enough)

-- ============================================================
-- 🏷️ TITLE BAR (draggable)
-- ============================================================
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 52)
titleBar.BackgroundTransparency = 1
titleBar.Parent = root

local titleDot = Instance.new("Frame")
titleDot.Size = UDim2.new(0, 10, 0, 10)
titleDot.Position = UDim2.new(0, 18, 0.5, -5)
titleDot.BackgroundColor3 = Theme.accent
titleDot.BorderSizePixel = 0
titleDot.Parent = titleBar
corner(titleDot, 5)

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -140, 1, 0)
titleText.Position = UDim2.new(0, 38, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "Auto Utilities"
titleText.Font = FontBold
titleText.TextSize = 16
titleText.TextColor3 = Theme.text
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local version = Instance.new("TextLabel")
version.Size = UDim2.new(0, 60, 0, 16)
version.Position = UDim2.new(1, -130, 0.5, -8)
version.BackgroundTransparency = 1
version.Text = "v1.0"
version.Font = Font
version.TextSize = 11
version.TextColor3 = Theme.textDim
version.TextXAlignment = Enum.TextXAlignment.Right
version.Parent = titleBar

-- Minimize button
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -78, 0.5, -13)
minBtn.BackgroundColor3 = Theme.bg2
minBtn.Text = "–"
minBtn.Font = FontBold
minBtn.TextSize = 18
minBtn.TextColor3 = Theme.text
minBtn.AutoButtonColor = false
minBtn.Parent = titleBar
corner(minBtn, 8)
stroke(minBtn, Theme.stroke, 1, 0.3)

-- Close button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -44, 0.5, -13)
closeBtn.BackgroundColor3 = Theme.bg2
closeBtn.Text = "✕"
closeBtn.Font = FontBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Theme.text
closeBtn.AutoButtonColor = false
closeBtn.Parent = titleBar
corner(closeBtn, 8)
stroke(closeBtn, Theme.stroke, 1, 0.3)

-- Divider
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -32, 0, 1)
divider.Position = UDim2.new(0, 16, 0, 52)
divider.BackgroundColor3 = Theme.stroke
divider.BackgroundTransparency = 0.5
divider.BorderSizePixel = 0
divider.Parent = root

-- ============================================================
-- 📊 CONTENT AREA (scrollable in spirit — fixed for now)
-- ============================================================
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -32, 1, -68)
content.Position = UDim2.new(0, 16, 0, 60)
content.BackgroundTransparency = 1
content.Parent = root

-- Section: STATUS
local function makeSectionLabel(text, yOffset)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 16)
    l.Position = UDim2.new(0, 4, 0, yOffset)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = FontBold
    l.TextSize = 11
    l.TextColor3 = Theme.textDim
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = content
    return l
end

makeSectionLabel("SYSTEM STATUS", 0)

-- Status card
local statusCard = Instance.new("Frame")
statusCard.Size = UDim2.new(1, 0, 0, 64)
statusCard.Position = UDim2.new(0, 0, 0, 22)
statusCard.BackgroundColor3 = Theme.bg2
statusCard.BorderSizePixel = 0
statusCard.Parent = content
corner(statusCard, 10)
stroke(statusCard, Theme.stroke, 1, 0.4)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 12, 0, 12)
statusDot.Position = UDim2.new(0, 16, 0, 16)
statusDot.BackgroundColor3 = Theme.success
statusDot.BorderSizePixel = 0
statusDot.Parent = statusCard
corner(statusDot, 6)

local statusDotGlow = Instance.new("Frame")
statusDotGlow.Size = UDim2.new(0, 12, 0, 12)
statusDotGlow.Position = UDim2.new(0, 0, 0, 0)
statusDotGlow.BackgroundColor3 = Theme.success
statusDotGlow.BackgroundTransparency = 0.6
statusDotGlow.BorderSizePixel = 0
statusDotGlow.ZIndex = statusDot.ZIndex - 1
statusDotGlow.Parent = statusDot
corner(statusDotGlow, 6)

local statusTitle = Instance.new("TextLabel")
statusTitle.Size = UDim2.new(1, -160, 0, 18)
statusTitle.Position = UDim2.new(0, 38, 0, 12)
statusTitle.BackgroundTransparency = 1
statusTitle.Text = "ACTIVE"
statusTitle.Font = FontBold
statusTitle.TextSize = 14
statusTitle.TextColor3 = Theme.text
statusTitle.TextXAlignment = Enum.TextXAlignment.Left
statusTitle.Parent = statusCard

local statusSub = Instance.new("TextLabel")
statusSub.Size = UDim2.new(1, -160, 0, 16)
statusSub.Position = UDim2.new(0, 38, 0, 32)
statusSub.BackgroundTransparency = 1
statusSub.Text = "Watching for errors & idle"
statusSub.Font = Font
statusSub.TextSize = 11
statusSub.TextColor3 = Theme.textDim
statusSub.TextXAlignment = Enum.TextXAlignment.Left
statusSub.Parent = statusCard

-- Uptime counter
local uptimeLabel = Instance.new("TextLabel")
uptimeLabel.Size = UDim2.new(0, 100, 0, 18)
uptimeLabel.Position = UDim2.new(1, -110, 0, 22)
uptimeLabel.BackgroundTransparency = 1
uptimeLabel.Text = "00:00:00"
uptimeLabel.Font = FontBold
uptimeLabel.TextSize = 13
uptimeLabel.TextColor3 = Theme.accent2
uptimeLabel.TextXAlignment = Enum.TextXAlignment.Right
uptimeLabel.Parent = statusCard

-- Pulse animation on status dot
local pulseTween
local function startPulse()
    pulseTween = TweenService:Create(
        statusDotGlow,
        TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { BackgroundTransparency = 0.2, Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, -7, 0, -7) }
    )
    pulseTween:Play()
end
startPulse()

-- ============================================================
-- 🎛️ FEATURE TOGGLES (animated switches)
-- ============================================================
makeSectionLabel("FEATURES", 100)

local function createToggle(yPos, labelText, description, initialOn)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 54)
    row.Position = UDim2.new(0, 0, 0, yPos)
    row.BackgroundColor3 = Theme.bg2
    row.BorderSizePixel = 0
    row.Parent = content
    corner(row, 10)
    stroke(row, Theme.stroke, 1, 0.5)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -100, 0, 20)
    lbl.Position = UDim2.new(0, 16, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.Font = FontBold
    lbl.TextSize = 13
    lbl.TextColor3 = Theme.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -100, 0, 16)
    sub.Position = UDim2.new(0, 16, 0, 28)
    sub.BackgroundTransparency = 1
    sub.Text = description
    sub.Font = Font
    sub.TextSize = 11
    sub.TextColor3 = Theme.textDim
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = row

    -- Toggle track
    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 48, 0, 26)
    track.Position = UDim2.new(1, -64, 0.5, -13)
    track.BackgroundColor3 = initialOn and Theme.accent or Color3.fromRGB(60, 65, 85)
    track.BorderSizePixel = 0
    track.Parent = row
    corner(track, 13)
    stroke(track, Theme.stroke, 1, 0.4)

    -- Knob
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = initialOn and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 4, 0.5, -10)
    knob.BackgroundColor3 = Theme.text
    knob.BorderSizePixel = 0
    knob.Parent = track
    corner(knob, 10)

    local state = { on = initialOn }

    local function setState(on, animated)
        state.on = on
        local targetColor = on and Theme.accent or Color3.fromRGB(60, 65, 85)
        local targetPos = on and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 4, 0.5, -10)
        if animated then
            tween(track, 0.25, { BackgroundColor3 = targetColor })
            tween(knob, 0.25, { Position = targetPos })
        else
            track.BackgroundColor3 = targetColor
            knob.Position = targetPos
        end
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row
    btn.MouseButton1Click:Connect(function()
        setState(not state.on, true)
        if callbacks[labelText] then callbacks[labelText](state.on) end
    end)

    return state
end

-- Callback table
local callbacks = {}

local antiAfkState = createToggle(122, "Anti-AFK", "Prevents 20-min idle kick", true)
local rejoinState = createToggle(182, "Auto Rejoin", "Reconnects on error pop-ups", true)

-- ============================================================
-- 📝 LOG FEED (animated slide-in)
-- ============================================================
makeSectionLabel("ACTIVITY LOG", 244)

local logFrame = Instance.new("Frame")
logFrame.Size = UDim2.new(1, 0, 0, 120)
logFrame.Position = UDim2.new(0, 0, 0, 266)
logFrame.BackgroundColor3 = Theme.bg2
logFrame.BorderSizePixel = 0
logFrame.ClipsDescendants = true
logFrame.Parent = content
corner(logFrame, 10)
stroke(logFrame, Theme.stroke, 1, 0.5)

local logLayout = Instance.new("UIListLayout")
logLayout.Padding = UDim.new(0, 4)
logLayout.SortOrder = Enum.SortOrder.LayoutOrder
logLayout.Parent = logFrame

local logPad = Instance.new("UIPadding")
logPad.PaddingTop = UDim.new(0, 8)
logPad.PaddingLeft = UDim.new(0, 10)
logPad.PaddingRight = UDim.new(0, 10)
logPad.Parent = logFrame

local logCount = 0
local function addLog(message, color)
    logCount = logCount + 1
    color = color or Theme.textDim

    local entry = Instance.new("TextLabel")
    entry.Size = UDim2.new(1, 0, 0, 16)
    entry.BackgroundTransparency = 1
    entry.Text = "›  " .. message
    entry.Font = Font
    entry.TextSize = 11
    entry.TextColor3 = color
    entry.TextXAlignment = Enum.TextXAlignment.Left
    entry.LayoutOrder = logCount
    entry.TextTransparency = 1
    entry.Position = UDim2.new(0, -10, 0, 0) -- for slide-in
    entry.Parent = logFrame

    -- Slide-in + fade-in animation
    TweenService:Create(entry, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        TextTransparency = 0,
        Position = UDim2.new(0, 0, 0, 0),
    }):Play()

    -- Keep only latest 6 logs
    local entries = {}
    for _, child in ipairs(logFrame:GetChildren()) do
        if child:IsA("TextLabel") then table.insert(entries, child) end
    end
    if #entries > 6 then
        local oldest = entries[1]
        for _, e in ipairs(entries) do
            if e.LayoutOrder < oldest.LayoutOrder then oldest = e end
        end
        local fade = TweenService:Create(oldest, TweenInfo.new(0.2), { TextTransparency = 1 })
        fade.Completed:Connect(function() oldest:Destroy() end)
        fade:Play()
    end
end

addLog("System initialized", Theme.success)

-- ============================================================
-- 🔄 UPTIME COUNTER
-- ============================================================
local startTime = os.clock()
task.spawn(function()
    while screenGui.Parent do
        local elapsed = os.clock() - startTime
        local h = math.floor(elapsed / 3600)
        local m = math.floor((elapsed % 3600) / 60)
        local s = math.floor(elapsed % 60)
        uptimeLabel.Text = string.format("%02d:%02d:%02d", h, m, s)
        task.wait(1)
    end
end)

-- ============================================================
-- 🖱️ DRAG TITLEBAR
-- ============================================================
do
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = root.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ============================================================
-- 🎬 WINDOW OPEN ANIMATION
-- ============================================================
root.BackgroundTransparency = 1
titleBar.BackgroundTransparency = 1
content.BackgroundTransparency = 1
task.spawn(function()
    task.wait(0.05)
    root.Position = UDim2.new(0, 40, 0, 120)
    root.Size = UDim2.new(0, 340, 0, 400)
    TweenService:Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 40, 0, 80),
        Size = UDim2.new(0, 380, 0, 460),
    }):Play()
    TweenService:Create(root, TweenInfo.new(0.4), { BackgroundTransparency = 0 }):Play()
    task.wait(0.15)
    -- Fade in title bar children (simple fade for the bar)
    titleBar.BackgroundTransparency = 1 -- stays transparent (it's just a container)
end)

-- ============================================================
-- ❌ CLOSE / MINIMIZE
-- ============================================================
local minimized = false
local function toggleMinimize()
    minimized = not minimized
    if minimized then
        tween(root, 0.35, { Size = UDim2.new(0, 380, 0, 52) }, Enum.EasingStyle.Quart)
        tween(content, 0.25, { BackgroundTransparency = 1 })
        content.Visible = false
        minBtn.Text = "+"
    else
        content.Visible = true
        tween(root, 0.35, { Size = UDim2.new(0, 380, 0, 460) }, Enum.EasingStyle.Back)
        minBtn.Text = "–"
    end
end
minBtn.MouseButton1Click:Connect(toggleMinimize)

closeBtn.MouseButton1Click:Connect(function()
    TweenService:Create(root, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") then
            TweenService:Create(d, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
        elseif d:IsA("Frame") then
            TweenService:Create(d, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
        elseif d:IsA("TextButton") then
            TweenService:Create(d, TweenInfo.new(0.2), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
        end
    end
    task.delay(0.3, function() screenGui:Destroy() end)
end)

-- ============================================================
-- ⚙️ CORE LOGIC: ANTI-AFK
-- ============================================================
player.Idled:Connect(function()
    if not antiAfkState.on then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
    addLog("Idle detected — anti-AFK triggered", Theme.warn)
end)

-- ============================================================
-- 🔁 CORE LOGIC: AUTO REJOIN
-- ============================================================
local isRejoining = false
local REJOIN_DELAY = 3

local function setStatusActive(active, text)
    local target = active and Theme.success or Theme.danger
    tween(statusDot, 0.3, { BackgroundColor3 = target })
    tween(statusDotGlow, 0.3, { BackgroundColor3 = target })
    statusTitle.Text = active and "ACTIVE" or "ERROR"
    statusSub.Text = text or (active and "Watching for errors & idle" or "Disconnected")
end

GuiService.ErrorMessageChanged:Connect(function(msg)
    if not msg or msg == "" or not rejoinState.on or isRejoining then return end

    isRejoining = true
    addLog("Error: " .. msg:sub(1, 40), Theme.danger)
    setStatusActive(false, "Error detected — rejoining...")

    task.wait(REJOIN_DELAY)

    local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end)
    if not ok then
        addLog("Rejoin failed — new server", Theme.danger)
        pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
    else
        addLog("Rejoined original server", Theme.success)
    end

    task.delay(10, function()
        isRejoining = false
        setStatusActive(true)
    end)
end)

-- ============================================================
-- 🎛️ TOGGLE CALLBACKS
-- ============================================================
callbacks["Anti-AFK"] = function(on)
    addLog("Anti-AFK " .. (on and "enabled" or "disabled"), on and Theme.success or Theme.textDim)
end
callbacks["Auto Rejoin"] = function(on)
    addLog("Auto Rejoin " .. (on and "enabled" or "disabled"), on and Theme.success or Theme.textDim)
end

print("[Auto Utilities] UI Dashboard ready.")
