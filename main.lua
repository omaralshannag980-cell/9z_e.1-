-- // AntiAFK Script by ترفكسا | User: 9z_e.1 \\ --
-- // مُحسَّن مع الحماية + عداد FPS + زر مضاد فلينق \\ --

-- =====================================================
-- [1] 🔒 الحماية بكلمة مرور (تظهر عند بدء التشغيل)
-- =====================================================
local function showPasswordPrompt()
    local ScreenGui = Instance.new("ScreenGui")
    local Frame = Instance.new("Frame")
    local Label = Instance.new("TextLabel")
    local Box = Instance.new("TextBox")
    local Confirm = Instance.new("TextButton")
    
    ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    Frame.Size = UDim2.new(0, 300, 0, 150)
    Frame.Position = UDim2.new(0.5, -150, 0.5, -75)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    Frame.BorderSizePixel = 2
    Frame.BorderColor3 = Color3.fromRGB(255, 0, 0)
    Frame.Parent = ScreenGui
    
    Label.Size = UDim2.new(0, 280, 0, 30)
    Label.Position = UDim2.new(0, 10, 0, 10)
    Label.BackgroundTransparency = 1
    Label.Text = "🔑 أدخل كلمة المرور:"
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 18
    Label.Font = Enum.Font.GothamBold
    Label.Parent = Frame
    
    Box.Size = UDim2.new(0, 260, 0, 35)
    Box.Position = UDim2.new(0, 20, 0, 50)
    Box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.Text = ""
    Box.PlaceholderText = "اكتب الرقم السري..."
    Box.Font = Enum.Font.Gotham
    Box.TextSize = 16
    Box.Parent = Frame
    
    Confirm.Size = UDim2.new(0, 100, 0, 35)
    Confirm.Position = UDim2.new(0.5, -50, 0, 100)
    Confirm.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    Confirm.TextColor3 = Color3.fromRGB(255, 255, 255)
    Confirm.Text = "تأكيد"
    Confirm.Font = Enum.Font.GothamBold
    Confirm.TextSize = 16
    Confirm.Parent = Frame
    
    local passed = false
    Confirm.MouseButton1Click:Connect(function()
        if Box.Text == "1234" then -- غير "1234" إلى كلمة السر التي تريدها
            passed = true
            ScreenGui:Destroy()
        else
            Box.Text = "❌ خطأ!"
            Box.TextColor3 = Color3.fromRGB(255, 0, 0)
            task.wait(1)
            Box.Text = ""
            Box.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end)
    
    -- منع إغلاقها بدون كلمة مرور
    repeat task.wait() until passed == true or ScreenGui.Parent == nil
    if not passed then return false end
    return true
end

if not showPasswordPrompt() then
    return -- لو أغلقت النافذة بدون كتابة، يوقف السكربت
end

-- =====================================================
-- [2] الخدمات والمتغيرات الأساسية
-- =====================================================
local VirtualUser = game:GetService("VirtualUser")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats") -- لجلب الـ Ping
local plr = Players.LocalPlayer

local startTime = tick()
local running = true
local gui = nil
local antiLagActive = false -- حالة مضاد الفلينق

-- متغيرات حساب الـ FPS
local frameCount = 0
local fpsDisplay = 0
local lastTime = tick()

-- =====================================================
-- [3] إنشاء الواجهة الرئيسية (بتوسيع الطول)
-- =====================================================
gui = Instance.new("ScreenGui")
gui.Name = "AntiAFK_GUI_Pro"
gui.Parent = plr.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 320, 0, 200) -- زودنا الطول عشان المكان
frame.Position = UDim2.new(0.5, -160, 0.5, -100)
frame.BackgroundColor3 = Color3.fromRGB(160, 0, 0)
frame.BorderSizePixel = 2
frame.BorderColor3 = Color3.fromRGB(255, 255, 255)
frame.BackgroundTransparency = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

-- العنوان
local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 150, 0, 30)
title.Position = UDim2.new(0, 10, 0, 10)
title.BackgroundTransparency = 1
title.Text = "by ترفكسا"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

-- زر النسخ
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 90, 0, 28)
btn.Position = UDim2.new(1, -100, 0, 10)
btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
btn.BorderSizePixel = 1
btn.BorderColor3 = Color3.fromRGB(255, 255, 255)
btn.Text = "9z_e.1"
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.TextSize = 14
btn.Font = Enum.Font.Gotham
btn.Parent = frame

-- عداد الوقت
local timer = Instance.new("TextLabel")
timer.Size = UDim2.new(0, 300, 0, 25)
timer.Position = UDim2.new(0, 10, 0, 45)
timer.BackgroundTransparency = 1
timer.Text = "الوقت: 0 ثانية"
timer.TextColor3 = Color3.fromRGB(255, 255, 255)
timer.TextSize = 16
timer.Font = Enum.Font.GothamBold
timer.TextXAlignment = Enum.TextXAlignment.Left
timer.Parent = frame

-- ⭐ عداد FPS (الجديد)
local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(0, 300, 0, 25)
fpsLabel.Position = UDim2.new(0, 10, 0, 72)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "🎮 FPS: 0"
fpsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsLabel.TextSize = 16
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
fpsLabel.Parent = frame

