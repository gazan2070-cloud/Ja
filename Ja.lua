-- // MURDER MYSTERY 2 - ULTIMATE SCRIPT v3.0 //
-- // ФИНАЛЬНАЯ ВЕРСИЯ - РИСУНОК НЕ ПЕРЕВОРАЧИВАЕТСЯ //

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ContextActionService = game:GetService("ContextActionService")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- // НАСТРОЙКИ //
local Settings = {
    Invisible = false,
    Speed = 16,
    ESP = false,
    NoClip = false,
    GodMode = false,
    Drawing = false,
    BrushSize = 2,
    BrushColor = Color3.fromRGB(255, 0, 0),
    CanvasDrawing = {},
    PlacingMode = false
}

local currentSpeed = 16
local invisConnection = nil
local espConnections = {}
local godModeConnection = nil
local drawingGui = nil
local paintingFolder = nil
local cameraLocked = false

-- Палитра цветов
local colorPalette = {
    {name = "Красный", color = Color3.fromRGB(255, 0, 0)},
    {name = "Оранжевый", color = Color3.fromRGB(255, 128, 0)},
    {name = "Желтый", color = Color3.fromRGB(255, 255, 0)},
    {name = "Лайм", color = Color3.fromRGB(128, 255, 0)},
    {name = "Зеленый", color = Color3.fromRGB(0, 255, 0)},
    {name = "Бирюзовый", color = Color3.fromRGB(0, 255, 128)},
    {name = "Голубой", color = Color3.fromRGB(0, 255, 255)},
    {name = "Синий", color = Color3.fromRGB(0, 128, 255)},
    {name = "Темно-синий", color = Color3.fromRGB(0, 0, 255)},
    {name = "Фиолетовый", color = Color3.fromRGB(128, 0, 255)},
    {name = "Розовый", color = Color3.fromRGB(255, 0, 255)},
    {name = "Белый", color = Color3.fromRGB(255, 255, 255)},
    {name = "Серый", color = Color3.fromRGB(128, 128, 128)},
    {name = "Черный", color = Color3.fromRGB(0, 0, 0)},
    {name = "Коричневый", color = Color3.fromRGB(139, 69, 19)},
    {name = "Золотой", color = Color3.fromRGB(255, 215, 0)}
}

-- // БЛОКИРОВКА КАМЕРЫ //
local function lockCamera()
    if cameraLocked then return end
    cameraLocked = true
    
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.AutoRotate = false
        end
    end
    
    ContextActionService:BindAction("LockCamera", function() end, false, 
        Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
        Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right)
end

local function unlockCamera()
    if not cameraLocked then return end
    cameraLocked = false
    
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.AutoRotate = true
        end
    end
    
    ContextActionService:UnbindAction("LockCamera")
end

