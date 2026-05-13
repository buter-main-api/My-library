-- ============================================================
-- BUTER UI LIBRARY  (host as raw URL and loadstring in main script)
-- Usage: local BuLib = loadstring(game:HttpGet("YOUR_RAW_URL"))()
--        local AddPage, makeGB, mainColor = BuLib.AddPage, BuLib.makeGB, BuLib.mainColor
-- ============================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local LocalPlayer      = Players.LocalPlayer
local IsMobile         = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

return (function()

-- ============================================================
-- BUTER UI FRAMEWORK
-- ============================================================

-- Font
local _buterFont = nil
do
    local _folderPath = "butercel"
    local _fontName   = "Windows-XP-Tahoma"
    local _fontUrl    = "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/windows-xp-tahoma.ttf"
    pcall(function()
        if not isfolder(_folderPath) then makefolder(_folderPath) end
        if not isfile(_folderPath .. "/" .. _fontName .. ".ttf") then
            writefile(_folderPath .. "/" .. _fontName .. ".ttf", game:HttpGet(_fontUrl))
        end
        if not isfile(_folderPath .. "/" .. _fontName .. ".json") then
            local data = {
                name  = _fontName,
                faces = {{ name="Regular", weight=200, style="normal", assetId=getcustomasset(_folderPath.."/".. _fontName ..".ttf") }}
            }
            writefile(_folderPath .. "/" .. _fontName .. ".json", game:GetService("HttpService"):JSONEncode(data))
        end
        _buterFont = Font.new(getcustomasset(_folderPath .. "/" .. _fontName .. ".json"))
    end)
    if not _buterFont then
        _buterFont = Font.new("rbxasset://fonts/families/Arial.json")
    end
end

local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")

local mainColor  = Color3.fromRGB(170, 60, 230)
local font       = _buterFont

local Library = { IsVisible = true }

local function tw(obj, props, dur)
    dur = dur or 0.2
    TweenService:Create(obj, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- Toggle widget
local function _mkToggle(parent, name, default, callback)
    local toggle = {value = default or false}
    local frame  = Instance.new("Frame", parent)
    frame.BorderSizePixel = 0; frame.BackgroundTransparency = 1
    frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
    frame.Size = UDim2.new(1,0,0,20)
    local lbl = Instance.new("TextLabel", frame)
    lbl.TextStrokeTransparency=1; lbl.BorderSizePixel=0; lbl.TextSize=10
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.BackgroundTransparency=1
    lbl.TextColor3=Color3.fromRGB(200,200,200); lbl.Size=UDim2.new(1,-26,1,0)
    lbl.Position=UDim2.new(0,2,0,0); lbl.Text=name; lbl.FontFace=font
    local checkbox = Instance.new("Frame", frame)
    checkbox.Size=UDim2.new(0,10,0,10); checkbox.Position=UDim2.new(1,-18,0.5,-5)
    checkbox.BorderSizePixel=0; checkbox.BackgroundColor3=Color3.fromRGB(18,18,18)
    local cbStroke = Instance.new("UIStroke", checkbox)
    cbStroke.Color=Color3.fromRGB(60,60,60); cbStroke.Thickness=1
    local function updateToggle()
        if toggle.value then
            TweenService:Create(checkbox, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3=mainColor}):Play()
            cbStroke.Color=mainColor
        else
            TweenService:Create(checkbox, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3=Color3.fromRGB(18,18,18)}):Play()
            cbStroke.Color=Color3.fromRGB(60,60,60)
        end
        if callback then pcall(callback, toggle.value) end
    end
    updateToggle()
    local clickBtn = Instance.new("TextButton", frame)
    clickBtn.Size=UDim2.new(1,0,1,0); clickBtn.BackgroundTransparency=1; clickBtn.Text=""
    clickBtn.ZIndex = 10
    clickBtn.Activated:Connect(function() toggle.value=not toggle.value; updateToggle() end)
    -- touch support
    function toggle:Set(v) toggle.value=v; updateToggle() end
    function toggle:Get() return toggle.value end
    return toggle
end

