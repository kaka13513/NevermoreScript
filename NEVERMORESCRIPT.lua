--[[
    NEVERMORESCRIPT — Ультрахак для MM2
    ESP, Aimbot, KillAll, SpeedHack, NoClip, Infinite Jump
    Минималистичный HUD: чёрный фон, белый текст
]]--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Настройки
local SETTINGS = {
    ESP = false,
    SpeedHack = false,
    SpeedValue = 30,
    InfiniteJump = false,
    NoClip = false,
    Aimbot = false,
    KillAllKey = Enum.KeyCode.K,
}

-- Получение роли
local function getRole(plr)
    local folder = workspace:FindFirstChild("PlayerData")
    if folder then
        local data = folder:FindFirstChild(plr.Name)
        if data then
            local roleObj = data:FindFirstChild("Role")
            if roleObj and roleObj:IsA("StringValue") then
                return roleObj.Value
            end
        end
    end
    local role = plr:FindFirstChild("Role")
    if role and role:IsA("StringValue") then
        return role.Value
    end
    return "Innocent"
end

-- ========== GUI (ЧЁРНЫЙ ФОН, БЕЛЫЙ ТЕКСТ) ==========
local Gui = Instance.new("ScreenGui")
Gui.Name = "NEVERMORE"
Gui.ResetOnSpawn = false
Gui.Parent = Player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 260)
MainFrame.Position = UDim2.new(1, -210, 0, 10)
MainFrame.BackgroundColor3 = Color3.new(0, 0, 0)        -- чисто чёрный
MainFrame.BackgroundTransparency = 0                    -- без прозрачности
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = Gui

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 24)
Title.BackgroundTransparency = 1
Title.Text = "NEVERMORE"
Title.TextColor3 = Color3.new(1, 1, 1)                 -- белый
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

-- Роли
local SheriffLabel = Instance.new("TextLabel")
SheriffLabel.Size = UDim2.new(1, -10, 0, 20)
SheriffLabel.Position = UDim2.new(0, 5, 0, 30)
SheriffLabel.BackgroundTransparency = 1
SheriffLabel.Text = "Шериф: ?"
SheriffLabel.TextColor3 = Color3.new(1, 1, 1)
SheriffLabel.Font = Enum.Font.Gotham
SheriffLabel.TextSize = 12
SheriffLabel.TextXAlignment = Enum.TextXAlignment.Left
SheriffLabel.Parent = MainFrame

local MurdererLabel = Instance.new("TextLabel")
MurdererLabel.Size = UDim2.new(1, -10, 0, 20)
MurdererLabel.Position = UDim2.new(0, 5, 0, 50)
MurdererLabel.BackgroundTransparency = 1
MurdererLabel.Text = "Убийца: ?"
MurdererLabel.TextColor3 = Color3.new(1, 1, 1)
MurdererLabel.Font = Enum.Font.Gotham
MurdererLabel.TextSize = 12
MurdererLabel.TextXAlignment = Enum.TextXAlignment.Left
MurdererLabel.Parent = MainFrame

local InnocentsLabel = Instance.new("TextLabel")
InnocentsLabel.Size = UDim2.new(1, -10, 0, 20)
InnocentsLabel.Position = UDim2.new(0, 5, 0, 70)
InnocentsLabel.BackgroundTransparency = 1
InnocentsLabel.Text = "Мирные: ..."
InnocentsLabel.TextColor3 = Color3.new(1, 1, 1)
InnocentsLabel.Font = Enum.Font.Gotham
InnocentsLabel.TextSize = 12
InnocentsLabel.TextXAlignment = Enum.TextXAlignment.Left
InnocentsLabel.Parent = MainFrame

-- Разделитель
local Sep = Instance.new("Frame")
Sep.Size = UDim2.new(1, -10, 0, 1)
Sep.Position = UDim2.new(0, 5, 0, 95)
Sep.BackgroundColor3 = Color3.new(1, 1, 1)             -- белая линия
Sep.BorderSizePixel = 0
Sep.Parent = MainFrame

-- Функция создания переключателя (чёрно-белый стиль)
local function createToggle(name, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 24)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)   -- тёмно-серый (выкл)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = MainFrame

    local enabled = false
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        btn.Text = name .. (enabled and ": ON" or ": OFF")
        btn.BackgroundColor3 = enabled and Color3.new(0, 0, 0) or Color3.new(0.2, 0.2, 0.2)
        callback(enabled)
    end)
    return btn
end

-- Кнопка Kill All
local KillAllBtn = Instance.new("TextButton")
KillAllBtn.Size = UDim2.new(1, -10, 0, 30)
KillAllBtn.Position = UDim2.new(0, 5, 0, 230)
KillAllBtn.BackgroundColor3 = Color3.new(0.5, 0, 0)    -- тёмно-красный
KillAllBtn.Text = "KILL ALL [K]"
KillAllBtn.TextColor3 = Color3.new(1, 1, 1)
KillAllBtn.Font = Enum.Font.GothamBold
KillAllBtn.TextSize = 13
KillAllBtn.BorderSizePixel = 0
KillAllBtn.Parent = MainFrame
KillAllBtn.Visible = false

