local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local playerGui = LocalPlayer.PlayerGui

-- ========== ПЕРЕМЕННЫЕ ==========
local flyEnabled = false
local flySpeed = 50
local flyBV = nil
local flyGyro = nil
local isMenuOpen = false

local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local rootPart = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart")
local humanoid = char:FindFirstChild("Humanoid") or char:WaitForChild("Humanoid")

-- ========== СОЗДАЁМ GUI ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobileFlyGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- ========== ИКОНКА OPEN MENU (КРУГЛАЯ) ==========
local menuButton = Instance.new("ImageButton")
menuButton.Size = UDim2.new(0, 60, 0, 60)
menuButton.Position = UDim2.new(1, -75, 0, 15)
menuButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
menuButton.BackgroundTransparency = 0.2
menuButton.Image = "rbxassetid://1234567890" -- Можно сменить на свою иконку
menuButton.ImageColor3 = Color3.fromRGB(255, 255, 255)
menuButton.ImageTransparency = 0.3
menuButton.Parent = screenGui

-- Делаем круглым
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = menuButton

-- Текст на иконке
local menuLabel = Instance.new("TextLabel")
menuLabel.Size = UDim2.new(1, 0, 1, 0)
menuLabel.BackgroundTransparency = 1
menuLabel.Text = "📱"
menuLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
menuLabel.TextSize = 28
menuLabel.Font = Enum.Font.GothamBold
menuLabel.Parent = menuButton

-- Подпись под иконкой
local subLabel = Instance.new("TextLabel")
subLabel.Size = UDim2.new(0, 70, 0, 20)
subLabel.Position = UDim2.new(1, -82, 0, 78)
subLabel.BackgroundTransparency = 1
subLabel.Text = "OPEN MENU"
subLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
subLabel.TextSize = 10
subLabel.Font = Enum.Font.GothamSemibold
subLabel.TextScaled = true
subLabel.Parent = screenGui

-- ========== ГЛАВНОЕ МЕНЮ (СКРЫТО) ==========
local menuFrame = Instance.new("Frame")
menuFrame.Size = UDim2.new(0, 220, 0, 320)
menuFrame.Position = UDim2.new(0.5, -110, 0.5, -160)
menuFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
menuFrame.BackgroundTransparency = 0.15
menuFrame.Visible = false
menuFrame.Active = true
menuFrame.Draggable = true
menuFrame.Parent = screenGui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.Text = "✈️ FLY CONTROL"
title.TextColor3 = Color3.fromRGB(0, 200, 255)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.BackgroundTransparency = 1
title.Parent = menuFrame

-- Кнопка закрыть меню (крестик)
local closeMenu = Instance.new("TextButton")
closeMenu.Size = UDim2.new(0, 30, 0, 30)
closeMenu.Position = UDim2.new(1, -35, 0, 8)
closeMenu.Text = "✕"
closeMenu.TextColor3 = Color3.fromRGB(255, 50, 50)
closeMenu.TextSize = 18
closeMenu.BackgroundTransparency = 1
closeMenu.Parent = menuFrame
closeMenu.MouseButton1Click:Connect(function()
    toggleMenu()
end)

-- ========== ФУНКЦИЯ ОТКРЫТИЯ/ЗАКРЫТИЯ МЕНЮ ==========
local function toggleMenu()
    isMenuOpen = not isMenuOpen
    menuFrame.Visible = isMenuOpen
    
    -- Анимация иконки
    local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    if isMenuOpen then
        TweenService:Create(menuButton, tweenInfo, {BackgroundTransparency = 0.5}):Play()
        TweenService:Create(menuButton, tweenInfo, {Size = UDim2.new(0, 70, 0, 70)}):Play()
    else
        TweenService:Create(menuButton, tweenInfo, {BackgroundTransparency = 0.2}):Play()
        TweenService:Create(menuButton, tweenInfo, {Size = UDim2.new(0, 60, 0, 60)}):Play()
    end
end

menuButton.MouseButton1Click:Connect(toggleMenu)

-- ========== СОЗДАНИЕ КНОПОК В МЕНЮ ==========
local function createMenuButton(text, y, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 16
    btn.Font = Enum.Font.GothamSemibold
    btn.BackgroundColor3 = color or Color3.fromRGB(30, 30, 50)
    btn.BackgroundTransparency = 0.3
    btn.Parent = menuFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        callback()
        -- Меняем цвет при нажатии
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.6}):Play()
        task.wait(0.1)
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.3}):Play()
    end)
    
    return btn
end

-- ========== КНОПКА: ВКЛ/ВЫКЛ ПОЛЁТ ==========
local flyButtonText = "✈️ ВЗЛЕТЕТЬ"
local flyButton
flyButton = createMenuButton(flyButtonText, 60, function()
    flyEnabled = not flyEnabled
    if flyEnabled then
        flyButton.Text = "🛬 СЕСТЬ"
        flyButton.BackgroundColor3 = Color3.fromRGB(0, 200, 50)
        startFly()
    else
        flyButton.Text = "✈️ ВЗЛЕТЕТЬ"
        flyButton.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
        stopFly()
    end
end, Color3.fromRGB(30, 30, 50))