-- Slider widget  (supports integer AND float steps via optional 'step' arg)
local function _mkSlider(parent, name, minV, maxV, default, callback, step)
    step = step or 1
    local isFloat = (step < 1)
    local function snapVal(raw)
        if isFloat then
            local snapped = math.floor(raw / step + 0.5) * step
            -- round to avoid float noise
            local dec = math.max(0, math.ceil(-math.log10(step)))
            local factor = 10^dec
            return math.clamp(math.floor(snapped * factor + 0.5) / factor, minV, maxV)
        else
            return math.clamp(math.floor(minV+(raw-minV)/step+0.5)*step, minV, maxV)
        end
    end
    local slider = {value = snapVal(default or minV)}
    local frame  = Instance.new("Frame", parent)
    frame.BorderSizePixel=0; frame.BackgroundTransparency=1; frame.Size=UDim2.new(1,0,0,40)
    local lbl = Instance.new("TextLabel", frame)
    lbl.TextStrokeTransparency=1; lbl.BorderSizePixel=0; lbl.TextSize=10
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.BackgroundTransparency=1
    lbl.TextColor3=Color3.fromRGB(180,180,180); lbl.Size=UDim2.new(1,0,0,14); lbl.Position=UDim2.new(0,0,0,0)
    lbl.FontFace=font
    local track = Instance.new("Frame", frame)
    track.Size=UDim2.new(1,0,0,14); track.Position=UDim2.new(0,0,0,18)
    track.BackgroundColor3=Color3.fromRGB(30,30,30); track.BorderSizePixel=0
    local trackStroke = Instance.new("UIStroke", track)
    trackStroke.Color=Color3.fromRGB(255,255,255); trackStroke.Thickness=1; trackStroke.Transparency=0.75
    local fill = Instance.new("Frame", track)
    fill.Size=UDim2.new(0,0,1,0); fill.Position=UDim2.new(0,0,0,0)
    fill.BackgroundColor3=mainColor; fill.BorderSizePixel=0
    local function fmtVal(v)
        if isFloat then return string.format("%.2f", v) else return tostring(v) end
    end
    local function refreshBar(val)
        local pos = (val-minV)/math.max(maxV-minV,0.0001)
        fill.Size = UDim2.new(math.clamp(pos,0,1),0,1,0)
        lbl.Text = name..": "..fmtVal(val)
    end
    local draggingSl = false
    local function updateSl(input)
        local relX = input.Position.X - track.AbsolutePosition.X
        local pos  = math.clamp(relX/math.max(track.AbsoluteSize.X,1), 0, 1)
        local raw  = minV + (maxV-minV)*pos
        slider.value = snapVal(raw)
        refreshBar(slider.value)
        if callback then pcall(callback, slider.value) end
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            draggingSl=true; updateSl(i)
        end
    end)
    track.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            draggingSl=false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if not draggingSl then return end
        if i.UserInputType==Enum.UserInputType.MouseMovement then updateSl(i)
        elseif i.UserInputType==Enum.UserInputType.Touch then
            local cx2 = math.clamp(i.Position.X, track.AbsolutePosition.X, track.AbsolutePosition.X+track.AbsoluteSize.X)
            updateSl({Position=Vector3.new(cx2,i.Position.Y,0)})
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then draggingSl=false end
    end)
    refreshBar(slider.value)
    function slider:Set(v) slider.value=snapVal(v); refreshBar(slider.value); if callback then pcall(callback,slider.value) end end
    function slider:Get() return slider.value end
    return slider
end