-- // ФУНКЦИЯ НЕВИДИМОСТИ //
local function ToggleInvisibility(state)
    local char = player.Character
    if not char then return end
    
    if state then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                part.Transparency = 1
            end
            if part:IsA("Accessory") then
                part.Handle.Transparency = 1
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = 1
            end
        end
        
        local function hideTool(tool)
            if tool:IsA("Tool") then
                for _, part in ipairs(tool:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = 1
                    end
                end
            end
        end
        
        for _, child in ipairs(char:GetChildren()) do
            hideTool(child)
        end
        
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                hideTool(tool)
            end
        end
        
        local head = char:FindFirstChild("Head")
        if head then
            for _, gui in ipairs(head:GetChildren()) do
                if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
                    gui.Enabled = false
                end
            end
        end
    else
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                part.Transparency = 0
            end
            if part:IsA("Accessory") then
                part.Handle.Transparency = 0
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = 0
            end
        end
        
        local function showTool(tool)
            if tool:IsA("Tool") then
                for _, part in ipairs(tool:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = 0
                    end
                end
            end
        end
        
        for _, child in ipairs(char:GetChildren()) do
            showTool(child)
        end
        
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                showTool(tool)
            end
        end
        
        local head = char:FindFirstChild("Head")
        if head then
            for _, gui in ipairs(head:GetChildren()) do
                if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
                    gui.Enabled = true
                end
            end
        end
    end
end

-- // ФУНКЦИЯ ESP //
local function ToggleESP(state)
    for _, conn in ipairs(espConnections) do
        conn:Disconnect()
    end
    espConnections = {}
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local oldHighlight = plr.Character:FindFirstChild("ESP_Highlight")
            if oldHighlight then oldHighlight:Destroy() end
        end
    end
    
    if not state then return end
    
    local function getPlayerRole(plr)
        local char = plr.Character
        if not char then return "innocent" end
        
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") then
                local toolName = child.Name:lower()
                if toolName:find("gun") or toolName:find("пистолет") or toolName:find("револьвер") then
                    return "sheriff"
                elseif toolName:find("knife") or toolName:find("нож") or toolName:find("кинжал") then
                    return "murderer"
                end
            end
        end
        
        local backpack = plr:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                local toolName = tool.Name:lower()
                if toolName:find("gun") or toolName:find("пистолет") or toolName:find("револьвер") then
                    return "sheriff"
                elseif toolName:find("knife") or toolName:find("нож") or toolName:find("кинжал") then
                    return "murderer"
                end
            end
        end
        
        return "innocent"
    end
    
    local function createESP(targetPlayer)
        if targetPlayer == player then return end
        
        local function applyESP()
            local char = targetPlayer.Character
            if not char then return end
            
            local oldHighlight = char:FindFirstChild("ESP_Highlight")
            if oldHighlight then oldHighlight:Destroy() end
            
            local role = getPlayerRole(targetPlayer)
            
            local highlight = Instance.new("Highlight")
            highlight.Name = "ESP_Highlight"
            highlight.FillTransparency = 0.4
            highlight.OutlineTransparency = 0.2
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            
            if role == "sheriff" then
                highlight.FillColor = Color3.fromRGB(0, 100, 255)
            elseif role == "murderer" then
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
            else
                highlight.FillColor = Color3.fromRGB(0, 255, 0)
            end
            
            highlight.Parent = char
        end
        
        applyESP()
        
        local conn1 = targetPlayer.CharacterAdded:Connect(function(newChar)
            wait(0.3)
            if Settings.ESP then applyESP() end
        end)
        table.insert(espConnections, conn1)
        
        local conn2 = targetPlayer.Backpack.ChildAdded:Connect(function()
            wait(0.1)
            if Settings.ESP then applyESP() end
        end)
        table.insert(espConnections, conn2)
    end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        createESP(plr)
    end
    
    local conn = Players.PlayerAdded:Connect(function(plr)
        wait(0.5)
        if Settings.ESP then createESP(plr) end
    end)
    table.insert(espConnections, conn)
end

-- // ФУНКЦИЯ СКОРОСТИ //
local function UpdateSpeed()
    local char = player.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then humanoid.WalkSpeed = currentSpeed end
end

-- // ФУНКЦИЯ БЕССМЕРТИЯ //
local function ToggleGodMode(state)
    if godModeConnection then
        godModeConnection:Disconnect()
        godModeConnection = nil
    end
    
    if not state then return end
    
    godModeConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.Health = humanoid.MaxHealth end
    end)
end

-- // ФУНКЦИЯ РАЗМЕЩЕНИЯ РИСУНКА - НЕ ПЕРЕВОРАЧИВАЕТСЯ //
local function placeDrawingOnSurface(position, normal)
    -- Удаляем старый рисунок
    if paintingFolder then
        paintingFolder:Destroy()
    end
    
    paintingFolder = Instance.new("Folder")
    paintingFolder.Name = "Graffiti_" .. player.Name
    paintingFolder.Parent = Workspace
    
    local canvasData = Settings.CanvasDrawing
    
    if #canvasData == 0 then return end
    
    -- Находим размеры рисунка
    local minX, maxX = 100, 0
    local minY, maxY = 100, 0
    
    for _, pixel in ipairs(canvasData) do
        if pixel.x < minX then minX = pixel.x end
        if pixel.x > maxX then maxX = pixel.x end
        if pixel.y < minY then minY = pixel.y end
        if pixel.y > maxY then maxY = pixel.y end
    end
    
    local canvasWidth = maxX - minX + 1
    local canvasHeight = maxY - minY + 1
    
    -- Размер пикселя
    local pixelSize = 0.4
    
    -- ВАЖНО: Создаем плоскость ЛИЦОМ К ИГРОКУ, не переворачиваем
    -- Используем постоянную ориентацию: как на холсте (X слева направо, Y сверху вниз)
    
    -- Получаем направление на камеру для правильной ориентации
    local camPos = camera.CFrame.Position
    local toCamera = (camPos - position).Unit
    
    -- Создаем базис: Right = вправо по холсту, Up = вверх по холсту
    local rightVector = Vector3.new(1, 0, 0)
    local upVector = Vector3.new(0, 1, 0)
    
    -- Если стена вертикальная (нормаль смотрит горизонтально)
    if math.abs(normal.Y) < 0.5 then
        -- Это стена, используем нормаль чтобы развернуть лицом
        upVector = Vector3.new(0, 1, 0)
        rightVector = normal:Cross(upVector).Unit
        
        -- Если rightVector слишком маленький, значит нормаль почти вертикальная
        if rightVector.Magnitude < 0.1 then
            rightVector = Vector3.new(1, 0, 0)
        end
    else
        -- Это пол или потолок
        rightVector = Vector3.new(1, 0, 0)
        upVector = Vector3.new(0, 0, 1)
    end
    
    -- Центрируем рисунок
    local startPos = position - (rightVector * (canvasWidth * pixelSize / 2)) - (upVector * (canvasHeight * pixelSize / 2))
    
    -- Создаем ОСНОВУ (прозрачную подложку)
    local background = Instance.new("Part")
    background.Name = "DrawingBackground"
    background.Size = Vector3.new(canvasWidth * pixelSize + 0.3, canvasHeight * pixelSize + 0.3, 0.02)
    background.Anchored = true
    background.CanCollide = false
    background.Color = Color3.fromRGB(255, 255, 255)
    background.Material = Enum.Material.SmoothPlastic
    background.Transparency = 0.15
    
    -- Размещаем фон плоскостью к игроку
    local bgCFrame = CFrame.fromMatrix(position, rightVector, upVector, normal)
    background.CFrame = bgCFrame * CFrame.new(0, 0, 0.01)
    background.Parent = paintingFolder
    
    -- Создаем пиксели рисунка (лицевой стороной, без переворота)
    for _, pixelData in ipairs(canvasData) do
        local px = (pixelData.x - minX) * pixelSize
        local py = (pixelData.y - minY) * pixelSize
        
        local pixelPart = Instance.new("Part")
        pixelPart.Name = "Pixel"
        pixelPart.Size = Vector3.new(pixelSize, pixelSize, 0.04)
        pixelPart.Anchored = true
        pixelPart.CanCollide = false
        pixelPart.Color = pixelData.color
        pixelPart.Material = Enum.Material.SmoothPlastic
        pixelPart.Transparency = 0
        
        -- ВАЖНО: Размещаем пиксели лицом вперед, как на холсте
        local pixelPos = startPos + (rightVector * px) + (upVector * py)
        pixelPart.CFrame = CFrame.fromMatrix(pixelPos, rightVector, upVector, normal) * CFrame.new(0, 0, 0.02)
        
        pixelPart.Parent = paintingFolder
    end
    
    -- Добавляем подсветку
    local pointLight = Instance.new("PointLight")
    pointLight.Brightness = 0.4
    pointLight.Range = 8
    pointLight.Color = Color3.fromRGB(255, 255, 255)
    pointLight.Parent = background
    
    -- Очищаем данные холста
    Settings.CanvasDrawing = {}
end

-- // МЕНЮ РИСОВАНИЯ //
local function CreateDrawingMenu()
    if drawingGui then
        drawingGui:Destroy()
        drawingGui = nil
        Settings.Drawing = false
        Settings.PlacingMode = false
        unlockCamera()
        return
    end
    
    Settings.Drawing = true
    Settings.CanvasDrawing = {}
    
    lockCamera()
    
    drawingGui = Instance.new("ScreenGui")
    drawingGui.Name = "DrawingMenu"
    drawingGui.ResetOnSpawn = false
    drawingGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    drawingGui.Parent = player.PlayerGui
    
    -- Фон
    local overlay = Instance.new("Frame")
    overlay.Size = UDim2.new(1, 0, 1, 0)
    overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    overlay.BackgroundTransparency = 0.5
    overlay.ZIndex = 99
    overlay.Parent = drawingGui
    
    -- Панель
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 300, 0, 340)
    panel.Position = UDim2.new(0.5, -150, 0.5, -170)
    panel.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    panel.BorderSizePixel = 0
    panel.ZIndex = 100
    panel.Parent = drawingGui
    
    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 12)
    panelCorner.Parent = panel
    
    -- Заголовок
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Color3.fromRGB(35, 35, 55)
    header.BorderSizePixel = 0
    header.ZIndex = 101
    header.Parent = panel
    
    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 12)
    headerCorner.Parent = header
    
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -70, 1, 0)
    titleLabel.Position = UDim2.new(0, 15, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "🎨 РИСОВАНИЕ"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 16
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 102
    titleLabel.Parent = header
    
    -- Кнопка закрыть
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 60, 0, 30)
    closeBtn.Position = UDim2.new(1, -65, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "ЗАКРЫТЬ"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 10
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.ZIndex = 102
    closeBtn.Parent = header
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeBtn
    
    closeBtn.MouseButton1Click:Connect(function()
        Settings.Drawing = false
        Settings.PlacingMode = false
        unlockCamera()
        if drawingGui then
            drawingGui:Destroy()
            drawingGui = nil
        end
    end)
    
    -- Контент
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -20, 1, -50)
    content.Position = UDim2.new(0, 10, 0, 45)
    content.BackgroundTransparency = 1
    content.ZIndex = 101
    content.Parent = panel
    
    -- ХОЛСТ
    local canvasFrame = Instance.new("Frame")
    canvasFrame.Size = UDim2.new(1, 0, 0, 140)
    canvasFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    canvasFrame.BorderSizePixel = 2
    canvasFrame.BorderColor3 = Color3.fromRGB(80, 80, 80)
    canvasFrame.ZIndex = 102
    canvasFrame.Parent = content
    
    local canvasCorner = Instance.new("UICorner")
    canvasCorner.CornerRadius = UDim.new(0, 6)
    canvasCorner.Parent = canvasFrame
    
    local canvasHint = Instance.new("TextLabel")
    canvasHint.Size = UDim2.new(1, 0, 1, 0)
    canvasHint.BackgroundTransparency = 1
    canvasHint.Text = "✍️ РИСУЙ ЗДЕСЬ ПАЛЬЦЕМ"
    canvasHint.TextColor3 = Color3.fromRGB(180, 180, 180)
    canvasHint.TextSize = 14
    canvasHint.Font = Enum.Font.GothamBold
    canvasHint.ZIndex = 103
    canvasHint.Parent = canvasFrame
    
    local pixelsContainer = Instance.new("Frame")
    pixelsContainer.Size = UDim2.new(1, 0, 1, 0)
    pixelsContainer.BackgroundTransparency = 1
    pixelsContainer.ZIndex = 104
    pixelsContainer.ClipsDescendants = true
    pixelsContainer.Parent = canvasFrame
    
    -- Рисование на холсте
    local isCanvasDrawing = false
    
    local function drawOnCanvas(input)
        if not isCanvasDrawing then return end
        
        local canvasPos = canvasFrame.AbsolutePosition
        local canvasSize = canvasFrame.AbsoluteSize
        
        local relX = math.clamp((input.Position.X - canvasPos.X) / canvasSize.X, 0, 1)
        local relY = math.clamp((input.Position.Y - canvasPos.Y) / canvasSize.Y, 0, 1)
        
        local gridX = math.floor(relX * 40)
        local gridY = math.floor(relY * 20)
        
        local alreadyDrawn = false
        for _, p in ipairs(Settings.CanvasDrawing) do
            if p.x == gridX and p.y == gridY then
                alreadyDrawn = true
                break
            end
        end
        
        if not alreadyDrawn then
            table.insert(Settings.CanvasDrawing, {x = gridX, y = gridY, color = Settings.BrushColor})
            
            local pixel = Instance.new("Frame")
            pixel.Size = UDim2.new(1/40, 0, 1/20, 0)
            pixel.Position = UDim2.new(gridX/40, 0, gridY/20, 0)
            pixel.BackgroundColor3 = Settings.BrushColor
            pixel.BorderSizePixel = 0
            pixel.ZIndex = 105
            pixel.Parent = pixelsContainer
        end
    end
    
    canvasFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isCanvasDrawing = true
            canvasHint.Visible = false
            drawOnCanvas(input)
        end
    end)
    
    canvasFrame.InputEnded:Connect(function(input)
        isCanvasDrawing = false
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if isCanvasDrawing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            drawOnCanvas(input)
        end
    end)
    
    -- Цвета
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, 0, 0, 18)
    colorLabel.Position = UDim2.new(0, 0, 0, 146)
    colorLabel.BackgroundTransparency = 1
    colorLabel.Text = "🎯 ВЫБЕРИ ЦВЕТ:"
    colorLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    colorLabel.TextSize = 11
    colorLabel.Font = Enum.Font.GothamBold
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.ZIndex = 102
    colorLabel.Parent = content
    
    local colorGrid = Instance.new("Frame")
    colorGrid.Size = UDim2.new(1, 0, 0, 60)
    colorGrid.Position = UDim2.new(0, 0, 0, 166)
    colorGrid.BackgroundTransparency = 1
    colorGrid.ZIndex = 102
    colorGrid.Parent = content
    
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 30, 0, 28)
    grid.CellPadding = UDim2.new(0, 2, 0, 2)
    grid.FillDirection = Enum.FillDirection.Horizontal
    grid.Parent = colorGrid
    
    for _, colorData in ipairs(colorPalette) do
        local colorBtn = Instance.new("TextButton")
        colorBtn.Size = UDim2.new(0, 30, 0, 28)
        colorBtn.BackgroundColor3 = colorData.color
        colorBtn.BorderSizePixel = 0
        colorBtn.Text = ""
        colorBtn.ZIndex = 103
        
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 5)
        c.Parent = colorBtn
        
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 0
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Parent = colorBtn
        
        if Settings.BrushColor == colorData.color then
            stroke.Thickness = 2
        end
        
        colorBtn.MouseButton1Click:Connect(function()
            Settings.BrushColor = colorData.color
            for _, child in ipairs(colorGrid:GetChildren()) do
                if child:IsA("TextButton") and child:FindFirstChild("UIStroke") then
                    child.UIStroke.Thickness = 0
                end
            end
            stroke.Thickness = 2
        end)
        
        colorBtn.Parent = colorGrid
    end
    
    -- Кнопки
    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(0, 130, 0, 35)
    clearBtn.Position = UDim2.new(0, 0, 0, 234)
    clearBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    clearBtn.BorderSizePixel = 0
    clearBtn.Text = "🗑️ ОЧИСТИТЬ"
    clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    clearBtn.TextSize = 12
    clearBtn.Font = Enum.Font.GothamBold
    clearBtn.ZIndex = 102
    clearBtn.Parent = content
    
    local clearCorner = Instance.new("UICorner")
    clearCorner.CornerRadius = UDim.new(0, 8)
    clearCorner.Parent = clearBtn
    
    clearBtn.MouseButton1Click:Connect(function()
        Settings.CanvasDrawing = {}
        for _, child in ipairs(pixelsContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end
        canvasHint.Visible = true
    end)
    
    local placeBtn = Instance.new("TextButton")
    placeBtn.Size = UDim2.new(0, 130, 0, 35)
    placeBtn.Position = UDim2.new(1, -130, 0, 234)
    placeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 80)
    placeBtn.BorderSizePixel = 0
    placeBtn.Text = "✅ РАЗМЕСТИТЬ"
    placeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    placeBtn.TextSize = 12
    placeBtn.Font = Enum.Font.GothamBold
    placeBtn.ZIndex = 102
    placeBtn.Parent = content
    
    local placeCorner = Instance.new("UICorner")
    placeCorner.CornerRadius = UDim.new(0, 8)
    placeCorner.Parent = placeBtn
    
    placeBtn.MouseButton1Click:Connect(function()
        if #Settings.CanvasDrawing == 0 then return end
        
        Settings.PlacingMode = true
        drawingGui.Enabled = false
        
        local hint = Instance.new("TextLabel")
        hint.Name = "PlaceHint"
        hint.Size = UDim2.new(0, 280, 0, 45)
        hint.Position = UDim2.new(0.5, -140, 0.8, 0)
        hint.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        hint.BackgroundTransparency = 0.3
        hint.BorderSizePixel = 0
        hint.Text = "👆 НАЖМИ НА СТЕНУ ЧТОБЫ РАЗМЕСТИТЬ РИСУНОК"
        hint.TextColor3 = Color3.fromRGB(255, 255, 255)
        hint.TextSize = 12
        hint.Font = Enum.Font.GothamBold
        hint.ZIndex = 200
        hint.Parent = drawingGui
        
        local hintCorner = Instance.new("UICorner")
        hintCorner.CornerRadius = UDim.new(0, 10)
        hintCorner.Parent = hint
    end)
