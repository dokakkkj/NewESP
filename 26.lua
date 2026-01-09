-- ESP 2D com Box, Traceline, Name, Health, Team Check e Skeleton
-- Interface Moderna com Toggle Animado e Botão Externo

-- Configurações
local ESP = {
    Enabled = true,
    BoxEnabled = true,
    TraceEnabled = false,
    NameEnabled = true,
    HealthEnabled = true,
    SkeletonEnabled = true,
    TeamCheckEnabled = false,
    
    -- Cores
    BoxColor = Color3.fromRGB(255, 0, 0),
    TraceColor = Color3.fromRGB(0, 255, 0),
    NameColor = Color3.fromRGB(255, 255, 255),
    SkeletonColor = Color3.fromRGB(255, 255, 255),
    HealthColorGradient = true,
    
    -- Configurações visuais
    BoxThickness = 1,
    TraceThickness = 1,
    SkeletonThickness = 1,
    NameSize = 10,
    HealthSize = 12,
    TraceFrom = "Bottom",
}

-- Serviços
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

--======================== BOTÃO EXTERNO DE TOGGLE =========================--

local toggleButtonGui = Instance.new("ScreenGui")
toggleButtonGui.Name = "ESP_Toggle_Button"
toggleButtonGui.ResetOnSpawn = false
toggleButtonGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function()
    toggleButtonGui.Parent = game:GetService("CoreGui")
end)
if toggleButtonGui.Parent ~= game:GetService("CoreGui") then
    toggleButtonGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0, 120, 0, 45)
toggleButton.Position = UDim2.new(1, -130, 0, 20)
toggleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
toggleButton.Text = ""
toggleButton.AutoButtonColor = false
toggleButton.Parent = toggleButtonGui
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 10)

-- Borda RGB
local toggleButtonBorder = Instance.new("Frame")
toggleButtonBorder.Size = UDim2.new(1, 0, 1, 0)
toggleButtonBorder.Position = UDim2.new(0, 0, 0, 0)
toggleButtonBorder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
toggleButtonBorder.Parent = toggleButton
Instance.new("UICorner", toggleButtonBorder).CornerRadius = UDim.new(0, 10)

local toggleButtonRainbow = Instance.new("UIGradient")
toggleButtonRainbow.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.15, Color3.fromRGB(255, 128, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 128, 255)),
    ColorSequenceKeypoint.new(0.82, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
})
toggleButtonRainbow.Parent = toggleButtonBorder

local toggleButtonInner = Instance.new("Frame")
toggleButtonInner.Size = UDim2.new(1, -6, 1, -6)
toggleButtonInner.Position = UDim2.new(0, 3, 0, 3)
toggleButtonInner.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
toggleButtonInner.Parent = toggleButtonBorder
Instance.new("UICorner", toggleButtonInner).CornerRadius = UDim.new(0, 8)

local toggleButtonIcon = Instance.new("TextLabel")
toggleButtonIcon.Size = UDim2.new(1, 0, 1, 0)
toggleButtonIcon.Position = UDim2.new(0, 0, 0, 0)
toggleButtonIcon.BackgroundTransparency = 1
toggleButtonIcon.Text = "⚙️ MenuESP"
toggleButtonIcon.Font = Enum.Font.GothamBold
toggleButtonIcon.TextSize = 16
toggleButtonIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButtonIcon.Parent = toggleButtonInner

-- Animação RGB contínua
RunService.Heartbeat:Connect(function(dt)
    toggleButtonRainbow.Rotation = (toggleButtonRainbow.Rotation + dt * 60) % 360
end)

-- Função para corrigir posicionamento ao redimensionar a tela
local function updateButtonPosition()
    local cam = workspace.CurrentCamera
    if cam then
        local viewportSize = cam.ViewportSize
        
        -- Posição segura: canto superior direito
        local safeX = viewportSize.X - 130
        local safeY = 20
        
        -- Aplicar posição
        toggleButton.Position = UDim2.new(0, safeX, 0, safeY)
    end
end

-- Chamar inicialmente
task.wait(0.1)
updateButtonPosition()

-- Atualizar quando a tela mudar de tamanho
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait(0.1)
    updateButtonPosition()
end)

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateButtonPosition)

