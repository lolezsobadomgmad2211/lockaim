if not game:IsLoaded() then game.Loaded:Wait() end

-- [ SERVICES ]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- [ SETTINGS ]
getgenv().C6ndyConfig = {
    SilentAim = true,
    TargetPart = "Head",
    FOV_Radius = 150,
    FOV_Visible = true,
    EspLines = true,
    KnockCheck = true,
    UiVisible = true,
    ToggleKey = "Insert",
    Whitelist = {},
    Blacklist = {}
}
local Config = getgenv().C6ndyConfig

-- [ INTERNAL DATA ]
local TargetPartsList = {"Head", "Torso", "HumanoidRootPart"}
local CurrentPartIndex = 1
local WhitelistInputText = ""
local BlacklistInputText = ""

-- [ CACHE & DRAWING OPTIMIZATION ]
local LinesCache = {}
local FovCircle = Drawing.new("Circle")
FovCircle.Thickness = 1
FovCircle.Color = Color3.fromRGB(255, 255, 255)
FovCircle.Filled = false
FovCircle.Transparency = 0.7

local function CreateLine()
    local Line = Drawing.new("Line")
    Line.Thickness = 1
    Line.Color = Color3.fromRGB(255, 0, 0)
    Line.Transparency = 0.8
    return Line
end

-- [ UI CONSTRUCTION ]
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "C6ndyMenuUI"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 240, 0, 420)
MainFrame.Active = true
MainFrame.Draggable = true

-- Rounded Corners for UI Stability
local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 6)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Font = Enum.Font.SourceSansBold
Title.Text = "  silent aim for c6ndy"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 6)
TitleCorner.Parent = Title

-- Reusable UI Button Factory
local function CreateButton(name, text, yPos, activeBg, callback)
    local Btn = Instance.new("TextButton")
    Btn.Name = name
    Btn.Parent = MainFrame
    Btn.BackgroundColor3 = activeBg
    Btn.Position = UDim2.new(0.05, 0, 0, yPos)
    Btn.Size = UDim2.new(0.9, 0, 0, 30)
    Btn.Font = Enum.Font.SourceSans
    Btn.Text = text
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.TextSize = 13
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 4)
    Corner.Parent = Btn
    
    Btn.MouseButton1Click:Connect(callback)
    return Btn
end

-- Reusable UI TextBox Factory
local function CreateTextBox(name, placeholder, yPos, callback)
    local Box = Instance.new("TextBox")
    Box.Name = name
    Box.Parent = MainFrame
    Box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Box.Position = UDim2.new(0.05, 0, 0, yPos)
    Box.Size = UDim2.new(0.9, 0, 0, 30)
    Box.Font = Enum.Font.SourceSans
    Box.PlaceholderText = placeholder
    Box.Text = ""
    Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.TextSize = 13
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 4)
    Corner.Parent = Box
    
    Box.FocusLost:Connect(function(enterPressed)
        callback(Box.Text, enterPressed)
    end)
    return Box
end

-- Controls Positioning
local AimToggle = CreateButton("AimToggle", "Silent Aim: ON", 45, Color3.fromRGB(40, 150, 40), function()
    Config.SilentAim = not Config.SilentAim
    AimToggle.Text = Config.SilentAim and "Silent Aim: ON" or "Silent Aim: OFF"
    AimToggle.BackgroundColor3 = Config.SilentAim and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
end)

local FovToggle = CreateButton("FovToggle", "FOV Circle: ON", 80, Color3.fromRGB(40, 150, 40), function()
    Config.FOV_Visible = not Config.FOV_Visible
    FovToggle.Text = Config.FOV_Visible and "FOV Circle: ON" or "FOV Circle: OFF"
    FovToggle.BackgroundColor3 = Config.FOV_Visible and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
end)

local EspToggle = CreateButton("EspToggle", "ESP Lines: ON", 115, Color3.fromRGB(40, 150, 40), function()
    Config.EspLines = not Config.EspLines
    EspToggle.Text = Config.EspLines and "ESP Lines: ON" or "ESP Lines: OFF"
    EspToggle.BackgroundColor3 = Config.EspLines and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
end)

local KnockToggle = CreateButton("KnockToggle", "Knock Check: ON", 150, Color3.fromRGB(40, 150, 40), function()
    Config.KnockCheck = not Config.KnockCheck
    KnockToggle.Text = Config.KnockCheck and "Knock Check: ON" or "Knock Check: OFF"
    KnockToggle.BackgroundColor3 = Config.KnockCheck and Color3.fromRGB(40, 150, 40) or Color3.fromRGB(150, 40, 40)
end)

