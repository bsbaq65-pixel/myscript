-- OS-01 HOMELANDER SCRIPT (Delta Mobile) - ЧАСТЬ 1/3
-- Настройки + Переменные

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- ========== НАСТРОЙКИ ==========
local Settings = {
    ESP = {
        ShowHomelander = true,
        ShowPlayers = true,
        ShowVial = true,
        ShowName = true,
        ShowDistance = true,
        ShowHealth = true
    },
    Aimbot = {
        Enabled = true,
        OnlyIfHomelander = true,
        Smoothness = 0.2,
        FOV = 250,
        AimPart = "Head"
    },
    AutoShoot = {
        Enabled = false
    },
    TeleportToVial = {
        Enabled = true
    },
    InfiniteVial = {
        Enabled = true
    }
}

-- ========== ПЕРЕМЕННЫЕ ==========
local espFolder = nil
local currentTarget = nil
local isHomelander = false
local vialParts = {}
local lastShootTime = 0
local menuOpen = true
local dragging = false
local dragStart = nil
local dragStartPos = nil
-- OS-01 HOMELANDER SCRIPT (Delta Mobile) - ЧАСТЬ 2/3
-- Функции: ESP, Aimbot, Vial, Бесконечная V

local function findVialParts()
    vialParts = {}
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and (v.Name:lower():find("vial") or v.Name:lower():find("serum") or v.Name:lower():find("сыворот")) then
            table.insert(vialParts, v)
        end
        if v:IsA("Model") and (v.Name:lower():find("vial") or v.Name:lower():find("serum")) then
            for _, part in pairs(v:GetDescendants()) do
                if part:IsA("BasePart") then
                    table.insert(vialParts, part)
                end
            end
        end
    end
end

local function updateRole()
    local char = player.Character
    if not char then return end
    if char:FindFirstChild("LaserAbility") or char:FindFirstChild("HeatVision") or char:FindFirstChild("LaserEyes") then
        isHomelander = true
    else
        isHomelander = false
    end
    if char:FindFirstChild("Humanoid") then
        local displayName = char.Humanoid.DisplayName or ""
        if displayName:lower():find("homelander") or displayName:lower():find("хоумлендер") then
            isHomelander = true
        end
    end
end

local function infiniteVial()
    if not Settings.InfiniteVial.Enabled then return end
    local char = player.Character
    if not char then return end
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("NumberValue") and (v.Name:lower():find("timer") or v.Name:lower():find("time") or v.Name:lower():find("duration")) then
            pcall(function() v.Value = math.huge end)
        end
        if v:IsA("BoolValue") and (v.Name:lower():find("active") or v.Name:lower():find("enabled")) then
            pcall(function() v.Value = true end)
        end
    end
    local coreGui = CoreGui
    for _, v in pairs(coreGui:GetDescendants()) do
        if v:IsA("TextLabel") and (v.Text:lower():find("сек") or v.Text:lower():find("sec")) then
            pcall(function() v.Text = "∞ сек" end)
        end
    end
end

