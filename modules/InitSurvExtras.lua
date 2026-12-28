local E = ...
local Rick = E.Rick
local isKiller = E.isKiller
return function()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local G = (getgenv and getgenv()) or _G

local function path(...)
	local node = ReplicatedStorage
	for _, name in ipairs({ ... }) do
		node = node and node:FindFirstChild(name)
	end
	return node
end
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- ===== No Fall: laporan jatuh ke server tidak dikirim, jadi tidak ada damage/slow dari server =====
local fallRemote = nil
G.RickNoFallCheck = function(remote)
	if Rick.Settings["No Fall_Enabled"] ~= true or Rick._Unloaded then return false end
	if not (fallRemote and fallRemote.Parent) then
		fallRemote = path("Remotes", "Mechanics", "Fall")
	end
	return remote == fallRemote
end
if not G.RickNoFallHooked then
	if hookmetamethod and getnamecallmethod then
		local wrap = newcclosure or function(f) return f end
		local old
		old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if getnamecallmethod() == "FireServer" and G.RickNoFallCheck then
				local ok, block = pcall(G.RickNoFallCheck, self)
				if ok and block then return end
			end
			return old(self, ...)
		end))
		G.RickNoFallHooked = true
	else
		warn("[NoFall] executor has no hookmetamethod")
	end
end

-- ===== Aimbot skill Hidden: kunci kamera dan badan ke survivor selama lompatan =====
local HIDDEN_ANIM = "rbxassetid://98163597193511"
local HIDDEN_LOCK_S, HIDDEN_RANGE, HIDDEN_FOV_PX = 1.05, 90, 240
local lock = { active = false, started = 0, target = nil }

local function playingLeap(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	for _, track in ipairs(animator and animator:GetPlayingAnimationTracks() or {}) do
		if track.Animation and track.Animation.AnimationId == HIDDEN_ANIM then return true end
	end
	return false
end

local function pickSurvivor(camera)
	local center = camera.ViewportSize / 2
	local best, bestPx = nil, HIDDEN_FOV_PX
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p ~= LocalPlayer and p.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if root and hum and hum.Health > 0 and not isKiller(p)
			and not c:GetAttribute("Knocked") and not c:GetAttribute("IsHooked")
			and (root.Position - camera.CFrame.Position).Magnitude <= HIDDEN_RANGE then
			local screen, visible = camera:WorldToViewportPoint(root.Position)
			local px = (Vector2.new(screen.X, screen.Y) - center).Magnitude
			if visible and px < bestPx then best, bestPx = root, px end
		end
	end
	return best
end

local hitConn = nil
local function watchHit()
	if hitConn then return end
	local remote = path("Remotes", "Killers", "Hidden", "m2HitVM")
	if not remote then return end
	hitConn = remote.OnClientEvent:Connect(function(kind)
		if kind == "hit" or kind == "wall" then lock.target = nil; lock.started = 0 end
	end)
	table.insert(Rick.Connections, hitConn)
end

local function hiddenStep()
	local char = LocalPlayer.Character
	if Rick.Settings["Hidden Aimbot_Enabled"] ~= true or not char
		or LocalPlayer:GetAttribute("SelectedKiller") ~= "Hidden" or not playingLeap(char) then
		lock.active, lock.target = false, nil
		return
	end
	watchHit()
	local camera = workspace.CurrentCamera
	if not lock.active then
		lock.active, lock.started = true, os.clock()
	end
	if os.clock() - lock.started > HIDDEN_LOCK_S then return end
	lock.target = lock.target or pickSurvivor(camera)
	local target = lock.target
	local hum = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or target.Parent:GetAttribute("Knocked") then
		lock.target = nil
		return
	end
	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target.Position + Vector3.new(0, 1.4, 0))
	local root = char:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(target.Position.X, root.Position.Y, target.Position.Z))
	end
end

-- ===== Riot Shield: teleport ke depan killer begitu rush sudah cukup lama untuk stun =====
local TP_GAP = 3 -- stud di depan killer
local rush = { since = nil, done = false }
local readyTime = nil

local function stunReadyTime()
	if readyTime then return readyTime end
	local ok, hitbox = pcall(function()
		return require(path("Modules", "Items", "RiotShield", "RiotShieldHitbox"))
	end)
	if ok and type(hitbox) == "table" and type(hitbox.STUN_READY_TIME) == "number" then
		readyTime = hitbox.STUN_READY_TIME
		return readyTime
	end
	return nil
end

local function teleportStep()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if Rick.Settings["Riot Shield_Stun Teleport"] ~= true or not root
		or not char:FindFirstChild("Riot Shield") or not root:FindFirstChild("RushVelocity") then
		rush.since, rush.done = nil, false
		return
	end
	rush.since = rush.since or os.clock()
	if rush.done then return end
	local ready = stunReadyTime() or 0.5 -- 0.5 hanya dipakai kalau modul game tidak terbaca
	if os.clock() - rush.since < ready + 0.05 then return end

	local range = math.min(tonumber(Rick.Settings["Riot Shield_Teleport Range"]) or 6, 6)
	local killer, killerDist = nil, range
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p ~= LocalPlayer and isKiller(p) and p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if r then
			local d = (r.Position - root.Position).Magnitude
			if d <= killerDist then killer, killerDist = r, d end
		end
	end
	if not killer then return end

	-- arah rush milik game tetap, jadi muncul di posisi yang membuat killer tepat di depan
	local look = flat(root.CFrame.LookVector)
	if look.Magnitude < 0.1 then return end
	look = look.Unit
	local point = Vector3.new(killer.Position.X, killer.Position.Y, killer.Position.Z) - look * TP_GAP
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, killer.Parent }
	params.RespectCanCollide = true
	if workspace:Raycast(killer.Position, point - killer.Position, params) then return end
	rush.done = true
	root.CFrame = CFrame.lookAt(point, point + look)
end

table.insert(Rick.Connections, RunService.Heartbeat:Connect(function()
	local ok, err = pcall(teleportStep)
	if not ok then warn("[StunTeleport] " .. tostring(err)) end
end))
RunService:BindToRenderStep("RickHiddenAim", Enum.RenderPriority.Camera.Value + 1, function()
	if Rick._Unloaded then
		RunService:UnbindFromRenderStep("RickHiddenAim")
		return
	end
	local ok, err = pcall(hiddenStep)
	if not ok then warn("[HiddenAim] " .. tostring(err)) end
end)
end