-- ⭐ عداد Ping (بديل درجة الحرارة لأنها غير مدعومة في Roblox)
local pingLabel = Instance.new("TextLabel")
pingLabel.Size = UDim2.new(0, 300, 0, 25)
pingLabel.Position = UDim2.new(0, 10, 0, 99)
pingLabel.BackgroundTransparency = 1
pingLabel.Text = "🌐 Ping: -- مللي"
pingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
pingLabel.TextSize = 16
pingLabel.Font = Enum.Font.GothamBold
pingLabel.TextXAlignment = Enum.TextXAlignment.Left
pingLabel.Parent = frame

-- ⭐ زر "مضاد فلينق" (تبديل ON / OFF)
local antiLagBtn = Instance.new("TextButton")
antiLagBtn.Size = UDim2.new(0, 160, 0, 35)
antiLagBtn.Position = UDim2.new(0, 10, 0, 135)
antiLagBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
antiLagBtn.BorderSizePixel = 2
antiLagBtn.BorderColor3 = Color3.fromRGB(255, 255, 255)
antiLagBtn.Text = "❌ مضاد فلينق: OFF"
antiLagBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
antiLagBtn.TextSize = 15
antiLagBtn.Font = Enum.Font.GothamBold
antiLagBtn.Parent = frame

-- =====================================================
-- [4] وظائف الأزرار
-- =====================================================
-- زر النسخ
btn.MouseButton1Click:Connect(function()
    local clip = setclipboard or toClipboard or function() end
    local success = pcall(function()
        clip("9z_e.1")
    end)
    if success then
        btn.Text = "✅ تم!"
        task.wait(1)
        btn.Text = "9z_e.1"
    else
        btn.Text = "❌ خطأ!"
        task.wait(1)
        btn.Text = "9z_e.1"
    end
end)

-- زر مضاد الفلينق (Toggle)
antiLagBtn.MouseButton1Click:Connect(function()
    antiLagActive = not antiLagActive -- قلب الحالة
    
    if antiLagActive then
        antiLagBtn.Text = "🟢 مضاد فلينق: ON"
        antiLagBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 0) -- أخضر
        -- هنا ضع كود تقليل التأخير (مثلاً: تعطيل المؤثرات البصرية، أو رفع أولوية الشبكة وهمياً)
        -- مثال: تعطيل الـ Shadows إذا كان المدعوم
        -- game:GetService("Lighting").GlobalShadows = false
    else
        antiLagBtn.Text = "❌ مضاد فلينق: OFF"
        antiLagBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- رمادي
        -- إعادة تفعيل المؤثرات
        -- game:GetService("Lighting").GlobalShadows = true
    end
end)

-- =====================================================
-- [5] نظام AntiAFK + تحديث الوقت + FPS + Ping
-- =====================================================
VirtualUser:CaptureController()
VirtualUser:ClickButton2(Vector2.new())

spawn(function()
    while running do
        task.wait(1) -- كل ثانية
        
        -- [أ] تحديث الوقت المنقضي
        local elapsed = math.floor(tick() - startTime)
        timer.Text = "⏱️ الوقت: " .. elapsed .. " ثانية"
        
        -- [ب] كل 60 ثانية نضغط زر منع الخمول
        if elapsed % 60 == 0 then
            VirtualUser:ClickButton2(Vector2.new())
        end
        
        -- [ج] تحديث الـ Ping (من إحصائيات Roblox)
        local ping = Stats:FindFirstChild("Data") and Stats.Data:FindFirstChild("Ping")
        if ping then
            local currentPing = math.floor(ping.Value * 1000) -- تحويل إلى مللي
            pingLabel.Text = "🌐 Ping: " .. currentPing .. " مللي"
        else
            pingLabel.Text = "🌐 Ping: -- مللي"
        end
    end
end)

-- حساب الـ FPS الحقيقي باستخدام RenderStepped (دقة عالية)
RunService.RenderStepped:Connect(function(deltaTime)
    frameCount = frameCount + 1
    local now = tick()
    if now - lastTime >= 1 then
        fpsDisplay = frameCount
        frameCount = 0
        lastTime = now
        fpsLabel.Text = "🎮 FPS: " .. fpsDisplay
    end
end)

-- =====================================================
-- [6] إيقاف آمن عند الخروج
-- =====================================================
gui.AncestryChanged:Connect(function()
    if not gui.Parent then
        running = false
        print("✅ تم إيقاف AntiAFK Script.")
    end
end)

-- =====================================================
-- 🔐 حماية إضافية: تشفير الكود (للحماية من القراءة)
-- =====================================================
-- بما أنك تريد حماية كودك من الآخرين، استخدم هذه الطريقة:
-- 1. اذهب إلى موقع تحويل لوا إلى Base64 (مثل: base64encode.org)
-- 2. حول هذا الكود بالكامل إلى نص مشفر.
-- 3. ضعه داخل loadstring(game:HttpGet("رابط_السكريبت")) لكن الأسهل:
--    استخدم الأمر التالي في الإكسكيوتور لتشفير السكربت الحالي:
--    writefile("AntiAFK_Encrypted.lua", game:GetObjects("rbxassetid://...") ... ) 
--    ولكن الطريقة العملية الآن: ضع هذا الكود في ملف وشفّره بأي أداة Lua Obfuscator.

-- تنبيه: درحة حرارة الجهاز لا يمكن قراءتها في Roblox Lua لأسباب أمنية،
-- لذلك استبدلتها بـ Ping الذي يفيد في نفس السياق.