-- Обновление HUD
local function updateHUD()
    local myRole = getRole(Player)
    local sheriff, murderer, innocents = "", "", {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local role = getRole(plr)
        if role == "Sheriff" then
            sheriff = plr.Name
        elseif role == "Murderer" then
            murderer = plr.Name
        else
            table.insert(innocents, plr.Name)
        end
    end
    SheriffLabel.Text = "Шериф: " .. (sheriff ~= "" and sheriff or "Нет")
    MurdererLabel.Text = "Убийца: " .. (murderer ~= "" and murderer or "Нет")
    InnocentsLabel.Text = "Мирные: " .. (#innocents > 0 and table.concat(innocents, ", ") or "Нет")
    KillAllBtn.Visible = (myRole == "Murderer")
end

-- ========== ESP ==========
local espFolder = Instance.new("Folder")
espFolder.Name = "ESP_Highlights"
espFolder.Parent = workspace

local function updateESP()
    for _, obj in ipairs(espFolder:GetChildren()) do obj:Destroy() end
    if not SETTINGS.ESP then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == Player then continue end
        local char = plr.Character
        if not char then continue end
        local role = getRole(plr)
        local hl = Instance.new("Highlight")
        hl.Name = plr.Name
        hl.FillColor = role == "Sheriff" and Color3.fromRGB(100,150,255) or role == "Murderer" and Color3.fromRGB(255,80,80) or Color3.fromRGB(150,255,150)
        hl.OutlineColor = Color3.new(1,1,1)
        hl.FillTransparency = 0.4
        hl.Adornee = char
        hl.Parent = espFolder
    end
end

-- ========== SpeedHack ==========
local speedConnection
local function updateSpeedHack()
    if speedConnection then speedConnection:Disconnect(); speedConnection = nil end
    if Player.Character and Player.Character:FindFirstChild("Humanoid") then
        if SETTINGS.SpeedHack then
            Player.Character.Humanoid.WalkSpeed = SETTINGS.SpeedValue
            speedConnection = Player.Character.Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if SETTINGS.SpeedHack then Player.Character.Humanoid.WalkSpeed = SETTINGS.SpeedValue end
            end)
        else
            Player.Character.Humanoid.WalkSpeed = 16
        end
    end
end

-- ========== Infinite Jump ==========
local jumpConnection
local function updateInfiniteJump()
    if jumpConnection then jumpConnection:Disconnect(); jumpConnection = nil end
    if not SETTINGS.InfiniteJump then return end
    jumpConnection = RunService.Heartbeat:Connect(function()
        local char = Player.Character
        if not char then return end
        local hum = char:FindFirstChild("Humanoid")
        if hum and hum:GetState() == Enum.HumanoidStateType.Landed then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

-- ========== NoClip ==========
local noclipConnection
local function updateNoClip()
    if noclipConnection then noclipConnection:Disconnect(); noclipConnection = nil end
    if not SETTINGS.NoClip then return end
    noclipConnection = RunService.Stepped:Connect(function()
        local char = Player.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)
end

-- ========== Aimbot (Шериф) ==========
local aimbotConnection, lastShot = nil, 0
local function updateAimbot()
    if aimbotConnection then aimbotConnection:Disconnect(); aimbotConnection = nil end
    if not SETTINGS.Aimbot then return end
    local remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("ShootGun")
    if not remote then return end
    aimbotConnection = RunService.Heartbeat:Connect(function()
        if getRole(Player) ~= "Sheriff" then return end
        local murd = nil
        for _, plr in ipairs(Players:GetPlayers()) do
            if getRole(plr) == "Murderer" and plr.Character and plr.Character:FindFirstChild("Head") then
                murd = plr; break
            end
        end
        if not murd then return end
        local head = murd.Character.Head
        if tick() - lastShot > 0.5 then
            lastShot = tick()
            remote:FireServer(head.Position)
        end
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
    end)
end

-- ========== Kill All (Убийца) ==========
local function killAll()
    if getRole(Player) ~= "Murderer" then return end
    local remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Stab")
    if not remote then return end
    local targets = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
            table.insert(targets, plr)
        end
    end
    for _, target in ipairs(targets) do
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        local myRoot = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        if tRoot and myRoot then
            myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2)
            task.wait(0.05)
            remote:FireServer(target.Character.Head.Position)
            task.wait(0.1)
        end
    end
end

-- Кнопка и клавиша Kill All
KillAllBtn.MouseButton1Click:Connect(killAll)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == SETTINGS.KillAllKey and getRole(Player) == "Murderer" then
        killAll()
    end
end)

-- Создаём переключатели (сдвинуты, чтобы не перекрывать Kill All)
createToggle("ESP", 105, function(on) SETTINGS.ESP = on; updateESP() end)
createToggle("Speed", 135, function(on) SETTINGS.SpeedHack = on; updateSpeedHack() end)
createToggle("InfJump", 165, function(on) SETTINGS.InfiniteJump = on; updateInfiniteJump() end)
createToggle("NoClip", 195, function(on) SETTINGS.NoClip = on; updateNoClip() end)
createToggle("Aimbot", 225, function(on) SETTINGS.Aimbot = on; updateAimbot() end)

-- Переподключение при респавне
Player.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    updateSpeedHack()
    updateInfiniteJump()
    updateNoClip()
    updateAimbot()
end)

-- Периодическое обновление
coroutine.wrap(function()
    while task.wait(1) do
        updateHUD()
        updateESP()
    end
end)()

-- Первичный запуск
updateHUD()
updateESP()
if Player.Character then
    updateSpeedHack()
    updateInfiniteJump()
    updateNoClip()
    updateAimbot()
end

print("NEVERMORESCRIPT загружен!")