-- Drag para o botão externo
do
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local isClick = false
    local clickStartTime = 0
    
    local function updateDrag(input)
        if dragging and dragInput and input == dragInput then
            local delta = input.Position - dragStart
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            
            -- Limitar para não sair da tela
            local cam = workspace.CurrentCamera
            if cam then
                local screenSize = cam.ViewportSize
                newX = math.clamp(newX, 0, screenSize.X - 120)
                newY = math.clamp(newY, 0, screenSize.Y - 45)
            end
            
            toggleButton.Position = UDim2.new(0, newX, 0, newY)
        end
    end
    
    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            
            clickStartTime = tick()
            isClick = true
            
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = toggleButton.Position
            
            task.wait(0.2)
            if dragging and (tick() - clickStartTime) > 0.2 then
                isClick = false
            end
        end
    end
    
    local function endDrag(input)
        if dragInput and input == dragInput then
            local wasClick = isClick and (tick() - clickStartTime) < 0.2
            
            dragging = false
            dragInput = nil
            
            if wasClick then
                toggleButton.Position = startPos
            end
        end
    end
    
    toggleButton.InputBegan:Connect(beginDrag)
    toggleButton.InputEnded:Connect(endDrag)
    toggleButton.InputChanged:Connect(updateDrag)
    UIS.InputChanged:Connect(updateDrag)
end

--======================== GUI PRINCIPAL =========================--

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ESP_GUI_Modern"
screenGui.ResetOnSpawn = false

pcall(function()
    screenGui.Parent = game:GetService("CoreGui")
end)
if screenGui.Parent ~= game:GetService("CoreGui") then
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local GUI_WIDTH = 250
local TITLE_HEIGHT = 25
local PADDING = 8
local BUTTON_HEIGHT = 35
local TOTAL_BUTTONS = 7
local GUI_INNER_HEIGHT = TITLE_HEIGHT + PADDING * 2 + (BUTTON_HEIGHT + PADDING) * TOTAL_BUTTONS
local GUI_OUTER_HEIGHT = GUI_INNER_HEIGHT + 20

local mainGuiFrame = Instance.new("Frame")
mainGuiFrame.Name = "MainFrame"
mainGuiFrame.Size = UDim2.new(0, GUI_WIDTH, 0, GUI_OUTER_HEIGHT)
mainGuiFrame.AnchorPoint = Vector2.new(1, 0)
mainGuiFrame.Position = UDim2.new(0.62, 0, 0.1, -15)
mainGuiFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
mainGuiFrame.BorderSizePixel = 0
mainGuiFrame.Parent = screenGui
Instance.new("UICorner", mainGuiFrame).CornerRadius = UDim.new(0, 12)

local borderFrame = Instance.new("Frame")
borderFrame.Size = UDim2.new(1, 0, 1, 0)
borderFrame.Position = UDim2.new(0, 0, 0, 0)
borderFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
borderFrame.Parent = mainGuiFrame
Instance.new("UICorner", borderFrame).CornerRadius = UDim.new(0, 12)

local rainbowGradient = Instance.new("UIGradient")
rainbowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.15, Color3.fromRGB(255, 128, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 128, 255)),
    ColorSequenceKeypoint.new(0.82, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 255)),
})
rainbowGradient.Parent = borderFrame

RunService.Heartbeat:Connect(function(dt)
    rainbowGradient.Rotation = (rainbowGradient.Rotation + dt * 60) % 360
end)

local innerFrame = Instance.new("Frame")
innerFrame.Size = UDim2.new(1, -6, 1, -6)
innerFrame.Position = UDim2.new(0, 3, 0, 3)
innerFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
innerFrame.Parent = borderFrame
Instance.new("UICorner", innerFrame).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, TITLE_HEIGHT)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.Text = "⚡ ESP MENU "
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
titleLabel.Parent = innerFrame
Instance.new("UICorner", titleLabel).CornerRadius = UDim.new(0, 8)

