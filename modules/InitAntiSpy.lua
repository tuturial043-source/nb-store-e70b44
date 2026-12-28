local E = ...
local Rick = E.Rick
local toastMsg = E.toastMsg
local function boot()
if Rick._AntiSpyLoaded then
return
end
Rick._AntiSpyLoaded = true
pcall(function()
local out = (type(print) == "function") and print or warn
out("[RICK AntiSpy] v163 boot (module loaded)")
end)
local env = (getgenv and getgenv()) or _G
local getInfoFn = nil
if type(getinfo) == "function" then
getInfoFn = getinfo
elseif type(debug) == "table" and type(debug.getinfo) == "function" then
getInfoFn = debug.getinfo
end
local known = { ["=RICK_CORE"] = true }
pcall(function()
local P = env.RICK_PRE
if P and type(P.src) == "table" then
for n in pairs(P.src) do
known["=" .. tostring(n)] = true
end
end
end)
-- [AS-L0] rekam primitif bersih SEBELUM audit lain aktif
local function freshFn(build)
local ok, f = pcall(build)
if ok then
return f
end
return nil
end
local prim = {}
pcall(function()
prim.new = Instance.new
end)
pcall(function()
prim.rawmt = getrawmetatable
end)
prim.FireServer = freshFn(function()
local r = Instance.new("RemoteEvent")
local m = r.FireServer
r:Destroy()
return m
end)
prim.InvokeServer = freshFn(function()
local r = Instance.new("RemoteFunction")
local m = r.InvokeServer
r:Destroy()
return m
end)
local httpSlots = {}
local function trackHttp(container, key)
if type(container) ~= "table" then
return
end
local ok, v = pcall(function()
return container[key]
end)
if ok and type(v) == "function" then
httpSlots[#httpSlots + 1] = { c = container, k = key, orig = v }
end
end
trackHttp(env, "request")
trackHttp(env, "http_request")
trackHttp(syn, "request")
trackHttp(http, "request")
trackHttp(fluxus, "request")
prim.request = (httpSlots[1] and httpSlots[1].orig) or nil
-- verifikasi ganda: getinfo.what + string.dump (dump hanya jalan di closure Lua)
local function isLuaFn(f)
if type(f) ~= "function" then
return nil
end
local luaInfo = nil
if getInfoFn then
local ok, inf = pcall(getInfoFn, f)
if ok and type(inf) == "table" then
luaInfo = (inf.what == "Lua")
end
end
local luaDump = nil
if type(string.dump) == "function" then
local okD = pcall(string.dump, f)
luaDump = okD and true or false
end
if luaInfo ~= nil and luaDump ~= nil then
return (luaInfo or luaDump)
end
if luaInfo ~= nil then
return luaInfo
end
return luaDump
end
local function isOurs(f)
if not getInfoFn then
return true
end
local ok, inf = pcall(getInfoFn, f)
if not ok or type(inf) ~= "table" then
return true
end
if inf.what ~= "Lua" then
return true
end
local src2 = inf.source
if type(src2) ~= "string" then
return true
end
if known[src2] then
return true
end
if string.find(src2, "RICK", 1, true) then
return true
end
return false
end
-- closure Lua milik orang lain = wrapper/hook (custom spy pakai nama apa pun tetap ketahuan)
local function hookedLua(f)
if type(f) ~= "function" then
return false
end
if isOurs(f) then
return false
end
return isLuaFn(f) == true
end
-- [AS-L6] stealth hook probe: fungsi C asli TIDAK punya upvalue Lua;
-- hook newcclosure menyamar C (getinfo bilang C, string.dump gak ada di Luau) tapi TETAP
-- bawa upvalue (closure asli/hook lama/ref UI) -> getupvalues membongkarnya
-- v163 [G4]: getupvalues bisa gagal pada newcclosure -> fallback debug.getupvalue(i)
local function getUpvals(f)
if type(f) ~= "function" then
return nil
end
local guv = getupvalues or getupvals
if type(guv) == "function" then
local ok, uvs = pcall(guv, f)
if ok and type(uvs) == "table" then
return uvs
end
end
if type(debug) == "table" and type(debug.getupvalue) == "function" then
local out, i = {}, 1
while i <= 96 do
local okD, nm, v = pcall(debug.getupvalue, f, i)
if not okD or nm == nil then
break
end
out[i] = v
i = i + 1
end
if #out > 0 then
return out
end
end
return nil
end
local function upvHookSig(f)
if type(f) ~= "function" then
return false
end
local uvs = getUpvals(f)
if type(uvs) ~= "table" then
return false
end
local n = 0
for _, v in pairs(uvs) do
local t = type(v)
if t == "function" or t == "table" then
n = n + 1
end
end
return n > 0
end
-- [AS-L10] fingerprint dispatch: hook asing di __namecall yang membandingkan SATU nama
-- method remote saja (FireServer/InvokeServer) = dispatch spy remote -> CONFIRMED (v162 [D4]:
-- v161 butuh keduanya, spy FireServer-only lolos). Hook milik sendiri tetap dikecualikan isOurs.
-- Konstanta dibaca getconstants + getprotos rekursif.
local ncDispatchChecked = {}
local nChecked = 0
local function ncDispatchSig(nc)
if type(nc) ~= "function" then
return false
end
local cached = ncDispatchChecked[nc]
if cached == 2 then
return true
elseif cached == 1 then
return false
end
local gc2 = getconstants
if type(gc2) ~= "function" then
ncDispatchChecked[nc] = 1
return false
end
local seenC = {}
local fs, iv = false, false
local budget = { n = 0 }
local function scan(f, depth)
if budget.n > 600 or depth > 4 or seenC[f] then
return
end
seenC[f] = true
budget.n = budget.n + 1
local okC, consts = pcall(gc2, f)
if okC and type(consts) == "table" then
for _, c in ipairs(consts) do
if c == "FireServer" then
fs = true
elseif c == "InvokeServer" then
iv = true
end
end
end
if type(getprotos) == "function" then
local okP, protos = pcall(getprotos, f)
if okP and type(protos) == "table" then
for _, p in ipairs(protos) do
if type(p) == "function" then
scan(p, depth + 1)
end
end
end
end
end
scan(nc, 0)
if nChecked > 256 then
ncDispatchChecked = {}
nChecked = 0
end
nChecked = nChecked + 1
ncDispatchChecked[nc] = (fs or iv) and 2 or 1
return (fs or iv)
end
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
-- v162 [D1]: toastMsg hub memBUANG kind "Info"/"Success" (override: if cleanKind == "info" then return end)
-- -> laporan spy WAJIB kind "Warning", konfirmasi WAJIB "Error", dan selalu ada baris konsol (warn).
local function yn(v)
return (v == true) and "Y" or "N"
end
local function clog(msg)
if not opt("Anti Spy_Console Log", true) then
return
end
-- v163 [G5]: print + warn (konsol executor mana pun menampilkan salah satu)
pcall(function()
local line = "[RICK AntiSpy] " .. tostring(msg)
if type(print) == "function" then
print(line)
elseif type(warn) == "function" then
warn(line)
end
end)
end
local function say(title, msg, kind)
pcall(function()
if type(toastMsg) == "function" then
toastMsg(title, msg, kind or "Warning", 6.0)
end
end)
clog(msg)
end
-- API aman (kompatibel penuh dgn v158): lewat salinan primitif, bukan path __namecall yang di-hook spy
local pack = table.pack or function(...)
return { n = select("#", ...), ... }
end
local unpack = table.unpack or unpack
function Rick.SafeRequest(opts)
local f = prim.request
if type(f) ~= "function" then
f = env.request or http_request or request
end
if type(f) ~= "function" then
return nil
end
local ok, res = pcall(f, opts)
if ok then
return res
end
return nil
end
function Rick.SafeFire(remote, ...)
local args = pack(...)
local f = prim.FireServer
if type(f) == "function" then
local ok, res = pcall(f, remote, unpack(args, 1, args.n or #args))
if ok then
return true, res
end
end
if typeof(remote) == "Instance" then
return pcall(function()
remote:FireServer(unpack(args, 1, args.n or #args))
end)
end
return false
end
function Rick.SafeInvoke(remote, ...)
local args = pack(...)
local f = prim.InvokeServer
if type(f) == "function" then
return pcall(f, remote, unpack(args, 1, args.n or #args))
end
if typeof(remote) == "Instance" then
return pcall(function()
remote:InvokeServer(unpack(args, 1, args.n or #args))
end)
end
return false
end
local said = {}
local diag = {}
local confirmReason = nil
local function reportOnce(tag, title, msg, kind)
if said[tag] then
return
end
said[tag] = true
say(title, msg, kind or "Warning")
end
-- [AS-L1] klasifikasi boot: spy yang dipasang SEBELUM script jalan tidak mengubah __namecall lagi -> cek jenisnya
local lastNc = nil
pcall(function()
local mt = getrawmetatable(game)
lastNc = (mt and mt.__namecall) or nil
end)
local bootFlags = { ncLua = false, prim = false, httpLua = false, stealthNc = false, stealthPrim = false, dispatch = false, chain = false }
if type(lastNc) == "function" and hookedLua(lastNc) then
bootFlags.ncLua = true
reportOnce("boot_nc", "Anti Remote Spy", "__namecall was already hooked before boot (custom spy suspected).")
end
local function bootPrimCheck(name, f)
if hookedLua(f) then
bootFlags.prim = true
reportOnce("boot_prim_" .. name, "Anti Remote Spy", name .. " was already hooked before boot.")
end
end
bootPrimCheck("FireServer", prim.FireServer)
bootPrimCheck("InvokeServer", prim.InvokeServer)
local function bootPrimStealth(name, f)
if upvHookSig(f) and not hookedLua(f) then
bootFlags.stealthPrim = true
reportOnce("boot_stealth_" .. name, "Anti Remote Spy", name .. " is C-disguised but carries Lua upvalues (newcclosure hook suspected).")
end
end
bootPrimStealth("FireServer", prim.FireServer)
bootPrimStealth("InvokeServer", prim.InvokeServer)
if type(lastNc) == "function" and upvHookSig(lastNc) and not hookedLua(lastNc) then
bootFlags.stealthNc = true
reportOnce("boot_stealth_nc", "Anti Remote Spy", "__namecall is C-disguised but carries Lua upvalues (newcclosure hook suspected).")
end
-- [AS-L10] fingerprint dispatch pra-boot: hook Lua milik orang lain yang membandingkan
-- FireServer + InvokeServer sekaligus = dispatch spy remote, apa pun nama/tekniknya
if type(lastNc) == "function" and not isOurs(lastNc) and ncDispatchSig(lastNc) then
bootFlags.dispatch = true
reportOnce("boot_dispatch", "Anti Remote Spy", "__namecall hook dispatches FireServer/InvokeServer (remote spy fingerprint).")
end
-- [AS-L13] spy TERKUBUR: spy jalan sebelum hub -> hookmetamethod RICK membungkus spy sbg upvalue `old`
-- (mt.__namecall = hook C milik sendiri). v161 tidak melihat apa-apa. v162 [D5]: upvalue hook sendiri
-- berisi closure Lua asing dgn dispatch remote -> CONFIRMED ("chain"). (hook sendiri yang saling
-- membungkus = fungsi C newcclosure -> bukan hookedLua -> tidak kena)
local function chainForeign(f)
if type(f) ~= "function" then
return false
end
local uvs = getUpvals(f)
if type(uvs) ~= "table" then
return false
end
for _, v in pairs(uvs) do
if type(v) == "function" and hookedLua(v) and ncDispatchSig(v) then
return true
end
end
return false
end
if type(lastNc) == "function" and isOurs(lastNc) and chainForeign(lastNc) then
bootFlags.chain = true
reportOnce("boot_chain", "Anti Remote Spy", "A foreign remote-dispatch closure is buried under our own __namecall hook (pre-boot spy).")
end
-- soft: wrapper Lua di getrawmetatable/Instance.new bisa jadi shim executor yang sah -> hanya info, tanpa flag
if hookedLua(env.getrawmetatable) then
reportOnce("boot_rawmt", "Anti Remote Spy", "getrawmetatable is a Lua wrapper (executor shim or hook hiding).")
end
pcall(function()
if hookedLua(Instance.new) then
reportOnce("boot_inew", "Anti Remote Spy", "Instance.new is a Lua wrapper (shim or enumeration hook suspected).")
end
end)
for _, s in ipairs(httpSlots) do
-- soft: shim executor sering membungkus request dgn Lua -> hanya info, tanpa flag
if hookedLua(s.orig) then
reportOnce("boot_http", "Anti Http Spy", "Request slot '" .. s.k .. "' is a Lua wrapper (executor shim or http spy).")
end
end
-- [AS-L3] honeypot: marker acak per-probe, ditembakkan via path __namecall lalu dipindai di semua root env
local hp = nil
pcall(function()
hp = Instance.new("RemoteEvent")
end)
-- [AS-L0b] v162 [D8]: baris diagnosa boot di KONSOL executor = bukti modul jalan + API yg tersedia
local function ncDesc()
if type(lastNc) ~= "function" then
return "none"
end
return (isLuaFn(lastNc) and "Lua" or "C") .. "/" .. (isOurs(lastNc) and "ours" or "FOREIGN")
end
clog("v163 aktif | getinfo=" .. yn(getInfoFn ~= nil) .. " | __namecall=" .. ncDesc() .. " | getgc=" .. yn(type(getgc) == "function") .. " getconstants=" .. yn(type(getconstants) == "function") .. " getupvalues=" .. yn(type(getupvalues or getupvals) == "function") .. " getprotos=" .. yn(type(getprotos) == "function") .. " getconnections=" .. yn(type(getconnections) == "function") .. " getrawmetatable=" .. yn(type(getrawmetatable) == "function") .. " | honeypot=" .. yn(typeof(hp) == "Instance"))
local probeCount = 0
local lastMarker = nil
local confirmedSpy = false
local decoyOn = false
local kickScheduled = false
local probeMarkers = {}
local markerSet = {}
local function newMarker(n)
return "HP" .. string.format("%08x", math.random(1, 2147483647)) .. string.format("%08x", math.random(1, 2147483647)) .. "-" .. tostring(n)
end
local function rememberMarker(mk)
probeMarkers[#probeMarkers + 1] = mk
markerSet[mk] = true
if #probeMarkers > 8 then
table.remove(probeMarkers, 1)
end
end
local function walkTable(t, marker, seen, budget, depth)
if type(t) ~= "table" or depth > 6 or budget.n > 4000 then
return false
end
if seen[t] then
return false
end
seen[t] = true
for k, v in pairs(t) do
budget.n = budget.n + 1
if k == marker or v == marker then
return true
end
if type(v) == "table" and walkTable(v, marker, seen, budget, depth + 1) then
return true
end
if budget.n > 4000 then
return false
end
end
return false
end
local SCAN_SIGS = { FireServer = true, InvokeServer = true, OnClientEvent = true, OnServerEvent = true }
local function walkSpyLog(t, seen, budget, depth)
if type(t) ~= "table" or depth > 6 or budget.n > 4000 then
return nil
end
if seen[t] then
return nil
end
seen[t] = true
local hits = {}
for k, v in pairs(t) do
budget.n = budget.n + 1
if type(k) == "string" and SCAN_SIGS[k] then
hits[k] = true
end
if type(v) == "string" and SCAN_SIGS[v] then
hits[v] = true
end
if type(v) == "table" then
local sub = walkSpyLog(v, seen, budget, depth + 1)
if sub then
for kk in pairs(sub) do
hits[kk] = true
end
end
end
if budget.n > 4000 then
break
end
end
local cnt = 0
for _ in pairs(hits) do
cnt = cnt + 1
end
if cnt >= 3 then
return hits
end
return nil
end
local function scanRoots(marker)
local seen = {}
local budget = { n = 0 }
if walkTable(env, marker, seen, budget, 1) then
return true
end
if _G ~= env and walkTable(_G, marker, seen, budget, 1) then
return true
end
if type(shared) == "table" and walkTable(shared, marker, seen, budget, 1) then
return true
end
local okR, renv = pcall(function()
return getrenv()
end)
if okR and type(renv) == "table" and walkTable(renv, marker, seen, budget, 1) then
return true
end
return false
end
-- [AS-L9] honeypot via engine thread: BindableEvent menjalankan handler di thread ENGINE
-- (bukan thread executor) -> checkcaller() == false -> spy dgn filter executor JUSTRU
-- mencatat probe ini. Marker juga dipasang sebagai hp.Name (spy GUI menampilkan nama remote).
local engineBE = nil
local engineProbes = 0
pcall(function()
engineBE = Instance.new("BindableEvent")
end)
if engineBE then
pcall(function()
engineBE.Event:Connect(function(mk)
if typeof(hp) == "Instance" then
pcall(function()
hp.Name = mk
hp:FireServer(mk, 1337, "rick_probe")
end)
end
end)
end)
end
-- [AS-L12] v162 [D6]: spy gaya getconnections/OnClientEvent TIDAK meng-hook apa pun (hanya mendengarkan).
-- Kita TIDAK PERNAH menghubungkan apa pun ke honeypot sendiri -> koneksi terpasang di hp.OnClientEvent /
-- OnClientInvoke = pihak asing -> CONFIRMED ("listener").
local hpFn = nil
pcall(function()
hpFn = Instance.new("RemoteFunction")
end)
local function runListenerAudit()
if type(getconnections) ~= "function" then
return nil
end
local okC, list = pcall(function()
return getconnections(hp.OnClientEvent)
end)
if okC and type(list) == "table" and #list > 0 then
return "listener"
end
if typeof(hpFn) == "Instance" then
local okI, list2 = pcall(function()
return getconnections(hpFn.OnClientInvoke)
end)
if okI and type(list2) == "table" and #list2 > 0 then
return "listener"
end
local okF, inv = pcall(function()
return hpFn.OnClientInvoke
end)
if okF and type(inv) == "function" then
return "listener_invoke"
end
end
return nil
end
local function scanRootsSet(markers)
if type(markers) ~= "table" or #markers == 0 then
return false
end
local seen = {}
local budget = { n = 0 }
local roots = { env, _G }
if type(shared) == "table" then
roots[#roots + 1] = shared
end
for _, mk in ipairs(markers) do
for _, root in ipairs(roots) do
if type(root) == "table" and walkTable(root, mk, seen, budget, 1) then
return true
end
end
end
local okR, renv = pcall(function()
return getrenv()
end)
if okR and type(renv) == "table" then
for _, mk in ipairs(markers) do
if walkTable(renv, mk, seen, budget, 1) then
return true
end
end
end
return false
end
-- [AS-L4 v162 D3/D7] getgc di game besar = ratusan ribu objek; objek SPY adalah yang TERBARU (ekor).
-- v161 memotong 20000 objek PERTAMA (data game tertua) -> tabel/closure spy tidak pernah terjangkau.
-- v162: pindai dari EKOR, cache closure yang sudah diperiksa, budget waktu ketat (anti-lag).
local gcReason = nil
local scannedFn = setmetatable({}, { __mode = "k" })
local HOOK_INFRA = { ["__namecall"] = true, ["hookmetamethod"] = true, ["getnamecallmethod"] = true }
-- v163 [G2]: urutan getgc tidak pasti antar executor -> kepala (objek baru di banyak executor),
-- ekor, dan jendela berputar untuk objek lama. Semua dgn budget waktu ketat.
local gcCursor = 0
local function gcWindows(objs, perWin)
local n = #objs
local wins = {}
if n <= perWin * 3 then
return { { 1, n } }
end
wins[#wins + 1] = { 1, perWin }
wins[#wins + 1] = { n - perWin + 1, n }
if gcCursor <= 1 or gcCursor > n then
gcCursor = n - perWin
end
local a = gcCursor - perWin + 1
if a < perWin + 1 then
a = perWin + 1
end
wins[#wins + 1] = { a, gcCursor }
gcCursor = a - 1
if gcCursor < perWin + 1 then
gcCursor = n - perWin
end
return wins
end
local function hasMarkerShallow(t, cap)
if type(t) ~= "table" then
return false
end
local n = 0
local function rec(tb, depth)
for k, v in pairs(tb) do
n = n + 1
if n > cap then
return false
end
if type(k) == "string" and markerSet[k] then
return true
end
if type(v) == "string" and markerSet[v] then
return true
end
if type(v) == "table" and depth < 5 and rec(v, depth + 1) then
return true
end
end
return false
end
return rec(t, 1)
end
local function fnFingerprint(f)
local okC, consts = pcall(getconstants, f)
if not okC or type(consts) ~= "table" then
return nil
end
local hasRE, hasRF, sig, hookInf = false, false, 0, false
for _, c in ipairs(consts) do
if type(c) == "string" then
if c == "RemoteEvent" then
hasRE = true
elseif c == "RemoteFunction" then
hasRF = true
elseif SCAN_SIGS[c] then
sig = sig + 1
elseif HOOK_INFRA[c] then
hookInf = true
end
end
end
if hasRE and hasRF and sig > 0 then
return "gc"
end
-- spy gaya BareBone: {FireServer, InvokeServer, getnamecallmethod} tanpa RemoteEvent/RemoteFunction
if sig > 0 and hookInf then
return "gc_dispatch"
end
return nil
end
local function scanGcTables()
if type(getgc) ~= "function" or #probeMarkers == 0 then
return false
end
local ok, objs = pcall(getgc, false)
if not ok or type(objs) ~= "table" then
return false
end
local wins = gcWindows(objs, 1500)
local t0 = os.clock()
for _, w in ipairs(wins) do
for i = w[1], w[2] do
if type(objs[i]) == "table" and hasMarkerShallow(objs[i], 150) then
return true
end
end
if os.clock() - t0 > 0.08 then
break
end
end
return false
end
-- [AS-L11] pindai GUI spy: log spy gaya BareBone hidup di PlayerGui/gethui.
-- Marker probe di teks GUI -> "ui"; FireServer + InvokeServer tampil bersamaan (code-gen spy) -> "uispy".
-- GUI milik sendiri (HR_*/Rick*) dikecualikan. Murni deteksi: caller yang confirm.
local function collectGuiTexts(gui, acc, budget)
local okD, list = pcall(function()
return gui:GetDescendants()
end)
if not okD or type(list) ~= "table" then
return
end
for i = 1, #list do
budget.n = budget.n + 1
if budget.n > 700 then
return
end
local d = list[i]
if typeof(d) == "Instance" then
local okT, tx = pcall(function()
return d.Text
end)
if okT and type(tx) == "string" and #tx > 0 and #tx < 4000 then
acc[#acc + 1] = tx
end
end
end
end
local function runUiScan()
local svc = nil
pcall(function()
svc = game:GetService("Players")
end)
local lp = nil
if svc then
pcall(function()
lp = svc.LocalPlayer
end)
end
local roots = {}
if lp then
pcall(function()
local pg = lp:FindFirstChildOfClass("PlayerGui")
if pg then
roots[#roots + 1] = { r = pg, mo = false }
end
end)
end
pcall(function()
if type(gethui) == "function" then
local h = gethui()
if h then
roots[#roots + 1] = { r = h, mo = false }
end
end
end)
-- v162: CoreGui juga dipindai, tapi HANYA utk marker probe (teks editor executor bisa memuat
-- "FireServer"+"InvokeServer" -> heuristik uispy tidak dipakai di sini)
pcall(function()
roots[#roots + 1] = { r = game:GetService("CoreGui"), mo = true }
end)
local t0 = os.clock()
for _, entry in ipairs(roots) do
if os.clock() - t0 > 0.2 then
break
end
local root = entry.r
if typeof(root) == "Instance" then
local okK, kids = pcall(function()
return root:GetChildren()
end)
if okK and type(kids) == "table" then
local budget = { n = 0 }
for _, g in ipairs(kids) do
local nm = ""
pcall(function()
nm = tostring(g.Name or "")
end)
local own = string.find(nm, "Rick", 1, true) ~= nil or string.find(nm, "HR_", 1, true) ~= nil
if not own and typeof(g) == "Instance" then
local texts = {}
collectGuiTexts(g, texts, budget)
local hasFS, hasIV = false, false
for _, tx in ipairs(texts) do
if string.find(tx, "FireServer", 1, true) then
hasFS = true
end
if string.find(tx, "InvokeServer", 1, true) then
hasIV = true
end
for _, mk in ipairs(probeMarkers) do
if string.find(tx, mk, 1, true) then
return "ui"
end
end
end
-- v163 [G7]: teks ":FireServer"/":InvokeServer" tunggal di GUI asing = tampilan spy remote
if (hasFS or hasIV) and not entry.mo then
return "uispy"
end
end
if budget.n > 700 then
break
end
end
end
end
end
return nil
end
local function runProbe()
if typeof(hp) ~= "Instance" then
return false
end
probeCount = probeCount + 1
local mk = newMarker(probeCount)
lastMarker = mk
rememberMarker(mk)
pcall(function()
hp.Name = mk
hp:FireServer(mk, 1337, "rick_probe")
end)
local found = false
pcall(function()
found = scanRoots(mk)
end)
return found
end
-- [AS-L4] gc scan: fingerprint konstanta closure spy + tabel marker, dibatasi budget (kecuali source RICK)
-- [AS-L4] gc scan v162: ekor getgc (objek terbaru) + cache closure + fingerprint A (RemoteEvent+
-- RemoteFunction+method) atau B (method remote + infra hook: getnamecallmethod/__namecall/hookmetamethod)
local function runGcScan()
if type(getgc) ~= "function" or type(getconstants) ~= "function" then
return false
end
local ok, objs = pcall(getgc, false)
if not ok or type(objs) ~= "table" then
return false
end
local wins = gcWindows(objs, 1200)
local t0 = os.clock()
local foundClosure = false
for _, w in ipairs(wins) do
for i = w[1], w[2] do
local o = objs[i]
local to = type(o)
if to == "function" then
if not scannedFn[o] then
scannedFn[o] = true
if not isOurs(o) then
local why = fnFingerprint(o)
if why then
foundClosure = true
gcReason = why
break
end
end
end
elseif to == "table" and #probeMarkers > 0 and hasMarkerShallow(o, 150) then
foundClosure = true
gcReason = "gctable_marker"
break
end
end
if foundClosure or os.clock() - t0 > 0.06 then
break
end
end
return foundClosure
end
-- [AS-L7] memory differential: memori yang RETAIN tumbuh konsisten per batch probe = ada yang
-- mencatat tiap panggilan; kena apa pun teknik/nama/lokasi log (GUI/konsol/tabel lokal),
-- termasuk hook newcclosure yang gak kelihatan getinfo/getconstants
local function memKb()
local ok, v = pcall(collectgarbage, "count")
if ok and type(v) == "number" then
return v
end
return nil
end
local function batchProbe(n)
for _ = 1, n do
pcall(function()
if typeof(hp) == "Instance" then
hp:FireServer("HP" .. string.format("%08x", math.random(1, 2147483647)), 1337, "rick_probe")
end
end)
end
end
local function runMemDelta()
local okc = pcall(collectgarbage, "collect")
if not okc then
return false
end
local base = memKb()
if not base then
return false
end
batchProbe(400)
pcall(collectgarbage, "collect")
local m1 = memKb()
batchProbe(400)
pcall(collectgarbage, "collect")
local m2 = memKb()
if not m1 or not m2 then
return false
end
local d1 = m1 - base
local d2 = m2 - m1
if d1 <= 0 or d2 <= 0 then
return false
end
-- >32KB per 400 panggilan DAN konsisten antar batch (log spy tumbuh ~equal per batch)
local ratio = d2 / d1
if d1 > 32 and d2 > 32 and ratio >= 0.35 and ratio <= 2.8 then
probeCount = probeCount + 800
return true
end
return false
end
-- [AS-L15 v163 G5] banner ScreenGui milik sendiri: bypass sistem notifikasi hub (bisa mati /
-- menu tertutup) dan tetap terlihat walau Kick diblokir anti-kick. Murni visual, pasif.
local bannerShown = false
local function showBanner(reason)
if bannerShown then
return
end
bannerShown = true
task.spawn(function()
pcall(function()
local Players2 = game:GetService("Players")
local lp2 = Players2.LocalPlayer
local pg2 = lp2:FindFirstChildOfClass("PlayerGui")
if not pg2 then
return
end
local sg = Instance.new("ScreenGui")
sg.Name = "HR_AntiSpyAlert"
sg.ResetOnSpawn = false
sg.DisplayOrder = 2147481000
local lbl = Instance.new("TextLabel")
lbl.Name = "Alert"
lbl.Size = UDim2.new(0.62, 0, 0, 46)
lbl.Position = UDim2.new(0.19, 0, 0.08, 0)
lbl.BackgroundColor3 = Color3.fromRGB(150, 20, 20)
lbl.BackgroundTransparency = 0.08
lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
lbl.Font = Enum.Font.GothamBold
lbl.TextScaled = true
lbl.Text = "RICK HUB: REMOTE SPY TERDETEKSI (" .. tostring(reason) .. ") - log spy diracuni"
lbl.Parent = sg
sg.Parent = pg2
task.wait(12)
pcall(function()
sg:Destroy()
end)
end)
end)
end
-- [AS-L5] respons terkonfirmasi: toast + decoy poison + auto kick (tanpa unhook, tanpa blok)
local function confirmSpy(reason)
if confirmedSpy then
return
end
confirmedSpy = true
confirmReason = reason
showBanner(reason)
reportOnce("confirm_" .. reason, "Anti Remote Spy", "Custom remote spy CONFIRMED (" .. reason .. "). Decoy stream active, spy log is being poisoned.", "Error")
-- [AS-L8] auto kick saat terkonfirmasi (default true, bisa dimatikan di Settings)
if opt("Anti Spy_Kick On Confirm", true) then
kickScheduled = true
task.delay(1.2, function()
pcall(function()
local pl = game:GetService("Players")
local lp = pl and pl.LocalPlayer
if lp then
lp:Kick("RICK HUB Anti Spy: remote spy terdeteksi (" .. reason .. "). Koneksi diputus.")
end
end)
end)
end
if opt("Anti Spy_Decoy Flood", true) then
decoyOn = true
task.spawn(function()
local i = 0
while not Rick._Unloaded do
task.wait(5)
i = i + 1
local fake = "DC" .. string.format("%08x", math.random(1, 2147483647)) .. "-" .. tostring(i)
pcall(function()
if typeof(hp) ~= "Instance" then
return
end
-- [AS-L9] decoy lewat engine thread: spy ber-filter executor ikut mencatat racun
if typeof(engineBE) == "Instance" then
pcall(function()
engineBE:Fire(fake)
end)
end
pcall(function()
hp.Name = fake
hp:FireServer(fake, math.random(1, 1000000), "decoy:" .. fake, { token = fake })
end)
end)
end
end)
end
end
-- status query: Rick.AntiSpyStatus() utk UI/user, tanpa menyimpan marker di env
function Rick.AntiSpyStatus()
return {
loaded = true,
bootNcLua = bootFlags.ncLua,
bootPrimHook = bootFlags.prim,
bootHttpLua = bootFlags.httpLua,
stealthNc = bootFlags.stealthNc,
stealthPrim = bootFlags.stealthPrim,
dispatch = bootFlags.dispatch,
confirmed = confirmedSpy,
decoy = decoyOn,
kick = kickScheduled,
chain = bootFlags.chain,
reason = confirmReason,
error = Rick._AntiSpyError,
namecall = ncDesc(),
diag = diag,
gcReason = gcReason,
probes = probeCount,
probesEngine = engineProbes
}
end
-- [AS-L9] siklus probe engine-thread + pindai tertunda (handler engine dijadwalkan scheduler)
local function engineProbeCycle()
if typeof(hp) ~= "Instance" or not engineBE then
return false
end
engineProbes = engineProbes + 1
diag.engine = true
local mk = newMarker(700000 + engineProbes)
rememberMarker(mk)
local okF = false
pcall(function()
engineBE:Fire(mk)
okF = true
end)
if not okF then
return false
end
task.delay(1.0, function()
if confirmedSpy then
return
end
local hit = false
pcall(function()
hit = scanRootsSet(probeMarkers)
end)
if hit then
confirmSpy("probe_engine")
return
end
if opt("Anti Spy_Ui Scan", true) then
local uiReason = nil
pcall(function()
uiReason = runUiScan()
end)
if uiReason then
diag.ui = true
confirmSpy(uiReason)
return
end
end
pcall(function()
hit = scanGcTables()
end)
if hit then
diag.gctable = true
confirmSpy("gctable")
end
end)
return false
end
-- [AS-L6b] koraborasi berlapis: probe -> gc -> dispatch -> (heavy) memdelta + engine probe
local function corroborate(heavy)
local hit = false
pcall(function()
hit = runProbe()
end)
if hit then
diag.probe = true
confirmSpy("probe")
return true
end
pcall(function()
hit = runGcScan()
end)
if hit then
diag.gc = true
confirmSpy("gc")
return true
end
-- [AS-L10] fingerprint dispatch pada hook aktif saat ini
pcall(function()
local okD, mtD = pcall(getrawmetatable, game)
local ncD = okD and mtD and mtD.__namecall or nil
if type(ncD) == "function" and not isOurs(ncD) and ncDispatchSig(ncD) then
diag.dispatch = true
hit = true
confirmSpy("nc_dispatch")
end
end)
if hit then
return true
end
if heavy then
pcall(function()
hit = runMemDelta()
end)
if hit then
diag.mem = true
confirmSpy("memdelta")
return true
end
if opt("Anti Spy_Engine Probe", true) then
pcall(function()
engineProbeCycle()
end)
end
end
return false
end
-- [AS-L14] v162 [D8] self-test manual: getgenv().Rick.AntiSpySelfTest() -> jalankan SEMUA lapisan
-- sekarang + cetak hasil per-lapisan ke konsol executor (diagnosa "ga work" di executor lain).
function Rick.AntiSpySelfTest()
diag.probe, diag.gc, diag.gctable, diag.dispatch, diag.mem, diag.engine, diag.listener, diag.ui = false, false, false, false, false, false, false, false
local hit = false
pcall(function()
hit = corroborate(true)
end)
if not hit then
pcall(function()
local r = runListenerAudit()
diag.listener = (r ~= nil)
if r then
confirmSpy(r)
hit = true
end
end)
end
if not hit then
pcall(function()
local r = runUiScan()
if r then
diag.ui = true
confirmSpy(r)
hit = true
end
end)
end
clog("self-test | probe=" .. yn(diag.probe) .. " gc=" .. yn(diag.gc) .. "(" .. tostring(gcReason) .. ") gctable=" .. yn(diag.gctable) .. " dispatch=" .. yn(diag.dispatch) .. " chain=" .. yn(diag.chain) .. " listener=" .. yn(diag.listener) .. " ui=" .. yn(diag.ui) .. " mem=" .. yn(diag.mem) .. " engine=" .. yn(diag.engine) .. " | __namecall=" .. ncDesc() .. " | CONFIRMED=" .. yn(confirmedSpy) .. (confirmedSpy and (" (" .. tostring(confirmReason) .. ")") or ""))
return Rick.AntiSpyStatus()
end
-- loop audit utama
local stealthNcChecked = nil
local chainChecked = {}
local function suspicious()
return bootFlags.ncLua or bootFlags.prim or bootFlags.stealthNc or bootFlags.stealthPrim or bootFlags.dispatch or bootFlags.chain or stealthNcChecked ~= nil
end
task.spawn(function()
local tick2 = 0
while not Rick._Unloaded do
task.wait(3)
tick2 = tick2 + 1
if not opt("Anti Spy_Enabled", true) then
-- diam saja saat dimatikan
else
for _, s in ipairs(httpSlots) do
local ok, cur = pcall(function()
return s.c[s.k]
end)
if ok and type(cur) == "function" and cur ~= s.orig then
if opt("Anti Spy_Restore Http Hook", true) then
local okW = pcall(function()
s.c[s.k] = s.orig
end)
if okW then
reportOnce("http", "Anti Http Spy", "Request function was hooked, original restored.")
else
reportOnce("httpw", "Anti Http Spy", "Request hook detected, restore blocked.")
end
else
reportOnce("httpd", "Anti Http Spy", "Request hook detected.")
end
end
end
-- [AS-L2] audit namecall: perubahan identitas + klasifikasi persisten
if opt("Anti Spy_Watch Namecall", true) and type(getrawmetatable) == "function" then
local ok2, mt2 = pcall(getrawmetatable, game)
local nc = ok2 and mt2 and mt2.__namecall or nil
if type(nc) == "function" then
if nc ~= lastNc then
lastNc = nc
if not isOurs(nc) then
reportOnce("nc", "Anti Remote Spy", "New __namecall hook detected (possible remote spy).")
end
end
if hookedLua(nc) then
reportOnce("nc_persist", "Anti Remote Spy", "__namecall is a Lua closure (hook active).")
if not confirmedSpy then
corroborate(false)
end
end
if upvHookSig(nc) and not hookedLua(nc) then
reportOnce("stealth_nc", "Anti Remote Spy", "__namecall is C-disguised but carries Lua upvalues (newcclosure hook suspected).")
if nc ~= stealthNcChecked and not confirmedSpy then
stealthNcChecked = nc
corroborate(true)
end
end
-- [AS-L10] fingerprint dispatch pada hook aktif (nama/teknik spy apa pun)
if not confirmedSpy and not isOurs(nc) and ncDispatchSig(nc) then
diag.dispatch = true
confirmSpy("nc_dispatch")
end
-- [AS-L13] hook milik sendiri yang membungkus closure dispatch asing (spy pra-boot terkubur)
if not confirmedSpy and isOurs(nc) and chainChecked[nc] == nil then
chainChecked[nc] = chainForeign(nc)
if chainChecked[nc] then
diag.chain = true
confirmSpy("chain")
end
end
end
end
-- [AS-L12] audit listener honeypot tiap tick (murah: 2x getconnections)
if not confirmedSpy then
local lr = nil
pcall(function()
lr = runListenerAudit()
end)
if lr then
diag.listener = true
confirmSpy(lr)
end
end
-- [AS-L2b] audit primitif: hookfunction setelah boot mengubah identitas
if opt("Anti Spy_Watch Primitives", true) then
local fs = freshFn(function()
local r = Instance.new("RemoteEvent")
local m = r.FireServer
r:Destroy()
return m
end)
if type(fs) == "function" and type(prim.FireServer) == "function" and fs ~= prim.FireServer then
reportOnce("fs_chg", "Anti Remote Spy", "FireServer primitive changed identity (hookfunction suspected).")
end
local iv = freshFn(function()
local r = Instance.new("RemoteFunction")
local m = r.InvokeServer
r:Destroy()
return m
end)
if type(iv) == "function" and type(prim.InvokeServer) == "function" and iv ~= prim.InvokeServer then
reportOnce("iv_chg", "Anti Remote Spy", "InvokeServer primitive changed identity (hookfunction suspected).")
end
if not confirmedSpy and type(fs) == "function" and fs ~= prim.FireServer and not isOurs(fs) and hookedLua(fs) and ncDispatchSig(fs) then
confirmSpy("prim_dispatch")
end
if upvHookSig(fs) and not hookedLua(fs) and not confirmedSpy then
reportOnce("stealth_fs", "Anti Remote Spy", "FireServer is C-disguised but carries Lua upvalues (newcclosure hook suspected).")
corroborate(false)
end
if upvHookSig(iv) and not hookedLua(iv) and not confirmedSpy then
reportOnce("stealth_iv", "Anti Remote Spy", "InvokeServer is C-disguised but carries Lua upvalues (newcclosure hook suspected).")
corroborate(false)
end
pcall(function()
if type(Instance.new) == "function" and type(prim.new) == "function" and Instance.new ~= prim.new then
reportOnce("new_chg", "Anti Remote Spy", "Instance.new was re-wrapped.")
end
end)
pcall(function()
if type(env.getrawmetatable) == "function" and type(prim.rawmt) == "function" and env.getrawmetatable ~= prim.rawmt then
reportOnce("rawmt_chg", "Anti Remote Spy", "getrawmetatable was re-wrapped (hook hiding suspected).")
end
end)
end
-- [AS-L11] pindai GUI spy tiap tick ke-3 (marker probe / teks FireServer+InvokeServer)
if opt("Anti Spy_Ui Scan", true) and not confirmedSpy and tick2 % 3 == 0 then
local uiReason = nil
pcall(function()
uiReason = runUiScan()
end)
if uiReason then
diag.ui = true
confirmSpy(uiReason)
end
end
-- [AS-L3] honeypot marker probe tiap tick genap
if opt("Anti Spy_Deep Scan", true) and tick2 % 2 == 0 then
local hit = false
pcall(function()
hit = runProbe()
end)
if hit then
diag.probe = true
confirmSpy("probe")
end
end
-- [AS-L3b] pindai log spy generik tiap tick ganjil
if opt("Anti Spy_Deep Scan", true) and tick2 % 2 == 1 then
local seen = {}
local budget = { n = 0 }
local hits = nil
pcall(function()
hits = walkSpyLog(env, seen, budget, 1)
end)
if not hits and _G ~= env then
pcall(function()
hits = walkSpyLog(_G, seen, budget, 1)
end)
end
if not hits and type(shared) == "table" then
pcall(function()
hits = walkSpyLog(shared, seen, budget, 1)
end)
end
if hits then
diag.logtable = true
confirmSpy("logtable")
end
end
-- [AS-L4] gc scan tiap tick ke-4
if opt("Anti Spy_Deep Scan", true) and tick2 % 4 == 2 then
local hit = false
pcall(function()
hit = runGcScan()
end)
if hit then
diag.gc = true
confirmSpy("gc")
end
end
-- [AS-L9] honeypot engine-thread tiap tick ke-6 (tembus filter checkcaller spy)
if opt("Anti Spy_Deep Scan", true) and opt("Anti Spy_Engine Probe", true) and not confirmedSpy and tick2 % 6 == 3 then
pcall(function()
engineProbeCycle()
end)
end
-- [AS-L7] memory differential tiap tick ke-12 (berat: 800 probe + full GC x3)
-- v162 [D7]: memdelta (800 probe + 3x GC penuh) HANYA bila ada indikasi spy + tiap 72 detik (anti-lag)
if opt("Anti Spy_Deep Scan", true) and tick2 % 24 == 0 and not confirmedSpy and suspicious() then
local hit = false
pcall(function()
hit = runMemDelta()
end)
if hit then
confirmSpy("memdelta")
end
end
end
end
end)
-- [AS-L1b] koraborasi boot: hook pra-boot -> probe + gc + dispatch + memdelta + engine probe langsung
if bootFlags.ncLua or bootFlags.prim or bootFlags.stealthNc or bootFlags.stealthPrim or bootFlags.dispatch or bootFlags.chain then
task.spawn(function()
task.wait(0.5)
if not corroborate(true) then
reportOnce("boot_soft", "Anti Remote Spy", "Pre-boot hook suspected, no spy log found yet. Monitoring...")
end
end)
end
end
-- v162 [D2]: init error tidak lagi senyap (runInit = pcall). Bisa dijalankan ulang: Rick._AntiSpyBoot()
local function safeBoot()
local ok, err = pcall(boot)
if not ok then
Rick._AntiSpyLoaded = nil
Rick._AntiSpyError = tostring(err)
pcall(function()
warn("[RICK AntiSpy] init error: " .. tostring(err))
end)
end
return ok
end
Rick._AntiSpyBoot = safeBoot
return safeBoot