local E = ...
local Rick = E.Rick
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local isInActiveGameTeam = E.isInActiveGameTeam
local toastMsg = E.toastMsg
return function()
local inMatch = false
local lastPoll = 0
local espKeys = {
"Killer ESP_Enabled",
"Survivor ESP_Enabled",
"Me ESP_Enabled",
"Generator ESP_Enabled",
"Exit Gate ESP_Enabled",
"Hook ESP_Enabled",
"Pallet ESP_Enabled",
"Vaults ESP_Enabled",
"Bear Trap ESP_Enabled",
"Zombie ESP_Enabled",
}
local function clearBoostAttrs(char)
if not char then
return
end
pcall(char.SetAttribute, char, "donttrack", nil)
pcall(char.SetAttribute, char, "AC_MovementGraceUntil", nil)
pcall(char.SetAttribute, char, "AC_AllowedSpeed", nil)
pcall(char.SetAttribute, char, "NetTraversalUntil", nil)
end
local function pollMatch()
if Rick._Unloaded or Rick._Teleporting then
return
end
local now = os.clock()
if (now - lastPoll) < 0.35 then
return
end
lastPoll = now
local active = false
pcall(function()
active = isInActiveGameTeam(LocalPlayer) and true or false
end)
if active == inMatch then
return
end
inMatch = active
Rick.InActiveMatch = active
if not active then
return
end
task.spawn(function()
task.wait(0.75)
if Rick._Unloaded or Rick._Teleporting then
return
end
if Rick.RefreshEspWorld then
pcall(Rick.RefreshEspWorld)
end
local espOn = false
for _, key in ipairs(espKeys) do
if Rick.Settings[key] == true then
espOn = true
break
end
end
local boostOn = (Rick.Settings["Speed Boost_Enabled"] == true)
if boostOn and Rick.ToggleSpeedBoost then
pcall(Rick.ToggleSpeedBoost, true)
end
pcall(clearBoostAttrs, LocalPlayer and LocalPlayer.Character)
local parts = {}
if espOn then
parts[#parts + 1] = "ESP"
end
if boostOn then
parts[#parts + 1] = "Speed Boost"
end
if #parts > 0 then
pcall(toastMsg, "Match Sync", table.concat(parts, " + ") .. " re-checked & active for this round.", "success")
end
end)
end
table.insert(Rick.Connections, RunService.Heartbeat:Connect(pollMatch))
local function reapplyCharBoost(char)
if not Rick.InActiveMatch then
return
end
if Rick.Settings["Speed Boost_Enabled"] ~= true then
return
end
task.delay(0.6, function()
if Rick._Unloaded or Rick._Teleporting or not char or not char.Parent then
return
end
if not isInActiveGameTeam(LocalPlayer) then
return
end
pcall(clearBoostAttrs, char)
if Rick.ToggleSpeedBoost then
pcall(Rick.ToggleSpeedBoost, true)
end
end)
end
if LocalPlayer then
pcall(function()
LocalPlayer.CharacterAdded:Connect(reapplyCharBoost)
end)
end
end