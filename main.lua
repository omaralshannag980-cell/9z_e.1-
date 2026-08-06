-- سكربت التتبع المتطور (بالصورة والقائمة) By omarshannag1234

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService") -- للتعامل مع التواريخ

-- ===== واجهة المستخدم =====
local gui = Instance.new("ScreenGui")
gui.Name = "TrackerProGUI"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 480) -- ارتفاع أطول عشان القائمة
mainFrame.Position = UDim2.new(0.5, -190, 0, 15)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 1
mainFrame.BorderColor3 = Color3.fromRGB(200, 200, 200)
mainFrame.Parent = gui

-- ===== الصف العلوي (البحث والأزرار) =====
local topRow = Instance.new("Frame")
topRow.Size = UDim2.new(1, -10, 0, 40)
topRow.Position = UDim2.new(0, 5, 0, 5)
topRow.BackgroundTransparency = 1
topRow.Parent = mainFrame

-- زر O (أسود)
local btnO = Instance.new("TextButton")
btnO.Size = UDim2.new(0, 40, 0, 40)
btnO.Position = UDim2.new(0, 0, 0, 0)
btnO.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
btnO.Text = "O"
btnO.TextColor3 = Color3.fromRGB(255, 255, 255)
btnO.TextScaled = true
btnO.Font = Enum.Font.GothamBold
btnO.Parent = topRow

-- حقل البحث
local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(0, 150, 0, 40)
searchBox.Position = UDim2.new(0, 45, 0, 0)
searchBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
searchBox.BackgroundTransparency = 0.2
searchBox.Text = ""
searchBox.PlaceholderText = "3 أحرف..."
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.TextScaled = true
searchBox.Font = Enum.Font.Gotham
searchBox.Parent = topRow

-- زر تسجيل (أحمر)
local btnRecord = Instance.new("TextButton")
btnRecord.Size = UDim2.new(0, 80, 0, 40)
btnRecord.Position = UDim2.new(1, -85, 0, 0)
btnRecord.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
btnRecord.Text = "تسجيل"
btnRecord.TextColor3 = Color3.fromRGB(255, 255, 255)
btnRecord.TextScaled = true
btnRecord.Font = Enum.Font.GothamBold
btnRecord.Parent = topRow

-- ===== منطقة عرض بيانات اللاعب الحالي (الصورة + الاسم + الوقت) =====
local playerDisplay = Instance.New("Frame")
playerDisplay.Size = UDim2.new(1, -10, 0, 70)
playerDisplay.Position = UDim2.new(0, 5, 0, 50)
playerDisplay.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
playerDisplay.BackgroundTransparency = 0.3
playerDisplay.BorderSizePixel = 0
playerDisplay.Parent = mainFrame

-- صورة اللاعب (وجهه)
local avatarImage = Instance.new("ImageLabel")
avatarImage.Size = UDim2.new(0, 60, 0, 60)
avatarImage.Position = UDim2.new(0, 5, 0, 5)
avatarImage.BackgroundTransparency = 1
avatarImage.Image = "rbxassetid://0" -- تظهر بعد البحث
avatarImage.Parent = playerDisplay

-- اسم اللاعب
local playerNameLabel = Instance.new("TextLabel")
playerNameLabel.Size = UDim2.new(0, 200, 0, 30)
playerNameLabel.Position = UDim2.new(0, 70, 0, 5)
playerNameLabel.BackgroundTransparency = 1
playerNameLabel.Text = "إنتظر البحث..."
playerNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
playerNameLabel.TextXAlignment = Enum.TextXAlignment.Left
playerNameLabel.TextScaled = true
playerNameLabel.Font = Enum.Font.GothamBold
playerNameLabel.Parent = playerDisplay

-- حالة الدخول/الخروج والوقت (جنب بعض)
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 250, 0, 25)
statusLabel.Position = UDim2.new(0, 70, 0, 38)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "دخول: 0  |  خروج: 0  |  الوقت: 00:00"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = playerDisplay

-- ===== قائمة السجل (التاريخ) =====
local logFrame = Instance.new("ScrollingFrame")
logFrame.Size = UDim2.new(1, -10, 0, 300)
logFrame.Position = UDim2.new(0, 5, 0, 130)
logFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
logFrame.BackgroundTransparency = 0.2
logFrame.BorderSizePixel = 1
logFrame.BorderColor3 = Color3.fromRGB(100, 100, 100)
logFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
logFrame.ScrollBarThickness = 4
logFrame.Parent = mainFrame

-- عنوان القائمة
local logTitle = Instance.new("TextLabel")
logTitle.Size = UDim2.new(1, 0, 0, 25)
logTitle.BackgroundTransparency = 1
logTitle.Text = "📋 سجل الدخول والخروج"
logTitle.TextColor3 = Color3.fromRGB(255, 255, 0)
logTitle.TextScaled = true
logTitle.Font = Enum.Font.GothamBold
logTitle.Parent = logFrame

-- ===== متغيرات التتبع =====
local trackedPlayer = nil
local isRecording = false
local startTick = 0
local elapsedSeconds = 0
local isPlayerExited = false
local logEntries = {} -- لتخزين عناصر القائمة