-- Drag mobile + pc para GUI principal
do
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local hasMoved = false
    
    local function updateDrag(input)
        if dragging and dragInput and input == dragInput then
            local delta = input.Position - dragStart
            
            if not hasMoved and (math.abs(delta.X) > 5 or math.abs(delta.Y) > 5) then
                hasMoved = true
            end
            
            if hasMoved then
                mainGuiFrame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end
    end
    
    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = mainGuiFrame.Position
            hasMoved = false
        end
    end
    
    local function endDrag(input)
        if dragInput and input == dragInput then
            dragging = false
            dragInput = nil
            hasMoved = false
        end
    end
    
    titleLabel.InputBegan:Connect(beginDrag)
    titleLabel.InputEnded:Connect(endDrag)
    titleLabel.InputChanged:Connect(updateDrag)
    UIS.InputChanged:Connect(updateDrag)
end

-- Toggle do GUI principal
local guiVisible = true
local isAnimating = false

toggleButton.MouseButton1Click:Connect(function()
    if isAnimating then return end
    isAnimating = true
    
    local originalPosition = toggleButton.Position
    
    guiVisible = not guiVisible
    mainGuiFrame.Visible = guiVisible
    
    local targetColor = guiVisible and Color3.fromRGB(20, 20, 28) or Color3.fromRGB(35, 35, 50)
    
    TweenService:Create(toggleButtonInner, TweenInfo.new(0.2), {
        BackgroundColor3 = targetColor
    }):Play()
    
    TweenService:Create(toggleButton, TweenInfo.new(0.1), {
        Size = UDim2.new(0, 110, 0, 40)
    }):Play()
    
    task.wait(0.1)
    
    TweenService:Create(toggleButton, TweenInfo.new(0.1), {
        Size = UDim2.new(0, 120, 0, 45)
    }):Play()
    
    toggleButton.Position = originalPosition
    
    task.wait(0.1)
    isAnimating = false
end)

-- Efeito hover (brilho) para o botão
toggleButton.MouseEnter:Connect(function()
    if not isAnimating then
        TweenService:Create(toggleButtonInner, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        }):Play()
    end
end)

toggleButton.MouseLeave:Connect(function()
    if not isAnimating then
        local currentColor = guiVisible and Color3.fromRGB(20, 20, 28) or Color3.fromRGB(35, 35, 50)
        TweenService:Create(toggleButtonInner, TweenInfo.new(0.2), {
            BackgroundColor3 = currentColor
        }):Play()
    end
end)

--======================== FUNÇÕES DE TOGGLE =========================--

local function CreateToggleButton(name, yPosition, defaultState, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -PADDING*2, 0, BUTTON_HEIGHT)
    btn.Position = UDim2.new(0, PADDING, 0, yPosition)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    btn.AutoButtonColor = false
    btn.Parent = innerFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local btnText = Instance.new("TextLabel")
    btnText.Size = UDim2.new(1, -65, 1, 0)
    btnText.Position = UDim2.new(0, 10, 0, 0)
    btnText.Text = name .. ": OFF"
    btnText.Font = Enum.Font.GothamBold
    btnText.TextSize = 14
    btnText.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnText.BackgroundTransparency = 1
    btnText.TextXAlignment = Enum.TextXAlignment.Left
    btnText.Parent = btn
    
    local toggleTrack = Instance.new("Frame")
    toggleTrack.Size = UDim2.new(0, 53, 0, 25)
    toggleTrack.Position = UDim2.new(1, -8, 0.5, 0)
    toggleTrack.AnchorPoint = Vector2.new(1, 0.5)
    toggleTrack.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    toggleTrack.Parent = btn
    Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(1, 0)
    
    local toggleCircle = Instance.new("Frame")
    toggleCircle.Size = UDim2.new(0, 18, 0, 18)
    toggleCircle.Position = UDim2.new(0, 4, 0.5, 0)
    toggleCircle.AnchorPoint = Vector2.new(0, 0.5)
    toggleCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    toggleCircle.Parent = toggleTrack
    Instance.new("UICorner", toggleCircle).CornerRadius = UDim.new(1, 0)
    
    local state = defaultState
    
    local function UpdateToggle(active)
        local trackColor = active and Color3.fromRGB(60, 180, 60) or Color3.fromRGB(100, 100, 100)
        local posOff = 4
        local posOn = toggleTrack.AbsoluteSize.X - toggleCircle.AbsoluteSize.X - 4
        local finalX = active and posOn or posOff
        
        TweenService:Create(toggleTrack, TweenInfo.new(0.25), {
            BackgroundColor3 = trackColor
        }):Play()
        
        TweenService:Create(toggleCircle, TweenInfo.new(0.25), {
            Position = UDim2.new(0, finalX, 0.5, 0)
        }):Play()
        
        btnText.Text = active and name .. ": ON" or name .. ": OFF"
    end
    
    btn.MouseButton1Click:Connect(function()
        state = not state
        UpdateToggle(state)
        callback(state)
    end)
    
    UpdateToggle(defaultState)
    
    return btn