-- Dropdown widget
local function _mkDropdown(parent, name, options, default, callback)
    local dropdown={value=default or options[1]}
    local frame=Instance.new("Frame",parent)
    frame.BorderSizePixel=0; frame.BackgroundColor3=Color3.fromRGB(0,0,0)
    frame.Size=UDim2.new(1,0,0,26); frame.BackgroundTransparency=1
    local lbl=Instance.new("TextLabel",frame); lbl.TextStrokeTransparency=1; lbl.BorderSizePixel=0
    lbl.TextSize=10; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.BackgroundTransparency=1
    lbl.TextColor3=Color3.fromRGB(200,200,200); lbl.Size=UDim2.new(0.5,-5,1,0); lbl.Position=UDim2.new(0,5,0,0)
    lbl.Text=name; lbl.FontFace=font
    local selLbl=Instance.new("TextLabel",frame); selLbl.TextStrokeTransparency=1; selLbl.BorderSizePixel=0
    selLbl.TextSize=10; selLbl.TextXAlignment=Enum.TextXAlignment.Right; selLbl.BackgroundTransparency=1
    selLbl.TextColor3=mainColor; selLbl.Size=UDim2.new(0.5,-10,1,0); selLbl.Position=UDim2.new(0.5,0,0,0)
    selLbl.Text=dropdown.value; selLbl.FontFace=font; selLbl.TextTruncate=Enum.TextTruncate.AtEnd
    local ddGui=Instance.new("ScreenGui"); ddGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; ddGui.DisplayOrder=999
    pcall(function() ddGui.Parent=CoreGui end)
    if not ddGui.Parent then ddGui.Parent=LocalPlayer:WaitForChild("PlayerGui") end
    local optOuter=Instance.new("Frame",ddGui); optOuter.BorderSizePixel=0
    optOuter.BackgroundColor3=Color3.fromRGB(8,8,8); optOuter.Size=UDim2.new(0,0,0,0); optOuter.Visible=false
    optOuter.ClipsDescendants=true
    Instance.new("UIStroke",optOuter).Color=Color3.fromRGB(40,40,40)
    local optFrame=Instance.new("ScrollingFrame",optOuter)
    optFrame.Size=UDim2.new(1,0,1,0); optFrame.Position=UDim2.new(0,0,0,0)
    optFrame.BackgroundTransparency=1; optFrame.BorderSizePixel=0
    optFrame.ScrollBarThickness=4; optFrame.ScrollBarImageColor3=mainColor
    optFrame.ScrollingDirection=Enum.ScrollingDirection.Y
    optFrame.CanvasSize=UDim2.new(0,0,0,0); optFrame.AutomaticCanvasSize=Enum.AutomaticSize.Y
    optFrame.ElasticBehavior=Enum.ElasticBehavior.Never
    Instance.new("UIListLayout",optFrame).SortOrder=Enum.SortOrder.LayoutOrder
    local expanded=false
    local MAX_DD_H=200
    for _,opt in ipairs(options) do
        local btn=Instance.new("TextButton",optFrame); btn.Size=UDim2.new(1,0,0,22); btn.BackgroundColor3=Color3.fromRGB(12,12,12)
        btn.BorderSizePixel=0; btn.Text=opt; btn.FontFace=font; btn.TextSize=10; btn.TextColor3=Color3.fromRGB(200,200,200)
        btn.Activated:Connect(function()
            dropdown.value=opt; selLbl.Text=opt
            TweenService:Create(optOuter,TweenInfo.new(0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(0,frame.AbsoluteSize.X,0,0)}):Play()
            task.delay(0.15,function() optOuter.Visible=false end); expanded=false
            if callback then pcall(callback,opt) end
        end)
    end
    local clickBtn=Instance.new("TextButton",frame); clickBtn.Size=UDim2.new(1,0,1,0)
    clickBtn.BackgroundTransparency=1; clickBtn.Text=""
    local function toggleDD()
        expanded=not expanded
        if expanded then
            local ap=frame.AbsolutePosition; local as=frame.AbsoluteSize
            optOuter.Position=UDim2.new(0,ap.X,0,ap.Y+as.Y); optOuter.Size=UDim2.new(0,as.X,0,0); optOuter.Visible=true
            local targetH=math.min(#options*22,MAX_DD_H)
            TweenService:Create(optOuter,TweenInfo.new(0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(0,as.X,0,targetH)}):Play()
        else
            TweenService:Create(optOuter,TweenInfo.new(0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(0,frame.AbsoluteSize.X,0,0)}):Play()
            task.delay(0.15,function() optOuter.Visible=false end)
        end
    end
    clickBtn.Activated:Connect(toggleDD)
    function dropdown:Set(v) dropdown.value=v; selLbl.Text=v; if callback then pcall(callback,v) end end
    function dropdown:Get() return dropdown.value end
    return dropdown
end

-- ── Main UI ───────────────────────────────────────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name = "VomaglaUI"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ResetOnSpawn = false
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local mainOuter = Instance.new("Frame")
mainOuter.BackgroundTransparency = 1; mainOuter.BorderSizePixel = 0
mainOuter.Size = UDim2.new(0,510,0,385)
mainOuter.Position = UDim2.new(0.5,-255,0.5,-192)
mainOuter.Parent = gui; mainOuter.ZIndex = 0

local main = Instance.new("Frame")
main.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
main.Size = UDim2.new(0,500,0,375)
main.Position = UDim2.new(0.5,-250,0.5,-187)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UIStroke", main).Color = Color3.fromRGB(40,40,40)

local isLocked = false

-- Toggle UI button
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0,100,0,24)
toggleButton.Position = UDim2.new(0,15,0,15)
toggleButton.BackgroundColor3 = Color3.fromRGB(0,0,0)
toggleButton.BorderSizePixel = 0; toggleButton.Text = ""
toggleButton.Parent = gui; toggleButton.ZIndex = 1000
Instance.new("UIStroke", toggleButton).Color = Color3.fromRGB(40,40,40)
local tgl = Instance.new("TextLabel", toggleButton)
tgl.Size = UDim2.new(1,0,1,0); tgl.BackgroundTransparency=1
tgl.Text = "toggle ui"; tgl.TextColor3 = mainColor
tgl.TextSize = 11; tgl.FontFace = font

local lockButton = Instance.new("TextButton")
lockButton.Size = UDim2.new(0,100,0,24)
lockButton.Position = UDim2.new(0,15,0,44)
lockButton.BackgroundColor3 = Color3.fromRGB(0,0,0)
lockButton.BorderSizePixel = 0; lockButton.Text = ""
lockButton.Parent = gui; lockButton.ZIndex = 1000
Instance.new("UIStroke", lockButton).Color = Color3.fromRGB(40,40,40)
local lbl2 = Instance.new("TextLabel", lockButton)
lbl2.Size = UDim2.new(1,0,1,0); lbl2.BackgroundTransparency=1
lbl2.Text = "lock ui"; lbl2.TextColor3 = mainColor
lbl2.TextSize = 11; lbl2.FontFace = font

local function toggleUIVisible()
    Library.IsVisible = not Library.IsVisible
    main.Visible = Library.IsVisible
    mainOuter.Visible = Library.IsVisible
    tgl.TextColor3 = Library.IsVisible and mainColor or Color3.fromRGB(100,100,100)
