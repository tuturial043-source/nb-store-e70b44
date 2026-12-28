local E = ...
local Rick = E.Rick
local toastMsg = E.toastMsg
local function boot()
if Rick._AntiDumpLoaded then
return
end
Rick._AntiDumpLoaded = true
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
local line = "[RICK AntiDump] " .. tostring(msg)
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
if opt("Anti Dump_Console Log", true) then
log(msg)
end
if type(toastMsg) == "function" then
pcall(toastMsg, "Anti Dump", msg, "Warning", 6.0)
end
end
-- [AD-1] string.dump / debug.dump dibungkus pass-through: closure RICK -> byte-code RUSAK
local blocked, suspected = 0, 0
local function poison()
local p = {}
for i = 1, 96 do
p[i] = string.char(math.random(0, 255))
end
return table.concat(p)
end
local function wrapDump(container, key, label)
if type(container) ~= "table" then
return false
end
local ok, orig = pcall(function()
return container[key]
end)
if type(orig) ~= "function" then
return false
end
if isLuaFn(orig) and isOurs(orig) then
return true
end
if isLuaFn(orig) then
reportOnce("prewrap_" .. label, label .. " sudah dibungkus closure Lua asing SEBELUM eksekusi (dump tool pra-eksekusi dicurigai)")
end
local wrapper = function(f, ...)
if type(f) == "function" and isOurs(f) and isLuaFn(f) then
blocked = blocked + 1
Rick._AntiDumpBlocked = blocked
reportOnce("block", label .. " pada closure RICK diblokir (hasil diracuni) x" .. tostring(blocked))
return poison()
end
return orig(f, ...)
end
pcall(function()
setreadonly(container, false)
end)
local okS = pcall(function()
container[key] = wrapper
end)
if not okS then
reportOnce("ro_" .. label, label .. " tidak bisa dibungkus (tabel read-only)")
return false
end
Rick._AntiDumpHooked = (Rick._AntiDumpHooked or 0) + 1
return true
end
local function isC(f)
return type(f) == "function" and not isLuaFn(f)
end
if opt("Anti Dump_Hook String Dump", true) then
pcall(wrapDump, string, "dump", "string.dump")
if type(debug) == "table" then
pcall(wrapDump, debug, "dump", "debug.dump")
end
end
-- [AD-2] fingerprint dump tool di GC: getscriptbytecode/decompile/dumpstring/saveinstance atau string+dump
local DUMP_SIGS = { ["getscriptbytecode"] = true, ["decompile"] = true, ["decompiler"] = true, ["dumpstring"] = true, ["saveinstance"] = true }
local scanned = setmetatable({}, { __mode = "k" })
local function dumpFingerprint(f)
local okC, consts = pcall(getconstants, f)
if not okC or type(consts) ~= "table" then
return false
end
local hasDump, hasString = false, false
for _, c in ipairs(consts) do
if type(c) == "string" then
if DUMP_SIGS[c] then
return true
end
if c == "dump" then
hasDump = true
elseif c == "string" then
hasString = true
end
end
end
return hasDump and hasString
end
local function scanDumpTools()
if type(getgc) ~= "function" or type(getconstants) ~= "function" then
return
end
local ok, objs = pcall(getgc, false)
if not ok or type(objs) ~= "table" then
return
end
local n = #objs
local ranges = { { 1, math.min(n, 800) }, { math.max(1, n - 799), n } }
local t0 = os.clock()
for _, r in ipairs(ranges) do
for i = r[1], r[2] do
local o = objs[i]
if type(o) == "function" and not scanned[o] then
scanned[o] = true
if not isOurs(o) and dumpFingerprint(o) then
suspected = suspected + 1
Rick._AntiDumpSuspected = suspected
reportOnce("tool" .. tostring(i), "Fingerprint dump tool ditemukan di memori (getscriptbytecode/decompile/string.dump)")
end
end
if os.clock() - t0 > 0.05 then
break
end
end
end
end
task.spawn(function()
while not Rick._Unloaded do
task.wait(20)
if opt("Anti Dump_Scan Tools", true) then
pcall(scanDumpTools)
end
end
end)
local hookedStr = "tidak tersedia"
if type(string.dump) == "function" then
hookedStr = isLuaFn(string.dump) and "terbungkus" or "asli (C)"
end
reportOnce("boot", "v164 aktif | string.dump=" .. hookedStr .. " | debug.dump=" .. (type(debug) == "table" and type(debug.dump) == "function" and "ada" or "tidak ada") .. " | getinfo=" .. (getInfoFn and "Y" or "N"))
function Rick.AntiDumpStatus()
return { loaded = Rick._AntiDumpLoaded == true, hooked = Rick._AntiDumpHooked or 0, blocked = blocked, suspected = suspected, getinfo = getInfoFn ~= nil }
end
end
local function safeBoot()
local ok, err = pcall(boot)
if not ok then
Rick._AntiDumpLoaded = nil
Rick._AntiDumpError = tostring(err)
pcall(function()
warn("[RICK AntiDump] init error: " .. tostring(err))
end)
end
return ok
end
Rick._AntiDumpBoot = safeBoot
return safeBoot