-- ========== КНОПКА: SPEED + ==========
local speedValue = 50
local speedButton
speedButton = createMenuButton("⚡ SPEED: " .. speedValue, 115, function()
    speedValue = speedValue + 10
    if speedValue > 150 then speedValue = 50 end
    speedButton.Text = "⚡ SPEED: " .. speedValue
    if flyEnabled then
        -- Обновляем скорость в полёте
    end
end, Color3.fromRGB(50, 50, 100))

-- ========== КНОПКА: WALLHACK ==========
local wallhackEnabled = false
local wallButton
wallButton = createMenuButton("👁️ WALLHACK OFF", 170, function()
    wallhackEnabled = not wallhackEnabled
    wallButton.Text = wallhackEnabled and "👁️ WALLHACK ON" or "👁️ WALLHACK OFF"
    wallButton.BackgroundColor3 = wallhackEnabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(30, 30, 50)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            for _, part in ipairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.LocalTransparencyModifier = wallhackEnabled and 0.25 or 0
                end
            end
        end
    end
end, Color3.fromRGB(30, 30, 50))

-- ========== КНОПКА: FLING ==========
local flingEnabled = false
local flingButton
flingButton = createMenuButton("💥 FLING OFF", 225, function()
    flingEnabled = not flingEnabled
    flingButton.Text = flingEnabled and "💥 FLING ON" or "💥 FLING OFF"
    flingButton.BackgroundColor3 = flingEnabled and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(30, 30, 50)
    
    if flingEnabled then
        setupFling()
    end
end, Color3.fromRGB(30, 30, 50))

-- ========== КНОПКА: NOCLIP ==========
local noclipEnabled = false
local noclipButton
noclipButton = createMenuButton("🌀 NOCLIP OFF", 280, function()
    noclipEnabled = not noclipEnabled
    noclipButton.Text = noclipEnabled and "🌀 NOCLIP ON" or "🌀 NOCLIP OFF"
    noclipButton.BackgroundColor3 = noclipEnabled and Color3.fromRGB(100, 0, 150) or Color3.fromRGB(30, 30, 50)
end, Color3.fromRGB(30, 30, 50))

-- ========== ФУНКЦИИ ПОЛЁТА ==========
function startFly()
    char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    rootPart = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart")
    humanoid = char:FindFirstChild("Humanoid") or char:WaitForChild("Humanoid")
    
    if not rootPart or not humanoid then return end
    
    humanoid.PlatformStand = true
    humanoid.AutoRotate = false
    
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e7, 1e7, 1e7)
    flyBV.Velocity = Vector3.new(0, 0, 0)
    flyBV.Parent = rootPart
    
    flyGyro = Instance.new("BodyGyro")
    flyGyro.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
    flyGyro.CFrame = rootPart.CFrame
    flyGyro.Parent = rootPart
    
    -- Запускаем обновление движения
    RunService.Heartbeat:Connect(function()
        if not flyEnabled or not rootPart or not rootPart.Parent then
            return
        end
        
        -- Читаем джойстик (левая сторона экрана)
        local moveDir = humanoid.MoveDirection
        
        -- Преобразуем в мировые координаты
        local forward = Camera.CFrame.LookVector * Vector3.new(1, 0, 1)
        local right = Camera.CFrame.RightVector * Vector3.new(1, 0, 1)
        
        local move = Vector3.new(0, 0, 0)
        if moveDir.Magnitude > 0.1 then
            move = (right * moveDir.X) + (forward * -moveDir.Z)
            move = Vector3.new(move.X, 0, move.Z)
            
            if move.Magnitude > 0 then
                move = move.Unit * speedValue
            end
        end
        
        -- Вертикальное управление (свайп вверх/вниз по правой части)
        -- Используем Touch для высоты
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            move = move + Vector3.new(0, speedValue * 0.5, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            move = move - Vector3.new(0, speedValue * 0.5, 0)
        end
        
        flyBV.Velocity = move
        flyGyro.CFrame = Camera.CFrame
    end)
end

function stopFly()
    flyEnabled = false
    if humanoid then
        humanoid.PlatformStand = false
        humanoid.AutoRotate = true
    end
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyGyro then flyGyro:Destroy() flyGyro = nil end
end

-- ========== ФУНКЦИЯ FLING ==========
function setupFling()
    char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Touched:Connect(function(hit)
                if not flingEnabled then return end
                local target = Players:GetPlayerFromCharacter(hit.Parent)
                if target and target ~= LocalPlayer then
                    local root = hit.Parent:FindFirstChild("HumanoidRootPart")
                    if root then
                        local dir = (root.Position - part.Position).Unit
                        local bv = Instance.new("BodyVelocity")
                        bv.MaxForce = Vector3.new(1e7, 1e7, 1e7)
                        bv.Velocity = dir * 4000 + Vector3.new(0, 2000, 0)
                        bv.Parent = root
                        task.delay(0.3, function() bv:Destroy() end)
                    end
                end
            end)
        end
    end
end

-- ========== NOCLIP LOOP ==========
RunService.Heartbeat:Connect(function()
    if noclipEnabled then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- ========== ОБРАБОТКА ПЕРЕРОЖДЕНИЯ ==========
LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.5)
    char = newChar
    rootPart = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart")
    humanoid = char:FindFirstChild("Humanoid") or char:WaitForChild("Humanoid")
    
    if flyEnabled then
        stopFly()
        task.wait(0.3)
        startFly()
    end
    
    if flingEnabled then
        setupFling()
    end
end)
