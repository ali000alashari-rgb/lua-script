-- MADE BY MYSTER! | FLICKSHOT FRVR (NO CRASH)

local player = game.Players.LocalPlayer
local Camera = workspace.CurrentCamera
local UserInput = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local aimbotOn = true
local espOn = true
local teamCheckOn = true
local showFOV = true
local triggerOn = false
local fovSize = 100

local aiming = false
local fovCircle = nil
local espList = {}

local function isEnemy(t)
    if t == player then return false end
    if not teamCheckOn then return true end
    local mc = player.Character
    local tc = t.Character
    if mc and tc then
        local mh = mc:FindFirstChild("Head")
        local th = tc:FindFirstChild("Head")
        if mh and th then return mh.Color ~= th.Color end
    end
    return true
end

local function getTarget()
    local closest = nil
    local minDist = fovSize
    local sc = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    for _, t in pairs(Players:GetPlayers()) do
        if t ~= player and t.Character and t.Character:FindFirstChild("Head") and isEnemy(t) then
            local sp = Camera:WorldToViewportPoint(t.Character.Head.Position)
            if sp then
                local d = (sc - Vector2.new(sp.X, sp.Y)).Magnitude
                if d < minDist then
                    minDist = d
                    closest = t
                end
            end
        end
    end
    return closest
end

local function aim()
    local t = getTarget()
    if t and t.Character and t.Character:FindFirstChild("Head") then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Character.Head.Position)
    end
end

UserInput.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton2 and aimbotOn then
        aiming = true
    end
end)

UserInput.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
    end
end)

RunService.RenderStepped:Connect(function()
    if aiming and aimbotOn then
        aim()
    end
end)

local function updateFOV()
    if fovCircle then fovCircle:Destroy() end
    if not showFOV then return end
    fovCircle = Instance.new("Frame")
    fovCircle.Size = UDim2.new(0, fovSize*2, 0, fovSize*2)
    fovCircle.Position = UDim2.new(0.5, -fovSize, 0.5, -fovSize)
    fovCircle.BackgroundTransparency = 0.9
    fovCircle.BorderSizePixel = 2
    fovCircle.BorderColor3 = Color3.fromRGB(255,0,0)
    fovCircle.Parent = game.CoreGui
end

local function clearESP()
    for _, e in pairs(espList) do pcall(function() e:Destroy() end) end
    espList = {}
end

local function updateESP()
    if not espOn then clearESP() return end
    for _, t in pairs(Players:GetPlayers()) do
        if t ~= player and t.Character and t.Character:FindFirstChild("Head") and isEnemy(t) then
            local head = t.Character.Head
            local ex = head:FindFirstChild("MESP")
            if not ex then
                local b = Instance.new("BillboardGui")
                b.Name = "MESP"
                b.Size = UDim2.new(0,100,0,30)
                b.StudsOffset = Vector3.new(0,2,0)
                b.AlwaysOnTop = true
                local l = Instance.new("TextLabel")
                l.Size = UDim2.new(1,0,1,0)
                l.BackgroundTransparency = 1
                l.TextScaled = true
                l.Font = Enum.Font.GothamBold
                l.TextColor3 = Color3.fromRGB(255,0,0)
                l.Text = t.Name
                l.Parent = b
                b.Parent = head
                espList[t] = b
            end
        end
    end
end

RunService.RenderStepped:Connect(updateESP)

local gui = Instance.new("ScreenGui")
gui.Name = "MysterGUI"
gui.Parent = game.CoreGui

local f = Instance.new("Frame")
f.Size = UDim2.new(0,280,0,280)
f.Position = UDim2.new(0.5,-140,0.5,-140)
f.BackgroundColor3 = Color3.fromRGB(25,25,35)
f.BorderSizePixel = 1
f.Active = true
f.Draggable = true
f.Parent = gui

local t = Instance.new("TextLabel")
t.Size = UDim2.new(1,0,0,35)
t.Text = "MYSTER | FLICKSHOT"
t.TextColor3 = Color3.fromRGB(255,200,100)
t.BackgroundColor3 = Color3.fromRGB(35,35,45)
t.Font = Enum.Font.GothamBold
t.Parent = f

local function addBtn(text, y, get, set)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0,200,0,30)
    btn.Position = UDim2.new(0.5,-100,0,y)
    btn.Text = text..": "..(get() and "ON" or "OFF")
    btn.BackgroundColor3 = Color3.fromRGB(60,65,75)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = f
    btn.MouseButton1Click:Connect(function()
        local n = not get()
        set(n)
        btn.Text = text..": "..(n and "ON" or "OFF")
        if text == "FOV" then updateFOV() end
    end)
    return y+36
end

local function addSlide(text, y, min, max, get, set)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0,120,0,25)
    lbl.Position = UDim2.new(0.5,-130,0,y)
    lbl.Text = text..": "..get()
    lbl.TextColor3 = Color3.fromRGB(200,200,200)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.Parent = f
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0,60,0,25)
    box.Position = UDim2.new(0.5,70,0,y)
    box.Text = get()
    box.BackgroundColor3 = Color3.fromRGB(60,65,75)
    box.TextColor3 = Color3.fromRGB(255,255,255)
    box.Font = Enum.Font.Gotham
    box.Parent = f
    box.FocusLost:Connect(function()
        local v = tonumber(box.Text)
        if v then
            local nv = math.clamp(v, min, max)
            set(nv)
            box.Text = nv
            lbl.Text = text..": "..nv
            if text == "FOV" then updateFOV() end
        end
    end)
    return y+33
end

local y = 45
y = addBtn("Aimbot (MB2)", y, function() return aimbotOn end, function(v) aimbotOn = v end)
y = addBtn("ESP", y, function() return espOn end, function(v) espOn = v end)
y = addBtn("Team Check", y, function() return teamCheckOn end, function(v) teamCheckOn = v end)
y = addBtn("FOV Circle", y, function() return showFOV end, function(v) showFOV = v updateFOV() end)
y = addSlide("FOV Size", y, 30, 300, function() return fovSize end, function(v) fovSize = v end)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1,0,0,40)
info.Position = UDim2.new(0,0,0,y)
info.Text = "HOLD MB2 = AIM\nK = HIDE GUI"
info.TextColor3 = Color3.fromRGB(150,150,180)
info.BackgroundTransparency = 1
info.Font = Enum.Font.Gotham
info.TextSize = 10
info.Parent = f

local visible = true
UserInput.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.K then
        visible = not visible
        f.Visible = visible
        if fovCircle then fovCircle.Visible = visible end
    end
end)

updateFOV()
game.StarterGui:SetCore("SendNotification", {Title="Myster", Text="Loaded | MB2=Aim | K=GUI", Duration=3})
