-- HUNT GHOST KING - V5 (Ghost Tracker & ESP Added)
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = game.Players.LocalPlayer

-- حذف الواجهة القديمة لتجنب التكرار
local oldGui = game:GetService("CoreGui"):FindFirstChild("HuntGhostKing_Final")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HuntGhostKing_Final"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

-- متغيرات الحالة
local selectedLocationName = "مكاني الحالي"

local Locations = {
    ["المدخل"] = Vector3.new(-30.6, -27.8, -67.7),
    ["المطبخ"] = Vector3.new(-26.8, -27.8, -79),
    ["امام المدخل"] = Vector3.new(-46.9, -27.8, -71.7),
    ["القعدة"] = Vector3.new(-67.3, -27.8, -72.2),
    ["المخزن"] = Vector3.new(-40.1, -27.8, -84.4),
    ["الصالة"] = Vector3.new(-39.8, -27.8, -58.3),
    ["المكتب"] = Vector3.new(-22.3, -27.8, -50.5),
    ["الحمام"] = Vector3.new(-38.8, -27.8, -44.8),
    ["غرفة النوم"] = Vector3.new(-60.9, -27.8, -56.9),
    ["مكان الشبح"] = "GhostPos",
    ["مكاني الحالي"] = "Mine"
}

local ItemsPaths = {
    ["ليزر"] = {"8", "Handle"},
    ["كاميرا"] = {"1", "Handle"},
    ["EMF"] = {"6", "Handle"},
    ["حرارة"] = {"2", "Handle"},
    ["بوكس"] = {"5", "Handle"},
    ["كتاب"] = {"3", "RootPart"},
    ["زهرية"] = {"9", "Handle"},
    ["أثار"] = {"4", "Handle"}
}

-- دالة النقل الآمنة
local function SafeTeleport(obj, targetPos)
    if obj and targetPos then
        if obj:IsA("Model") then
            obj:MoveTo(targetPos)
        elseif obj:IsA("BasePart") then
            obj.CFrame = CFrame.new(targetPos)
        end
    end
end

-- === نظام الـ ESP (تتبع الشبح) ===
local function CreateGhostESP(part)
    if part:FindFirstChild("GhostTag") then return end
    
    local bbg = Instance.new("BillboardGui")
    bbg.Name = "GhostTag"
    bbg.Parent = part
    bbg.AlwaysOnTop = true
    bbg.Size = UDim2.new(0, 200, 0, 50)
    bbg.ExtentsOffset = Vector3.new(0, 3, 0)

    local topLabel = Instance.new("TextLabel", bbg)
    topLabel.Size = UDim2.new(1, 0, 0.5, 0)
    topLabel.BackgroundTransparency = 1
    topLabel.Text = "Ghost 👻"
    topLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
    topLabel.TextScaled = true
    topLabel.Font = Enum.Font.GothamBold

    local distLabel = Instance.new("TextLabel", bbg)
    distLabel.Name = "DistanceLabel"
    distLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    distLabel.TextScaled = true
    distLabel.Font = Enum.Font.Gotham

    -- تحديث المسافة تلقائياً
    task.spawn(function()
        while part and part.Parent do
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (player.Character.HumanoidRootPart.Position - part.Position).Magnitude
                distLabel.Text = string.format("[يبعد عنك %.1f متر]", dist)
            end
            task.wait(0.1)
        end
    end)
end

-- الواجهة الرئيسية (زيادة الارتفاع لـ 350)
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 320, 0, 350)
Main.Position = UDim2.new(0.5, -160, 0.5, -175)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Main.Parent = ScreenGui
Main.Active = true

local Corner = Instance.new("UICorner", Main)
Corner.CornerRadius = UDim.new(0, 15)

-- زر X
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -40, 0, 5)
CloseBtn.Text = "X"
CloseBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Parent = Main
Instance.new("UICorner", CloseBtn)

-- زر G (للفتح والاصغار)
local GBtn = Instance.new("TextButton")
GBtn.Size = UDim2.new(0, 50, 0, 50)
GBtn.Position = UDim2.new(0.5, -25, 0.05, 0)
GBtn.Text = "G"
GBtn.TextSize = 30
GBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
GBtn.Visible = false
GBtn.Parent = ScreenGui
Instance.new("UICorner", GBtn).CornerRadius = UDim.new(0, 10)

-- القوائم
local LocScroll = Instance.new("ScrollingFrame")
LocScroll.Size = UDim2.new(0, 120, 0, 290)
LocScroll.Position = UDim2.new(0, 10, 0, 45)
LocScroll.BackgroundTransparency = 0.9
LocScroll.Parent = Main
local LocList = Instance.new("UIListLayout", LocScroll)

local ItemGrid = Instance.new("ScrollingFrame")
ItemGrid.Size = UDim2.new(0, 170, 0, 140)
ItemGrid.Position = UDim2.new(0, 140, 0, 45)
ItemGrid.BackgroundTransparency = 1
ItemGrid.Parent = Main
local Grid = Instance.new("UIGridLayout", ItemGrid)
Grid.CellSize = UDim2.new(0, 80, 0, 35)

