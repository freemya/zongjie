local AZS = AZSRuntimeExplorer

function AZS:AddOutput(line)
 if not self.console or not self.console.output then return end
 local box = self.console.output
 local old = box:GetText() or ""
 box:SetText(old .. tostring(line) .. "\n")
 if string.len(box:GetText()) > 26000 then
  box:SetText(string.sub(box:GetText(), -18000))
 end
end

function AZS:ShowReport(lines)
 if not self.console or not self.console.output then return end
 local out = table.concat(lines, "\n")
 self.console.output:SetText(out)
 self.console.output:SetHeight(math.max(360, table.getn(lines) * 14 + 30))
 self.console.output:SetCursorPosition(0)
end

function AZS:CreateConsole()
 if self.console then return end
 local f = CreateFrame("Frame", "AZSRuntimeExplorerConsole", UIParent)
 f:SetWidth(650)
 f:SetHeight(440)
 f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
 f:SetFrameStrata("DIALOG")
 f:SetMovable(true)
 f:EnableMouse(true)
 f:RegisterForDrag("LeftButton")
 f:SetScript("OnDragStart", function() this:StartMoving() end)
 f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
 f:SetBackdrop({
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = true, tileSize = 16, edgeSize = 16,
  insets = {left = 4, right = 4, top = 4, bottom = 4}
 })
 f:SetBackdropColor(0, 0, 0, 0.94)

 local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
 title:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -12)
 title:SetText("AZS Runtime Explorer 0.2.0 - automatic gear inspection")

 local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
 close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -4, -4)
 close:SetScript("OnClick", function() f:Hide() end)

 local scan = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
 scan:SetWidth(90)
 scan:SetHeight(22)
 scan:SetPoint("TOPRIGHT", f, "TOPRIGHT", -42, -32)
 scan:SetText("Rescan")
 scan:SetScript("OnClick", function() AZS:RunScan("button") end)

 local scroll = CreateFrame("ScrollFrame", "AZSRuntimeExplorerScroll", f, "UIPanelScrollFrameTemplate")
 scroll:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -58)
 scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -34, 14)

 local output = CreateFrame("EditBox", "AZSRuntimeExplorerOutput", scroll)
 output:SetMultiLine(true)
 output:SetAutoFocus(false)
 output:SetMaxLetters(0)
 output:SetFontObject(GameFontHighlightSmall)
 output:SetWidth(590)
 output:SetHeight(360)
 output:SetText("AZS Runtime Explorer loaded. Waiting for runtime scan...")
 output:SetScript("OnEscapePressed", function() this:ClearFocus() end)
 scroll:SetScrollChild(output)

 self.console = {frame = f, output = output, scroll = scroll}
 f:Show()
 self:Log("Automatic inspection window created.")
end
