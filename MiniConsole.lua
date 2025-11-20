-- Roblox Mini Console (LocalScript)
-- 사용법:
-- 1) 이 코드를 LocalScript로 만들어 StarterPlayerScripts 또는 StarterGui에 넣으세요.
-- 2) 스크립트를 실행하면 플레이어 GUI에 바로 미니콘솔이 생성됩니다.
-- 설명: Studio 출력(LogService.MessageOut)을 수집하고, print/warn/error를 오버라이드하여 가능한 한 많은 로그를 화면에 표시합니다.
-- 또한 간단한 명령 입력창이 있어 클라이언트에서 Lua 코드를 실행할 수 있습니다.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LogService = game:GetService("LogService")

local player = Players.LocalPlayer
if not player then
    Players.PlayerAdded:Wait()
    player = Players.LocalPlayer
end

-- 중복 생성 방지
if player.PlayerGui:FindFirstChild("MiniConsole_ScreenGui") then
    return
end

-- 유틸 함수
local function new(class, props)
    local obj = Instance.new(class)
    if props then
        for k, v in pairs(props) do
            obj[k] = v
        end
    end
    return obj
end

-- ScreenGui
local screenGui = new("ScreenGui", {
    Name = "MiniConsole_ScreenGui",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999
})
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Root Frame
local rootFrame = new("Frame", {
    Name = "MiniConsoleRoot",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 10),
    Size = UDim2.new(0, 420, 0, 200),
    BackgroundTransparency = 0.25,
    BackgroundColor3 = Color3.fromRGB(0,0,0),
    BorderSizePixel = 0,
    ZIndex = 9999
})
rootFrame.Parent = screenGui

-- Title Bar
local titleBar = new("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 0.6,
    BackgroundColor3 = Color3.fromRGB(20,20,20),
    BorderSizePixel = 0,
    ZIndex = 10000
})
titleBar.Parent = rootFrame

local titleLabel = new("TextLabel", {
    Name = "TitleLabel",
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.new(0,0,0,0),
    BackgroundTransparency = 1,
    Text = "Mini Console",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    Font = Enum.Font.SourceSansBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255,255,255),
    ZIndex = 10001
})
titleLabel.Parent = titleBar

-- Toggle Button
local toggleBtn = new("TextButton", {
    Name = "ToggleButton",
    Size = UDim2.new(0, 48, 1, 0),
    Position = UDim2.new(1, -48, 0, 0),
    BackgroundTransparency = 0.3,
    BackgroundColor3 = Color3.fromRGB(40,40,40),
    BorderSizePixel = 0,
    Text = "Hide",
    Font = Enum.Font.SourceSansBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255,255,255),
    ZIndex = 10002
})
toggleBtn.Parent = titleBar

-- Clear Button
local clearBtn = new("TextButton", {
    Name = "ClearButton",
    Size = UDim2.new(0, 48, 1, 0),
    Position = UDim2.new(1, -96, 0, 0),
    BackgroundTransparency = 0.3,
    BackgroundColor3 = Color3.fromRGB(40,40,40),
    BorderSizePixel = 0,
    Text = "Clear",
    Font = Enum.Font.SourceSansBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255,255,255),
    ZIndex = 10002
})
clearBtn.Parent = titleBar

-- 로그 영역
local logFrame = new("Frame", {
    Name = "LogFrame",
    Size = UDim2.new(1, 0, 1, -26),
    Position = UDim2.new(0,0,0,26),
    BackgroundTransparency = 1,
    ZIndex = 9999
})
logFrame.Parent = rootFrame

-- ScrollingFrame 개선 (스크롤바 추가)
local scrolling = new("ScrollingFrame", {
    Name = "Scrolling",
    Size = UDim2.new(1,0,1,-36),
    Position = UDim2.new(0,0,0,0),
    BackgroundTransparency = 1,
    CanvasSize = UDim2.new(0,0,0,0),
    ScrollBarThickness = 10,
    ScrollBarImageColor3 = Color3.fromRGB(180,180,180),
    VerticalScrollBarInset = Enum.ScrollBarInset.Always,
    ZIndex = 9999,
    AutomaticCanvasSize = Enum.AutomaticSize.Y
})
scrolling.Parent = logFrame

local uiList = new("UIListLayout", {
    Name = "LogList",
    FillDirection = Enum.FillDirection.Vertical,
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0,4)
})
uiList.Parent = scrolling

local uiPadding = new("UIPadding", {
    PaddingTop = UDim.new(0,6),
    PaddingBottom = UDim.new(0,6),
    PaddingLeft = UDim.new(0,6),
    PaddingRight = UDim.new(0,6)
})
uiPadding.Parent = scrolling

-- 스크롤 자동 이동
uiList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    local contentHeight = uiList.AbsoluteContentSize.Y
    local scrollHeight = scrolling.AbsoluteWindowSize.Y
    if contentHeight > scrollHeight then
        scrolling.CanvasPosition = Vector2.new(0, contentHeight - scrollHeight)
    end
end)

