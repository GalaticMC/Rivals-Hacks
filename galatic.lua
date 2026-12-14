-- Rivals Hub (Stable Build)
-- Fixes: ChatSpam loop duplication, ESP respawn handling, AutoRespawn timing, UI layout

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
    ActiveLoops = {} -- Track active loops to prevent duplicates
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ChatService = game:GetService("Chat")

local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- UI SETUP
-- ==========================================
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

-- UI Helper: Create Toggle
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

-- ==========================================
-- TAB CONTENT
-- ==========================================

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
    if RivalsHub.Config.Notifications then warn("[RivalsHub] ESP: " .. tostring(val)) end
    -- Apply immediately
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hl = p.Character:FindFirstChild("RivalsHub_ESP")
            if hl then
                hl.Enabled = val
            end
        end
    end
end)

-- Settings Tab
local SettingsTab = Instance.new("Frame")
SettingsTab.Name = "SettingsTab"
SettingsTab.Size = UDim2.new(1, 0, 1, 0)
SettingsTab.BackgroundTransparency = 1
SettingsTab.Parent = ContentFrame
SettingsTab.Visible = false

local settingsScroll = Instance.new("ScrollingFrame")
settingsScroll.Name = "SettingsScroll"
settingsScroll.Size = UDim2.new(1, 0, 1, 0)
settingsScroll.BackgroundTransparency = 1
settingsScroll.ScrollBarThickness = 0
settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 300)
settingsScroll.Parent = SettingsTab

local settingsUIList = Instance.new("UIListLayout")
settingsUIList.Padding = UDim2.new(0, 5)
settingsUIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
settingsUIList.Parent = settingsScroll

createToggle(settingsScroll, "Notifications", RivalsHub.Config.Notifications, function(val)
    RivalsHub.Config.Notifications = val
end)

createToggle(settingsScroll, "Log Actions", RivalsHub.Config.LogActions, function(val)
    RivalsHub.Config.LogActions = val
end)

createToggle(settingsScroll, "Chat Spam", RivalsHub.Config.ChatSpam, function(val)
    RivalsHub.Config.ChatSpam = val
    if RivalsHub.Config.Notifications then warn("[RivalsHub] Chat Spam: " .. tostring(val)) end
    -- Handle loop start/stop
    if val and not RivalsHub.ActiveLoops.ChatSpam then
        RivalsHub.ActiveLoops.ChatSpam = true
        task.spawn(function()
            while RivalsHub.Config.ChatSpam do
                if LocalPlayer and LocalPlayer.Character then
                    ChatService:Say(RivalsHub.Config.SpamMessage)
                end
                task.wait(RivalsHub.Config.SpamInterval)
            end
            RivalsHub.ActiveLoops.ChatSpam = false
        end)
    end
end)

-- Tab Switching
for i, btn in ipairs(TabButtons) do
    btn.MouseButton1Click:Connect(function()
        for j, tab in ipairs(Tabs) do
            local tabFrame = ContentFrame:FindFirstChild(tab .. "Tab")
            if tabFrame then
                tabFrame.Visible = (tab == btn.Name:sub(1, -3))
            end
        end
    end)
end

-- ==========================================
-- CORE LOGIC
-- ==========================================

-- ESP Function
local function applyESP(player, char)
    if player == LocalPlayer or not char then return end
    if char:FindFirstChild("RivalsHub_ESP") then
        char:FindFirstChild("RivalsHub_ESP").Enabled = RivalsHub.Config.ESP
        return
    end
    
    local hl = Instance.new("Highlight")
    hl.Name = "RivalsHub_ESP"
    hl.FillColor = player.Team and player.Team.TeamColor and player.Team.TeamColor.Color or Color3.fromRGB(255, 0, 0)
    hl.OutlineColor = hl.FillColor
    hl.Enabled = RivalsHub.Config.ESP
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char
    
    char:AncestryChanged(function(newParent)
        if newParent ~= workspace then
            hl:Destroy()
        end
    end)
end

-- Initialize ESP for existing players
for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then
        applyESP(p, p.Character)
    end
end

-- Connect new players
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char)
        applyESP(player, char)
    end)
    if player.Character then
        applyESP(player, player.Character)
    end
end)

-- Auto Respawn
LocalPlayer.CharacterAdded:Connect(function(newChar)
    if not RivalsHub.Config.AutoRespawn then return end
    task.wait(RivalsHub.Config.RespawnTime)
    local hr = newChar:FindFirstChild("Humanoid")
    if hr and hr.Health > 0 then
        if RivalsHub.Config.LogActions then
            warn("[RivalsHub] Auto Respawn triggered.")
        end
        hr.Health = 0
    end
end)

-- Anti AFK
task.spawn(function()
    while true do
        if RivalsHub.Config.AntiAFK then
            local char = LocalPlayer.Character
            if char then
                local hr = char:FindFirstChildOfClass("Humanoid")
                if hr then
                    -- Simulate movement input to prevent AFK kick
                    hr:Move(Vector3.new(0, 0, 0))
                end
            end
        end
        task.wait(0.5)
    end
end)

-- Auto Farm & Auto PvP (Placeholders for now)
task.spawn(function()
    while true do
        if RivalsHub.Config.AutoFarm then
            -- Add farm logic here
        end
        if RivalsHub.Config.AutoPvP then
            -- Add PvP logic here
        end
        task.wait(1)
    end
end)

print("[RivalsHub] Loaded successfully. Stable Build.")
