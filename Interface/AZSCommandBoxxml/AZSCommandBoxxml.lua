-- XML-defined frame controller for the MPQ loading test.
AZSCommandBoxXMLDB = AZSCommandBoxXMLDB or {}
AZSCommandBoxxml = AZSCommandBoxxml or {}
local A = AZSCommandBoxxml

local function AddLine(s)
    if not A.output then return end
    A.output:SetText((A.output:GetText() or "") .. tostring(s) .. "\n")
end

function AZSCommandBoxXML_OnLoad(frame)
    A.frame = frame
    A.output = getglobal("AZSCommandBoxXMLOutput")
    A.input = getglobal("AZSCommandBoxXMLInput")
    frame:Show()
    AddLine("XML + Lua 插件已执行。")
    AddLine("输入 help 查看命令。")
end

function AZSCommandBoxXML_Run()
    if not A.input or not A.output then return end
    local cmd = A.input:GetText() or ""
    local c = string.lower(cmd)
    AddLine("> " .. cmd)
    AZSCommandBoxXMLDB.lastCommand = cmd

    if c == "help" then
        AddLine("help | status | frames | globals | clear")
    elseif c == "status" then
        AddLine("AZSCommandBoxxml XML + Lua mode is running.")
        AddLine("CreateFrame: " .. tostring(type(CreateFrame)))
        AddLine("GlueParent: " .. tostring(GlueParent))
        AddLine("UIParent: " .. tostring(UIParent))
    elseif c == "frames" then
        AddLine("GlueParent exists: " .. tostring(GlueParent ~= nil))
        AddLine("UIParent exists: " .. tostring(UIParent ~= nil))
        AddLine("Frame: " .. tostring(A.frame))
    elseif c == "globals" then
        AddLine("CreateFrame=" .. tostring(type(CreateFrame)))
        AddLine("GetBuildInfo=" .. tostring(type(GetBuildInfo)))
        AddLine("GetCVar=" .. tostring(type(GetCVar)))
        AddLine("LoadAddOn=" .. tostring(type(LoadAddOn)))
    elseif c == "clear" then
        A.output:SetText("")
    elseif c == "" then
        AddLine("请输入命令。输入 help 查看命令。")
    else
        AddLine("未知命令。输入 help 查看命令。")
    end
    A.input:SetText("")
    A.input:SetFocus()
end
