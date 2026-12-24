local AZS=AZSRuntimeExplorer
function AZS:AddOutput(line)
 if not self.console or not self.console.output then return end
 local box=self.console.output
 box:SetText((box:GetText() or "")..tostring(line).."\n")
 if string.len(box:GetText())>14000 then box:SetText(string.sub(box:GetText(),-10000)) end
end
function AZS:CreateConsole()
 if self.console then return end
 local f=CreateFrame("Frame","AZSRuntimeExplorerConsole",UIParent)
 f:SetWidth(520); f:SetHeight(300); f:SetPoint("CENTER",UIParent,"CENTER",0,0)
 f:SetFrameStrata("DIALOG"); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
 f:SetScript("OnDragStart",function() this:StartMoving() end)
 f:SetScript("OnDragStop",function() this:StopMovingOrSizing() end)
 f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=16,insets={left=4,right=4,top=4,bottom=4}})
 f:SetBackdropColor(0,0,0,0.92)
 local title=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
 title:SetPoint("TOPLEFT",f,"TOPLEFT",12,-10); title:SetText("AZS Runtime Explorer 0.1.0")
 local close=CreateFrame("Button",nil,f,"UIPanelCloseButton")
 close:SetPoint("TOPRIGHT",f,"TOPRIGHT",-4,-4); close:SetScript("OnClick",function() f:Hide() end)
 local scroll=CreateFrame("ScrollFrame","AZSRuntimeExplorerScroll",f,"UIPanelScrollFrameTemplate")
 scroll:SetPoint("TOPLEFT",f,"TOPLEFT",12,-34); scroll:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-30,42)
 local output=CreateFrame("EditBox","AZSRuntimeExplorerOutput",scroll)
 output:SetMultiLine(true); output:SetAutoFocus(false); output:SetFontObject(GameFontHighlightSmall)
 output:SetWidth(470); output:SetHeight(210); output:SetText("AZS Runtime Explorer ready. Type help below.")
 output:SetScript("OnEscapePressed",function() this:ClearFocus() end); scroll:SetScrollChild(output)
 local input=CreateFrame("EditBox","AZSRuntimeExplorerInput",f,"InputBoxTemplate")
 input:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",14,12); input:SetWidth(470); input:SetHeight(24); input:SetAutoFocus(false)
 input:SetScript("OnEnterPressed",function()
  local command=this:GetText(); this:SetText(""); this:ClearFocus(); AZS:Command(command)
 end)
 self.console={frame=f,output=output,input=input}
 self:Log("Console created. Type help for commands.")
end
function AZS:Command(message)
 local _,_,cmd,arg=string.find(tostring(message or ""),"^%s*(%S*)%s*(.-)%s*$")
 cmd=string.lower(cmd or ""); arg=arg or ""
 if cmd=="" or cmd=="show" then
  if self.console then self.console.frame:Show() else self:CreateConsole() end
 elseif cmd=="help" then
  self:Log("Commands: help, status, scan, find <text>, globals <text>, frames, sniff start|stop|show, export, hide, show")
 elseif cmd=="status" then self:Status()
 elseif cmd=="scan" then self:ScanGlobals()
 elseif cmd=="find" or cmd=="globals" then self:FindGlobals(arg,100)
 elseif cmd=="frames" then self:ScanFrames()
 elseif cmd=="sniff" then self:Sniff(arg)
 elseif cmd=="export" then
  self:Log("Exporting "..tostring(table.getn(self.notes)).." entries to chat.")
  for i,line in ipairs(self.notes) do
   if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then DEFAULT_CHAT_FRAME:AddMessage("|cff66ccff[AZSX-EXPORT]|r "..line) end
  end
 elseif cmd=="hide" then if self.console then self.console.frame:Hide() end
 else self:Log("Unknown command. Type help.") end
end
