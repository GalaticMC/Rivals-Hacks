-- ==========================================
-- Rivals Hub (Bulletproof Build)
-- ==========================================

-- 1. GLOBAL ERROR HANDLER
-- This ensures if anything fails, you see the error in the console.
local original_pcall = pcall
pcall = function(...)
    local success, err = original_pcall(...)
    if not success then
        warn("[RivalsHub ERROR] " .. tostring(err))
    end
    return success, err
end

-- 2. CORE SETUP
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ChatService = game:GetService("Chat")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    error("RivalsHub: LocalPlayer not found.")
    return
end

local RivalsHub = {
    Config = {
        AutoFarm = false,
        AutoPvP = false,
        ESP = false,
        AntiAFK = true,
        AutoRespawn = true,
        RespawnTime = 5,
        ChatSpam = false,
        SpamMessage = "RivalsHub is the best!",
        SpamInterval = 2,
        Notifications = true,
        LogActions = true
    },
    ActiveLoops = {}
}

-- 3. UI CREATION
local function createUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "RivalsHubUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = game:WaitForChild("PlayerGui")

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 350, 0, 450)
    MainFrame.Position = UDim2.new(0.5, -175, 0.5, -225)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = UDim2.new(0, 10)
    MainCorner.Parent = MainFrame

    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Size = UDim2.new(1, 0, 0, 40)
    Title.Position = UDim2.new(0, 0, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "Rivals Hub"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextScaled = true
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MainFrame

    local TabContainer = Instance.new("Frame")
    TabContainer.Name = "TabContainer"
    TabContainer.Size = UDim2.new(1, -20, 0, 30)
    TabContainer.Position = UDim2.new(0, 10, 0, 45)
    TabContainer.BackgroundTransparency = 1
    TabContainer.Parent = MainFrame

    local Tabs = {"Main", "Combat", "Visuals", "Settings"}
    local TabButtons = {}
    for i, tabName in ipairs(Tabs) do
        local btn = Instance.new("TextButton")
        btn.Name = tabName .. "Tab"
        btn.Size = UDim2.new(1/4, -2.5, 1, 0)
        btn.Position = UDim2.new((i-1)/4, 0, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        btn.Text = tabName
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextScaled = true
        btn.Font = Enum.Font.Gotham
        btn.Parent = TabContainer
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim2.new(0, 5)
        corner.Parent = btn
        table.insert(TabButtons, btn)
    end

    local ContentFrame = Instance.new("Frame")
    ContentFrame.Name = "ContentFrame"
    ContentFrame.Size = UDim2.new(1, -20, 1, -80)
    ContentFrame.Position = UDim2.new(0, 10, 0, 80)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.Parent = MainFrame

    -- Toggle Helper
    local function createToggle(parent, name, defaultValue, callback)
        local toggle = Instance.new("TextButton")
        toggle.Name = name
        toggle.Size = UDim2.new(1, -10, 0, 30)
        toggle.Position = UDim2.new(0, 5, 0, 0)
        toggle.BackgroundColor3 = defaultValue and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(50, 50, 50)
        toggle.Text = name
        toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggle.TextScaled = true
        toggle.Font = Enum.Font.Gotham
        toggle.Parent = parent
        
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim2.new(0, 5)
        corner.Parent = toggle
        
        toggle.MouseButton1Click:Connect(function()
            local currentState = toggle.BackgroundColor3 == Color3.fromRGB(50, 150, 50)
            toggle.BackgroundColor3 = currentState and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(50, 150, 50)
            if callback then
                callback(not currentState)
            end
        end)
        return toggle
    end

    -- Main Tab
    local MainTab = Instance.new("Frame")
    MainTab.Name = "MainTab"
    MainTab.Size = UDim2.new(1, 0, 1, 0)
    MainTab.BackgroundTransparency = 1
    MainTab.Parent = ContentFrame
    MainTab.Visible = true

    local mainScroll = Instance.new("ScrollingFrame")
    mainScroll.Name = "MainScroll"
    mainScroll.Size = UDim2.new(1, 0, 1, 0)
    mainScroll.BackgroundTransparency = 1
    mainScroll.ScrollBarThickness = 0
    mainScroll.CanvasSize = UDim2.new(0, 0, 0, 300)
    mainScroll.Parent = MainTab

    local mainUIList = Instance.new("UIListLayout")
    mainUIList.Padding = UDim2.new(0, 5)
    mainUIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    mainUIList.Parent = mainScroll

    createToggle(mainScroll, "Auto Farm", RivalsHub.Config.AutoFarm, function(val)
        RivalsHub.Config.AutoFarm = val
        if RivalsHub.Config.Notifications then warn("[RivalsHub] Auto Farm: " .. tostring(val)) end
    end)

    createToggle(mainScroll, "Auto PvP", RivalsHub.Config.AutoPvP, function(val)
        RivalsHub.Config.AutoPvP = val
        if RivalsHub.Config.Notifications then warn("[RivalsHub] Auto PvP: " .. tostring(val)) end
    end)

    createToggle(mainScroll, "Anti AFK", RivalsHub.Config.AntiAFK, function(val)
        RivalsHub.Config.AntiAFK = val
        if RivalsHub.Config.Notifications then warn("[RivalsHub] Anti AFK: " .. tostring(val)) end
    end)

    createToggle(mainScroll, "Auto Respawn", RivalsHub.Config.AutoRespawn, function(val)
        RivalsHub.Config.AutoRespawn = val
        if RivalsHub.Config.Notifications then warn("[RivalsHub] Auto Respawn: " .. tostring(val)) end
    end)

    -- Combat Tab
    local CombatTab = Instance.new("Frame")
    CombatTab.Name = "CombatTab"
    CombatTab.Size = UDim2.new(1, 0, 1, 0)
    CombatTab.BackgroundTransparency = 1
    CombatTab.Parent = ContentFrame
    CombatTab.Visible = false

    local combatScroll = Instance.new("ScrollingFrame")
    combatScroll.Name = "CombatScroll"
    combatScroll.Size = UDim2.new(1, 0, 1, 0)
    combatScroll.BackgroundTransparency = 1
    combatScroll.ScrollBarThickness = 0
    combatScroll.CanvasSize = UDim2.new(0, 0, 0, 300)
    combatScroll.Parent = CombatTab

    local combatUIList = Instance.new("UIListLayout")
    combatUIList.Padding = UDim2.new(0, 5)
    combatUIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    combatUIList.Parent = combatScroll

    local combatInfo = Instance.new("TextLabel")
    combatInfo.Size = UDim2.new(1, -10, 0, 30)
    combatInfo.Position = UDim2.new(0, 5, 0, 0)
    combatInfo.BackgroundTransparency = 1
    combatInfo.Text = "Combat modules (Aimbot/FOV) removed in this build."
    combatInfo.TextColor3 = Color3.fromRGB(150, 150, 150)
    combatInfo.TextScaled = true
    combatInfo.Font = Enum.Font.Gotham
    combatInfo.Parent = combatScroll

    -- Visuals Tab
    local VisualsTab = Instance.new("Frame")
    VisualsTab.Name = "VisualsTab"
    VisualsTab.Size = UDim2.new(1, 0, 1, 0)
    VisualsTab.BackgroundTransparency = 1
    VisualsTab.Parent = ContentFrame
    VisualsTab.Visible = false

    local visualsScroll = Instance.new("ScrollingFrame")
    visualsScroll.Name = "VisualsScroll"
    visualsScroll.Size = UDim2.new(1, 0, 1, 0)
    visualsScroll.BackgroundTransparency = 1
    visualsScroll.ScrollBarThickness = 0
    visualsScroll.CanvasSize = UDim2.new(0, 0, 0, 300)
    visualsScroll.Parent = VisualsTab

    local visualsUIList = Instance.new("UIListLayout")
    visualsUIList.Padding = UDim2.new(0, 5)
    visualsUIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    visualsUIList.Parent = visualsScroll

    createToggle(visualsScroll, "ESP", RivalsHub.Config.ESP, function(val)
        RivalsHub.Config.ESP = val
        if RivalsHub.Config.Notifications
