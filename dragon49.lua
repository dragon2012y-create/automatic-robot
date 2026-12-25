--// DRAGON HUB - UI ONLY
--// เก็บไว้เฉพาะหน้าต่าง UI และระบบเปิด/ปิด UI ด้วยการแตะ 4 นิ้ว 2 ครั้ง

local UserInputService = game:GetService("UserInputService")

local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

local Window = WindUI:CreateWindow({
    Title = "DRAGON HUB",
    Icon = "",
    IconSize = 40,
    Folder = "MyTestHub",
    Size = UDim2.fromOffset(500, 400),
    Theme = "Dark",
    Transparent = true,
})

-- ปิดปุ่มเปิดหน้าต่างเล็กของไลบรารี
local function hideOpenButton()
    pcall(function()
        Window:EditOpenButton({ Enabled = false })
    end)
end

hideOpenButton()

-- แท็บว่าง: ไม่มีระบบแต่งตัวหรือฟังก์ชันอื่นเหลืออยู่
local MainTab = Window:Tab({
    Title = "หน้าหลัก",
    Icon = "house",
})

pcall(function()
    Window:SelectTab(1)
end)

--------------------------------------------------
-- แตะ 4 นิ้ว 2 ครั้ง เพื่อเปิด/ปิด UI
--------------------------------------------------

local FINGERS = 4
local GROUP_WINDOW = 0.5
local DOUBLE_WINDOW = 0.9

local uiVisible = true

local function reallyClosed()
    local ok, closed = pcall(function()
        return Window.Closed
    end)
    return ok and closed == true
end

pcall(function()
    Window:OnClose(function()
        uiVisible = false
    end)
end)

pcall(function()
    Window:OnOpen(function()
        uiVisible = true
    end)
end)

local function setUI(show)
    local ok = pcall(function()
        if show then
            Window:Open()
        else
            Window:Close()
        end
    end)

    if ok then
        uiVisible = show
    end

    if not show then
        hideOpenButton()
    else
        task.delay(0.5, function()
            if uiVisible and reallyClosed() then
                pcall(function()
                    Window:Open()
                end)
            end
        end)
    end
end

local function toggleUI()
    local isOpen = uiVisible and not reallyClosed()
    setUI(not isOpen)
end

local starts = {}
local lastGroup = 0

local function isDown(touch)
    local state = touch.UserInputState
    return state ~= Enum.UserInputState.End
        and state ~= Enum.UserInputState.Cancel
end

UserInputService.TouchStarted:Connect(function(touch)
    local now = os.clock()
    local keep = {}

    for _, entry in ipairs(starts) do
        if now - entry.time <= GROUP_WINDOW and isDown(entry.touch) then
            keep[#keep + 1] = entry
        end
    end

    keep[#keep + 1] = {
        time = now,
        touch = touch,
    }
    starts = keep

    if #starts >= FINGERS then
        starts = {}

        if now - lastGroup <= DOUBLE_WINDOW then
            lastGroup = 0
            toggleUI()
        else
            lastGroup = now
        end
    end
end)

UserInputService.TouchEnded:Connect(function(touch)
    for i = #starts, 1, -1 do
        if starts[i].touch == touch then
            table.remove(starts, i)
        end
    end
end)

-- เริ่มต้นโดยซ่อนหน้าต่างไว้ก่อน
task.delay(0.5, function()
    setUI(false)
end)