local function createESP()
    if espFolder then espFolder:Destroy() end
    espFolder = Instance.new("Folder")
    espFolder.Name = "OS01_HomelanderESP"
    espFolder.Parent = CoreGui
    
    RunService.RenderStepped:Connect(function()
        updateRole()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player then
                local char = plr.Character
                if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                    local head = char:FindFirstChild("Head")
                    if not head then goto continue end
                    
                    local isTargetHomelander = false
                    if char:FindFirstChild("LaserAbility") or char:FindFirstChild("HeatVision") then
                        isTargetHomelander = true
                    end
                    
                    local showESP = false
                    if isTargetHomelander and Settings.ESP.ShowHomelander then
                        showESP = true
                    elseif isHomelander and Settings.ESP.ShowPlayers then
                        showESP = true
                    end
                    
                    if not showESP then goto continue end
                    
                    local screenPos, onScreen = Camera:WorldToScreenPoint(head.Position)
                    if not onScreen then goto continue end
                    
                    local espFrame = espFolder:FindFirstChild(plr.Name)
                    if not espFrame then
                        espFrame = Instance.new("Frame")
                        espFrame.Name = plr.Name
                        espFrame.Size = UDim2.new(0, 80, 0, 100)
                        espFrame.BackgroundTransparency = 0.6
                        espFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                        espFrame.BorderSizePixel = 2
                        espFrame.BorderColor3 = isTargetHomelander and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 100)
                        espFrame.Parent = espFolder
                        
                        local nameLabel = Instance.new("TextLabel")
                        nameLabel.Name = "Name"
                        nameLabel.Size = UDim2.new(1, 0, 0, 20)
                        nameLabel.BackgroundTransparency = 1
                        nameLabel.Font = Enum.Font.GothamBold
                        nameLabel.TextSize = 12
                        nameLabel.TextColor3 = isTargetHomelander and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 255)
                        nameLabel.Parent = espFrame
                        
                        local healthBar = Instance.new("Frame")
                        healthBar.Name = "HealthBar"
                        healthBar.Size = UDim2.new(1, 0, 0, 4)
                        healthBar.Position = UDim2.new(0, 0, 1, -4)
                        healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                        healthBar.Parent = espFrame
                    end
                    
                    local espFrame = espFolder[plr.Name]
                    local yOffset = -50
                    espFrame.Position = UDim2.new(0, screenPos.X - 40, 0, screenPos.Y + yOffset)
                    espFrame.Visible = true
                    
                    if Settings.ESP.ShowName and espFrame:FindFirstChild("Name") then
                        local name = plr.Name
                        if isTargetHomelander then
                            name = "👑 " .. name .. " (HOMELANDER)"
                        end
                        if Settings.ESP.ShowDistance then
                            local dist = (char.HumanoidRootPart.Position - (player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position or Vector3.new(0,0,0))).Magnitude
                            name = name .. " [" .. math.floor(dist) .. "m]"
                        end
                        espFrame.Name.Text = name
                    end
                    
                    if Settings.ESP.ShowHealth and espFrame:FindFirstChild("HealthBar") then
                        local health = char.Humanoid.Health / char.Humanoid.MaxHealth
                        espFrame.HealthBar.Size = UDim2.new(health, 0, 0, 4)
                        espFrame.HealthBar.BackgroundColor3 = Color3.fromRGB(0, 255 * health, 0)
                    end
                    
                    ::continue::
                end
            end
        end
        
        if Settings.ESP.ShowVial then
            findVialParts()
            for _, part in pairs(vialParts) do
                if part and part.Parent then
                    local screenPos, onScreen = Camera:WorldToScreenPoint(part.Position)
                    if onScreen then
                        local vialFrame = espFolder:FindFirstChild("Vial_" .. part.Name)
                        if not vialFrame then
                            vialFrame = Instance.new("Frame")
                            vialFrame.Name = "Vial_" .. part.Name
                            vialFrame.Size = UDim2.new(0, 20, 0, 20)
                            vialFrame.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
                            vialFrame.BackgroundTransparency = 0.3
                            vialFrame.BorderSizePixel = 2
                            vialFrame.BorderColor3 = Color3.fromRGB(255, 200, 0)
                            vialFrame.Parent = espFolder
                            
                            local vialLabel = Instance.new("TextLabel")
                            vialLabel.Name = "Label"
                            vialLabel.Size = UDim2.new(1, 0, 0, 20)
                            vialLabel.Position = UDim2.new(0, 0, 1, 0)
                            vialLabel.Text = "🧪 V"
                            vialLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
                            vialLabel.BackgroundTransparency = 1
                            vialLabel.Font = Enum.Font.GothamBold
                            vialLabel.TextSize = 10
                            vialLabel.Parent = vialFrame
                        end
                        vialFrame.Position = UDim2.new(0, screenPos.X - 10, 0, screenPos.Y - 10)
                        vialFrame.Visible = true
                    end
                end
            end
        end
    end)
end

local function teleportToVial()
    if not Settings.TeleportToVial.Enabled then return end
    findVialParts()
    local closest = nil
    local closestDist = math.huge
    for _, part in pairs(vialParts) do
        if part and part.Parent then
            local dist = (part.Position - (player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position or Vector3.new(0,0,0))).Magnitude
            if dist < closestDist then
                closestDist = dist
                closest = part
            end
        end
    end
    if closest and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        player.Character.HumanoidRootPart.CFrame = CFrame.new(closest.Position + Vector3.new(0, 3, 0))
    end
end