-- 입력창
local inputBox = new("TextBox", {
    Name = "CommandBox",
    Size = UDim2.new(1,-6,0,24),
    Position = UDim2.new(0,3,1,-30),
    AnchorPoint = Vector2.new(0,0),
    BackgroundTransparency = 0.6,
    BackgroundColor3 = Color3.fromRGB(30,30,30),
    Font = Enum.Font.Code,
    TextSize = 14,
    Text = "",
    ClearTextOnFocus = false,
    PlaceholderText = "명령어 입력 후 Enter -> 실행 (클라이언트 한정)",
    TextColor3 = Color3.fromRGB(255,255,255),
    ZIndex = 10000
})
inputBox.Parent = rootFrame

-- 로그 추가 함수
local function addLog(message, kind)
    kind = kind or "log"
    local lbl = new("TextLabel", {
        Name = "LogLine",
        BackgroundTransparency = 1,
        Size = UDim2.new(1,-12,0,18),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Font = Enum.Font.Code,
        TextSize = 14,
        TextWrapped = true,
        Text = message,
        ZIndex = 10000
    })
    if kind == "error" then
        lbl.TextColor3 = Color3.fromRGB(255,120,120)
    elseif kind == "warn" then
        lbl.TextColor3 = Color3.fromRGB(255,200,120)
    elseif kind == "info" then
        lbl.TextColor3 = Color3.fromRGB(120,220,255)
    else
        lbl.TextColor3 = Color3.fromRGB(220,220,220)
    end
    lbl.Parent = scrolling
end

-- Clear 버튼
clearBtn.MouseButton1Click:Connect(function()
    for _, v in ipairs(scrolling:GetChildren()) do
        if v:IsA("TextLabel") then v:Destroy() end
    end
    scrolling.CanvasPosition = Vector2.new(0,0)
end)

-- Show 버튼 (처음에는 숨김)
local showBtn = new("TextButton", {
    Name = "ShowButton",
    Size = UDim2.new(0, 60, 0, 24),
    Position = UDim2.new(1, -70, 0, 10),
    BackgroundColor3 = Color3.fromRGB(40,40,40),
    BorderSizePixel = 0,
    Text = "Show",
    Font = Enum.Font.SourceSansBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255,255,255),
    ZIndex = 10001,
    Visible = false
})
showBtn.Parent = screenGui

-- Toggle 버튼
local visible = true
toggleBtn.MouseButton1Click:Connect(function()
    visible = not visible
    rootFrame.Visible = visible
    toggleBtn.Text = visible and "Hide" or "Show"
    showBtn.Visible = not visible
end)

showBtn.MouseButton1Click:Connect(function()
    rootFrame.Visible = true
    toggleBtn.Text = "Hide"
    visible = true
    showBtn.Visible = false
end)

-- print/warn/error 오버라이드
local oldPrint, oldWarn, oldError = print, warn, error

print = function(...)
    local args = {...}
    local parts = {}
    for i=1,#args do parts[#parts+1] = tostring(args[i]) end
    local line = table.concat(parts,"\t")
    oldPrint(unpack(args))
    addLog(line,"log")
end

warn = function(...)
    local args = {...}
    local parts = {}
    for i=1,#args do parts[#parts+1] = tostring(args[i]) end
    local line = table.concat(parts,"\t")
    oldWarn(unpack(args))
    addLog(line,"warn")
end

error = function(...)
    local args = {...}
    local parts = {}
    for i=1,#args do parts[#parts+1] = tostring(args[i]) end
    local line = table.concat(parts,"\t")
    oldError(unpack(args))
    addLog(line,"error")
end

-- LogService 연결
pcall(function()
    LogService.MessageOut:Connect(function(message, messageType)
        local kind = "log"
        if messageType == Enum.MessageType.MessageError then kind = "error"
        elseif messageType == Enum.MessageType.MessageWarning then kind = "warn" end
        addLog(tostring(message), kind)
    end)
end)

-- Studio 히스토리
pcall(function()
    if LogService.GetLogHistory then
        for _, entry in ipairs(LogService:GetLogHistory()) do
            if type(entry)=="table" then
                local kind = "log"
                if entry.messageType == Enum.MessageType.MessageError then kind="error"
                elseif entry.messageType == Enum.MessageType.MessageWarning then kind="warn" end
                addLog(tostring(entry.message), kind)
            end
        end
    end
end)

-- 입력 실행
inputBox.FocusLost:Connect(function(enterPressed)
    if not enterPressed then return end
    local code = inputBox.Text
    if code == "" then return end
    addLog("> "..code,"info")
    local fn, err = loadstring("return ("..code..")")
    if not fn then fn, err = loadstring(code) end
    if not fn then
        addLog("[exec error] "..tostring(err),"error")
    else
        local ok,res = pcall(fn)
        if not ok then addLog("[runtime error] "..tostring(res),"error")
        else addLog(res==nil and "[nil]" or tostring(res),"info") end
    end
end)

-- 초기 로드 메시지
addLog("Mini Console loaded. Type Lua in the input box and press Enter.","info")

-- 항상 최상단 유지
spawn(function()
    while screenGui.Parent do
        rootFrame.ZIndex = 9999
        titleBar.ZIndex = 10000
        wait(2)
    end
end)
