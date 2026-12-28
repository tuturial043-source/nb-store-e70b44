local E = ...
local Rick = E.Rick
local toastMsg = E.toastMsg
local function boot()
if Rick._AntiPreExecLoaded then
return
end
Rick._AntiPreExecLoaded = true
local env = (getgenv and getgenv()) or _G
local getInfoFn = nil
if type(getinfo) == "function" then
getInfoFn = getinfo
elseif type(debug) == "table" and type(debug.getinfo) == "function" then
getInfoFn = debug.getinfo
end
local known = { ["=RICK_CORE"] = true, ["=InitAntiSpy"] = true, ["=InitAntiPreExec"] = true, ["=InitAntiDump"] = true }
pcall(function()
local P = env.RICK_PRE
if P and type(P.src) == "table" then
for n in pairs(P.src) do
known["=" .. tostring(n)] = true
end
end
end)
local function opt(key, default)
local st = Rick.Settings
if type(st) ~= "table" then
return default
end
local v = st[key]
if v == nil then
return default
end
return v
end
-- verifikasi ganda: getinfo.what + string.dump
local function isLuaFn(f)
if type(f) ~= "function" then
return false
end
if getInfoFn then
local ok, inf = pcall(getInfoFn, f)
if ok and type(inf) == "table" then
return inf.what == "Lua"
end
end
if type(string.dump) == "function" then
local okD, d = pcall(string.dump, f)
return okD and type(d) == "string"
end
return false
end
local function isOurs(f)
if type(f) ~= "function" then
return true
end
if not isLuaFn(f) then
return true
end
if not getInfoFn then
return true
end
local ok, inf = pcall(getInfoFn, f)
if not ok or type(inf) ~= "table" or type(inf.source) ~= "string" then
return true
end
if known[inf.source] then
return true
end
return string.find(inf.source, "RICK", 1, true) ~= nil
end
local function log(msg)
pcall(function()
local line = "[RICK AntiPreExec] " .. tostring(msg)
if type(print) == "function" then
print(line)
elseif type(warn) == "function" then
warn(line)
end
end)
end
local said = {}
local function reportOnce(tag, msg)
if said[tag] then
return
end
said[tag] = true
if opt("Anti PreExec_Console Log", true) then
log(msg)
end
if type(toastMsg) == "function" then
pcall(toastMsg, "Anti Pre-Exec Hook", msg, "Warning", 6.0)
end
end
-- [PE] slot primitif yang diaudit (nama, pengambil nilai saat ini, apakah terkait remote)
local function freshFn(build)
local ok, f = pcall(build)
if ok then
return f
end
return nil
end
local slots = {}
-- kind: "hook" = primitif yang tidak boleh dibungkus Lua asing; "shim" = API executor yang
-- sering dibungkus shim sah oleh executor (hanya info, tidak dianggap hook)
local function addSlot(name, getter, remote, kind)
slots[#slots + 1] = { name = name, get = getter, remote = remote or false, kind = kind or "hook" }
end
addSlot("print", function()
return env.print
end)
addSlot("warn", function()
return env.warn
end)
addSlot("hookfunction", function()
return env.hookfunction
end, false, "shim")
addSlot("hookmetamethod", function()
return env.hookmetamethod
end, false, "shim")
addSlot("getrawmetatable", function()
return env.getrawmetatable
end, false, "shim")
addSlot("getgenv", function()
return env.getgenv
end, false, "shim")
addSlot("getconnections", function()
return env.getconnections
end, false, "shim")
addSlot("getgc", function()
return env.getgc
end, false, "shim")
addSlot("getconstants", function()
return env.getconstants
end, false, "shim")
addSlot("getupvalues", function()
return env.getupvalues or env.getupvals
end, false, "shim")
addSlot("request", function()
return env.request or env.http_request
end, true, "shim")
addSlot("task.spawn", function()
return task and task.spawn
end)
addSlot("task.wait", function()
return task and task.wait
end)
addSlot("Instance.new", function()
return Instance and Instance.new
end)
addSlot("FireServer", function()
return freshFn(function()
local r = Instance.new("RemoteEvent")
local m = r.FireServer
r:Destroy()
return m
end)
end, true)
addSlot("InvokeServer", function()
return freshFn(function()
local r = Instance.new("RemoteFunction")
local m = r.InvokeServer
r:Destroy()
return m
end)
end, true)
addSlot("LocalPlayer.Kick", function()
local ok, f = pcall(function()
return game:GetService("Players").LocalPlayer.Kick
end)
if ok then
return f
end
return nil
end)
addSlot("__namecall", function()
local ok, mt = pcall(getrawmetatable, game)
return ok and mt and mt.__namecall or nil
end, true)
addSlot("__index", function()
local ok, mt = pcall(getrawmetatable, game)
return ok and mt and mt.__index or nil
end)
addSlot("__newindex", function()
local ok, mt = pcall(getrawmetatable, game)
return ok and mt and mt.__newindex or nil
end)
addSlot("string.__index", function()
local ok, mt = pcall(getrawmetatable, "")
return ok and mt and mt.__index or nil
end)
-- klasifikasi: C = bersih, Lua/ours = milik sendiri, Lua/FOREIGN = hook asing
local function classify(f)
if type(f) ~= "function" then
return "nil"
end
if not isLuaFn(f) then
return "C"
end
return isOurs(f) and "Lua/ours" or "Lua/FOREIGN"
end
local function audit()
local found, shims, remote = {}, {}, false
for _, s in ipairs(slots) do
local ok, f = pcall(s.get)
if ok and type(f) == "function" and classify(f) == "Lua/FOREIGN" then
if s.kind == "shim" then
shims[#shims + 1] = s.name
else
found[#found + 1] = s.name
end
if s.remote then
remote = true
end
end
end
return found, shims, remote
end
local findings, shims, remoteHit = audit()
Rick._AntiPreExecFindings = findings
Rick._AntiPreExecShims = shims
if #shims > 0 then
reportOnce("shims", "Executor API berupa Lua wrapper (shim, info saja): " .. table.concat(shims, ", "))
end
if #findings > 0 then
local list = table.concat(findings, ", ")
reportOnce("boot", "Pre-execution hook terdeteksi: " .. list .. (remoteHit and " (remote-related -> Anti Spy)" or ""))
else
reportOnce("boot_clean", "v164 aktif | tidak ada hook pra-eksekusi pada " .. tostring(#slots) .. " primitif | getinfo=" .. (getInfoFn and "Y" or "N"))
end
-- audit ulang tiap 5 detik: hook yang baru muncul SETELAH eksekusi
task.spawn(function()
while not Rick._Unloaded do
task.wait(5)
if opt("Anti PreExec_Enabled", true) then
local okA, now, nowShims, nowRemote = pcall(audit)
if okA then
local seen = {}
for _, n in ipairs(findings) do
seen[n] = true
end
local newOnes = {}
for _, n in ipairs(now) do
if not seen[n] then
newOnes[#newOnes + 1] = n
findings[#findings + 1] = n
end
end
if #newOnes > 0 then
Rick._AntiPreExecFindings = findings
reportOnce("post_" .. table.concat(newOnes, ","), "Hook baru terpasang setelah eksekusi: " .. table.concat(newOnes, ", ") .. (nowRemote and " (remote-related -> Anti Spy)" or ""))
end
end
end
end
end)
function Rick.AntiPreExecStatus()
return { loaded = Rick._AntiPreExecLoaded == true, findings = Rick._AntiPreExecFindings or {}, shims = Rick._AntiPreExecShims or {}, getinfo = getInfoFn ~= nil, slots = #slots }
end
Rick._AntiPreExecSlots = #slots
end
local function safeBoot()
local ok, err = pcall(boot)
if not ok then
Rick._AntiPreExecLoaded = nil
Rick._AntiPreExecError = tostring(err)
pcall(function()
warn("[RICK AntiPreExec] init error: " .. tostring(err))
end)
end
return ok
end
Rick._AntiPreExecBoot = safeBoot
return safeBoot