local function updateAimbot()
    if not Settings.Aimbot.Enabled then return end
    if Settings.Aimbot.OnlyIfHomelander and not isHomelander then return end
    
    local bestTarget = nil
    local bestDist = Settings.Aimbot.FOV
    local camera = Camera
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local aimPart = char:FindFirstChild(Settings.Aimbot.AimPart) or char:FindFirstChild("Head")
                if aimPart then
                    local screenPos, onScreen = camera:WorldToScreenPoint(aimPart.Position)
                    if onScreen then
                        local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            bestTarget = aimPart
                        end
                    end
                end
            end
        end
    end
    
    if bestTarget then
        currentTarget = bestTarget
        local screenPos = camera:WorldToScreenPoint(bestTarget.Position)
        local targetScreen = Vector2.new(screenPos.X, screenPos.Y)
        local currentScreen = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
        local delta = (targetScreen - currentScreen) * Settings.Aimbot.Smoothness
        camera.CFrame = camera.CFrame * CFrame.new(delta.X/1000, -delta.Y/1000, 0)
    else
        currentTarget = nil
    end
end

local function autoShoot()
    if not Settings.AutoShoot.Enabled then return end
    if not isHomelander then return end
    if not currentTarget then return end
    local now = tick()
    if now - lastShootTime < 0.1 then return end
    lastShootTime = now
    pcall(function() mouse1click() end)
end
-- OS-01 HOMELANDER SCRIPT (Delta Mobile) - ЧАСТЬ 3/3
-- Меню + Запуск