end

toggleButton.Activated:Connect(toggleUIVisible)

lockButton.Activated:Connect(function()
    isLocked = not isLocked
    lbl2.Text = isLocked and "unlock ui" or "lock ui"
    lbl2.TextColor3 = isLocked and Color3.fromRGB(200,100,255) or mainColor
end)

-- Dragging (header bar only)
local dragBar = Instance.new("TextButton")
dragBar.Size = UDim2.new(1,-220,0,26); dragBar.Position = UDim2.new(0,200,0,0)
dragBar.BackgroundTransparency = 1; dragBar.Text = ""; dragBar.ZIndex = 5; dragBar.Parent = main
local dragging, dragInput, dragStart, startPos, outerStartPos = false,nil,nil,nil,nil
dragBar.InputBegan:Connect(function(input)
    if isLocked then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=main.Position; outerStartPos=mainOuter.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging=false end
        end)
    end
end)
dragBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging and not isLocked then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        mainOuter.Position = UDim2.new(outerStartPos.X.Scale, outerStartPos.X.Offset + delta.X, outerStartPos.Y.Scale, outerStartPos.Y.Offset + delta.Y)
    end
end)

-- Header
local innerFrame = main
local tl1 = Instance.new("TextLabel", innerFrame)
tl1.BackgroundTransparency=1; tl1.RichText=true
tl1.Size=UDim2.new(0,200,0,26); tl1.Position=UDim2.new(0,8,0,0)
tl1.Text='<font color="#c8c8c8">vomagla rost</font><font color="#aa3ce6"> | alpha</font>'
tl1.FontFace=font; tl1.TextSize=11
tl1.TextXAlignment=Enum.TextXAlignment.Left; tl1.TextYAlignment=Enum.TextYAlignment.Center

local headerLine = Instance.new("Frame", innerFrame)
headerLine.Size=UDim2.new(1,0,0,1); headerLine.Position=UDim2.new(0,0,0,26)
headerLine.BackgroundColor3=mainColor; headerLine.BorderSizePixel=0; headerLine.ZIndex=50

local contentFrame = Instance.new("Frame", innerFrame)
contentFrame.BackgroundColor3=Color3.fromRGB(8,8,8); contentFrame.Size=UDim2.new(1,0,1,-27)
contentFrame.Position=UDim2.new(0,0,0,27); contentFrame.BorderSizePixel=0; contentFrame.ClipsDescendants=true

local tabBarBg=Instance.new("Frame",contentFrame)
tabBarBg.Size=UDim2.new(1,0,0,26); tabBarBg.Position=UDim2.new(0,0,0,0)
tabBarBg.BackgroundColor3=Color3.fromRGB(8,8,8); tabBarBg.BorderSizePixel=0
local tabBarLine=Instance.new("Frame",tabBarBg)
tabBarLine.Size=UDim2.new(1,0,0,1); tabBarLine.Position=UDim2.new(0,0,1,-1)
tabBarLine.BackgroundColor3=Color3.fromRGB(40,40,40); tabBarLine.BorderSizePixel=0
local tabBar=Instance.new("ScrollingFrame",tabBarBg)
tabBar.BackgroundTransparency=1; tabBar.Size=UDim2.new(1,0,1,0)
tabBar.ScrollBarThickness=0; tabBar.ScrollingDirection=Enum.ScrollingDirection.X
tabBar.CanvasSize=UDim2.new(0,0,0,0); tabBar.AutomaticCanvasSize=Enum.AutomaticSize.X
tabBar.ClipsDescendants=true

local pages = {}
local _tabIndex = 0

