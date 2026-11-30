-- Tear mapper: read-only observation + local STOP button.
-- No require, remotes, HTTP, hooks, or teleport.

local W = game:GetService("Workspace")
local Players = game:GetService("Players")
local H = game:GetService("HttpService")
local player = Players.LocalPlayer
local parent = player and player:FindFirstChildOfClass("PlayerGui")
if not parent then
    warn("TEAR_MAP | Karakter/UI belum siap.")
    return
end

local UI_NAME = "TearMapMonitor"
if parent:FindFirstChild(UI_NAME) then
    warn("TEAR_MAP | Pemantau ini masih ada. Tekan STOP dahulu.")
    return
end

local points = {
    {"Fisherman", 43.6, 9.9, 2813.2},
    {"Cooper Canyon", -4145.0, 7.9, 617.4},
    {"Kohana", -643.8, 16.0, 627.4},
    {"Kohana Volcano", -511.6, 18.0, 155.4},
    {"Coral", -2794.4, 9.3, 2094.1},
    {"Esoteric", 3195.0, -1302.7, 1457.4},
    {"Tropical", -2038.5, 6.3, 3666.0},
    {"Crater", 974.1, 7.4, 4892.2},
    {"Treasure Room", -3600.5, -266.6, -1557.5},
    {"Sysipus Isle", -3693.9, -135.6, -1039.8},
    {"Planetary Obser", 385.3, 3.3, 2147.3},
    {"Lava Basin", 1022.5, 85.9, -10243.9},
    {"Ancient Jungle", 1313.1, 7.8, -177.6},
    {"Secret Temple", 1485.8, 7.9, -545.3},
    {"Esoteric Groove", 2425.7, -1150.3, 1299.0},
    {"Stringray", -2043.6, 5.8, -587.4},
    {"Canyoon Mines", -4166.6, -554.2, 534.8},
    {"Underwater", -3183.4, -636.6, -10232.1},
    {"Sewers", -1416.6, -1041.6, -10411.4},
    {"Ancient Ruin", 6050.2, -553.0, 4444.1},
    {"Pirate Cove", 3330.6, 4.2, 3540.4},
    {"Gloomcamp", 5827.2, -860.2, 12328.3},
    {"Highwind", 469.3, 1897.9, -5666.4},
    {"Cloudstone Temple", 287.7, 690.1, -5573.2},
    {"Elemental", -664.6, 4.2, 5155.2},
    {"Ruang Tahta", -1235.2, -853.1, 5502.5},
    {"Pirate Treasure", 3349.4, -297.9, 3086.0},
    {"Crystal Depth", 5614.2, -903.6, 15345.9},
    {"Underground Cellar", 2161.4, -91.2, -729.2},
}

for _, point in ipairs(points) do
    point.position = Vector3.new(point[2], point[3], point[4])
end

local statusLabel
local started = os.clock()
local running = true
local reason = "MANUAL"
local previous = {}
local first = true
local reports = 0

local function round(n)
    return math.round(n * 10) / 10
end

local function log(kind, data)
    data = data or {}
    data.kind = kind
    data.seconds = math.floor(os.clock() - started)
    local ok, text = pcall(function()
        return H:JSONEncode(data)
    end)
    if ok then print("TEAR_MAP | " .. text) end
end

local function nearest(position)
    local name, distance
    for _, point in ipairs(points) do
        local d = (position - point.position).Magnitude
        if not distance or d < distance then
            name, distance = point[1], d
        end
    end
    return name, distance
end

local function positionOf(object)
    if object:IsA("BasePart") then
        return object.Position
    elseif object:IsA("Model") then
        return object:GetPivot().Position
    elseif object:IsA("Attachment") then
        return object.WorldPosition
    end
end

local function report(kind, position)
    local name, distance = nearest(position)
    reports = reports + 1
    log(kind, {
        nearest_reference = name,
        reference_distance = round(distance),
        x = round(position.X),
        y = round(position.Y),
        z = round(position.Z),
    })
end

