-- AZSCommandBox: pure-Lua frame creation test for MPQ loading.
-- Compatible with the classic WoW 1.12-era Lua API style.
AZSCommandBoxDB = AZSCommandBoxDB or {}
AZSCommandBox = AZSCommandBox or {}
local A = AZSCommandBox

local function PrintLine(s)
    if not A.output then return end
    local old = A.output:GetText() or ""
    A.output:SetText(old .. tostring(s) .. "\n")
end

local function RunCommand()
    if not A.input then return end
    local cmd = A.input:GetText() or ""
    local c = string.lower(cmd)
    PrintLine("> " .. cmd)
    AZSCommandBoxDB.lastCommand = cmd

    if c == "help" then
        PrintLine("help | status | frames | globals | clear")
    elseif c == "status" then
        PrintLine("AZSCommandBox Lua mode is running.")
        PrintLine("CreateFrame: " .. tostring(type(CreateFrame)))
        PrintLine("GlueParent: " .. tostring(GlueParent))
        PrintLine("UIParent: " .. tostring(UIParent))
    elseif c == "frames" then
        PrintLine("GlueParent exists: " .. tostring(GlueParent ~= nil))
        PrintLine("UIParent exists: " .. tostring(UIParent ~= nil))
        PrintLine("Current parent: " .. tostring(A.parent))
    elseif c == "globals" then
        PrintLine("CreateFrame=" .. tostring(type(CreateFrame)))
        PrintLine("GetBuildInfo=" .. tostring(type(GetBuildInfo)))
        PrintLine("GetCVar=" .. tostring(type(GetCVar)))
        PrintLine("LoadAddOn=" .. tostring(type(LoadAddOn)))
    elseif c == "clear" then
        A.output:SetText("")
    elseif c == "" then
        PrintLine("请输入命令。输入 help 查看命令。")
    else
        PrintLine("未知命令。输入 help 查看命令。")
    end
    A.input:SetText("")
    A.input:SetFocus()
end

local function CreatePanel()
    if A.frame or type(CreateFrame) ~= "function" then return end
    local parent = GlueParent or UIParent
    if not parent then return end
    A.parent = parent

    local f = CreateFrame("Frame", "AZSCommandBoxFrame", parent)
    A.frame = f
    f:SetWidth(440)
    f:SetHeight(300)
    f:SetPoint("CENTER", parent, "CENTER", 0, 0)
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function() this:StartMoving() end)
    f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 11, right = 12, top = 12, bottom = 11 }
        })
    end

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", f, "TOP", 0, -18)
    title:SetText("AZS MPQ Command Box - Lua")

    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -48)
    hint:SetText("人物选择界面加载测试：输入 help 查看命令")

    local out = CreateFrame("EditBox", "AZSCommandBoxOutput", f)
    A.output = out
    out:SetMultiLine(true)
    out:SetAutoFocus(false)
    out:SetFontObject(GameFontHighlightSmall)
    out:SetWidth(394)
    out:SetHeight(174)
    out:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -72)
    out:SetText("插件 Lua 已执行。\n")
    out:EnableMouse(true)
    out:SetScript("OnEscapePressed", function() this:ClearFocus() end)

    local input = CreateFrame("EditBox", "AZSCommandBoxInput", f)
    A.input = input
    input:SetAutoFocus(false)
    input:SetFontObject(GameFontHighlight)
    input:SetWidth(285)
    input:SetHeight(28)
    input:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 22, 22)
    input:SetText("")
    input:SetScript("OnEnterPressed", function() RunCommand() end)
    input:SetScript("OnEscapePressed", function() this:ClearFocus() end)
    if input.SetBackdrop then
        input:SetBackdrop({
            bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 }
        })
        input:SetBackdropColor(0, 0, 0, 0.85)
    end

    local btn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    btn:SetWidth(105)
    btn:SetHeight(26)
    btn:SetPoint("LEFT", input, "RIGHT", 10, 0)
    btn:SetText("执行命令")
    btn:SetScript("OnClick", function() RunCommand() end)

    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -5, -5)
    close:SetScript("OnClick", function() f:Hide() end)

    PrintLine("已创建 Lua 测试框体。")
    PrintLine("输入 help 查看可用命令。")
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function()
    if event == "ADDON_LOADED" and arg1 == "AZSCommandBox" then
        CreatePanel()
    end
end)
if GlueParent or UIParent then CreatePanel() end
