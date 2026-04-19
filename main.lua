local p = game:GetService("Players").LocalPlayer
local rs = game:GetService("RunService")
local uis = game:GetService("UserInputService")
local tween = game:GetService("TweenService")
local core = game:GetService("CoreGui")

if core:FindFirstChild("TanakaGodFixed") then core.TanakaGodFixed:Destroy() end

local Tanaka = Instance.new("ScreenGui", core)
Tanaka.Name = "TanakaGodFixed"

-- === 管理フラグ (初期値はすべてfalse) ===
local _G = {
    fly = false, 
    fSpeed = 60, 
    noclip = false, 
    god = false, 
    infJump = false, 
    chaos = false
}
local downPressed = false
local targetName = ""

-- === 共通機能 (ドラッグ & 音) ===
local function makeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = frame.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    rs.RenderStepped:Connect(function()
        if dragging and dragInput then
            local delta = dragInput.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function playSound(id, vol)
    local s = Instance.new("Sound", core); s.SoundId = "rbxassetid://"..id; s.Volume = vol or 1; s:Play()
    game:GetService("Debris"):AddItem(s, 2)
end

-- === メインGUI ===
local Main = Instance.new("Frame", Tanaka)
Main.BackgroundColor3 = Color3.fromRGB(2, 2, 8)
Main.Position = UDim2.new(0.5, -175, 0.5, -200)
Main.Size = UDim2.new(0, 350, 0, 420)
Main.Visible = false; Main.Active = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)
local Stroke = Instance.new("UIStroke", Main); Stroke.Color = Color3.fromRGB(0, 255, 255); Stroke.Thickness = 2
makeDraggable(Main)

-- === 最小化「田」ボタン ===
local Mini = Instance.new("TextButton", Tanaka)
Mini.Size = UDim2.new(0, 65, 0, 65); Mini.Position = UDim2.new(0.05, 0, 0.4, 0); Mini.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
Mini.Text = "田"; Mini.TextColor3 = Color3.fromRGB(255, 0, 255); Mini.TextSize = 38; Mini.Font = Enum.Font.GothamBold; Mini.Visible = false
Instance.new("UICorner", Mini).CornerRadius = UDim.new(1, 0)
local MStroke = Instance.new("UIStroke", Mini); MStroke.Color = Color3.fromRGB(0, 255, 255); MStroke.Thickness = 2
makeDraggable(Mini)

-- === パーツ ===
local Close = Instance.new("TextButton", Main)
Close.Size = UDim2.new(0, 40, 0, 40); Close.Position = UDim2.new(1, -45, 0, 5); Close.Text = "×"; Close.TextColor3 = Color3.new(1,0,0); Close.BackgroundTransparency = 1; Close.TextSize = 30

local Down = Instance.new("TextButton", Tanaka)
Down.Size = UDim2.new(0, 85, 0, 85); Down.Position = UDim2.new(0.8, 0, 0.7, 0); Down.BackgroundColor3 = Color3.fromRGB(15, 15, 25); Down.Text = "DOWN"; Down.TextColor3 = Color3.new(1,1,1); Down.Visible = false; Down.Font = Enum.Font.GothamBold
Instance.new("UICorner", Down); Instance.new("UIStroke", Down).Color = Color3.fromRGB(255, 0, 255)

Close.MouseButton1Click:Connect(function() Main.Visible = false; Mini.Visible = true end)
Mini.MouseButton1Click:Connect(function() Mini.Visible = false; Main.Visible = true end)
Down.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then downPressed = true end end)
Down.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then downPressed = false end end)

local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size = UDim2.new(1, -20, 1, -80); Scroll.Position = UDim2.new(0, 10, 0, 70); Scroll.BackgroundTransparency = 1; Scroll.CanvasSize = UDim2.new(0,0,4.5,0); Scroll.ScrollBarThickness = 2
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 10)

-- === コンポーネント ===
local function createToggle(name, callback)
    local f = Instance.new("Frame", Scroll); f.Size = UDim2.new(1,0,0,35); f.BackgroundTransparency = 1
    local l = Instance.new("TextLabel", f); l.Size = UDim2.new(0,180,1,0); l.Text = name:upper(); l.TextColor3 = Color3.fromRGB(0, 255, 255); l.Font = Enum.Font.GothamBold; l.BackgroundTransparency = 1; l.TextXAlignment = 0
    local s = Instance.new("TextButton", f); s.Size = UDim2.new(0,45,0,22); s.Position = UDim2.new(1,-50,0.5,-11); s.BackgroundColor3 = Color3.fromRGB(30,30,45); s.Text = ""
    Instance.new("UICorner", s).CornerRadius = UDim.new(1,0)
    local c = Instance.new("Frame", s); c.Size = UDim2.new(0,16,0,16); c.Position = UDim2.new(0,3,0.5,-8); c.BackgroundColor3 = Color3.new(1,1,1); Instance.new("UICorner", c).CornerRadius = UDim.new(1,0)
    local state = false
    s.MouseButton1Click:Connect(function()
        state = not state
        playSound(12222242, 0.5)
        tween:Create(c, TweenInfo.new(0.2), {Position = state and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)}):Play()
        tween:Create(s, TweenInfo.new(0.2), {BackgroundColor3 = state and Color3.fromRGB(255, 0, 255) or Color3.fromRGB(30,30,45)}):Play()
        callback(state)
    end)
