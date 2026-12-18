-- HISANNO ping test: 1 KB, no network inside, no CoreGui, no file io.
-- If this freezes the phone, the executor/device is the problem, not HISANNO.
local plr = game:GetService("Players").LocalPlayer
local pg = plr and plr:FindFirstChild("PlayerGui")
if not pg then
    return
end

local old = pg:FindFirstChild("HISANNO_PING")
if old then
    old:Destroy()
end

local sg = Instance.new("ScreenGui")
sg.Name = "HISANNO_PING"
sg.ResetOnSpawn = false
sg.DisplayOrder = 1200

local box = Instance.new("Frame")
box.AnchorPoint = Vector2.new(0.5, 0.5)
box.Position = UDim2.fromScale(0.5, 0.5)
box.Size = UDim2.fromOffset(240, 110)
box.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
box.BorderSizePixel = 0
box.Parent = sg

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = box

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(138, 92, 246)
stroke.Transparency = 0.35
stroke.Parent = box

local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.Size = UDim2.new(1, -24, 0, 30)
label.Position = UDim2.fromOffset(12, 10)
label.Font = Enum.Font.GothamBold
label.TextSize = 15
label.TextColor3 = Color3.fromRGB(246, 246, 248)
label.TextXAlignment = Enum.TextXAlignment.Left
label.Text = "PING OK - script runs"
label.Parent = box

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -24, 0, 38)
btn.Position = UDim2.fromOffset(12, 56)
btn.BackgroundColor3 = Color3.fromRGB(138, 92, 246)
btn.BorderSizePixel = 0
btn.AutoButtonColor = false
btn.Font = Enum.Font.GothamMedium
btn.TextSize = 13
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "tap me"
btn.Parent = box

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 9)
btnCorner.Parent = btn

btn.MouseButton1Click:Connect(function()
    label.Text = "PING OK - tap works"
end)