local gui = Instance.new("ScreenGui")
gui.Name = UI_NAME
gui.ResetOnSpawn = false

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(240, 150)
panel.Position = UDim2.new(0, 12, 0.5, -75)
panel.BackgroundColor3 = Color3.fromRGB(29, 24, 40)
panel.BorderSizePixel = 0
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 0, 28)
title.Position = UDim2.fromOffset(10, 2)
title.BackgroundTransparency = 1
title.Text = "DNA by Panda"
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextColor3 = Color3.fromRGB(225, 205, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(28, 24)
minimize.Position = UDim2.new(1, -34, 0, 4)
minimize.BackgroundColor3 = Color3.fromRGB(65, 48, 85)
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 18
minimize.Text = "-"
minimize.Parent = panel

local panda = Instance.new("TextButton")
panda.Size = UDim2.fromOffset(44, 44)
panda.Position = panel.Position
panda.BackgroundColor3 = Color3.fromRGB(45, 32, 62)
panda.Text = "🐼"
panda.TextSize = 28
panda.Visible = false
panda.Parent = gui
local pandaCorner = Instance.new("UICorner")
pandaCorner.CornerRadius = UDim.new(1, 0)
pandaCorner.Parent = panda

local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -16, 0, 25)
button.Position = UDim2.new(0, 8, 1, -32)
button.Text = "STOP"
button.TextSize = 12
button.BackgroundColor3 = Color3.fromRGB(125, 38, 65)
button.TextColor3 = Color3.new(1, 1, 1)
button.Parent = panel

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 80)
statusLabel.Position = UDim2.fromOffset(8, 31)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.new(1, 1, 1)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextWrapped = true
statusLabel.Text = "Menunggu Tear yang tersedia di klien..."
statusLabel.Parent = panel
-- Lampu notifikasi terpisah dari detektor jarak.
local notificationConnections = {}
local lamp = Instance.new("Frame")
lamp.Name = "LampuNotifikasi"
lamp.Size = UDim2.fromOffset(12, 12)
lamp.Position = UDim2.new(1, -54, 0, 10)
lamp.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
lamp.BorderSizePixel = 0
lamp.Parent = panel
local lampCorner = Instance.new("UICorner", lamp)
lampCorner.CornerRadius = UDim.new(1, 0)
title.Size = UDim2.new(1, -70, 0, 28)
local smallLamp = lamp:Clone()
smallLamp.Position = UDim2.new(1, -13, 0, 1)
smallLamp.Parent = panda
local TextChatService = game:GetService("TextChatService")
local watchedText = setmetatable({}, {__mode = "k"})
local function notificationConnect(signal, callback)
    table.insert(notificationConnections, signal:Connect(callback))
end
local function hasWord(text, words)
    for _, word in ipairs(words) do
        if string.find(text, word, 1, true) then return true end
    end
    return false
end
local function readNotification(raw)
    if not running or type(raw) ~= "string" then return end
    local text = string.lower(raw:gsub("<[^>]->", ""))
    if not string.find(text, "tear", 1, true) then return end
    local color
    if hasWord(text, {"found an anomaly tear", "anomaly tear gave you", "collected", "claimed", "picked up", "diambil", "mengambil", "dikumpulkan"}) then
        color = Color3.fromRGB(220, 40, 45)
    elseif hasWord(text, {"has opened", "spawn", "appeared", "muncul"}) then
        color = Color3.fromRGB(0, 210, 80)
    end
    if color then
        lamp.BackgroundColor3 = color
        smallLamp.BackgroundColor3 = color
    end
end
local function textVisible(object)
    local ancestor = object
    while ancestor and ancestor ~= parent do
        if ancestor:IsA("GuiObject") and not ancestor.Visible then return false end
        if ancestor:IsA("ScreenGui") and not ancestor.Enabled then return false end
        ancestor = ancestor.Parent
    end
    return ancestor == parent
end
local function watchText(object, isNew)
    if object:IsDescendantOf(gui) or watchedText[object] then return end
    if not (object:IsA("TextLabel") or object:IsA("TextButton")) then return end
    watchedText[object] = true
    local function inspect()
        if running and object:IsDescendantOf(parent) and textVisible(object) then
            readNotification(object.Text)
        end
    end
    local lastVisibleText
    if not isNew and textVisible(object) then
        lastVisibleText = object.Text -- Jangan putar ulang riwayat lama.
    end
    local function checkChange()
        if not running or not object:IsDescendantOf(parent) then return end
        if textVisible(object) then
            if object.Text ~= lastVisibleText then
                lastVisibleText = object.Text
                inspect()
            end
        else
            lastVisibleText = nil
        end
    end
    notificationConnect(object:GetPropertyChangedSignal("Text"), checkChange)
    notificationConnect(object:GetPropertyChangedSignal("Visible"), checkChange)
    task.spawn(function()
        while running and object:IsDescendantOf(parent) do
            checkChange()
            task.wait(0.25)
        end
    end)
    if isNew then task.defer(checkChange) end
