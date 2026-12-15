-- NOVA CAPITAL RP V1 - Painel mobile com botao flutuante
-- Uso: coloque este LocalScript em StarterPlayer > StarterPlayerScripts
-- Projeto para seu proprio jogo no Roblox Studio. Nao funciona como executor/cheat
-- em jogos de terceiros nem pode ser executado diretamente no Xbox.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("NovaCapitalRP")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "NovaCapitalRP"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local purple = Color3.fromRGB(178, 45, 255)
local dark = Color3.fromRGB(20, 8, 32)
local panelDark = Color3.fromRGB(35, 12, 54)
local white = Color3.fromRGB(245, 235, 255)

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 2
    s.Parent = obj
end

-- Botao flutuante da coroa
local crown = Instance.new("TextButton")
crown.Name = "BotaoFlutuante"
crown.Size = UDim2.fromOffset(62, 62)
crown.Position = UDim2.new(0, 18, 0.55, -31)
crown.BackgroundColor3 = dark
crown.Text = "👑"
crown.TextSize = 31
crown.TextColor3 = white
crown.AutoButtonColor = true
crown.Parent = gui
corner(crown, 31)
stroke(crown, purple, 3)

-- Painel principal
local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.Size = UDim2.new(0.88, 0, 0, 390)
panel.Position = UDim2.new(0.06, 0, 0.5, -195)
panel.BackgroundColor3 = dark
panel.Visible = false
panel.Parent = gui
corner(panel, 16)
stroke(panel, purple, 2)

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MaxSize = Vector2.new(520, 430)
sizeLimit.MinSize = Vector2.new(280, 330)
sizeLimit.Parent = panel

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 54)
header.BackgroundColor3 = panelDark
header.Parent = panel
corner(header, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -58, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "👑 NOVA CAPITAL RP V1"
title.TextColor3 = white
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(42, 42)
close.Position = UDim2.new(1, -47, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(75, 20, 100)
close.Text = "✕"
close.TextColor3 = white
close.TextSize = 22
close.Font = Enum.Font.GothamBold
close.Parent = header
corner(close, 10)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -24, 0, 38)
hint.Position = UDim2.fromOffset(12, 62)
hint.BackgroundTransparency = 1
hint.Text = "Painel mobile • toque nos botoes para alternar"
hint.TextColor3 = Color3.fromRGB(205, 165, 230)
hint.TextSize = 12
hint.Font = Enum.Font.Gotham
hint.Parent = panel

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -24, 1, -112)
list.Position = UDim2.fromOffset(12, 104)
list.BackgroundTransparency = 1
list.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local states = {}
local descriptions = {
    {"Fly", "Botao visual; conecte a sua mecanica de voo."},
    {"Speed", "Botao visual; configure a velocidade no seu jogo."},
    {"Jump Boost", "Botao visual; configure a altura do pulo."},
    {"ESP", "Botao visual; use apenas para informacoes do seu jogo."},
    {"Aimbot NPC", "Espaco reservado para assistencia contra NPCs do seu proprio jogo."}
}

for index, info in ipairs(descriptions) do
    local name, description = info[1], info[2]
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 48)
    row.BackgroundColor3 = panelDark
    row.LayoutOrder = index
    row.Parent = list
    corner(row, 10)
    stroke(row, Color3.fromRGB(90, 35, 120), 1)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -100, 1, 0)
    label.Position = UDim2.fromOffset(10, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = white
    label.TextSize = 15
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(76, 32)
    toggle.Position = UDim2.new(1, -86, 0.5, -16)
    toggle.BackgroundColor3 = Color3.fromRGB(75, 65, 85)
    toggle.Text = "OFF"
    toggle.TextColor3 = white
    toggle.TextSize = 13
    toggle.Font = Enum.Font.GothamBold
    toggle.Parent = row
    corner(toggle, 9)

    states[name] = false
    toggle.Activated:Connect(function()
        states[name] = not states[name]
        toggle.Text = states[name] and "ON" or "OFF"
        toggle.BackgroundColor3 = states[name] and purple or Color3.fromRGB(75, 65, 85)
        print("[NovaCapitalRP] " .. name .. ": " .. (states[name] and "ON" or "OFF"))
    end)
end

crown.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

close.Activated:Connect(function()
    panel.Visible = false
end)

-- Arrastar o botao flutuante com toque ou mouse
local dragging = false
local dragInput
local dragStart
local startPos

crown.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = crown.Position
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        crown.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input == dragInput then
        dragging = false
    end
end)
