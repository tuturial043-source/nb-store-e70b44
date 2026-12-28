local E = ...
local Rick = E.Rick
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller
local toastMsg = E.toastMsg

return function()
    local CollectionService = game:GetService("CollectionService")
    local HttpService = game:GetService("HttpService")
    local Workspace = game:GetService("Workspace")
    local G = (getgenv and getgenv()) or _G

    local CONFIG = {
        DISARM_REMOTE_PATH = { "Remotes", "Killers", "Butcher", "DisarmTrap" },
        TRAP_TAG = "BearTrap",
        ATTR_ARMED = "Armed",
        ATTR_TRIGGERED = "Triggered",
        SAVE_FILE = "RICK_AutoDisarm.json",
        SCAN_GAP_S = 0.12,
        DIAG_GAP_S = 3,
        TRY_GAP_S = 2.5,
        MAX_TRIES = 3,
        BLACKLIST_S = 20,
        VERIFY_WAIT_S = 1.2,
        RANGE_SLACK = 3,
        HINT_GAP_S = 20,
        LEARN_WAIT_S = 40,
        LEARN_IDLE_S = 1.5,
        LEARN_MAX_S = 12,
        TRAP_NEAR_STUDS = 12,
        NEAREST_TRAP_STUDS = 40,
        MAX_STEPS = 12,
        MAX_ARGS = 8,
    }

    local KEY_ON = "Auto Disarm Trap_Auto Disarm Trap"
    local KEY_RANGE = "Auto Disarm Trap_Disarm Range"
    local DISARM_HOLD = 8 -- detik, tetap; tidak ada slider dan tidak diganti hasil ukur

    local BUSY_CHAR_ATTRS = {
        "Knocked", "IsHooked", "IsCarried", "IsDead", "Trapped", "downed", "hooked",
        "IsStunned", "Immobile", "isvaulting", "issliding", "Repairing", "Healing",
    }
    local BUSY_CI_ATTRS = {
        "isVaulting", "isSliding", "isRepairing", "isHealing", "isUnhooking",
        "isCarried", "isDisarming", "isExiting",
    }

    local function log(msg)
        
    end

    local function notify(title, msg, kind, tag)
        pcall(toastMsg, title, msg, kind, nil, tag)
    end

    local function setting(key, default)
        local v = Rick.Settings and Rick.Settings[key]
        if v == nil then
            return default
        end
        return v
    end

    local function pivotOf(inst)
        local ok, cf = pcall(function()
            if inst:IsA("Model") then
                return inst:GetPivot()
            end
            if inst:IsA("BasePart") then
                return inst.CFrame
            end
            return nil
        end)
        if ok and typeof(cf) == "CFrame" then
            local p = cf.Position
            if p.X == p.X and p.Y == p.Y and p.Z == p.Z then
                return cf
            end
        end
        return nil
    end

    local disarmRemote = nil
    local function getRemote()
        if disarmRemote and disarmRemote.Parent then
            return disarmRemote
        end
        disarmRemote = nil
        local node = ReplicatedStorage
        for _, name in ipairs(CONFIG.DISARM_REMOTE_PATH) do
            node = node and node:FindFirstChild(name)
        end
        if node and node:IsA("RemoteEvent") then
            disarmRemote = node
        end
        return disarmRemote
    end

    local named = setmetatable({}, { __mode = "k" })
    local function considerNamed(inst)
        if (inst:IsA("Model") or inst:IsA("BasePart"))
            and string.find(string.lower(inst.Name), "beartrap", 1, true) then
            named[inst] = true
        end
    end
    task.spawn(function()
        local count = 0
        for _, d in ipairs(Workspace:GetDescendants()) do
            considerNamed(d)
            count += 1
            if count % 1500 == 0 then
                task.wait()
            end
        end
    end)
    table.insert(Rick.Connections, Workspace.DescendantAdded:Connect(considerNamed))

    local function collectTraps()
        local list, seen = {}, {}
        local ok, tagged = pcall(CollectionService.GetTagged, CollectionService, CONFIG.TRAP_TAG)
        if ok then
            for _, t in ipairs(tagged) do
                if not seen[t] then
                    seen[t] = true
                    list[#list + 1] = t
                end
            end
        end
        for t in pairs(named) do
            if t.Parent and not seen[t] then
                seen[t] = true
                list[#list + 1] = t
            end
        end
        return list
    end

    local function isCandidate(n)
        if not (n:IsA("Model") or n:IsA("BasePart")) then
            return false
        end
        return CollectionService:HasTag(n, CONFIG.TRAP_TAG) or n:GetAttribute(CONFIG.ATTR_ARMED) ~= nil
    end


    local function rootOf(inst)
        local strong, weak = nil, nil
        local n = inst
        while n and n ~= Workspace and n ~= game do
            if n:IsA("Model") or n:IsA("BasePart") then
                if isCandidate(n) then
                    strong = n
                end
                local name = string.lower(n.Name)
                if string.find(name, "beartrap", 1, true) and string.sub(name, -5) ~= "traps" then
                    weak = n
                end
            end
            n = n.Parent
        end
        return strong or weak
    end

    local KEY_OVERLAY = "Auto Disarm Trap_Timer Overlay"
    local overlay, overlayFill, overlayText
    local overlayStart, overlayDur = nil, 0

    if G.RICK_DISARM_GUI then
        pcall(G.RICK_DISARM_GUI.Destroy, G.RICK_DISARM_GUI)
    end

    local function hideOverlay()
        overlayStart = nil
        if overlay then
            overlay.Enabled = false
        end
    end

    local function buildOverlay()
        overlay = Instance.new("ScreenGui")
        overlay.Name = "RickDisarmTimer"
        overlay.ResetOnSpawn = false
        overlay.DisplayOrder = 50
        local box = Instance.new("Frame", overlay)
        box.AnchorPoint = Vector2.new(0.5, 0.5)
        box.Position = UDim2.fromScale(0.5, 0.68)
        box.Size = UDim2.fromOffset(220, 40)
        box.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
        box.BackgroundTransparency = 0.2
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
        overlayText = Instance.new("TextLabel", box)
        overlayText.BackgroundTransparency = 1
        overlayText.Size = UDim2.new(1, 0, 0, 24)
        overlayText.Font = Enum.Font.GothamBold
        overlayText.TextSize = 14
        overlayText.TextColor3 = Color3.new(1, 1, 1)
        local track = Instance.new("Frame", box)
        track.Position = UDim2.new(0, 10, 1, -12)
        track.Size = UDim2.new(1, -20, 0, 6)
        track.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
        track.BorderSizePixel = 0
        overlayFill = Instance.new("Frame", track)
        overlayFill.Size = UDim2.fromScale(0, 1)
        overlayFill.BackgroundColor3 = Color3.fromRGB(124, 124, 124)
        overlayFill.BorderSizePixel = 0
        local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
        if not pcall(function()
            overlay.Parent = parent
        end) then
            overlay.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end
        G.RICK_DISARM_GUI = overlay
    end

    local function showOverlay(duration)
        if setting(KEY_OVERLAY, true) ~= true then
            return
        end
        if not overlay or not overlay.Parent then
            buildOverlay()
        end
        overlayStart, overlayDur = os.clock(), math.max(duration, 0.1)
        overlay.Enabled = true
    end

    table.insert(Rick.Connections, game:GetService("RunService").Heartbeat:Connect(function()
        if not overlayStart then
            return
        end
        local elapsed = os.clock() - overlayStart
        if elapsed > overlayDur + 0.4 or Rick._Unloaded then
            hideOverlay()
            return
        end
        overlayText.Text = string.format("DISARM  %.1fs left", math.max(0, overlayDur - elapsed))
        overlayFill.Size = UDim2.fromScale(math.clamp(elapsed / overlayDur, 0, 1), 1)
    end))

    local TIMING_FILE = "RICK_AutoDisarm_timing.json"
    local measured = nil
    local pending = nil

    local function loadTiming()
        pcall(function()
            if isfile(TIMING_FILE) then
                local m = HttpService:JSONDecode(readfile(TIMING_FILE))
                if type(m) == "table" and type(m.hold) == "number" and m.hold > 0.3 and m.hold < 20
                    and type(m.path) == "table" then
                    measured = m
                end
            end
        end)
    end

    local function observe(args, now)
        if args[1] == "begin" and typeof(args[2]) == "Instance" then
            local arg = args[2]
            local root = rootOf(arg) or arg
            local path, node = {}, arg
            while node and node ~= root do
                table.insert(path, 1, node.Name)
                node = node.Parent
            end
            pending = { t = now, path = path }
            local info = string.format("manual begin: %s %s root=%s tagged=%s",
                arg.ClassName, arg:GetFullName(), root:GetFullName(),
                tostring(CollectionService:HasTag(root, CONFIG.TRAP_TAG)))
            for k, v in pairs(root:GetAttributes()) do
                info = info .. " " .. k .. "=" .. tostring(v)
            end
            task.defer(log, info)
            if measured then
                task.defer(showOverlay, DISARM_HOLD)
            end
        elseif args[1] == "commit" and pending then
            local hold = now - pending.t
            if hold > 0.3 and hold < 20 then
                measured = { hold = hold, path = pending.path }
                task.defer(function()
                    pcall(function()
                        writefile(TIMING_FILE, HttpService:JSONEncode(measured))
                    end)
                    local msg = string.format("Measured disarm time: %.2f s", hold)
                    log(msg)
                    notify("Auto Disarm", msg, "success", "autodisarm")
                end)
            end
            pending = nil
            task.defer(hideOverlay)
        end
    end


    local function isBusy(char, ignoreDisarming)
        for _, a in ipairs(BUSY_CHAR_ATTRS) do
            if char:GetAttribute(a) == true then
                return true
            end
        end
        local ci = char:FindFirstChild("CheckInterractable")
        if ci then
            for _, a in ipairs(BUSY_CI_ATTRS) do
                if not (ignoreDisarming and a == "isDisarming") and ci:GetAttribute(a) == true then
                    return true
                end
            end
        end
        if LocalPlayer:GetAttribute("Knocked") == true or LocalPlayer:GetAttribute("IsHooked") == true then
            return true
        end
        if Rick._IsInteractingPrompt then
            return true
        end
        return false
    end

    local function recordCall(self, ...)
        local remote = getRemote()
        if remote and self == remote then
            observe(table.pack(...), os.clock())
        end
    end

    local function ensureHook()
        if G.RICK_AUTODISARM_HOOKED then
            return true
        end
        if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
            return false
        end
        local nc = (type(newcclosure) == "function" and newcclosure) or function(f)
            return f
        end
        local old
        local ok = pcall(function()
            old = hookmetamethod(game, "__namecall", nc(function(self, ...)
                local method = getnamecallmethod()
                if method == "FireServer" then
                    local cb = G.RICK_AUTODISARM_CB
                    if cb and cb.active() and not (type(checkcaller) == "function" and checkcaller()) then
                        pcall(cb.record, self, ...)
                        if type(setnamecallmethod) == "function" then
                            setnamecallmethod("FireServer")
                        end
                    end
                end
                return old(self, ...)
            end))
        end)
        if ok and old then
            G.RICK_AUTODISARM_HOOKED = true
            return true
        end
        return false
    end

    G.RICK_AUTODISARM_CB = {
        active = function()
            return not Rick._Unloaded
        end,
        record = recordCall,
    }
    if not ensureHook() then
        log("no hookmetamethod: the disarm time cannot be measured, the hold stays fixed at 8 seconds")
    end

    local guiDumped = false
    local function trapGui()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        return pg and pg:FindFirstChild("TrapDisarm")
    end
    local function dumpGui(g)
        if guiDumped then
            return
        end
        guiDumped = true
        local n = 0
        log("PlayerGui.TrapDisarm found, contents (max 40):")
        for _, d in ipairs(g:GetDescendants()) do
            n += 1
            if n > 40 then
                break
            end
            local extra = ""
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                extra = " text=" .. tostring(d.Text)
            end
            log("  " .. d.ClassName .. " " .. d:GetFullName():gsub("^.-TrapDisarm", "TrapDisarm") .. extra)
        end
    end

    local function runKnownDisarm(trap, range)
        local remote = getRemote()
        if not remote then
            return false, "DisarmTrap remote not found"
        end
        local cf = pivotOf(trap)
        if not cf then
            return false, "trap has no position"
        end
        local target = trap
        if measured then
            for _, name in ipairs(measured.path) do
                target = target and target:FindFirstChild(name)
            end
            target = target or trap
        end
        local okB, errB = pcall(remote.FireServer, remote, "begin", target)
        if not okB then
            return false, tostring(errB)
        end
        local t0 = os.clock()
        local gui = nil
        while os.clock() - t0 < 1.5 do
            gui = trapGui()
            if gui then
                break
            end
            task.wait(0.05)
        end
        if gui then
            pcall(dumpGui, gui)
        else
            log("TrapDisarm GUI did not appear after begin (server may have rejected it: too far or not a valid trap)")
        end
        local hold = DISARM_HOLD
        local t1 = os.clock()
        showOverlay(hold)
        while os.clock() - t1 < hold do
            if Rick._Unloaded then
                return false, "unloaded"
            end
            if not trap.Parent then
                return true
            end
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if not hrp then
                return false, "aborted (character missing)"
            end
            if char:GetAttribute("Knocked") == true or char:GetAttribute("IsHooked") == true
                or char:GetAttribute("IsCarried") == true then
                return false, "aborted (player down)"
            end
            if (hrp.Position - cf.Position).Magnitude > range + CONFIG.RANGE_SLACK + 6 then
                return false, "aborted (moved out of range)"
            end
            task.wait(0.05)
        end
        local okC, errC = pcall(remote.FireServer, remote, "commit")
        if not okC then
            return false, tostring(errC)
        end
        return true
    end


    local state = setmetatable({}, { __mode = "k" })
    local inFlight = false

    local lastDiag = 0
    local function diag(force)
        local now = os.clock()
        if not force and now - lastDiag < CONFIG.DIAG_GAP_S then
            return
        end
        lastDiag = now
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local total, armedN, nearest = 0, 0, math.huge
        for _, trap in ipairs(collectTraps()) do
            total += 1
            if trap:GetAttribute(CONFIG.ATTR_ARMED) ~= false then
                armedN += 1
            end
            local cf = pivotOf(trap)
            if cf and hrp then
                nearest = math.min(nearest, (cf.Position - hrp.Position).Magnitude)
            end
        end
        log(string.format("diag on=%s inMatch=%s killer=%s busy=%s traps=%d notDisarmed=%d nearest=%.1f range=%s",
            tostring(setting(KEY_ON, false)), tostring(Rick.InActiveMatch),
            tostring(type(isKiller) == "function" and isKiller(LocalPlayer)),
            tostring(char and isBusy(char, false)), total, armedN,
            nearest == math.huge and -1 or nearest, tostring(math.min(tonumber(setting(KEY_RANGE, 5)) or 5, 5))))
    end
    G.RICK_DISARM_DIAG = function() diag(true) end

    local function autoStep()
        if setting(KEY_ON, false) ~= true then
            return
        end
        if Rick.InActiveMatch ~= true then
            diag(false)
            return
        end
        if inFlight then
            return
        end
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum and hum.Health > 0) then
            return
        end
        if type(isKiller) == "function" and isKiller(LocalPlayer) then
            return
        end
        if isBusy(char, false) then
            return
        end
        local range = math.clamp(tonumber(setting(KEY_RANGE, 5)) or 5, 1, 5)
        local now = os.clock()
        local best, bestD = nil, math.huge
        if pending and now - pending.t < 12 then
            return
        end
        for _, raw in ipairs(collectTraps()) do
            local trap = rootOf(raw) or raw
            if trap.Parent
                and trap:GetAttribute(CONFIG.ATTR_ARMED) ~= false
                and trap:GetAttribute(CONFIG.ATTR_TRIGGERED) ~= true then
                local st = state[trap]
                local blocked = st and st.blocked and st.blocked > now
                local recent = st and st.last and (now - st.last) < CONFIG.TRY_GAP_S
                if not blocked and not recent then
                    local cf = pivotOf(trap)
                    if cf then
                        local d = (cf.Position - hrp.Position).Magnitude
                        if d == d and d <= range and d < bestD then
                            best, bestD = trap, d
                        end
                    end
                end
            end
        end
        if not best then
            diag(false)
            return
        end
        inFlight = true
        task.spawn(function()
            pcall(function()
                local st = state[best]
                if not st then
                    st = { tries = 0 }
                    state[best] = st
                end
                st.tries += 1
                st.last = os.clock()
                local ok, why = runKnownDisarm(best, range)
                hideOverlay()
                if ok then
                    task.wait(CONFIG.VERIFY_WAIT_S)
                    local armed = best.Parent and best:GetAttribute(CONFIG.ATTR_ARMED)
                    if (not best.Parent) or armed == false then
                        st.tries = 0
                        notify("Auto Disarm", "Trap disarmed.", "success", "autodisarm")
                    elseif armed == nil and st.tries < CONFIG.MAX_TRIES then
                        log("commit sent, but this trap has no Armed attribute: result cannot be verified")
                    elseif st.tries >= CONFIG.MAX_TRIES then
                        st.blocked = os.clock() + CONFIG.BLACKLIST_S
                        st.tries = 0
                        notify("Auto Disarm", "Trap still armed after " .. CONFIG.MAX_TRIES .. " tries. The game may need extra steps.", "warning", "autodisarm")
                    end
                else
                    log("disarm attempt failed: " .. tostring(why))
                    if st.tries >= CONFIG.MAX_TRIES then
                        st.blocked = os.clock() + CONFIG.BLACKLIST_S
                        st.tries = 0
                    end
                end
            end)
            inFlight = false
        end)
    end

    loadTiming()
    G.RICK_DISARM_CLEAR = function()
        measured = nil
    end

    task.spawn(function()
        while not Rick._Unloaded do
            task.wait(CONFIG.SCAN_GAP_S)
            pcall(autoStep)
        end
    end)
end