-- زر نقل اللاعب للمكان المختار
local TeleportMeBtn = Instance.new("TextButton")
TeleportMeBtn.Size = UDim2.new(0, 170, 0, 35)
TeleportMeBtn.Position = UDim2.new(0, 140, 0, 195)
TeleportMeBtn.Text = "نقل اللاعب للمختار"
TeleportMeBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
TeleportMeBtn.TextColor3 = Color3.new(1, 1, 1)
TeleportMeBtn.Parent = Main
Instance.new("UICorner", TeleportMeBtn)

-- زر "انقلني للشبح" (أحمر ناري)
local TpGhostBtn = Instance.new("TextButton")
TpGhostBtn.Size = UDim2.new(0, 170, 0, 40)
TpGhostBtn.Position = UDim2.new(0, 140, 0, 235)
TpGhostBtn.Text = "نقل إلى الشبح 💀"
TpGhostBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
TpGhostBtn.TextColor3 = Color3.new(1, 1, 1)
TpGhostBtn.Font = Enum.Font.GothamBold
TpGhostBtn.Parent = Main
Instance.new("UICorner", TpGhostBtn)

-- زر "انقلني حالا" (البرتقالي القديم)
local InstantTpBtn = Instance.new("TextButton")
InstantTpBtn.Size = UDim2.new(0, 170, 0, 40)
InstantTpBtn.Position = UDim2.new(0, 140, 0, 285)
InstantTpBtn.Text = "انقلني حالا"
InstantTpBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
InstantTpBtn.TextColor3 = Color3.new(1, 1, 1)
InstantTpBtn.Parent = Main
Instance.new("UICorner", InstantTpBtn)

-- إنشاء أزرار المواقع
for name, pos in pairs(Locations) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 30)
    b.Text = name
    b.BackgroundColor3 = (name == selectedLocationName) and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(40, 40, 40)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Parent = LocScroll
    Instance.new("UICorner", b)
    
    b.MouseButton1Click:Connect(function()
        selectedLocationName = name
        for _, v in pairs(LocScroll:GetChildren()) do
            if v:IsA("TextButton") then v.BackgroundColor3 = Color3.fromRGB(40, 40, 40) end
        end
        b.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    end)
end

-- وظيفة جلب موقع الشبح الحالي
local function GetGhostPosition()
    local g = workspace:FindFirstChild("Ghost")
    if g and g:FindFirstChild("ZoneCheckPart") then
        return g.ZoneCheckPart.Position
    end
    return nil
end

-- برمجة زر نقل اللاعب
TeleportMeBtn.MouseButton1Click:Connect(function()
    local target
    if selectedLocationName == "GhostPos" then
        target = GetGhostPosition()
    elseif selectedLocationName == "Mine" then
        return
    else
        target = Locations[selectedLocationName]
    end
    
    if target then
        SafeTeleport(player.Character.HumanoidRootPart, target)
    end
end)

-- برمجة زر النقل الفوري للشبح
TpGhostBtn.MouseButton1Click:Connect(function()
    local ghostPos = GetGhostPosition()
    if ghostPos then
        SafeTeleport(player.Character.HumanoidRootPart, ghostPos)
    end
end)

-- برمجة زر "انقلني حالا"
InstantTpBtn.MouseButton1Click:Connect(function()
    local targetPosition = Vector3.new(-17.9, -27.7, -72.5)
    SafeTeleport(player.Character.HumanoidRootPart, targetPosition)
end)

-- برمجة أزرار الأدوات
for displayName, path in pairs(ItemsPaths) do
    local b = Instance.new("TextButton")
    b.Text = displayName
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Parent = ItemGrid
    Instance.new("UICorner", b)
    
    b.MouseButton1Click:Connect(function()
        local targetPos
        if selectedLocationName == "مكاني الحالي" then
            targetPos = player.Character.HumanoidRootPart.Position
        elseif selectedLocationName == "مكان الشبح" then
            targetPos = GetGhostPosition()
        else
            targetPos = Locations[selectedLocationName]
        end
        
        if targetPos then
            local itemFolder = workspace:FindFirstChild("Items")
            if itemFolder then
                local toolFolder = itemFolder:FindFirstChild(path[1])
                if toolFolder then
                    local handle = toolFolder:FindFirstChild(path[2])
                    SafeTeleport(handle, targetPos)
                end
            end
        end
    end)
end

-- نظام التعقب المستمر (يتحقق كل ثانية من وجود الشبح)
task.spawn(function()
    while true do
        local ghostPart = workspace:FindFirstChild("Ghost") and workspace.Ghost:FindFirstChild("ZoneCheckPart")
        if ghostPart then
            CreateGhostESP(ghostPart)
        end
        task.wait(1)
    end
end)

-- نظام السحب (Drag)
local function Drag(obj)
    local dragging, dragInput, dragStart, startPos
    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = obj.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    obj.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

Drag(Main)
Drag(GBtn)

CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false GBtn.Visible = true end)
GBtn.MouseButton1Click:Connect(function() Main.Visible = true GBtn.Visible = false end)

print("HUNT GHOST KING V5 - Ghost Tracker & ESP Loaded!")