local function createDraggableMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "OS01_HomelanderMenu"
    screenGui.Parent = CoreGui
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    local menuFrame = Instance.new("Frame")
    menuFrame.Size = UDim2.new(0, 220, 0, 320)
    menuFrame.Position = UDim2.new(0.5, -110, 0.3, 0)
    menuFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    menuFrame.BackgroundTransparency = 0.15
    menuFrame.BorderSizePixel = 2
    menuFrame.BorderColor3 = Color3.fromRGB(255, 0, 0)
    menuFrame.Parent = screenGui
    
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 35)
    titleBar.BackgroundColor3 = Color3.fromRGB(30, 0, 0)
    titleBar.BackgroundTransparency = 0.3
    titleBar.Parent = menuFrame
    
    local titleText = Instance.new("TextLabel")
    titleText.Size = UDim2.new(1, -40, 1, 0)
    titleText.Position = UDim2.new(0, 10, 0, 0)
    titleText.Text = "⚡ HOMELANDER ⚡"
    titleText.TextColor3 = Color3.fromRGB(255, 0, 0)
    titleText.BackgroundTransparency = 1
    titleText.Font = Enum.Font.GothamBold
    titleText.TextSize = 14
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Parent = titleBar
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 30, 1, 0)
    toggleBtn.Position = UDim2.new(1, -35, 0, 0)
    toggleBtn.Text = "▼"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.BackgroundTransparency = 1
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 14
    toggleBtn.Parent = titleBar
    
    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, 0, 1, -35)
    contentFrame.Position = UDim2.new(0, 0, 0, 35)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = menuFrame
    
    local function createToggleButton(name, text, yPos, settingPath)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 200, 0, 30)
        btn.Position = UDim2.new(0.5, -100, 0, yPos)
        btn.Text = text .. ": ON"
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        btn.Parent = contentFrame
        
        local isOn = true
        btn.MouseButton1Click:Connect(function()
            isOn = not isOn
            btn.Text = text .. ": " .. (isOn and "ON" or "OFF")
            btn.BackgroundColor3 = isOn and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
            local parts = {}
            for part in string.gmatch(settingPath, "[^%.]+") do
                table.insert(parts, part)
            end
            local current = Settings
            for i = 1, #parts - 1 do
                current = current[parts[i]]
            end
            current[parts[#parts]] = isOn
        end)
        return btn
    end
    
    createToggleButton("Aimbot", "🎯 Aimbot", 10, "Aimbot.Enabled")
    createToggleButton("AutoShoot", "🔫 AutoShoot", 45, "AutoShoot.Enabled")
    createToggleButton("ESP", "👁️ ESP", 80, "ESP.ShowPlayers")
    createToggleButton("Vial ESP", "🧪 Vial ESP", 115, "ESP.ShowVial")
    createToggleButton("Inf V", "♾️ Infinite V", 150, "InfiniteVial.Enabled")
    createToggleButton("Teleport V", "🚀 Teleport V", 185, "TeleportToVial.Enabled")
    
    local fovLabel = Instance.new("TextLabel")
    fovLabel.Size = UDim2.new(0, 200, 0, 20)
    fovLabel.Position = UDim2.new(0.5, -100, 0, 220)
    fovLabel.Text = "📏 FOV: " .. Settings.Aimbot.FOV
    fovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    fovLabel.BackgroundTransparency = 1
    fovLabel.TextSize = 11
    fovLabel.Parent = contentFrame
    
    local fovMinus = Instance.new("TextButton")
    fovMinus.Size = UDim2.new(0, 60, 0, 25)
    fovMinus.Position = UDim2.new(0.5, -100, 0, 245)
    fovMinus.Text = "-10"
    fovMinus.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
    fovMinus.TextColor3 = Color3.new(1,1,1)
    fovMinus.Font = Enum.Font.Gotham
    fovMinus.TextSize = 12
    fovMinus.Parent = contentFrame
    
    local fovPlus = Instance.new("TextButton")
    fovPlus.Size = UDim2.new(0, 60, 0, 25)
    fovPlus.Position = UDim2.new(0.5, 40, 0, 245)
    fovPlus.Text = "+10"
    fovPlus.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
    fovPlus.TextColor3 = Color3.new(1,1,1)
    fovPlus.Font = Enum.Font.Gotham
    fovPlus.TextSize = 12
    fovPlus.Parent = contentFrame
    
    fovMinus.MouseButton1Click:Connect(function()
        Settings.Aimbot.FOV = math.max(50, Settings.Aimbot.FOV - 10)
        fovLabel.Text = "📏 FOV: " .. Settings.Aimbot.FOV
    end)
    
    fovPlus.MouseButton1Click:Connect(function()
        Settings.Aimbot.FOV = math.min(350, Settings.Aimbot.FOV + 10)
        fovLabel.Text = "📏 FOV: " .. Settings.Aimbot.FOV
    end)
    
    local roleLabel = Instance.new("TextLabel")
    roleLabel.Size = UDim2.new(0, 200, 0, 20)
    roleLabel.Position = UDim2.new(0.5, -100, 0, 280)
    roleLabel.Text = "👤 Роль: Игрок"
    roleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    roleLabel.BackgroundTransparency = 1
    roleLabel.TextSize = 11
    roleLabel.Parent = contentFrame
    
    local function startDragging(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            dragStartPos = menuFrame.Position
        end
    end
    
    local function updateDragging(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            menuFrame.Position = UDim2.new(
                dragStartPos.X.Scale,
                dragStartPos.X.Offset + delta.X,
                dragStartPos.Y.Scale,
                dragStartPos.Y.Offset + delta.Y
            )
        end
    end
    
    local function stopDragging(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end
    
    titleBar.InputBegan:Connect(startDragging)
    titleBar.InputChanged:Connect(updateDragging)
    titleBar.InputEnded:Connect(stopDragging)
    menuFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            startDragging(input)
        end
    end)
    menuFrame.InputChanged:Connect(updateDragging)
    menuFrame.InputEnded:Connect(stopDragging)
    
    local collapsed = false
    toggleBtn.MouseButton1Click:Connect(function()
        collapsed = not collapsed
        toggleBtn.Text = collapsed and "▶" or "▼"
        if collapsed then
            contentFrame.Visible = false
            menuFrame.Size = UDim2.new(0, 220, 0, 35)
        else
            contentFrame.Visible = true
            menuFrame.Size = UDim2.new(0, 220, 0, 320)
        end
    end)
    
    task.spawn(function()
        while true do
            task.wait(0.5)
            updateRole()
            if isHomelander then
                roleLabel.Text = "⚡ Роль: ХОУМЛЕНДЕР"
                roleLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
            else
                roleLabel.Text = "👤 Роль: Игрок"
                roleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
        end
    end)
    
    return screenGui
end

-- ========== ХОТКЕИ ==========
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F then
        teleportToVial()
    end
end)

-- ========== ЗАПУСК ==========
createDraggableMenu()
createESP()

RunService.RenderStepped:Connect(function()
    updateAimbot()
    if Settings.AutoShoot.Enabled then
        autoShoot()
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if Settings.InfiniteVial.Enabled then
            pcall(infiniteVial)
        end
    end
end)

print("⚡ OS-01 HOMELANDER SCRIPT ЗАГРУЖЕН!")
print("📱 Меню можно ПЕРЕТАСКИВАТЬ за заголовок")
print("▼ Стрелка в заголовке — свернуть/развернуть")
print("🎯 F — Телепорт к сыворотке V")