local PartToggle = CreateButton("PartToggle", "Target: Head", 185, Color3.fromRGB(45, 45, 45), function()
    CurrentPartIndex = CurrentPartIndex + 1
    if CurrentPartIndex > #TargetPartsList then CurrentPartIndex = 1 end
    Config.TargetPart = TargetPartsList[CurrentPartIndex]
    PartToggle.Text = "Target: " .. Config.TargetPart
end)

local KeyBindButton = CreateButton("KeyBindButton", "UI Key: Insert", 220, Color3.fromRGB(45, 45, 45), function()
    KeyBindButton.Text = "Press any key..."
    local connection
    connection = UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard then
            Config.ToggleKey = input.KeyCode.Name
            KeyBindButton.Text = "UI Key: " .. Config.ToggleKey
            connection:Disconnect()
        end
    end)
end)

-- Whitelist / Blacklist Handlers
CreateTextBox("WhitelistBox", "Type user to Whitelist & Press Enter", 260, function(text, enter)
    if enter and text ~= "" then
        Config.Whitelist[text] = true
        Config.Blacklist[text] = nil
    end
end)

CreateTextBox("BlacklistBox", "Type user to Blacklist & Press Enter", 295, function(text, enter)
    if enter and text ~= "" then
        Config.Blacklist[text] = true
        Config.Whitelist[text] = nil
    end
end)

CreateButton("ClearLists", "Clear White/Black Lists", 330, Color3.fromRGB(55, 55, 55), function()
    Config.Whitelist = {}
    Config.Blacklist = {}
end)

-- [ TOGGLE UI ]
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode.Name == Config.ToggleKey then
        Config.UiVisible = not Config.UiVisible
        MainFrame.Visible = Config.UiVisible
    end
end)

-- [ CORE LOGIC WITH CRASH PREVENTION ]
-- Validates if a target is downed across common game frameworks
local function IsKnocked(player)
    if not Config.KnockCheck then return false end
    local char = player.Character
    if not char then return true end
    
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health <= 0 then return true end

    if char:FindFirstChild("KO") or char:FindFirstChild("Knocked") then return true end
    if char:GetAttribute("Knocked") == true or char:GetAttribute("Downed") == true then return true end
    
    local bodyEffects = player:FindFirstChild("Backpack") or char:FindFirstChild("BodyEffects")
    if bodyEffects and (bodyEffects:FindFirstChild("Kicked") or bodyEffects:FindFirstChild("Dead")) then return true end
    
    return false
end

local function IsValidTarget(player)
    if player == LocalPlayer then return false end
    if Config.Blacklist[player.Name] then return false end
    if next(Config.Whitelist) and not Config.Whitelist[player.Name] then return false end
    if IsKnocked(player) then return false end
    return true
end

local function GetClosestPlayer()
    local closestTarget = nil
    local maxDistance = Config.FOV_Radius
    local mousePos = UserInputService:GetMouseLocation()

    for _, player in pairs(Players:GetPlayers()) do
if IsValidTarget(player) and player.Character then
            local targetPart = player.Character:FindFirstChild(Config.TargetPart)
            if not targetPart and Config.TargetPart == "Torso" then
                targetPart = player.Character:FindFirstChild("UpperTorso") or player.Character:FindFirstChild("Torso")
            end

            if targetPart then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if distance < maxDistance then
                        closestTarget = targetPart
                        maxDistance = distance
                    end
                end
            end
        end
    end
    return closestTarget
end

-- Render loop handles visuals at precise intervals to safeguard memory allocations
RunService.Heartbeat:Connect(function()
    local mousePos = UserInputService:GetMouseLocation()
    
    -- FOV Update
    if Config.FOV_Visible and Config.SilentAim then
        FovCircle.Position = mousePos
        FovCircle.Radius = Config.FOV_Radius
        FovCircle.Visible = true
    else
        FovCircle.Visible = false
    end

    -- ESP Lines Frame-rate Independent Update
    if not Config.EspLines then
        for _, line in pairs(LinesCache) do line.Visible = false end
        return
    end

    for _, player in pairs(Players:GetPlayers()) do
        if IsValidTarget(player) and player.Character then
            local root = player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
                if onScreen then