local function AddPage(name)
    _tabIndex = _tabIndex + 1
    local page = {columns={}, groupboxes={}}
    local tabBtn = Instance.new("TextButton")
    tabBtn.TextStrokeTransparency=1; tabBtn.TextSize=10; tabBtn.TextColor3=Color3.fromRGB(100,100,100); tabBtn.FontFace=font
    tabBtn.BackgroundColor3=Color3.fromRGB(8,8,8); tabBtn.BackgroundTransparency=0
    tabBtn.Size=UDim2.new(0,60,1,0); tabBtn.BorderSizePixel=0; tabBtn.Text=name
    tabBtn.Position=UDim2.new(0,(_tabIndex-1)*60,0,0); tabBtn.Parent=tabBar
    local tabUL=Instance.new("Frame",tabBtn); tabUL.Name="UL"
    tabUL.Size=UDim2.new(1,0,0,1); tabUL.Position=UDim2.new(0,0,1,-1)
    tabUL.BackgroundColor3=mainColor; tabUL.BorderSizePixel=0; tabUL.Visible=false
    local contentHolder = Instance.new("Frame", contentFrame)
    contentHolder.BorderSizePixel=0; contentHolder.BackgroundColor3=Color3.fromRGB(8,8,8)
    contentHolder.Size=UDim2.new(1,0,1,-26); contentHolder.Position=UDim2.new(0,0,0,26)
    contentHolder.ClipsDescendants=false; contentHolder.Visible=false
    local colW = 243
    for i=1,2 do
        local col = Instance.new("ScrollingFrame", contentHolder)
        col.BorderSizePixel=0; col.BackgroundTransparency=1
        if i==1 then
            col.Size=UDim2.new(0,colW,1,0); col.Position=UDim2.new(0,0,0,0)
        else
            col.Size=UDim2.new(0,colW,1,0); col.Position=UDim2.new(0,colW+8,0,0)
        end
        col.ScrollBarThickness=3; col.ScrollBarImageColor3=mainColor
        col.ScrollingDirection=Enum.ScrollingDirection.Y
        col.ElasticBehavior=Enum.ElasticBehavior.WhenScrollable
        col.CanvasSize=UDim2.new(0,0,0,0); col.AutomaticCanvasSize=Enum.AutomaticSize.Y
        col.ScrollingEnabled=true
        local layout=Instance.new("UIListLayout",col)
        layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,3)
        local pad=Instance.new("UIPadding",col)
        pad.PaddingLeft=UDim.new(0,5); pad.PaddingRight=UDim.new(0,5); pad.PaddingTop=UDim.new(0,4)
        page.columns[i]=col
    end
    page.content=contentHolder; page.button=tabBtn; page.currentColumn=1
    local function switchToThis()
        for _,p in pairs(pages) do
            p.content.Visible=false
            tw(p.button,{TextColor3=Color3.fromRGB(130,100,160)})
            local ul=p.button:FindFirstChild("UL"); if ul then ul.Visible=false end
        end
        contentHolder.Visible=true
        tw(tabBtn,{TextColor3=Color3.fromRGB(230,210,255)})
        local ul=tabBtn:FindFirstChild("UL"); if ul then ul.Visible=true end
    end
    tabBtn.Activated:Connect(switchToThis)
    table.insert(pages, page)
    if _tabIndex==1 then
        contentHolder.Visible=true
        tw(tabBtn,{TextColor3=Color3.fromRGB(230,210,255)})
        local ul=tabBtn:FindFirstChild("UL"); if ul then ul.Visible=true end
    end
    return page
end

local function AddGroupbox(page, name, colIdx)
    colIdx = colIdx or 1
    local targetCol = page.columns[colIdx]
    local gb = {name=name, content=nil}
    local frame = Instance.new("Frame", targetCol)
    frame.BorderSizePixel=0; frame.BackgroundTransparency=1
    frame.Size=UDim2.new(1,0,0,0); frame.AutomaticSize=Enum.AutomaticSize.Y
    local header=Instance.new("Frame",frame); header.Size=UDim2.new(1,0,0,18)
    header.BackgroundTransparency=1; header.BorderSizePixel=0
    local lbl=Instance.new("TextLabel",header)
    lbl.TextStrokeTransparency=1; lbl.BorderSizePixel=0; lbl.TextSize=10
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.BackgroundTransparency=1
    lbl.TextColor3=mainColor; lbl.Size=UDim2.new(1,0,1,0); lbl.Position=UDim2.new(0,0,0,0)
    lbl.Text=name; lbl.FontFace=font
    local divLine=Instance.new("Frame",header)
    divLine.Size=UDim2.new(1,0,0,1); divLine.Position=UDim2.new(0,0,1,-1)
    divLine.BackgroundColor3=mainColor; divLine.BorderSizePixel=0
    local content=Instance.new("Frame",frame)
    content.Size=UDim2.new(1,0,0,0); content.Position=UDim2.new(0,0,0,20)
    content.BackgroundTransparency=1; content.BorderSizePixel=0; content.AutomaticSize=Enum.AutomaticSize.Y
    local layout=Instance.new("UIListLayout",content); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Padding=UDim.new(0,3)
    local pad=Instance.new("UIPadding",content); pad.PaddingBottom=UDim.new(0,6)
    gb.frame=frame; gb.content=content
    return gb
end

