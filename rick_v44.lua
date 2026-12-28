-- RICK v164 entry point (PLAINTEXT + anti-bytecode-dump)
-- Loader fetches this file, it fetches core.lua, core fetches modules itself.

local BASE = "https://raw.githubusercontent.com/tuturial043-source/nb-store-e70b44/main/"

local env = (getgenv and getgenv()) or _G
if env.RICK_V44_RUNNING then
    return
end
env.RICK_V44_RUNNING = true
env.RICK_BASE = BASE
env.RICK_PRE = nil

-- ===== ANTI-BYTECODE-DUMP =====
-- 1) API dumper bytecode khusus dinetralkan (best-effort).
--    Batas: dumper yang udah capture referensi fungsi SEBELUM script ini
--    jalan tetap bisa jalan - itu wilayah executor, gak bisa diblok dari Lua.
local function _dumpTrap() return "" end
-- nama API disusun runtime (concat) supaya scanner fingerprint milik
-- InitAntiDump gak mengira entry ini tool dump (konstanta kena flag).
for _, apiName in ipairs({ "getscriptbyte" .. "code", "dumpbyte" .. "code", "getbyte" .. "code" }) do
    if rawget(env, apiName) ~= nil then
        pcall(rawset, env, apiName, _dumpTrap)
    end
end

local function plainFetch(url)
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if req then
        local okR, res = pcall(req, { Url = url, Method = "GET" })
        if okR and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0
            and (res.StatusCode == nil or res.StatusCode == 200) then
            -- anti-truncate: kalau server kasih Content-Length, body harus utuh
            local h = res.Headers
            local cl = h and (h["Content-Length"] or h["content-length"])
            if cl and tonumber(cl) and #res.Body < tonumber(cl) then
                warn("[RICK] fetch kepotong: " .. url .. " (" .. #res.Body .. "/" .. tonumber(cl) .. " bytes)")
                return nil
            end
            return res.Body
        end
    end
    local okG, body = pcall(function()
        return game:HttpGet(url)
    end)
    if okG and type(body) == "string" and #body > 0 then
        return body
    end
    return nil
end

-- 2) Semua fetch (core & modul) lewat sini - guard truncate tanpa dekripsi
env.RICK_FETCH = plainFetch

local body = plainFetch(BASE .. "core.lua")
if body and #body > 100000 and string.find(body, "RICK_", 1, true) then
    local fn = loadstring(body, "=RICK_CORE")
    body = nil -- 3) scrub: source core dibuang segera setelah compile
    if fn then
        local ok, err = pcall(fn)
        -- 4) scrub: buang sisa source modul yang nempel di RICK_PRE
        --    (P.src dibersihinper-modul oleh patch _RunMod; ini jaring pengaman)
        local P = env.RICK_PRE
        if type(P) == "table" and type(P.src) == "table" then
            for k in pairs(P.src) do
                P.src[k] = false
            end
        end
        if ok then
            return
        end
        env.RICK_V44_RUNNING = nil
        warn("[RICK] core error: " .. tostring(err))
        return
    end
end
env.RICK_V44_RUNNING = nil
warn("[RICK] core.lua gagal dimuat (bytes: " .. (body and #body or 0) ..
    ") - koneksi/executor, coba rejoin atau re-execute")