end

--======================== CRIANDO BOTÕES =========================--

local yPos = TITLE_HEIGHT + PADDING

CreateToggleButton("ESP", yPos, ESP.Enabled, function(state)
    ESP.Enabled = state
end)
yPos = yPos + BUTTON_HEIGHT + PADDING

CreateToggleButton("Box", yPos, ESP.BoxEnabled, function(state)
    ESP.BoxEnabled = state
end)
yPos = yPos + BUTTON_HEIGHT + PADDING

CreateToggleButton("Tracer", yPos, ESP.TraceEnabled, function(state)
    ESP.TraceEnabled = state
end)
yPos = yPos + BUTTON_HEIGHT + PADDING

CreateToggleButton("Name", yPos, ESP.NameEnabled, function(state)
    ESP.NameEnabled = state
end)
yPos = yPos + BUTTON_HEIGHT + PADDING

CreateToggleButton("Health", yPos, ESP.HealthEnabled, function(state)
    ESP.HealthEnabled = state
end)
yPos = yPos + BUTTON_HEIGHT + PADDING

CreateToggleButton("Skeleton", yPos, ESP.SkeletonEnabled, function(state)
    ESP.SkeletonEnabled = state
end)
yPos = yPos + BUTTON_HEIGHT + PADDING

CreateToggleButton("Team Check", yPos, ESP.TeamCheckEnabled, function(state)
    ESP.TeamCheckEnabled = state
end)

--======================== ESP LOGIC =========================--

local Drawings = {}

local function CreateDrawing(type)
    local drawing = Drawing.new(type)
    table.insert(Drawings, drawing)
    return drawing
end

local function GetCamera()
    local cam = workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
    if cam and cam.Parent then
        return cam
    end
    return nil
end

local function WorldToScreen(position)
    local Camera = GetCamera()
    if not Camera then return Vector2.new(0, 0), false, 0 end
    
    local success, result = pcall(function()
        local screenPos, onScreen = Camera:WorldToViewportPoint(position)
        return {screenPos, onScreen}
    end)
    
    if success and result then
        local depth = result[1].Z
        local isVisible = depth > 0
        return Vector2.new(result[1].X, result[1].Y), isVisible, depth
    end
    return Vector2.new(0, 0), false, 0
end

local function GetTracePosition()
    local Camera = GetCamera()
    if not Camera then return Vector2.new(0, 0) end
    
    local viewportSize = Camera.ViewportSize
    
    if ESP.TraceFrom == "Top" then
        return Vector2.new(viewportSize.X / 2, 0)
    elseif ESP.TraceFrom == "Center" then
        return Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    else
        return Vector2.new(viewportSize.X / 2, viewportSize.Y)
    end
end

local function IsSameTeam(player)
    if not ESP.TeamCheckEnabled then return false end
    if not LocalPlayer.Team or not player.Team then return false end
    return LocalPlayer.Team == player.Team
end

local function GetHealthColor(healthPercent)
    if not ESP.HealthColorGradient then
        return Color3.fromRGB(0, 255, 0)
    end
    
    if healthPercent > 0.5 then
        local t = (healthPercent - 0.5) * 2
        return Color3.new(1 - t, 1, 0)
    else
        local t = healthPercent * 2
        return Color3.new(1, t, 0)
    end
end

