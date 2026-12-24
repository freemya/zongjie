AZSRuntimeExplorer = AZSRuntimeExplorer or {}
local AZS = AZSRuntimeExplorer

AZS.version = "0.2.0"
AZS.loaded = false
AZS.logs = AZS.logs or {}
AZS.maxLogs = 160
AZS.scanQueued = false
AZS.eventFrame = CreateFrame("Frame")

AZSRuntimeExplorerDB = AZSRuntimeExplorerDB or {}
local DB = AZSRuntimeExplorerDB
DB.version = AZS.version
DB.runs = DB.runs or {}

function AZS:Log(message)
 local line = tostring(message)
 table.insert(self.logs, line)
 while table.getn(self.logs) > self.maxLogs do table.remove(self.logs, 1) end
 if self.console and self.console.output then self:AddOutput(line) end
end

function AZS:SaveReport(lines)
 DB.version = self.version
 DB.lastScan = date and date("%Y-%m-%d %H:%M:%S") or "game-time"
 DB.lastReport = table.concat(lines, "\n")
 DB.runs = DB.runs or {}
 table.insert(DB.runs, DB.lastScan .. " | " .. tostring(table.getn(lines)) .. " lines")
 while table.getn(DB.runs) > 12 do table.remove(DB.runs, 1) end
end

function AZS:RunScan(reason)
 if not self.ScanRuntime then return end
 local ok, lines = pcall(self.ScanRuntime, self, reason or "manual")
 if not ok then
  self:Log("Scan error: " .. tostring(lines))
  return
 end
 if type(lines) == "table" then
  self:SaveReport(lines)
  self:ShowReport(lines)
 end
end

function AZS:HandleEvent(ev, arg1)
 if ev == "ADDON_LOADED" and arg1 == "AZSRuntimeExplorer" then
  self.loaded = true
  self:Log("AZS Runtime Explorer 0.2.0 loaded.")
  if self.CreateConsole then self:CreateConsole() end
  self:RunScan("addon-loaded")
 elseif ev == "PLAYER_LOGIN" or ev == "PLAYER_ENTERING_WORLD" then
  self:Log(ev .. " received.")
  self:RunScan(ev)
 end
end

AZS.eventFrame:RegisterEvent("ADDON_LOADED")
AZS.eventFrame:RegisterEvent("PLAYER_LOGIN")
AZS.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
AZS.eventFrame:SetScript("OnEvent", function() AZS:HandleEvent(event, arg1) end)

SLASH_AZSRUNTIMEEXPLORER1 = "/azsx"
SlashCmdList = SlashCmdList or {}
SlashCmdList["AZSRUNTIMEEXPLORER"] = function(msg)
 local command = string.lower(tostring(msg or ""))
 if command == "scan" then AZS:RunScan("slash")
 elseif command == "hide" and AZS.console then AZS.console.frame:Hide()
 elseif AZS.console then AZS.console.frame:Show() end
end