-- ===== دالة جلب صورة اللاعب =====
local function getPlayerAvatar(userId)
    local success, imageUrl = pcall(function()
        return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
    end)
    if success and imageUrl then
        return imageUrl
    end
    return "rbxassetid://0"
end

-- ===== دالة البحث عن لاعب بأول 3 حروف =====
local function searchPlayer(query)
    if string.len(query) < 3 then return nil end
    local lowerQuery = string.lower(query)
    for _, player in pairs(Players:GetPlayers()) do
        if string.sub(string.lower(player.Name), 1, 3) == lowerQuery then
            return player
        end
    end
    return nil
end

-- ===== دالة إضافة سجل جديد للقائمة =====
local function addLogEntry(playerName, entryTime, exitTime)
    local entry = Instance.new("TextLabel")
    entry.Size = UDim2.new(1, -5, 0, 20)
    entry.BackgroundTransparency = 1
    entry.Text = string.format("🟢 %s  |  دخول: %s  |  خروج: %s", playerName, entryTime, exitTime or "لم يخرج")
    entry.TextColor3 = Color3.fromRGB(220, 220, 220)
    entry.TextXAlignment = Enum.TextXAlignment.Left
    entry.TextScaled = true
    entry.Font = Enum.Font.Gotham
    entry.Parent = logFrame

    -- تحديث حجم القائمة
    local count = #logFrame:GetChildren()
    logFrame.CanvasSize = UDim2.new(0, 0, 0, count * 22)
    table.insert(logEntries, entry)
end

-- ===== حدث خروج اللاعب =====
local function onPlayerRemoving(player)
    if player == trackedPlayer and isRecording then
        isPlayerExited = true
        isRecording = false
        local exitTime = os.date("%H:%M:%S")
        -- تحديث النص العلوي
        statusLabel.Text = "دخول: 1  |  خروج: 1  |  الوقت: " .. string.format("%02d:%02d", math.floor(elapsedSeconds/60), elapsedSeconds%60)
        -- إضافة السجل مع وقت الخروج
        local entryTime = os.date("%H:%M:%S", startTick)
        addLogEntry(player.Name .. " (" .. player.DisplayName .. ")", entryTime, exitTime)
        trackedPlayer = nil
        btnRecord.Text = "تسجيل"
    end
end
Players.PlayerRemoving:Connect(onPlayerRemoving)

-- ===== تحديث الوقت كل نص ثانية =====
coroutine.wrap(function()
    while wait(0.3) do
        if isRecording and trackedPlayer and not isPlayerExited then
            elapsedSeconds = math.floor(tick() - startTick)
            local mins = math.floor(elapsedSeconds / 60)
            local secs = elapsedSeconds % 60
            statusLabel.Text = string.format("دخول: 1  |  خروج: 0  |  الوقت: %02d:%02d", mins, secs)
        end
    end
end)()

-- ===== زر التسجيل =====
btnRecord.MouseButton1Click:Connect(function()
    local query = searchBox.Text
    if string.len(query) < 3 then
        searchBox.PlaceholderText = "أدخل 3 حروف!"
        return
    end

    local found = searchPlayer(query)
    if not found then
        searchBox.PlaceholderText = "مافي لاعب!"
        return
    end

    -- حفظ البيانات
    trackedPlayer = found
    isRecording = true
    isPlayerExited = false
    startTick = tick()
    elapsedSeconds = 0

    -- جلب الصورة وعرضها (دالة غير متزامنة)
    coroutine.wrap(function()
        local imgUrl = getPlayerAvatar(found.UserId)
        avatarImage.Image = imgUrl
    end)()

    -- تحديث النصوص
    playerNameLabel.Text = found.Name .. " (" .. found.DisplayName .. ")"
    statusLabel.Text = "دخول: 1  |  خروج: 0  |  الوقت: 00:00"
    btnRecord.Text = "جاري..."
    searchBox.PlaceholderText = "متتبع: " .. found.Name
end)

-- ===== زر O (مسح ووقف) =====
btnO.MouseButton1Click:Connect(function()
    searchBox.Text = ""
    searchBox.PlaceholderText = "3 أحرف..."
    if isRecording then
        isRecording = false
        btnRecord.Text = "تسجيل"
        -- لو كان الشخص لسه داخل وما طلع، نسجله كخروج يدوي
        if trackedPlayer and not isPlayerExited then
            local entryTime = os.date("%H:%M:%S", startTick)
            addLogEntry(trackedPlayer.Name .. " (" .. trackedPlayer.DisplayName .. ")", entryTime, "تم الإلغاء")
            trackedPlayer = nil
            playerNameLabel.Text = "إنتظر البحث..."
            avatarImage.Image = "rbxassetid://0"
            statusLabel.Text = "دخول: 0  |  خروج: 0  |  الوقت: 00:00"
        end
    end
end)

-- تنبيه: إذا غادر اللاعب أثناء التسجيل، يتم التسجيل تلقائياً في القائمة عن طريق الحدث أعلاه
