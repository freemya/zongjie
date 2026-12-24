local AZS=AZSRuntimeExplorer
function AZS:FindGlobals(term,limit)
 term=string.lower(tostring(term or "")); if term=="" then term="azs" end
 limit=tonumber(limit) or 100; local count,shown=0,0
 self:Log("Searching global names for: "..term)
 for key,value in pairs(getfenv(0)) do
  count=count+1
  if count>5000 then self:Log("Stopped at 5000 globals (safety limit)."); break end
  local name=tostring(key)
  if string.find(string.lower(name),term,1,true) then
   self:Log(name.." ["..type(value).."]"); shown=shown+1
   if shown>=limit then break end
  end
 end
 self:Log("Matched "..tostring(shown).." names.")
end
function AZS:ScanGlobals()
 local count,tables=0,0
 for key,value in pairs(getfenv(0)) do
  count=count+1; if type(value)=="table" then tables=tables+1 end
  if count>=5000 then break end
 end
 self:Log("Global scan inspected up to "..tostring(count).."; table globals="..tostring(tables))
end
function AZS:ScanFrames()
 if type(EnumerateFrames)~="function" then self:Log("EnumerateFrames API unavailable in this client."); return end
 local frame,count=EnumerateFrames(),0
 while frame and count<300 do
  count=count+1
  local name=frame.GetName and frame:GetName() or nil
  local shown=frame.IsShown and frame:IsShown()
  if name or shown then
   local line="Frame "..tostring(name or "(unnamed)").." shown="..tostring(shown)
   self:Log(line); self:Record(line)
  end
  frame=EnumerateFrames(frame)
 end
 self:Log("Frame scan inspected "..tostring(count).." frames (limit 300).")
end
function AZS:Sniff(action)
 if action=="start" then self.sniffing=true; self:Log("Recording system/loot chat events.")
 elseif action=="stop" then self.sniffing=false; self:Log("Recording stopped.")
 elseif action=="show" then
  local n=table.getn(self.notes); self:Log("Recorded entries: "..tostring(n))
  local first=math.max(1,n-20); for i=first,n do self:Log(self.notes[i]) end
 else self:Log("Usage: sniff start|stop|show") end
end
