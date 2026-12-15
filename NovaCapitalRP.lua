-- NOVA CAPITAL RP | LocalScript para SUA experiencia no Roblox
-- Instale em StarterPlayer > StarterPlayerScripts.
-- NPC ESP e Aim Assist procuram somente modelos dentro de workspace.NPCs.
-- Nao e um executor/cheat e nao usa loadstring ou HttpGet.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local state = {fly=false, speed=false, jump=false, esp=false, aim=false}
local connections = {}
local highlights = {}
local oldSpeed, oldJump
local flyAttachment, flyVelocity, flyGyro

local gui = Instance.new("ScreenGui")
gui.Name = "NovaCapitalRP"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local open = Instance.new("TextButton")
open.Name = "OpenButton"
open.Size = UDim2.fromOffset(54,54)
open.Position = UDim2.new(0,18,0.55,-27)
open.Text = "👑"
open.TextSize = 25
open.BackgroundColor3 = Color3.fromRGB(92,35,160)
open.TextColor3 = Color3.new(1,1,1)
open.Parent = gui
Instance.new("UICorner", open).CornerRadius = UDim.new(1,0)
local openStroke = Instance.new("UIStroke", open)
openStroke.Color = Color3.fromRGB(205,120,255)
openStroke.Thickness = 2

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(245,300)
panel.Position = UDim2.new(0,82,0.5,-150)
panel.BackgroundColor3 = Color3.fromRGB(22,12,38)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0,14)
local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(170,75,255)
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-18,0,42)
title.Position = UDim2.fromOffset(9,4)
title.BackgroundTransparency = 1
title.Text = "NOVA CAPITAL RP"
title.TextColor3 = Color3.fromRGB(220,170,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = panel

local function character()
    return player.Character
end

local function humanoid()
    local c = character()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function root()
    local c = character()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function stopFly()
    if flyVelocity then flyVelocity:Destroy(); flyVelocity=nil end
    if flyGyro then flyGyro:Destroy(); flyGyro=nil end
    if flyAttachment then flyAttachment:Destroy(); flyAttachment=nil end
end

local function startFly()
    local r = root()
    if not r then return end
    flyAttachment = Instance.new("Attachment")
    flyAttachment.Parent = r
    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.MaxForce = math.huge
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.Parent = r
    flyGyro = Instance.new("AlignOrientation")
    flyGyro.Attachment0 = flyAttachment
    flyGyro.MaxTorque = math.huge
    flyGyro.Responsiveness = 18
    flyGyro.Parent = r
end

local function setFly(on)
    state.fly = on
    if on then startFly() else stopFly() end
end

local function setSpeed(on)
    state.speed = on
    local h = humanoid()
    if h then
        if on then
            oldSpeed = oldSpeed or h.WalkSpeed
            h.WalkSpeed = 26
        else
            h.WalkSpeed = oldSpeed or 16
            oldSpeed = nil
        end
    end
end

local function setJump(on)
    state.jump = on
    local h = humanoid()
    if h then
        if on then
            oldJump = oldJump or h.JumpPower
            h.UseJumpPower = true
            h.JumpPower = 75
        else
            h.JumpPower = oldJump or 50
            oldJump = nil
        end
    end
end

local function clearESP()
    for model, item in pairs(highlights) do
        if item then item:Destroy() end
        highlights[model] = nil
    end
end

local function updateESP()
    local folder = workspace:FindFirstChild("NPCs")
    if not folder then clearESP(); return end
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
            if not highlights[model] then
                local hi = Instance.new("Highlight")
                hi.Name = "NovaNPCHighlight"
                hi.FillColor = Color3.fromRGB(170,70,255)
                hi.OutlineColor = Color3.fromRGB(235,190,255)
                hi.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hi.Parent = model
                highlights[model] = hi
            end
        end
    end
    for model, hi in pairs(highlights) do
        if not model.Parent then hi:Destroy(); highlights[model]=nil end
    end
end

local function nearestNPC()
    local folder = workspace:FindFirstChild("NPCs")
    local r = root()
    if not folder or not r then return nil end
    local best, bestDistance
    for _, model in ipairs(folder:GetChildren()) do
        local h = model:FindFirstChildOfClass("Humanoid")
        local part = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
        if h and h.Health > 0 and part then
            local distance = (part.Position-r.Position).Magnitude
            local _, visible = camera:WorldToViewportPoint(part.Position)
            if visible and distance < 100 and (not bestDistance or distance < bestDistance) then
                best, bestDistance = part, distance
            end
        end
    end
    return best
end

local function toggle(key)
    local newValue = not state[key]
    if key == "fly" then setFly(newValue)
    elseif key == "speed" then setSpeed(newValue)
    elseif key == "jump" then setJump(newValue)
    elseif key == "esp" then
        state.esp = newValue
        if not newValue then clearESP() end
    elseif key == "aim" then state.aim = newValue end
end

local labels = {
    {"fly","VOAR"},
    {"speed","VELOCIDADE"},
    {"jump","PULO ALTO"},
    {"esp","NPC ESP"},
    {"aim","AUXILIO DE MIRA NPC"}
}

for i, entry in ipairs(labels) do
    local key, label = entry[1], entry[2]
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1,-24,0,38)
    button.Position = UDim2.fromOffset(12,48+(i-1)*47)
    button.BackgroundColor3 = Color3.fromRGB(65,35,95)
    button.TextColor3 = Color3.new(1,1,1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 13
    button.Text = label .. "  [OFF]"
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0,9)
    button.MouseButton1Click:Connect(function()
        toggle(key)
        button.Text = label .. (state[key] and "  [ON]" or "  [OFF]")
        button.BackgroundColor3 = state[key] and Color3.fromRGB(120,55,175) or Color3.fromRGB(65,35,95)
    end)
end

open.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

-- Arrastar o painel/botao em telas touch ou com mouse.
local function makeDraggable(obj)
    local dragging, dragInput, startPos, objPos
    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; startPos = input.Position; objPos = obj.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    obj.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - startPos
            obj.Position = UDim2.new(objPos.X.Scale,objPos.X.Offset+delta.X,objPos.Y.Scale,objPos.Y.Offset+delta.Y)
        end
    end)
end
makeDraggable(open)
makeDraggable(panel)

RunService.Heartbeat:Connect(function()
    if state.fly and (not flyVelocity or not flyVelocity.Parent) then startFly() end
    if state.fly and flyVelocity then
        local h = humanoid()
        local r = root()
        if h and r then
            local direction = h.MoveDirection
            local vertical = h.Jump and 1 or 0
            flyVelocity.VectorVelocity = direction*55 + Vector3.new(0,vertical*45,0)
            if flyGyro then flyGyro.CFrame = camera.CFrame end
        end
    end
    if state.esp then updateESP() end
    if state.aim then
        local target = nearestNPC()
        if target then
            local desired = CFrame.lookAt(camera.CFrame.Position,target.Position)
            camera.CFrame = camera.CFrame:Lerp(desired,0.08)
        end
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(1)
    if state.speed then setSpeed(true) end
    if state.jump then setJump(true) end
    if state.fly then stopFly(); startFly() end
end)