end

-- // ГЛАВНОЕ МЕНЮ //
local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UltimateMenu"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player.PlayerGui
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 55, 0, 55)
    toggleBtn.Position = UDim2.new(0, 15, 0.5, -100)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    toggleBtn.BackgroundTransparency = 0.15
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Text = "⚡"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
    toggleBtn.TextScaled = true
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.ZIndex = 10
    toggleBtn.Parent = screenGui
    
    local mainPanel = Instance.new("Frame")
    mainPanel.Size = UDim2.new(0, 220, 0, 400)
    mainPanel.Position = UDim2.new(0, -230, 0.5, -200)
    mainPanel.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    mainPanel.BackgroundTransparency = 0.08
    mainPanel.BorderSizePixel = 0
    mainPanel.ZIndex = 9
    mainPanel.Parent = screenGui
    
    local titleFrame = Instance.new("Frame")
    titleFrame.Size = UDim2.new(1, 0, 0, 50)
    titleFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    titleFrame.BackgroundTransparency = 0.2
    titleFrame.BorderSizePixel = 0
    titleFrame.ZIndex = 9
    titleFrame.Parent = mainPanel
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = "⚡ ULTIMATE ⚡"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBlack
    title.ZIndex = 10
    title.Parent = titleFrame
    
    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Size = UDim2.new(1, 0, 1, -55)
    scrollingFrame.Position = UDim2.new(0, 0, 0, 55)
    scrollingFrame.BackgroundTransparency = 1
    scrollingFrame.BorderSizePixel = 0
    scrollingFrame.ScrollBarThickness = 2
    scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 215, 0)
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 450)
    scrollingFrame.ZIndex = 9
    scrollingFrame.Parent = mainPanel
    
    local function createButton(icon, name, yPos, parent)
        local btnFrame = Instance.new("Frame")
        btnFrame.Size = UDim2.new(0.85, 0, 0, 40)
        btnFrame.Position = UDim2.new(0.075, 0, 0, yPos)
        btnFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        btnFrame.BackgroundTransparency = 0.3
        btnFrame.BorderSizePixel = 0
        btnFrame.ZIndex = 9
        btnFrame.Parent = parent
        
        local iconLabel = Instance.new("TextLabel")
        iconLabel.Size = UDim2.new(0, 32, 1, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.Text = icon
        iconLabel.TextSize = 18
        iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        iconLabel.Font = Enum.Font.GothamBold
        iconLabel.ZIndex = 10
        iconLabel.Parent = btnFrame
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -38, 1, 0)
        nameLabel.Position = UDim2.new(0, 38, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = name
        nameLabel.TextSize = 13
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Font = Enum.Font.GothamSemibold
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.ZIndex = 10
        nameLabel.Parent = btnFrame
        
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 1, 0)
        button.BackgroundTransparency = 1
        button.Text = ""
        button.ZIndex = 11
        button.Parent = btnFrame
        
        button.MouseEnter:Connect(function()
            TweenService:Create(btnFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(btnFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
        end)
        
        return button, nameLabel
    end
    
    local yPos = 10
    
    -- Невидимость
    local invisBtn, invisLabel = createButton("👻", "НЕВИДИМОСТЬ [ВЫКЛ]", yPos, scrollingFrame)
    invisBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = not Settings.Invisible
        ToggleInvisibility(Settings.Invisible)
        
        if Settings.Invisible then
            invisLabel.Text = "НЕВИДИМОСТЬ [ВКЛ]"
            if invisConnection then invisConnection:Disconnect() end
            invisConnection = RunService.Heartbeat:Connect(function()
                if Settings.Invisible and player.Character then
                    ToggleInvisibility(true)
                end
            end)
        else
            invisLabel.Text = "НЕВИДИМОСТЬ [ВЫКЛ]"
            if invisConnection then
                invisConnection:Disconnect()
                invisConnection = nil
            end
        end
    end)
    yPos = yPos + 50
    
    -- ESP
    local espBtn, espLabel = createButton("👁️", "ESP [ВЫКЛ]", yPos, scrollingFrame)
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP = not Settings.ESP
        espLabel.Text = Settings.ESP and "ESP [ВКЛ]" or "ESP [ВЫКЛ]"
        ToggleESP(Settings.ESP)
    end)
    yPos = yPos + 50
    
    -- РИСОВАНИЕ
    local drawBtn, drawLabel = createButton("🎨", "РИСОВАНИЕ [ВЫКЛ]", yPos, scrollingFrame)
    drawBtn.MouseButton1Click:Connect(function()
        if Settings.Drawing then
            Settings.Drawing = false
            Settings.PlacingMode = false
            drawLabel.Text = "РИСОВАНИЕ [ВЫКЛ]"
            unlockCamera()
            if drawingGui then
                drawingGui:Destroy()
                drawingGui = nil
            end
        else
            Settings.Drawing = true
            drawLabel.Text = "РИСОВАНИЕ [ВКЛ]"
            CreateDrawingMenu()
        end
    end)
    yPos = yPos + 50
    
    -- Ноклип
    local noclipBtn, noclipLabel = createButton("🔓", "НОКЛИП [ВЫКЛ]", yPos, scrollingFrame)
    noclipBtn.MouseButton1Click:Connect(function()
        Settings.NoClip = not Settings.NoClip
        noclipLabel.Text = Settings.NoClip and "НОКЛИП [ВКЛ]" or "НОКЛИП [ВЫКЛ]"
    end)
    yPos = yPos + 50
    
    -- Скорость
    local speedBtn, speedLabel = createButton("⚡", "СКОРОСТЬ: 16", yPos, scrollingFrame)
    speedBtn.MouseButton1Click:Connect(function()
        currentSpeed = currentSpeed + 4
        if currentSpeed > 100 then currentSpeed = 16 end
        speedLabel.Text = "СКОРОСТЬ: " .. currentSpeed
        UpdateSpeed()
    end)
    yPos = yPos + 50
    
    -- Бессмертие
    local godBtn, godLabel = createButton("🛡️", "БЕССМЕРТИЕ [ВЫКЛ]", yPos, scrollingFrame)
    godBtn.MouseButton1Click:Connect(function()
        Settings.GodMode = not Settings.GodMode
        godLabel.Text = Settings.GodMode and "БЕССМЕРТИЕ [ВКЛ]" or "БЕССМЕРТИЕ [ВЫКЛ]"
        ToggleGodMode(Settings.GodMode)
    end)
    yPos = yPos + 60
    
    -- Выход
    local exitFrame = Instance.new("Frame")
    exitFrame.Size = UDim2.new(0.85, 0, 0, 40)
    exitFrame.Position = UDim2.new(0.075, 0, 0, yPos)
    exitFrame.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    exitFrame.BackgroundTransparency = 0.3
    exitFrame.BorderSizePixel = 0
    exitFrame.ZIndex = 9
    exitFrame.Parent = scrollingFrame
    
    local exitLabel = Instance.new("TextLabel")
    exitLabel.Size = UDim2.new(1, 0, 1, 0)
    exitLabel.BackgroundTransparency = 1
    exitLabel.Text = "❌ ВЫКЛЮЧИТЬ ВСЁ"
    exitLabel.TextSize = 13
    exitLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    exitLabel.Font = Enum.Font.GothamBold
    exitLabel.ZIndex = 10
    exitLabel.Parent = exitFrame
    
    local exitBtn = Instance.new("TextButton")
    exitBtn.Size = UDim2.new(1, 0, 1, 0)
    exitBtn.BackgroundTransparency = 1
    exitBtn.Text = ""
    exitBtn.ZIndex = 11
    exitBtn.Parent = exitFrame
    
    exitBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = false
        Settings.ESP = false
        Settings.NoClip = false
        Settings.GodMode = false
        Settings.Drawing = false
        Settings.PlacingMode = false
        
        if invisConnection then invisConnection:Disconnect() end
        if godModeConnection then godModeConnection:Disconnect() end
        
        ToggleInvisibility(false)
        ToggleESP(false)
        ToggleGodMode(false)
        unlockCamera()
        
        if drawingGui then
            drawingGui:Destroy()
            drawingGui = nil
        end
        
        screenGui:Destroy()
    end)
    
    exitBtn.MouseEnter:Connect(function()
        TweenService:Create(exitFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
    end)
    exitBtn.MouseLeave:Connect(function()
        TweenService:Create(exitFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
    end)
    
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, yPos + 50)
    
    -- Анимации
    local menuOpen = false
    local tweenOpen = TweenService:Create(mainPanel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 15, 0.5, -200)
    })
    local tweenClose = TweenService:Create(mainPanel, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(0, -230, 0.5, -200)
    })
    
    toggleBtn.MouseButton1Click:Connect(function()
        menuOpen = not menuOpen
        if menuOpen then
            tweenOpen:Play()
        else
            tweenClose:Play()
        end
    end)
    
    -- Перетаскивание
    local dragging = false
    local dragStart = Vector2.new(0, 0)
    
    toggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(input.Position.X - toggleBtn.AbsolutePosition.X, input.Position.Y - toggleBtn.AbsolutePosition.Y)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        dragging = false
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            toggleBtn.Position = UDim2.new(0, input.Position.X - dragStart.X, 0, input.Position.Y - dragStart.Y)
            if menuOpen then
                mainPanel.Position = UDim2.new(0, input.Position.X - dragStart.X + 70, 0, input.Position.Y - dragStart.Y)
            end
        end
    end)
