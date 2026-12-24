AZSRuntimeExplorer = AZSRuntimeExplorer or {}
local AZS = AZSRuntimeExplorer
AZS.version = "0.1.0"
AZS.loaded = false
AZS.logs = AZS.logs or {}
AZS.notes = AZS.notes or {}
AZS.maxLogs = 200
AZS.eventFrame = CreateFrame("Frame")

function AZS:Log(message)
 local line=tostring(message)
 table.insert(self.logs,line)
 while table.getn(self.logs)>self.maxLogs do table.remove(self.logs,1) end
 if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then DEFAULT_CHAT_FRAME:AddMessage("|cff66ccff[AZSX]|r "..line) end
 if self.console and self.console.output then self:AddOutput(line) end
end
function AZS:Record(value)
 table.insert(self.notes,tostring(value))
 while table.getn(self.notes)>300 do table.remove(self.notes,1) end
end
function AZS:Status()
 self:Log("version="..self.version.." loaded="..tostring(self.loaded))
 self:Log("player="..tostring(UnitName and UnitName("player") or "unavailable"))
 self:Log("realm="..tostring(GetRealmName and GetRealmName() or "unavailable"))
end
function AZS:HandleEvent(ev,...)
 if ev=="ADDON_LOADED" then
  local addonName=...
  if addonName=="AZSRuntimeExplorer" then
   self.loaded=true; self:Log("ADDON_LOADED received; explorer initialized.")
   if self.CreateConsole then self:CreateConsole() end
  end
 elseif ev=="PLAYER_LOGIN" or ev=="PLAYER_ENTERING_WORLD" or ev=="PLAYER_LEAVING_WORLD" then
  self:Log(ev)
 elseif (ev=="CHAT_MSG_SYSTEM" or ev=="CHAT_MSG_LOOT") and self.sniffing then
  local message=...; self:Record("["..ev.."] "..tostring(message))
 end
end
AZS.eventFrame:RegisterEvent("ADDON_LOADED")
AZS.eventFrame:RegisterEvent("PLAYER_LOGIN")
AZS.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
AZS.eventFrame:RegisterEvent("PLAYER_LEAVING_WORLD")
AZS.eventFrame:RegisterEvent("CHAT_MSG_SYSTEM")
AZS.eventFrame:RegisterEvent("CHAT_MSG_LOOT")
AZS.eventFrame:SetScript("OnEvent",function() AZS:HandleEvent(event,arg1,arg2,arg3,arg4) end)
SLASH_AZSRUNTIMEEXPLORER1="/azsx"
SlashCmdList=SlashCmdList or {}
SlashCmdList["AZSRUNTIMEEXPLORER"]=function(msg) AZS:Command(msg or "") end