end

-- === 機能割り当て (バグ修正済み) ===
createToggle("Fly Mode", function(v) 
    _G.fly = v
    Down.Visible = v
    if not v and p.Character then p.Character.Humanoid:ChangeState(1) end
end)

createToggle("Hitbox Chaos", function(v)
    _G.chaos = v
    if not v and p.Character then 
        p.Character.HumanoidRootPart.Size = Vector3.new(2,2,1)
        p.Character.HumanoidRootPart.Transparency = 0 
        p.Character.HumanoidRootPart.RotVelocity = Vector3.new(0,0,0)
    end
end)

createToggle("God Mode", function(v) _G.god = v end)
createToggle("Infinity Jump", function(v) _G.infJump = v end)
createToggle("No Clip", function(v) _G.noclip = v end)

local box = Instance.new("TextBox", Scroll); box.Size = UDim2.new(1,-10,0,35); box.BackgroundColor3 = Color3.fromRGB(15,15,25); box.PlaceholderText = "Target Player Name..."; box.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", box)
box.FocusLost:Connect(function() targetName = box.Text end)

local tpBtn = Instance.new("TextButton", Scroll); tpBtn.Size = UDim2.new(1,-10,0,40); tpBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 150); tpBtn.Text = "TELEPORT TO PLAYER"; tpBtn.TextColor3 = Color3.new(1,1,1); tpBtn.Font = Enum.Font.GothamBold; Instance.new("UICorner", tpBtn)
tpBtn.MouseButton1Click:Connect(function()
    if targetName == "" then return end
    for _, v in pairs(game.Players:GetPlayers()) do
        if v.Name:lower():find(targetName:lower()) or (v.DisplayName and v.DisplayName:lower():find(targetName:lower())) then
            if v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.CFrame = v.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
                playSound(131070686, 1)
                break
            end
        end
    end
end)

-- === ループ処理 (フラグチェックを徹底) ===
rs.Heartbeat:Connect(function()
    if _G.fly and p.Character then
        local hum = p.Character:FindFirstChild("Humanoid")
        if hum then
            local vert = (hum.Jump and 1 or (downPressed and -1 or 0))
            hum:ChangeState(11)
            p.Character.HumanoidRootPart.Velocity = (hum.MoveDirection * _G.fSpeed) + Vector3.new(0, vert * _G.fSpeed, 0)
        end
    end
end)

rs.Stepped:Connect(function()
    if _G.noclip and p.Character then
        for _, v in pairs(p.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end
    end
    if _G.god then
        for _, v in pairs(workspace:GetDescendants()) do 
            if v:IsA("TouchTransmitter") and (v.Parent.Name:lower():find("lava") or v.Parent.Name:find("溶岩")) then v:Destroy() end 
        end
    end
    if _G.chaos and p.Character then
        local hrp = p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Size = Vector3.new(20,20,20)
            hrp.Transparency = 0.8
            hrp.RotVelocity = Vector3.new(0,5000,0)
        end
    end
end)

uis.JumpRequest:Connect(function()
    if _G.infJump and p.Character then p.Character.HumanoidRootPart.Velocity = Vector3.new(0, 55, 0) end
end)

-- === 究極・起動演出 ===
task.spawn(function()
    playSound(138090511, 2)
    local screenFlash = Instance.new("Frame", Tanaka); screenFlash.Size = UDim2.new(1,0,1,0); screenFlash.BackgroundColor3 = Color3.new(0,1,1); screenFlash.ZIndex = 20
    tween:Create(screenFlash, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()
    
    local introTxt = Instance.new("TextLabel", Tanaka); introTxt.Size = UDim2.new(1,0,1,0); introTxt.Text = "TANAKA HUB : INITIALIZING"; introTxt.TextColor3 = Color3.new(1,1,1); introTxt.TextSize = 35; introTxt.Font = Enum.Font.GothamBold; introTxt.ZIndex = 21
    task.wait(1.5)
    introTxt.Text = "READY TO OVERLOAD."
    task.wait(1)
    tween:Create(introTxt, TweenInfo.new(0.5, Enum.EasingStyle.Back), {TextTransparency = 1, TextSize = 120}):Play()
    task.wait(0.5)
    introTxt:Destroy(); screenFlash:Destroy()
    
    Main.Visible = true; Main.Size = UDim2.new(0,0,0,0)
    tween:Create(Main, TweenInfo.new(0.7, Enum.EasingStyle.Elastic), {Size = UDim2.new(0, 350, 0, 420)}):Play()
    local t = Instance.new("TextLabel", Main); t.Size = UDim2.new(1,0,0,60); t.Text = "★ TANAKA : PERFECT ★"; t.TextColor3 = Color3.fromRGB(255,0,255); t.TextSize = 22; t.Font = Enum.Font.GothamBold; t.BackgroundTransparency = 1
end)