local function CreateESP(player)
    local esp = {
        Player = player,
        Box = {
            TopLeft = CreateDrawing("Line"),
            TopRight = CreateDrawing("Line"),
            BottomLeft = CreateDrawing("Line"),
            BottomRight = CreateDrawing("Line"),
        },
        Trace = CreateDrawing("Line"),
        Name = CreateDrawing("Text"),
        Health = CreateDrawing("Text"),
        Skeleton = {
            Head = CreateDrawing("Line"),
            Torso = CreateDrawing("Line"),
            LeftArm = CreateDrawing("Line"),
            RightArm = CreateDrawing("Line"),
            LeftLeg = CreateDrawing("Line"),
            RightLeg = CreateDrawing("Line"),
        },
    }
    
    for _, line in pairs(esp.Box) do
        line.Thickness = ESP.BoxThickness
        line.Color = ESP.BoxColor
        line.Visible = false
        line.Transparency = 1
    end
    
    esp.Trace.Thickness = ESP.TraceThickness
    esp.Trace.Color = ESP.TraceColor
    esp.Trace.Visible = false
    esp.Trace.Transparency = 1
    
    esp.Name.Size = ESP.NameSize
    esp.Name.Color = ESP.NameColor
    esp.Name.Center = true
    esp.Name.Outline = true
    esp.Name.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.Name.Visible = false
    esp.Name.Font = 2
    esp.Name.Transparency = 1
    
    esp.Health.Size = ESP.HealthSize
    esp.Health.Color = Color3.fromRGB(0, 255, 0)
    esp.Health.Center = true
    esp.Health.Outline = true
    esp.Health.OutlineColor = Color3.fromRGB(0, 0, 0)
    esp.Health.Visible = false
    esp.Health.Font = 2
    esp.Health.Transparency = 1
    
    for _, line in pairs(esp.Skeleton) do
        line.Thickness = ESP.SkeletonThickness
        line.Color = ESP.SkeletonColor
        line.Visible = false
        line.Transparency = 1
    end
    
    return esp
end