local function makeGB(page, name, col)
    local gb = AddGroupbox(page, name, col)
    local c = gb.content
    local o = {}
    o.content = c
    function o:AddToggle(key, data)
        return _mkToggle(c, data.Text or key, data.Default, data.Callback)
    end
    function o:AddSlider(key, data)
        local def = data.Default or data.Min or 0
        local step = data.Step or 1
        return _mkSlider(c, data.Text or key, data.Min or 0, data.Max or 100, def, data.Callback, step)
    end
    function o:AddDropdown(key, data)
        local vals = data.Values or {}
        local def = vals[data.Default] or vals[1]
        return _mkDropdown(c, data.Text or key, vals, def, data.Callback)
    end
    function o:AddLabel(text)
        local lf = Instance.new("TextLabel", c)
        lf.Text=text; lf.TextSize=10; lf.FontFace=font
        lf.TextColor3=Color3.fromRGB(160,160,160); lf.BackgroundTransparency=1
        lf.Size=UDim2.new(1,0,0,16); lf.TextXAlignment=Enum.TextXAlignment.Left
        -- stub AddColorPicker (not needed since HitboxColor was removed)
        local stub = {}
        function stub:AddColorPicker() return stub end
        return stub
    end
    function o:AddColorPicker(key, data)
        local default = data.Default or Color3.fromRGB(255,255,255)
        local callback = data.Callback
        local picker = {color = default}
        local frame = Instance.new("Frame", c)
        frame.BorderSizePixel = 0; frame.BackgroundTransparency = 1; frame.Size = UDim2.new(1,0,0,24)
        local lbl = Instance.new("TextLabel", frame)
        lbl.Text = data.Text or key; lbl.TextSize = 10; lbl.FontFace = font
        lbl.TextColor3 = Color3.fromRGB(200,200,200); lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1,-30,1,0); lbl.Position = UDim2.new(0,2,0,0)
        lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextStrokeTransparency = 1; lbl.BorderSizePixel = 0
        local swatch = Instance.new("TextButton", frame)
        swatch.Size = UDim2.new(0,18,0,18); swatch.Position = UDim2.new(1,-22,0.5,-9)
        swatch.BackgroundColor3 = default; swatch.BorderSizePixel = 1; swatch.Text = ""
        swatch.BorderColor3 = Color3.fromRGB(80,80,80)
        -- Simple popup to pick from preset colors
        local presets = {
            Color3.fromRGB(255,255,255), Color3.fromRGB(255,50,50),   Color3.fromRGB(50,255,50),
            Color3.fromRGB(50,150,255),  Color3.fromRGB(255,200,50),  Color3.fromRGB(255,100,200),
            Color3.fromRGB(100,255,255), Color3.fromRGB(180,100,255), Color3.fromRGB(255,140,0),
            Color3.fromRGB(0,0,0),
        }
        local popupGui = Instance.new("ScreenGui"); popupGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; popupGui.DisplayOrder = 999
        pcall(function() popupGui.Parent = game:GetService("CoreGui") end)
        if not popupGui.Parent then popupGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
        local popupFrame = Instance.new("Frame", popupGui)
        popupFrame.Visible = false; popupFrame.BackgroundColor3 = Color3.fromRGB(15,15,15)
        popupFrame.BorderSizePixel = 1; popupFrame.BorderColor3 = Color3.fromRGB(60,60,60)
        popupFrame.Size = UDim2.new(0,110,0,66)
        local layout = Instance.new("UIGridLayout", popupFrame)
        layout.CellSize = UDim2.new(0,20,0,20); layout.CellPadding = UDim2.new(0,2,0,2)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        Instance.new("UIPadding",popupFrame).PaddingLeft = UDim.new(0,4)
        for _, col in ipairs(presets) do
            local btn = Instance.new("TextButton", popupFrame)
            btn.BackgroundColor3 = col; btn.BorderSizePixel = 1; btn.BorderColor3 = Color3.fromRGB(60,60,60); btn.Text = ""
            btn.MouseButton1Click:Connect(function()
                picker.color = col; swatch.BackgroundColor3 = col
                popupFrame.Visible = false
                if callback then pcall(callback, col) end
            end)
        end
        local open = false
        swatch.MouseButton1Click:Connect(function()
            open = not open
            if open then
                local ap = swatch.AbsolutePosition; local as = swatch.AbsoluteSize
                popupFrame.Position = UDim2.new(0, ap.X - 90, 0, ap.Y + as.Y + 2)
            end
            popupFrame.Visible = open
        end)
        UserInputService.InputBegan:Connect(function(inp)
            if open and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                local mp = inp.Position; local fp = popupFrame.AbsolutePosition; local fs = popupFrame.AbsoluteSize
                if not (mp.X >= fp.X and mp.X <= fp.X+fs.X and mp.Y >= fp.Y and mp.Y <= fp.Y+fs.Y) then
                    local sp = swatch.AbsolutePosition; local ss = swatch.AbsoluteSize
                    if not (mp.X >= sp.X and mp.X <= sp.X+ss.X and mp.Y >= sp.Y and mp.Y <= sp.Y+ss.Y) then
                        open = false; popupFrame.Visible = false
                    end
                end
            end
        end)
        function picker:Set(v) picker.color = v; swatch.BackgroundColor3 = v; if callback then pcall(callback, v) end end
        function picker:Get() return picker.color end
        return picker
    end
    function o:AddKeybind() return o end  -- stub: keybinds are PC-only, mobile ignores them
    return o
end

-- ============================================================
-- ESP ENGINE (Drawing-based)
-- ============================================================