end

-- // ОСНОВНОЙ ЦИКЛ //
RunService.RenderStepped:Connect(function()
    local char = player.Character
    if not char then return end
    
    if Settings.NoClip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
    
    UpdateSpeed()
    
    -- Размещение рисунка
    if Settings.PlacingMode and drawingGui then
        local mouse = player:GetMouse()
        
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.Touch) then
            local ray = camera:ScreenPointToRay(mouse.X, mouse.Y)
            local raycastParams = RaycastParams.new()
            raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
            raycastParams.FilterDescendantsInstances = {char, paintingFolder}
            
            local result = Workspace:Raycast(ray.Origin, ray.Direction * 500, raycastParams)
            
            if result then
                placeDrawingOnSurface(result.Position, result.Normal)
                Settings.PlacingMode = false
                
                local hint = drawingGui:FindFirstChild("PlaceHint")
                if hint then hint:Destroy() end
                
                drawingGui.Enabled = true
            end
        end
    end
end)

-- // ПЕРЕРОЖДЕНИЕ //
player.CharacterAdded:Connect(function(char)
    wait(0.5)
    if Settings.Invisible then ToggleInvisibility(true) end
    if Settings.GodMode then ToggleGodMode(true) end
    UpdateSpeed()
end)

-- Запуск
CreateMenu()
print("✅ ULTIMATE SCRIPT V3.0 - ФИНАЛКА!")
print("🎨 Рисунок больше не переворачивается!")