local function UpdateESP(esp)
    if not esp or not esp.Player then return end
    
    local player = esp.Player
    
    if not player or not player.Parent then
        return
    end
    
    local character = player.Character
    
    if ESP.TeamCheckEnabled and IsSameTeam(player) then
        pcall(function()
            for _, line in pairs(esp.Box) do
                if line then line.Visible = false end
            end
            if esp.Trace then esp.Trace.Visible = false end
            if esp.Name then esp.Name.Visible = false end
            if esp.Health then esp.Health.Visible = false end
            for _, line in pairs(esp.Skeleton) do
                if line then line.Visible = false end
            end
        end)
        return
    end
    
    if not ESP.Enabled or not character or player == LocalPlayer then
        pcall(function()
            for _, line in pairs(esp.Box) do
                if line then line.Visible = false end
            end
            if esp.Trace then esp.Trace.Visible = false end
            if esp.Name then esp.Name.Visible = false end
            if esp.Health then esp.Health.Visible = false end
            for _, line in pairs(esp.Skeleton) do
                if line then line.Visible = false end
            end
        end)
        return
    end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if not humanoidRootPart or not humanoid or humanoid.Health <= 0 then
        pcall(function()
            for _, line in pairs(esp.Box) do
                if line then line.Visible = false end
            end
            if esp.Trace then esp.Trace.Visible = false end
            if esp.Name then esp.Name.Visible = false end
            if esp.Health then esp.Health.Visible = false end
            for _, line in pairs(esp.Skeleton) do
                if line then line.Visible = false end
            end
        end)
        return
    end
    
    local Camera = GetCamera()
    if not Camera then return end
    
    pcall(function()
        local rootPos = humanoidRootPart.Position
        local cameraPos = Camera.CFrame.Position
        local directionToCamera = (cameraPos - rootPos).Unit
        local lookAtCamera = CFrame.lookAt(rootPos, rootPos + directionToCamera)
        
        local width = 2
        local height = 3
        
        local function getCorner(x, y)
            return lookAtCamera * Vector3.new(x * width, y * height, 0)
        end
        
        local corners = {
            topLeft = getCorner(-1, 1),
            topRight = getCorner(1, 1),
            bottomLeft = getCorner(-1, -1),
            bottomRight = getCorner(1, -1),
        }
        
        local screenCorners = {}
        local allOnScreen = true
        local anyOnScreen = false
        
        for name, corner in pairs(corners) do
            local screenPos, onScreen = WorldToScreen(corner)
            screenCorners[name] = screenPos
            if onScreen then
                anyOnScreen = true
            else
                allOnScreen = false
            end
        end
        
        local shouldShow = anyOnScreen
        
        if ESP.BoxEnabled and allOnScreen then
            esp.Box.TopLeft.From = screenCorners.topLeft
            esp.Box.TopLeft.To = screenCorners.topRight
            esp.Box.TopLeft.Visible = true
            
            esp.Box.TopRight.From = screenCorners.topRight
            esp.Box.TopRight.To = screenCorners.bottomRight
            esp.Box.TopRight.Visible = true
            
            esp.Box.BottomLeft.From = screenCorners.bottomLeft
            esp.Box.BottomLeft.To = screenCorners.topLeft
            esp.Box.BottomLeft.Visible = true
            
            esp.Box.BottomRight.From = screenCorners.bottomRight
            esp.Box.BottomRight.To = screenCorners.bottomLeft
            esp.Box.BottomRight.Visible = true
        else
            for _, line in pairs(esp.Box) do
                if line then line.Visible = false end
            end
        end
        
        if ESP.TraceEnabled then
            local centerScreen, onScreen = WorldToScreen(rootPos)
            
            if onScreen then
                esp.Trace.From = GetTracePosition()
                esp.Trace.To = centerScreen
                esp.Trace.Visible = true
            else
                esp.Trace.Visible = false
            end
        else
            esp.Trace.Visible = false
        end
        
        if ESP.NameEnabled and shouldShow then
            local namePos = getCorner(0, 1.3)
            local nameScreen, nameOnScreen = WorldToScreen(namePos)
            
            if nameOnScreen then
                esp.Name.Position = nameScreen
                esp.Name.Text = player.Name
                esp.Name.Visible = true
            else
                esp.Name.Visible = false
            end
        else
            esp.Name.Visible = false
        end
        
        if ESP.HealthEnabled and shouldShow then
            local healthPos = getCorner(0, -1.2)
            local healthScreen, healthOnScreen = WorldToScreen(healthPos)
            
            if healthOnScreen then
                local currentHealth = math.floor(humanoid.Health)
                local maxHealth = math.floor(humanoid.MaxHealth)
                local healthPercent = currentHealth / maxHealth
                
                esp.Health.Position = healthScreen
                esp.Health.Text = string.format("%d HP", currentHealth)
                esp.Health.Color = GetHealthColor(healthPercent)
                esp.Health.Visible = true
            else
                esp.Health.Visible = false
            end
        else
            esp.Health.Visible = false
        end
        
        if ESP.SkeletonEnabled then
            local head = character:FindFirstChild("Head")
            local upperTorso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
            local lowerTorso = character:FindFirstChild("LowerTorso") or upperTorso
            local leftUpperArm = character:FindFirstChild("LeftUpperArm") or character:FindFirstChild("Left Arm")
            local leftLowerArm = character:FindFirstChild("LeftLowerArm") or leftUpperArm
            local rightUpperArm = character:FindFirstChild("RightUpperArm") or character:FindFirstChild("Right Arm")
            local rightLowerArm = character:FindFirstChild("RightLowerArm") or rightUpperArm
            local leftUpperLeg = character:FindFirstChild("LeftUpperLeg") or character:FindFirstChild("Left Leg")
            local leftLowerLeg = character:FindFirstChild("LeftLowerLeg") or leftUpperLeg
            local rightUpperLeg = character:FindFirstChild("RightUpperLeg") or character:FindFirstChild("Right Leg")
            local rightLowerLeg = character:FindFirstChild("RightLowerLeg") or rightUpperLeg
            
            local function DrawBone(from, to, line)
                if from and to and line then
                    local fromPos, fromOnScreen = WorldToScreen(from.Position)
                    local toPos, toOnScreen = WorldToScreen(to.Position)
                    
                    if fromOnScreen and toOnScreen then
                        line.From = fromPos
                        line.To = toPos
                        line.Visible = true
                    else
                        line.Visible = false
                    end
                else
                    if line then line.Visible = false end
                end
            end
            
            DrawBone(head, upperTorso, esp.Skeleton.Head)
            DrawBone(upperTorso, lowerTorso, esp.Skeleton.Torso)
            DrawBone(upperTorso, leftLowerArm, esp.Skeleton.LeftArm)
            DrawBone(upperTorso, rightLowerArm, esp.Skeleton.RightArm)
            DrawBone(lowerTorso, leftLowerLeg, esp.Skeleton.LeftLeg)
            DrawBone(lowerTorso, rightLowerLeg, esp.Skeleton.RightLeg)
        else
            for _, line in pairs(esp.Skeleton) do
                if line then line.Visible = false end
            end
        end
    end)