local espCache = {}
local function mkEsp()
    if not DrawingOK then return nil end
    local e = {}
    e.Box = Drawing.new("Square"); e.Box.Visible = false; e.Box.Thickness = 1; e.Box.Filled = false; e.Box.Transparency = 1
    e.BoxOutline = Drawing.new("Square"); e.BoxOutline.Visible = false; e.BoxOutline.Thickness = 3; e.BoxOutline.Filled = false; e.BoxOutline.Color = Color3.new(0,0,0); e.BoxOutline.Transparency = 1
    e.Name = Drawing.new("Text"); e.Name.Visible = false; e.Name.Center = true; e.Name.Outline = true; e.Name.Size = 13; e.Name.Font = 2
    e.Dist = Drawing.new("Text"); e.Dist.Visible = false; e.Dist.Center = true; e.Dist.Outline = true; e.Dist.Size = 13; e.Dist.Font = 2
    e.Weapon = Drawing.new("Text"); e.Weapon.Visible = false; e.Weapon.Center = true; e.Weapon.Outline = true; e.Weapon.Size = 11; e.Weapon.Font = 2
    e.HpBg = Drawing.new("Square"); e.HpBg.Visible = false; e.HpBg.Filled = true; e.HpBg.Color = Color3.new(0,0,0); e.HpBg.Transparency = 0.5
    e.Hp = Drawing.new("Square"); e.Hp.Visible = false; e.Hp.Filled = true; e.Hp.Transparency = 1
    e.Chams = nil; e.VisibleNow = false; e.LastVisCheck = 0
    return e
end

local function hideEsp(e)
    if not e then return end
    if e.Box then e.Box.Visible = false end
    if e.BoxOutline then e.BoxOutline.Visible = false end
    if e.Name then e.Name.Visible = false end
    if e.Dist then e.Dist.Visible = false end
    if e.Weapon then e.Weapon.Visible = false end
    if e.HpBg then e.HpBg.Visible = false end
    if e.Hp then e.Hp.Visible = false end
    if e.Chams then pcall(function() e.Chams:Destroy() end); e.Chams = nil end
end

local function rmEsp(plr)
    local e = espCache[plr]; if not e then return end
    pcall(function()
        if e.Box then e.Box:Remove() end; if e.BoxOutline then e.BoxOutline:Remove() end
        if e.Name then e.Name:Remove() end; if e.Dist then e.Dist:Remove() end
        if e.Weapon then e.Weapon:Remove() end
        if e.HpBg then e.HpBg:Remove() end; if e.Hp then e.Hp:Remove() end
        if e.Chams then e.Chams:Destroy() end
    end)
    espCache[plr] = nil
end
Players.PlayerRemoving:Connect(rmEsp)

local function isHeadHitboxVisible(character)
    local hitbox = character:FindFirstChild("HeadHitbox")
    if not hitbox then return false end
    return IsVisiblePW(character, hitbox)
end

-- espData[plr] holds per-player state updated on Heartbeat (NO position snapshot — hrp ref is live)
local espData = {}  -- [plr] = { hrp, hum, dist, hp, hpMax, weaponName, active, displayName }

local lastESPDataUpdate = 0
local espWasEnabled = false

-- HEARTBEAT PASS: culling, raycasts, weapon/chams checks — NO Drawing writes, NO pos snapshot
local function updateESPData()
    if not ESPOptions.Enabled then
        if espWasEnabled then
            espWasEnabled = false
            for plr, e in pairs(espCache) do hideEsp(e) end
            espData = {}
        end
        return
    end
    espWasEnabled = true
    if not DrawingOK then return end
    local now = tick()
    if now - lastESPDataUpdate < 0.1 then return end
    lastESPDataUpdate = now

    local myRoot = cachedChar and cachedChar:FindFirstChild("HumanoidRootPart")
    local myPos = myRoot and myRoot.Position
    local maxDist = ESPOptions.MaxDistance

    local seen = {}
    for plr in next, playerCache do
        local ch = plr.Character
        if not ch then espData[plr] = nil; if espCache[plr] then hideEsp(espCache[plr]) end; continue end
        local hrp = ch:FindFirstChild("HumanoidRootPart"); local hum = ch:FindFirstChild("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then espData[plr] = nil; if espCache[plr] then hideEsp(espCache[plr]) end; continue end

        -- Distance cull using current pos (only for culling, not stored)
        if myPos and (hrp.Position - myPos).Magnitude > maxDist then
            espData[plr] = nil; if espCache[plr] then hideEsp(espCache[plr]) end; continue
        end

        if not espCache[plr] then espCache[plr] = mkEsp() end
        local e = espCache[plr]; if not e then continue end

        -- Weapon scan throttled per player
        local weaponName = (espData[plr] and espData[plr].weaponName) or ""
        if ESPOptions.Weapon then
            if not e.LastWeaponCheck or (now - e.LastWeaponCheck) >= 0.3 then
                e.LastWeaponCheck = now
                weaponName = ""
                for _, child in ipairs(ch:GetChildren()) do if child:IsA("Tool") then weaponName = child.Name; break end end
            end
        end

        -- Chams raycast throttled per player
        if ESPOptions.Chams then
            local isVis = e.VisibleNow or false
            if now - (e.LastVisCheck or 0) >= 0.3 then
                e.LastVisCheck = now
                isVis = isHeadHitboxVisible(ch)
                e.VisibleNow = isVis
            end
            local chamsColor = isVis and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0)
            if not e.Chams or not e.Chams.Parent then
                if e.Chams then pcall(function() e.Chams:Destroy() end) end
                local hl = Instance.new("Highlight"); hl.FillTransparency = 0.5; hl.OutlineTransparency = 0.8; hl.FillColor = chamsColor; hl.Adornee = ch; hl.Parent = ch; e.Chams = hl
            else e.Chams.FillColor = chamsColor end
        else
            if e.Chams then pcall(function() e.Chams:Destroy() end); e.Chams = nil end
        end

        -- Store hrp/hum REFERENCES, not position snapshots
        -- drawESP reads hrp.Position live every RenderStepped frame = always current, no lag
        espData[plr] = {
            hrp = hrp, hum = hum,
            myPos = myPos,  -- snapshot our own pos for distance label (cheap)
            weaponName = weaponName,
            displayName = plr.DisplayName,
            active = true,
        }
        seen[plr] = true
    end

    for plr in next, espData do
        if not seen[plr] then
            espData[plr] = nil
            if espCache[plr] then hideEsp(espCache[plr]) end
        end
    end
