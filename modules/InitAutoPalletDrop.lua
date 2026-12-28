local E = ...
local Rick = E.Rick
local LocalPlayer = E.LocalPlayer
local ReplicatedStorage = E.ReplicatedStorage
local isKiller = E.isKiller

return function()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local HttpService = game:GetService("HttpService")
    local CollectionService = game:GetService("CollectionService")

    local KEY_ON = "Auto Drop Pallet_Auto Drop"
    local KEY_DIST = "Auto Drop Pallet_Killer Distance"
    local KEY_TRIGGER = "Auto Drop Pallet_Trigger"
    local KEY_FACING = "Auto Drop Pallet_Check Facing"
    local KEY_MODE = "Auto Drop Pallet_Drop Mode"
    local COOLDOWN, MAX_OWN, FACING_DOT, SIDE_MIN, SIDE_MAX_LATERAL = 5, 4.5, 0.25, 0.5, 3.25

    -- modul asli game: drop dijalankan persis seperti menekan tombol (animasi + remote yang benar)
    local mods
    local function gameModules()
        if mods ~= nil then return mods end
        mods = false
        pcall(function()
            local folder = ReplicatedStorage:WaitForChild("Modules", 5):WaitForChild("Survivors", 5)
            mods = {
                locks = require(folder:WaitForChild("ActionLocks", 5)),
                actions = require(folder:WaitForChild("SurvivorActions", 5)),
                proximity = require(folder:WaitForChild("SurvivorProximity", 5)),
            }
        end)
        return mods
    end

    local function palletOf(point)
        local owner = point.Parent
        if owner and owner.Name == "Intact" and owner.Parent and owner.Parent:IsA("Model") then
            return owner.Parent
        end
        return owner
    end

    local function busy(char, check)
        local root = char:FindFirstChild("HumanoidRootPart")
        if root and CollectionService:HasTag(root, "doing action") then return true end
        for _, n in ipairs({ "Trapped", "IsCarried", "IsHooked", "Interacting", "IsBeingHealed", "Healing" }) do
            if char:GetAttribute(n) then return true end
        end
        if check then
            for _, n in ipairs({ "isVaulting", "isSliding", "isDroppingPallet", "isRepairing", "isHealing", "isUnhooking", "isExiting" }) do
                if check:GetAttribute(n) then return true end
            end
        end
        return false
    end

    local function attacking(hum)
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then return false end
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            local n = string.lower((track.Animation and track.Animation.Name or "") .. " " .. track.Name)
            if track.TimePosition <= 0.6 and (n:find("attack") or n:find("lunge") or n:find("swing")) then
                return true
            end
        end
        return false
    end

    local function killerOk(char, center, trigger, facing)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 or char:GetAttribute("IsStunned") or char:GetAttribute("IsCarrying") then
            return false
        end
        if facing then
            local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
            local to = Vector3.new(center.X - head.Position.X, 0, center.Z - head.Position.Z)
            local look = Vector3.new(head.CFrame.LookVector.X, 0, head.CFrame.LookVector.Z)
            if to.Magnitude > 0.01 and look.Magnitude > 0.01 and look.Unit:Dot(to.Unit) <= FACING_DOT then
                return false
            end
        end
        return trigger ~= "On Attack" or attacking(hum)
    end

    -- titik drop terdekat (cadangan kalau helper game tidak bisa dipakai)
    local function nearestPoint(pos)
        local best, bd
        for _, p in ipairs(CollectionService:GetTagged("PalletPoint")) do
            if p:IsA("BasePart") and p.Parent and p.Parent.Name == "Intact" and p:IsDescendantOf(workspace) then
                local d = (p.Position - pos).Magnitude
                if not bd or d < bd then best, bd = p, d end
            end
        end
        return best
    end

    local context, lastTick, lastFire = nil, 0, -100

    local function tick()
        if Rick.Settings[KEY_ON] ~= true or isKiller(LocalPlayer) then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local check = char and char:FindFirstChild("CheckInterractable")
        if not (root and hum) or hum.Health <= 50 then return end
        local now = os.clock()
        if now - lastFire < COOLDOWN or busy(char, check) then return end

        local game_ = gameModules()
        if game_ then
            local ok, blocked = pcall(game_.locks.isBlocked, char, "palletdrop")
            if ok and blocked then return end
        end

        local point
        if game_ and check then
            if not context or context.character ~= char or context.script ~= check then
                local gui = LocalPlayer:FindFirstChild("PlayerGui")
                local prompts = gui and gui:FindFirstChild("pcprompts")
                local frame = prompts and prompts:FindFirstChild("Frame")
                context = {
                    character = char, humanoidRootPart = root, humanoid = hum, script = check, player = LocalPlayer,
                    checkPartDoingAction = true,
                    prompts = { palletDrop = frame and frame:FindFirstChild("PalletDropPromptGui") },
                }
                pcall(function() context.proximity = game_.proximity.new(context) end)
            end
            if context.proximity then
                local ok, p = pcall(function() return context.proximity:findBestPalletDropPoint() end)
                if ok then point = p end
            end
        end
        point = point or nearestPoint(root.Position)
        if not point or not point.Parent or (root.Position - point.Position).Magnitude > MAX_OWN then return end

        local pallet, other, span = palletOf(point), nil, 0
        for _, p in ipairs(CollectionService:GetTagged("PalletPoint")) do
            if p:IsA("BasePart") and p.Parent and palletOf(p) == pallet and p:IsDescendantOf(workspace) then
                local d = (p.Position - point.Position).Magnitude
                if d > span then other, span = p, d end
            end
        end
        local center = other and (point.Position + other.Position) * 0.5 or point.Position

        local trigger = tostring(Rick.Settings[KEY_TRIGGER] or "Proximity")
        local facing = Rick.Settings[KEY_FACING] == true
        local range = (tonumber(Rick.Settings[KEY_DIST]) or 7) + (trigger == "On Attack" and 2 or 0)
        local killer, best = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and isKiller(plr) then
                local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = math.min((r.Position - point.Position).Magnitude, (r.Position - center).Magnitude)
                    if d <= range and d < best and killerOk(plr.Character, center, trigger, facing) then
                        killer, best = r, d
                    end
                end
            end
        end
        if not killer then return end

        -- "Opposite Side": hanya jatuhkan kalau kamu dan killer berada di sisi berlawanan pallet
        if tostring(Rick.Settings[KEY_MODE] or "Opposite Side") == "Opposite Side" then
            if not other then return end
            local axis = Vector3.new(other.Position.X - point.Position.X, 0, other.Position.Z - point.Position.Z)
            if axis.Magnitude <= 0.1 then return end
            axis = axis.Unit
            local mine, theirs = root.Position - center, killer.Position - center
            local a, b = mine:Dot(axis), theirs:Dot(axis)
            if math.abs(a) <= SIDE_MIN or math.abs(b) <= SIDE_MIN or a * b >= 0 then return end
            local lateral = theirs - axis * b
            if Vector3.new(lateral.X, 0, lateral.Z).Magnitude > SIDE_MAX_LATERAL then return end
        end

        lastFire = now
        local done = false
        if game_ and context and context.proximity then
            done = pcall(game_.actions.startPalletDrop, context, point)
        end
        if not done then
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local folder = remotes and remotes:FindFirstChild("Pallet")
            local remote = folder and folder:FindFirstChild("PalletDropEvent")
            if remote then
                remote:FireServer(point, nil, nil, string.lower(HttpService:GenerateGUID(false)), char)
            end
        end
    end

    table.insert(Rick.Connections, RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - lastTick < 0.06 then return end
        lastTick = now
        pcall(tick)
    end))
end