end

local ActiveESPs = {}

local function RemoveESPDrawings(esp)
    if not esp then return end
    
    pcall(function()
        for _, line in pairs(esp.Box) do
            if line and line.Remove then
                line:Remove()
            end
        end
        if esp.Trace and esp.Trace.Remove then
            esp.Trace:Remove()
        end
        if esp.Name and esp.Name.Remove then
            esp.Name:Remove()
        end
        if esp.Health and esp.Health.Remove then
            esp.Health:Remove()
        end
        for _, line in pairs(esp.Skeleton) do
            if line and line.Remove then
                line:Remove()
            end
        end
    end)
end

local function AddPlayer(player)
    if player == LocalPlayer then return end
    
    if ActiveESPs[player] then
        RemoveESPDrawings(ActiveESPs[player])
    end
    
    ActiveESPs[player] = CreateESP(player)
    
    local function onCharacterAdded(character)
        task.wait(0.2)
        if not player or not player.Parent then return end
        
        if ActiveESPs[player] then
            RemoveESPDrawings(ActiveESPs[player])
        end
        ActiveESPs[player] = CreateESP(player)
    end
    
    player.CharacterAdded:Connect(onCharacterAdded)
    
    if player.Character then
        task.spawn(function()
            onCharacterAdded(player.Character)
        end)
    end
end

local function RemovePlayer(player)
    if ActiveESPs[player] then
        RemoveESPDrawings(ActiveESPs[player])
        ActiveESPs[player] = nil
    end
end

for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        task.spawn(function()
            AddPlayer(player)
        end)
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        task.spawn(function()
            task.wait(0.1)
            AddPlayer(player)
        end)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    task.spawn(function()
        RemovePlayer(player)
    end)
end)

local RenderConnection
local function StartRenderLoop()
    if RenderConnection then
        RenderConnection:Disconnect()
    end
    
    RenderConnection = RunService.Heartbeat:Connect(function()
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if not ActiveESPs[player] and player.Character then
                    task.spawn(function()
                        AddPlayer(player)
                    end)
                end
            end
        end
        
        for player, esp in pairs(ActiveESPs) do
            if not player or not player.Parent then
                task.spawn(function()
                    RemovePlayer(player)
                end)
            else
                UpdateESP(esp)
            end
        end
    end)
end

StartRenderLoop()

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    if not RenderConnection or not RenderConnection.Connected then
        StartRenderLoop()
    end
end)

task.spawn(function()
    while task.wait(2) do
        local cam = workspace.CurrentCamera
        if not cam or not cam.Parent then
            warn("[ESP] Câmera inválida detectada")
            task.wait(0.5)
            cam = workspace.CurrentCamera
        end
        
        if not RenderConnection or not RenderConnection.Connected then
            warn("[ESP] Reconectando RenderLoop...")
            StartRenderLoop()
        end
        
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if not ActiveESPs[player] then
                    warn("[ESP] Recriando ESP para:", player.Name)
                    task.spawn(function()
                        AddPlayer(player)
                    end)
                end
            end
        end
        
        for player, _ in pairs(ActiveESPs) do
            if not player or not player.Parent then
                warn("[ESP] Removendo ESP de jogador desconectado")
                RemovePlayer(player)
            end
        end
    end
end)

local function Cleanup()
    if RenderConnection then
        RenderConnection:Disconnect()
    end
    for _, drawing in pairs(Drawings) do
        if drawing and drawing.Remove then
            pcall(function()
                drawing:Remove()
            end)
        end
    end
    Drawings = {}
    for player, _ in pairs(ActiveESPs) do
        RemovePlayer(player)
    end
    if screenGui and screenGui.Parent then
        screenGui:Destroy()
    end
    if toggleButtonGui and toggleButtonGui.Parent then
        toggleButtonGui:Destroy()
    end
end

screenGui.AncestryChanged:Connect(function(_, parent)
    if not parent then
        Cleanup()
    end
end)

toggleButtonGui.AncestryChanged:Connect(function(_, parent)
    if not parent then
        Cleanup()
    end
end)

print("[ESP] Interface moderna com Skeleton, Toggle Button 120x45 carregada com sucesso!")