end

-- RENDERSTEP PASS: reads live hrp.Position every frame — box is always exactly on the player
local function drawESP()
    if not ESPOptions.Enabled or not DrawingOK then return end
    local cam = Workspace.CurrentCamera; if not cam then return end

    for plr, d in next, espData do
        if not d or not d.active then continue end
        local e = espCache[plr]; if not e then continue end
        local hrp = d.hrp
        if not hrp or not hrp.Parent then continue end  -- player may have died/reset

        local pos = hrp.Position  -- live position read every frame: no lag, no shake

        local topS = cam:WorldToViewportPoint(pos + Vector3New(0,3,0))
        local botS = cam:WorldToViewportPoint(pos - Vector3New(0,3,0))
        if topS.Z < 0 and botS.Z < 0 then hideEsp(e); continue end

        local h = mathAbs(botS.Y - topS.Y); local w = h*0.6
        local cx = (topS.X+botS.X)*0.5; local bx = cx-w*0.5; local by = topS.Y

        if ESPOptions.Box then
            e.BoxOutline.Visible = true; e.BoxOutline.Position = Vector2New(bx,by); e.BoxOutline.Size = Vector2New(w,h)
            e.Box.Visible = true; e.Box.Position = Vector2New(bx,by); e.Box.Size = Vector2New(w,h); e.Box.Color = ESPColors.Box1
        else e.Box.Visible = false; e.BoxOutline.Visible = false end

        if ESPOptions.Name then
            e.Name.Visible = true; e.Name.Position = Vector2New(cx,by-16); e.Name.Text = d.displayName; e.Name.Color = ESPColors.Name
        else e.Name.Visible = false end

        if ESPOptions.Distance then
            local dist = d.myPos and mathFloor((d.myPos - pos).Magnitude) or 0
            e.Dist.Visible = true; e.Dist.Position = Vector2New(cx,by+h+2); e.Dist.Text = dist.."m"; e.Dist.Color = ESPColors.Distance
        else e.Dist.Visible = false end

        if ESPOptions.Weapon then
            local wn = d.weaponName or ""
            if wn ~= "" then
                e.Weapon.Visible = true; e.Weapon.Position = Vector2New(cx,by+h+16); e.Weapon.Text = wn; e.Weapon.Color = Color3.fromRGB(255,200,100)
            else e.Weapon.Visible = false end
        else e.Weapon.Visible = false end

        if ESPOptions.HealthBar then
            local hum = d.hum
            if hum then
                local hp = mathClamp(hum.Health/hum.MaxHealth,0,1)
                local barX = bx-6; local barW = 3
                e.HpBg.Visible = true; e.HpBg.Position = Vector2New(barX,by); e.HpBg.Size = Vector2New(barW,h)
                e.Hp.Visible = true; e.Hp.Position = Vector2New(barX,by+h*(1-hp)); e.Hp.Size = Vector2New(barW,h*hp); e.Hp.Color = Color3.fromRGB(255*(1-hp),255*hp,0)
            end
        else e.HpBg.Visible = false; e.Hp.Visible = false end
    end
end


-- ── Expose public API ─────────────────────────────────────────────────────
return {
    AddPage   = AddPage,
    makeGB    = makeGB,
    mainColor = mainColor,
    font      = _buterFont,
    mainOuter = mainOuter,
    main      = main,
    toggleUIVisible = toggleUIVisible,
    isLocked  = function() return isLocked end,
    Library   = Library,
}

end)()
