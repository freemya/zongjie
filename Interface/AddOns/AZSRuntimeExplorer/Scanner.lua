local AZS = AZSRuntimeExplorer

local function SafeCall(fn, object, ...)
 if type(fn) ~= "function" then return nil end
 local ok, a, b, c = pcall(fn, object, ...)
 if ok then return a, b, c end
 return nil
end

local function Add(lines, value)
 table.insert(lines, tostring(value))
end

local function ReadObjectText(lines, name, object)
 local text = SafeCall(object.GetText, object)
 if text ~= nil and tostring(text) ~= "" then
  Add(lines, name .. ".text = " .. tostring(text))
 end
 local shown = SafeCall(object.IsShown, object)
 if shown ~= nil then Add(lines, name .. ".shown = " .. tostring(shown)) end
 local width = SafeCall(object.GetWidth, object)
 local height = SafeCall(object.GetHeight, object)
 if width or height then Add(lines, name .. ".size = " .. tostring(width) .. " x " .. tostring(height)) end
end

local function ReadChildren(lines, name, object)
 if type(object.GetChildren) == "function" then
  local result = {pcall(object.GetChildren, object)}
  if result[1] then
   for i = 2, table.getn(result) do
    local child = result[i]
    if child then
     local childName = SafeCall(child.GetName, child) or "(unnamed child)"
     local objectType = SafeCall(child.GetObjectType, child)
     Add(lines, "  child: " .. tostring(childName) .. " [" .. tostring(objectType) .. "]")
     ReadObjectText(lines, tostring(childName), child)
    end
   end
  end
 end
 if type(object.GetRegions) == "function" then
  local result = {pcall(object.GetRegions, object)}
  if result[1] then
   for i = 2, table.getn(result) do
    local region = result[i]
    if region then
     local regionName = SafeCall(region.GetName, region) or "(unnamed region)"
     local text = SafeCall(region.GetText, region)
     if text ~= nil and tostring(text) ~= "" then
      Add(lines, "  region text [" .. tostring(regionName) .. "] = " .. tostring(text))
     end
    end
   end
  end
 end
end

local function ReadGearTable(lines)
 local gear = getfenv(0).AZS_GEAR
 if type(gear) ~= "table" then
  Add(lines, "AZS_GEAR: not present in this screen/state")
  return
 end
 Add(lines, "AZS_GEAR entries:")
 local count = 0
 for key, item in pairs(gear) do
  count = count + 1
  if count > 80 then Add(lines, "... gear limit reached"); break end
  if type(item) == "table" then
   Add(lines, "  [" .. tostring(key) .. "] name=" .. tostring(item.name) ..
    " | slot=" .. tostring(item.slot) .. " | bonus=" .. tostring(item.bonus) ..
    " | text=" .. tostring(item.text) .. " | icon=" .. tostring(item.icon))
  else
   Add(lines, "  [" .. tostring(key) .. "] " .. tostring(item))
  end
 end
 if count == 0 then Add(lines, "  (empty)") end
end

local function ReadInspectObjects(lines)
 local env = getfenv(0)
 local names = {"AZSInspect", "AZSInspectGear", "AZSInspectGearScroll", "AZSInspectStats"}
 local total = 0
 for i = 1, table.getn(names) do
  local name = names[i]
  local object = env[name]
  if object ~= nil then
   total = total + 1
   Add(lines, name .. " = " .. type(object))
   if type(object) == "table" then
    for k, v in pairs(object) do
     if type(v) ~= "function" then
      Add(lines, "  " .. tostring(k) .. " = " .. tostring(v) .. " [" .. type(v) .. "]")
     end
    end
    ReadObjectText(lines, name, object)
    ReadChildren(lines, name, object)
   end
  end
 end
 if total == 0 then Add(lines, "Inspect objects are not initialized in this state.") end
end

function AZS:ScanRuntime(reason)
 local lines = {}
 Add(lines, "AZS Runtime Explorer " .. self.version)
 Add(lines, "Reason: " .. tostring(reason))
 Add(lines, "Player: " .. tostring(UnitName and UnitName("player") or "(not in world)"))
 Add(lines, "Realm: " .. tostring(GetRealmName and GetRealmName() or "(unavailable)"))
 Add(lines, "---- gear data ----")
 ReadGearTable(lines)
 Add(lines, "---- inspect objects ----")
 ReadInspectObjects(lines)

 Add(lines, "---- matching global names ----")
 local env = getfenv(0)
 local count, shown = 0, 0
 for key, value in pairs(env) do
  count = count + 1
  local name = tostring(key)
  local lower = string.lower(name)
  if string.find(lower, "azsinspect", 1, true) or string.find(lower, "azsgear", 1, true) or string.find(lower, "gear", 1, true) then
   Add(lines, name .. " [" .. type(value) .. "]")
   shown = shown + 1
   if shown >= 100 then Add(lines, "... name limit reached"); break end
  end
  if count >= 12000 then Add(lines, "... global scan limit reached"); break end
 end
 Add(lines, "Globals inspected: " .. tostring(count) .. "; matches: " .. tostring(shown))
 return lines
end