end
notificationConnect(parent.DescendantAdded, function(object) watchText(object, true) end)
for _, object in ipairs(parent:GetDescendants()) do watchText(object, false) end
local chatOK, chatError = pcall(function()
    notificationConnect(TextChatService.MessageReceived, function(message)
        readNotification(message.Text)
    end)
end)
if not chatOK then warn("Chat monitor: " .. tostring(chatError)) end
gui.Parent = parent

local minimizeConnection = minimize.Activated:Connect(function()
    panel.Visible = false
    panda.Visible = true
end)
local restoreConnection = panda.Activated:Connect(function()
    panda.Visible = false
    panel.Visible = true
end)
local connection = button.Activated:Connect(function()
    reason = "MANUAL"
    running = false
end)
log("START", {mode = "manual_stop", references = #points, scope = "Client-visible AnomalyTears only"})

local ok, err = pcall(function()
    local waiting = false
    while running do
        if gui.Parent ~= parent then
            reason = "UI_REMOVED"
            break
        end
        local current = {}
        local closestPosition, closestDistance
        local observedCount = 0
        local character = player.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        local folder = W:FindFirstChild("AnomalyTears")
        if not folder then
            if not waiting then
                log("WAITING_FOLDER")
                waiting = true
            end
        else
            waiting = false
            for _, object in ipairs(folder:GetDescendants()) do
                local readOK, position = pcall(function()
                    if not object:IsDescendantOf(folder) then return nil end
                    local ancestor = object.Parent
                    while ancestor and ancestor ~= folder do
                        if ancestor:IsA("Model") then return nil end
                        ancestor = ancestor.Parent
                    end
                    return positionOf(object)
                end)
                if readOK and position then
                    observedCount = observedCount + 1
                    local distance = rootPart and (position - rootPart.Position).Magnitude or math.huge
                    if not closestPosition or distance < closestDistance then
                        closestPosition, closestDistance = position, distance
                    end
                    local old = previous[object]
                    if not old then
                        report(first and "EXISTING" or "APPEARED", position)
                        current[object] = position
                    elseif (position - old).Magnitude >= 5 then
                        report("MOVED", position)
                        current[object] = position
                    else
                        -- Keep last reported position for movement comparison.
                        current[object] = old
                    end
                end
            end
        end
        for object, oldPosition in pairs(previous) do
            if not current[object] then
                report("NO_LONGER_OBSERVED", oldPosition)
            end
        end
        if first then
            local count = 0
            for _ in pairs(current) do count = count + 1 end
            log("BASELINE", {objects = count})
            first = false
        end
        if closestPosition then
            local name, distanceToReference = nearest(closestPosition)
            local playerDistance = rootPart and string.format("%.1f stud", closestDistance) or "karakter belum siap"
            statusLabel.Text = string.format(
                "Tear terbaca: %d | Terdekat darimu: %s\nAcuan wilayah: %s (%.1f stud)\nX %.1f | Y %.1f | Z %.1f\nAcuan terdekat, bukan batas wilayah pasti.",
                observedCount, playerDistance, name, distanceToReference,
                closestPosition.X, closestPosition.Y, closestPosition.Z
            )
        else
            statusLabel.Text = "Tidak ada Tear berposisi yang terbaca di klien saat ini.\nIni tidak berarti tidak ada Tear di seluruh map."
        end
        previous = current
        task.wait(1)
    end
end)

running = false
for _, notificationConnection in ipairs(notificationConnections) do
    notificationConnection:Disconnect()
end
connection:Disconnect()
minimizeConnection:Disconnect()
restoreConnection:Disconnect()
gui:Destroy()
if not ok then
    reason = "ERROR"
    log("ERROR", {message = tostring(err):sub(1, 180)})
end
log("STOP", {reason = reason, reports = reports})
