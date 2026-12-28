local E = ...
local Rick = E.Rick
local LocalPlayer = E.LocalPlayer
local RunService = E.RunService
local UserInputService = E.UserInputService
local isKiller = E.isKiller

return function()
	local genv = (getgenv and getgenv()) or _G
	if genv.RickSkillCheckStop then pcall(genv.RickSkillCheckStop) end

	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	local PERFECT_OFFSET, GOOD_OFFSET = 104, 122
	local PRESS_MARGIN, PRESS_WINDOW, TRAP_WINDOW = 1.5, 6, 8
	local LEGIT_MIN_PRESS_GAP = 0.08
	local SCOURGE_HOLD_S = 4
	local GUI_NAMES = { SkillCheckPromptGui = true, ["SkillCheckPromptGui-con"] = true }

	local running = false
	local conns = {}
	local watched = {}
	local hidden = {}
	local scourge = { active = false, expire = 0, serial = 0, point = nil, check = nil }

	local function mode()
		return Rick.Settings["Auto Skill Check_Mode"] == "Legit" and "Legit" or "Instant"
	end

	local function directMethod()
		return false -- jalur kirim hasil sendiri dimatikan: lag dan sering meledak
	end

	local function wanted()
		local on = Rick.Settings["Auto Skill Check_Enabled"]
		if on == nil then on = Rick.Settings["Auto Skill Check Engine_Enabled"] end
		return on == true and not Rick._Unloaded and not isKiller(LocalPlayer)
	end

	local function onSurvivorTeam()
		local team = LocalPlayer.Team
		return not team or team.Name == "Survivors"
	end

	local function track(list, connection)
		table.insert(list, connection)
		return connection
	end

	local function disconnectAll(list)
		for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
		table.clear(list)
	end

	local function angleDelta(a, b)
		return (b - a + 180) % 360 - 180
	end

	local function sweptThrough(from, to, target)
		local total = angleDelta(from, to)
		if total == 0 then return false end
		local part = angleDelta(from, target)
		if total > 0 then return part >= 0 and part <= total end
		return part <= 0 and part >= total
	end

	local function shouldPress(line, goal, previous, offset)
		local now = line % 360
		local target = (goal % 360 + offset + PRESS_MARGIN) % 360
		local past = angleDelta(target, now)
		local due = (past >= 0 and past <= PRESS_WINDOW)
			or (previous ~= nil and sweptThrough(previous % 360, now, target))
		return due, angleDelta(now, target)
	end

	local function rollOffset()
		if mode() == "Instant" then return PERFECT_OFFSET end
		local chance = math.clamp(tonumber(Rick.Settings["Auto Skill Check_Perfect Chance %"]) or 100, 0, 100)
		if chance >= 100 then return PERFECT_OFFSET end
		if chance <= 0 then return GOOD_OFFSET end
		return math.random() * 100 < chance and PERFECT_OFFSET or GOOD_OFFSET
	end

	local function skillKey()
		local console = LocalPlayer:GetAttribute("platform") == "Console"
		local name = LocalPlayer:GetAttribute(console and "pad_skillcheck" or "kb_skillcheck")
			or (console and "ButtonL1" or "Space")
		local ok, key = pcall(function() return Enum.KeyCode[tostring(name)] end)
		return (ok and key) or Enum.KeyCode.Space, console
	end

	local function actionButton()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then return end
		for _, name in ipairs({ "Survivor", "Survivor-mob" }) do
			local gui = pg:FindFirstChild(name)
			local controls = gui and gui:FindFirstChild("Controls")
			local action = controls and controls:FindFirstChild("action")
			if action and action:IsA("GuiButton") then return action end
		end
	end

	local logLines = {}
	local function debugLog(text)
		if Rick.Settings["Auto Skill Check_Debug Log"] ~= true then return end
		if #logLines >= 200 then table.remove(logLines, 1) end
		logLines[#logLines + 1] = string.format("%.3f %s", os.clock(), text)
		print("[SkillCheck] " .. text)
		if writefile then pcall(writefile, "rick_skillcheck_log.txt", table.concat(logLines, "\n")) end
	end

	local warnedButton = false
	local function pressTouch(downOnly)
		local action = actionButton()
		if type(getconnections) ~= "function" or not action then
			if not warnedButton then
				warnedButton = true
				warn("[SkillCheck] action button or getconnections missing")
			end
			return
		end
		local center = action.AbsolutePosition + action.AbsoluteSize / 2
		local events = downOnly and { "MouseButton1Down" }
			or { "MouseButton1Down", "MouseButton1Up", "MouseButton1Click" }
		for _, event in ipairs(events) do
			for _, c in ipairs(getconnections(action[event])) do
				if c.Function then
					task.spawn(c.Function, center.X, center.Y)
				else
					pcall(function() c:Fire(center.X, center.Y) end)
				end
			end
		end
	end

	local warnedInput = false
	local warnedDirect = false
	local warnedPress = false
	local function pressKey(downOnly)
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
			pcall(pressTouch, downOnly)
			return
		end
		local key = skillKey()
		local ok, err = pcall(function()
			local vim = game:GetService("VirtualInputManager")
			vim:SendKeyEvent(true, key, false, game)
			task.wait(0.01)
			vim:SendKeyEvent(false, key, false, game)
		end)
		if not ok and not warnedInput then
			warnedInput = true
			warn("[SkillCheck] could not send input: " .. tostring(err))
		end
	end

	local connectDirect

	-- Fungsi "tekan" milik game (memeriksa zona, kirim hasil, putar Great/Confirm) memegang Line sebagai upvalue.
	-- Struktur dari dump Skillcheck-gen: action.MouseButton1Down -> press; InputBegan -> handler -> press.
	local function upvaluesOf(f)
		local get = getupvalues or (debug and debug.getupvalues)
		if type(f) ~= "function" or type(get) ~= "function" then return {} end
		if isexecutorclosure and isexecutorclosure(f) then return {} end
		local ok, ups = pcall(get, f)
		return ok and type(ups) == "table" and ups or {}
	end

	local function holds(f, object)
		for _, v in pairs(upvaluesOf(f)) do
			if v == object then return true end
		end
		return false
	end

	local function findGamePresses(line)
		local found, seen = {}, {}
		if type(getconnections) ~= "function" then return found end
		local function add(f)
			if not seen[f] then
				seen[f] = true
				found[#found + 1] = f
			end
		end
		local action = actionButton()
		if action then
			for _, c in ipairs(getconnections(action.MouseButton1Down)) do
				if c.Enabled ~= false and holds(c.Function, line) then add(c.Function) end
			end
		end
		if #found > 0 then return found end
		for _, c in ipairs(getconnections(UserInputService.InputBegan)) do
			if c.Enabled ~= false then
				for _, v in pairs(upvaluesOf(c.Function)) do
					if type(v) == "function" and holds(v, line) then add(v) end
				end
			end
		end
		return found
	end

	-- ID dari menu dipasang ke objek game sound, jadi game sendiri yang memutarnya.
	local originalIds = {}
	local function applySoundIds()
		local char = LocalPlayer.Character
		for _, script in ipairs({ "Skillcheck-gen", "Skillcheck-player" }) do
			local holder = char and char:FindFirstChild(script)
			for name, key in pairs({ Sound = "Auto Skill Check_Appear Sound ID", Great = "Auto Skill Check_Hit Sound ID" }) do
				local sound = holder and holder:FindFirstChild(name)
				if sound then
					local custom = string.match(tostring(Rick.Settings[key] or ""), "%d+")
					if custom then
						originalIds[sound] = originalIds[sound] or sound.SoundId
						if sound.SoundId ~= "rbxassetid://" .. custom then sound.SoundId = "rbxassetid://" .. custom end
					elseif originalIds[sound] then
						sound.SoundId, originalIds[sound] = originalIds[sound], nil
					end
				end
			end
		end
	end

	local function restoreSoundIds()
		for sound, id in pairs(originalIds) do
			pcall(function() sound.SoundId = id end)
		end
		table.clear(originalIds)
	end

	local function finishScourge()
		scourge.active, scourge.expire, scourge.point, scourge.check = false, 0, nil, nil
		scourge.serial += 1
	end

	local function connectScourge()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local perks = remotes and remotes:FindFirstChild("KillerPerks")
		local folder = perks and perks:FindFirstChild("kingscourge")
		if not folder then return end
		local startEv = folder:FindFirstChild("KingScourgeStart")
		local endEv = folder:FindFirstChild("KingScourgeEnd")
		if startEv then
			scourge.trackFn = function(_, point)
				finishScourge()
				scourge.active, scourge.point = true, point
				scourge.expire = os.clock() + SCOURGE_HOLD_S
			end
			track(conns, startEv.OnClientEvent:Connect(scourge.trackFn))
		end
		if endEv then
			track(conns, endEv.OnClientEvent:Connect(function(point)
				if scourge.active and point == scourge.point then finishScourge() end
			end))
		end
	end

	local APPEAR_S, SWEEP_S, SWEEP_MIN_S, GOAL_MAX = 0.5, 1.3, 0.4, 200
	local INSTANT_FLASH = 0.15 -- lama UI terlihat; jarum sudah diam di zona Perfect
	local serial = 0
	local disabled = {}
	local ownHandler
	local view = nil

	local function hideUI()
		return mode() == "Instant" or Rick.Settings["Auto Skill Check_Hide UI"] == true
	end

	local function endView(owner)
		local v = view
		if not v or (owner and v.owner ~= owner) then return end
		view = nil
		pcall(function()
			v.check.Visible = false
			v.line.Rotation, v.goal.Rotation = v.lineRot, v.goalRot
			v.gui.Enabled = v.enabled
		end)
	end

	local function beginView(owner, goalRotation)
		endView()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then return nil end
		local console = LocalPlayer:GetAttribute("platform") == "Console"
		local first = console and "SkillCheckPromptGui-con" or "SkillCheckPromptGui"
		local second = console and "SkillCheckPromptGui" or "SkillCheckPromptGui-con"
		local gui = pg:FindFirstChild(first) or pg:FindFirstChild(second)
		local check = gui and gui:FindFirstChild("Check")
		local line = check and check:FindFirstChild("Line")
		local goal = check and check:FindFirstChild("Goal")
		if not line or not goal or check.Visible then return nil end
		view = { owner = owner, gui = gui, check = check, line = line, goal = goal,
			lineRot = line.Rotation, goalRot = goal.Rotation, enabled = gui.Enabled }
		goal.Rotation, line.Rotation = goalRotation, 0
		gui.Enabled = true
		check.Visible = true
		return view
	end

	-- Suara skill check: handler game dimatikan di mode Instant, jadi hub yang memutarnya.
	-- Nama objek game sound belum diketahui; dicari saat jalan, bisa ditimpa dengan ID dari menu.
	-- Sumber: dump "Skillcheck-gen" dan "Skillcheck-player" (build saat dump diambil).
	local function sameAttr(player, a, b)
		return player and a:GetAttribute(b) and player:GetAttribute(b)
	end
	local KINDS = {
		{
			folder = "Generator", script = "Skillcheck-gen", requestAttr = "RepairRequestId", activeAttr = "isRepairing",
			-- event: (generator, point, id, character, requestId); hasil: ("success", 1, generator, point, id, character)
			read = function(a, b, c, d, e) return d, e, { a, b, c, d } end,
			sweep = function(char) return math.max(SWEEP_S * (char:GetAttribute("skillcheckspeed") or 1), SWEEP_MIN_S) end,
		},
		{
			folder = "Healing", script = "Skillcheck-player", requestAttr = "HealRequestId", activeAttr = "isHealing",
			-- event: (pasien, id, character, requestId); hasil: ("success", 1, pasien, id, character)
			read = function(a, b, c, d) return c, d, { a, b, c } end,
			sweep = function(char, patient)
				local seconds = LocalPlayer:GetAttribute("platform") == "Mobile" and 1.55 or 1.2
				if sameAttr(patient, char, "ambitiousmedic") then seconds = seconds * 1.4 end
				return seconds
			end,
		},
	}

	-- Suara mode Instant: handler game dimatikan, jadi hub yang memutar.
	-- Hanya SoundId yang diambil (ID dari menu, atau objek "Sound"/"Great" milik skill check game);
	-- diputar lewat Sound milik hub, jadi volume/SoundGroup game tidak bisa membisukannya.
	local FALLBACK_SOUND = "rbxasset://sounds/electronicpingshort.wav"
	local SOUND_KINDS = {
		appear = { name = "Sound", key = "Auto Skill Check_Appear Sound ID", pitch = 0.9 },
		hit = { name = "Great", key = "Auto Skill Check_Hit Sound ID", pitch = 1.25 },
	}
	local pool, badIds, warnedSound = {}, {}, {}

	local function gameSound(cfg, char, name)
		local roots = { char, LocalPlayer:FindFirstChild("PlayerGui"), LocalPlayer:FindFirstChild("PlayerScripts"),
			game:GetService("StarterPlayer"), game:GetService("StarterGui"), ReplicatedStorage }
		for index = 1, 6 do
			local holder = roots[index] and roots[index]:FindFirstChild(cfg.script, true)
			local sound = holder and holder:FindFirstChild(name, true)
			if sound and sound:IsA("Sound") and sound.SoundId ~= "" then return sound end
		end
		return nil
	end

	local function prepare(id)
		local sound = pool[id]
		if sound and sound.Parent then return sound end
		sound = Instance.new("Sound")
		sound.Name = "RickSkillSound"
		sound.SoundId = id
		sound.Parent = game:GetService("SoundService")
		pool[id] = sound
		task.spawn(pcall, function()
			game:GetService("ContentProvider"):PreloadAsync({ sound }, function(_, status)
				if status == Enum.AssetFetchStatus.Failure then badIds[id] = true end
			end)
		end)
		return sound
	end

	local function resolveSound(kind, cfg, char)
		local info = SOUND_KINDS[kind]
		local custom = string.match(tostring(Rick.Settings[info.key] or ""), "%d+")
		if custom then return "rbxassetid://" .. custom, 1, "menu ID" end
		local original = gameSound(cfg, char, info.name)
		if original then return original.SoundId, original.PlaybackSpeed, "game sound" end
		return FALLBACK_SOUND, info.pitch, "fallback ping"
	end

	local function emit(id, speed)
		local sound = prepare(id)
		local percent = tonumber(Rick.Settings["Auto Skill Check_Sound Volume %"]) or 100
		sound.Volume = math.clamp(percent / 100, 0, 3)
		sound.PlaybackSpeed = speed
		sound.TimePosition = 0
		sound:Play()
		return sound
	end

	local function fallbackSound(kind, id)
		if not warnedSound[id] then
			warnedSound[id] = true
			warn("[SkillCheck] audio failed to load (wrong ID or no permission): " .. id .. " -> using ping")
		end
		emit(FALLBACK_SOUND, SOUND_KINDS[kind].pitch)
	end

	local function playSkillSound(kind, cfg, char, test)
		if not test and Rick.Settings["Auto Skill Check_Instant Sound"] == false then return end
		local id, speed, source = resolveSound(kind, cfg, char)
		if badIds[id] then
			fallbackSound(kind, id)
			return
		end
		local sound = emit(id, speed)
		if test then
			task.wait(1)
			print(string.format("[SkillCheck] test %s: %s %s loaded=%s length=%.2f volume=%.2f",
				kind, source, id, tostring(sound.IsLoaded), sound.TimeLength, sound.Volume))
		elseif not sound.IsLoaded then
			task.wait(1)
		end
		if id ~= FALLBACK_SOUND and (badIds[id] or not sound.IsLoaded) then
			fallbackSound(kind, id)
		end
	end

	local function preloadSounds(cfg)
		for kind in pairs(SOUND_KINDS) do
			local id = resolveSound(kind, cfg, LocalPlayer.Character)
			prepare(id)
		end
		prepare(FALLBACK_SOUND)
	end

	local function clearSounds()
		for _, sound in pairs(pool) do pcall(function() sound:Destroy() end) end
		table.clear(pool)
		table.clear(badIds)
	end

	local function skillRemote(name, folderName)
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local folder = remotes and remotes:FindFirstChild(folderName or "Generator")
		return folder and folder:FindFirstChild(name)
	end

	local function setDirect(on)
		if not on then
			for _, c in ipairs(disabled) do pcall(function() c:Enable() end) end
			table.clear(disabled)
			for _, cfg in ipairs(KINDS) do cfg.off = false end
			scourge.direct, scourge.directId = false, nil
			return
		end
		if type(getconnections) ~= "function" then return end
		-- King Scourge: hanya kalau handler generator sudah berhasil dimatikan
		if scourge.startEvent and KINDS[1].off and Rick.Settings["Auto Skill Check_During Kings Scourge"] ~= false then
			for _, c in ipairs(getconnections(scourge.startEvent.OnClientEvent)) do
				local f = c.Function
				if c.Enabled ~= false and f ~= scourge.handler and f ~= scourge.trackFn
					and not (f and isexecutorclosure and isexecutorclosure(f)) then
					if pcall(function() c:Disable() end) then
						table.insert(disabled, c)
						scourge.direct = true
					end
				end
			end
		end
		for _, cfg in ipairs(KINDS) do
			local event = cfg.handler and skillRemote("SkillCheckEvent", cfg.folder)
			for _, c in ipairs(event and getconnections(event.OnClientEvent) or {}) do
				local f = c.Function
				if c.Enabled ~= false and f ~= cfg.handler
					and not (f and isexecutorclosure and isexecutorclosure(f)) then
					if pcall(function() c:Disable() end) then
						table.insert(disabled, c)
						cfg.off = true
					end
				end
			end
		end
	end

	local function checkVisible()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		for name in pairs(GUI_NAMES) do
			local gui = pg and pg:FindFirstChild(name)
			local check = gui and gui:FindFirstChild("Check")
			if check and check.Visible then return true end
		end
		return false
	end

	local function connectKind(cfg)
		local event = skillRemote("SkillCheckEvent", cfg.folder)
		local result = skillRemote("SkillCheckResultEvent", cfg.folder)
		if not event or not result or cfg.event == event then return end
		cfg.event = event
		cfg.handler = function(...)
			local char, requestId, payload = cfg.read(...)
			if not char or char ~= LocalPlayer.Character then return end
			if not cfg.off then
				if not warnedDirect and mode() == "Instant" and directMethod() then
					warnedDirect = true
					warn("[SkillCheck] Instant unavailable: could not disable the game handler, using timed press")
				end
				return
			end
			local check = char:FindFirstChild("CheckInterractable")
			local function current()
				if not check then return true end
				return not requestId or check:GetAttribute(cfg.requestAttr) == requestId
			end
			if not current() then return end
			serial += 1
			local mine = serial
			local sweep = cfg.sweep(char, payload[1])
			local angle = math.random(0, GOAL_MAX) + PERFECT_OFFSET
			-- Waktu kirim hasil = muncul + lama jarum asli sampai zona. Dikirim lebih cepat dari itu
			-- kemungkinan ditolak server.
			local percent = math.clamp(tonumber(Rick.Settings["Auto Skill Check_Instant Time %"]) or 100, 0, 130) / 100
			local turbo = Rick.Settings["Auto Skill Check_Turbo"] == true
			if turbo then
				percent = 0 -- kirim langsung; server bisa saja menolak hasil secepat ini
			else
				task.spawn(pcall, playSkillSound, "appear", cfg, char)
			end
			local total, started = (APPEAR_S + angle / 360 * sweep) * percent, os.clock()
			while os.clock() - started < total and running and mine == serial do
				RunService.Heartbeat:Wait()
			end
			local function stillValid()
				if not running or mine ~= serial or mode() ~= "Instant" or not cfg.off then return false end
				if checkVisible() then
					warn("[SkillCheck] game UI already open, instant skipped (" .. cfg.folder .. ")")
					return false
				end
				if char ~= LocalPlayer.Character or not current() then return false end
				return percent == 0 or not (check and check:GetAttribute(cfg.activeAttr) == false)
			end
			if stillValid() then
				result:FireServer("success", 1, table.unpack(payload))
				task.spawn(pcall, playSkillSound, "hit", cfg, char)
				-- UI muncul bersamaan dengan suara: jarum sudah diam di zona
				local shown = (not turbo and not hideUI()) and beginView(mine, angle - PERFECT_OFFSET) or nil
				if shown then
					shown.line.Rotation = angle
					task.wait(INSTANT_FLASH)
				end
			end
			endView(mine)
		end
		track(conns, event.OnClientEvent:Connect(cfg.handler))
	end

	-- KingScourgeStart(gen, point, jumlahHit, id, character, requestId); tiap hit sukses:
	-- KingScourgeHit:FireServer(point, "success", id, character). Jeda antar hit belum dikalibrasi.
	scourge.connectDirect = function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		local perks = remotes and remotes:FindFirstChild("KillerPerks")
		local folder = perks and perks:FindFirstChild("kingscourge")
		local startEv = folder and folder:FindFirstChild("KingScourgeStart")
		local hit = folder and folder:FindFirstChild("KingScourgeHit")
		local endEv = folder and folder:FindFirstChild("KingScourgeEnd")
		if not startEv or not hit or scourge.startEvent == startEv then return end
		scourge.startEvent = startEv
		scourge.handler = function(_, point, count, id, char, requestId)
			if not scourge.direct or char ~= LocalPlayer.Character or scourge.directId == id then return end
			local check = char:FindFirstChild("CheckInterractable")
			if not check or (requestId and check:GetAttribute("RepairRequestId") ~= requestId) then return end
			scourge.directId = id
			local turbo = Rick.Settings["Auto Skill Check_Turbo"] == true
			local gap = turbo and 0.1
				or math.clamp(tonumber(Rick.Settings["Auto Skill Check_Scourge Hit Gap"]) or 0.6, 0.1, 2)
			if not turbo then task.wait(0.5) end -- game menampilkan dial setelah 0.5 dtk
			for _ = 1, tonumber(count) or 1 do
				task.wait(gap)
				if not running or not scourge.direct or scourge.directId ~= id or char ~= LocalPlayer.Character
					or check:GetAttribute("isRepairing") == false
					or (requestId and check:GetAttribute("RepairRequestId") ~= requestId) then
					break
				end
				hit:FireServer(point, "success", id, char)
			end
		end
		track(conns, startEv.OnClientEvent:Connect(scourge.handler))
		if endEv then
			track(conns, endEv.OnClientEvent:Connect(function(_, id)
				if id == scourge.directId then scourge.directId = nil end
			end))
		end
		track(conns, { Disconnect = function() scourge.startEvent, scourge.handler = nil, nil end })
	end

	function connectDirect()
		task.delay(1, function()
			if running then pcall(preloadSounds, KINDS[1]) end
		end)
		task.delay(5, function()
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			for _, d in ipairs(remotes and remotes:GetDescendants() or {}) do
				if string.find(string.lower(d.Name), "skillcheck", 1, true) and d:IsA("RemoteEvent")
					and d.Parent.Name ~= "Generator" and d.Parent.Name ~= "Healing" then
					warn("[SkillCheck] instant not supported yet: " .. d:GetFullName())
				end
			end
		end)
		for _, cfg in ipairs(KINDS) do connectKind(cfg) end
		local nextSync = 0
		-- script skill check game dibuat ulang tiap respawn: matikan lagi segera
		track(conns, LocalPlayer.CharacterAdded:Connect(function(c)
			nextSync = 0
			track(conns, c.ChildAdded:Connect(function() task.defer(function() nextSync = 0 end) end))
		end))
		track(conns, RunService.Heartbeat:Connect(function()
			local on = mode() == "Instant" and directMethod() and (not scourge.active or scourge.direct)
			if not on then
				if #disabled > 0 then setDirect(false) end
			elseif os.clock() >= nextSync then
				nextSync = os.clock() + 0.5 -- respawn/child baru tetap memaksa sinkron saat itu juga
				for _, cfg in ipairs(KINDS) do connectKind(cfg) end
				scourge.connectDirect()
				setDirect(true)
			end
		end))
		track(conns, { Disconnect = function() endView() setDirect(false) clearSounds()
			for _, cfg in ipairs(KINDS) do cfg.event, cfg.handler = nil, nil end
		end })
	end

	local function trapZone(check)
		local perfect = check:FindFirstChild("TrapPerfect")
		if perfect and perfect.Visible then return perfect, true end
		local goal = check:FindFirstChild("TrapGoal")
		if goal and goal.Visible then return goal, false end
		return nil
	end

	local function unhide(gui)
		if hidden[gui] then
			hidden[gui] = nil
			gui.Enabled = true
		end
	end

	local function watch(gui)
		local check = gui:WaitForChild("Check", 5)
		local line = check and check:WaitForChild("Line", 5)
		local goal = check and check:WaitForChild("Goal", 5)
		if not running or not line or not goal or watched[check] then return end
		local own = {}
		watched[check] = own

		local tZone, tRot, tChar, tOffset, tPressed
		track(own, RunService.Heartbeat:Connect(function()
			local zone, isPerfect = trapZone(check)
			local char = LocalPlayer.Character
			if not zone or not check.Visible or not char or char:GetAttribute("Trapped") ~= true or not onSurvivorTeam() then
				tZone = nil
				return
			end
			if tZone ~= zone or tRot ~= zone.Rotation or tChar ~= char then
				tZone, tRot, tChar, tPressed = zone, zone.Rotation, char, false
				tOffset = isPerfect and PERFECT_OFFSET or rollOffset()
			end
			if tPressed then return end
			local past = angleDelta((zone.Rotation + tOffset + PRESS_MARGIN) % 360, line.Rotation % 360)
			if past < 0 or past > TRAP_WINDOW then return end
			tPressed = true
			pressKey(true)
		end))

		local beat
		local offset, lastGoal, lastScourge, lastSerial, pressed, previous
		local appearAt, instantTried, snapped, retryAt = 0, false, nil, nil
		local lastPress = 0

		local function stopBeat()
			if beat then
				beat:Disconnect()
				beat = nil
			end
		end

		local function step()
			if view and view.check == check then return end
			if trapZone(check) then return end
			if not check.Visible or not onSurvivorTeam() then
				stopBeat()
				unhide(gui)
				return
			end
			if hideUI() then
				if gui.Enabled then
					hidden[gui] = true
					gui.Enabled = false
				end
			else
				unhide(gui)
			end
			local king = scourge.active
			if king then
				if scourge.check and scourge.check ~= check then return end
				scourge.check = check
			end
			if offset == nil or lastGoal ~= goal.Rotation or lastScourge ~= king or lastSerial ~= scourge.serial then
				offset = rollOffset() + math.floor(tonumber(Rick.Settings["Auto Skill Check_Needle Adjust"]) or 9)
				lastGoal, lastScourge, lastSerial = goal.Rotation, king, scourge.serial
				pressed, previous = false, nil
				appearAt, instantTried, retryAt = os.clock(), false, nil
			end

			if pressed then
				-- needle still being driven after an instant press = the game ignored it; fall back to timed press
				if retryAt and os.clock() >= retryAt and line.Rotation ~= snapped then
					pressed, previous, retryAt = false, nil, nil
				end
				return
			end

			local before = previous
			previous = line.Rotation
			local now = os.clock()
			local instant = mode() == "Instant" and not instantTried
			local due, remaining
			if instant then
				local delay = math.clamp(tonumber(Rick.Settings["Auto Skill Check_Instant Delay"]) or 0.1, 0.05, 1)
				if now - appearAt < delay then return end
				remaining = angleDelta(line.Rotation % 360, (goal.Rotation % 360 + offset) % 360)
				instantTried = true
			else
				due, remaining = shouldPress(line.Rotation, goal.Rotation, before, offset)
				if not due then return end
				if not king and now - lastPress < LEGIT_MIN_PRESS_GAP then return end
			end
			lastPress, pressed = now, true
			-- menekan tombol action ikut menjalankan interaksi (repair) tanpa pernah dilepas,
			-- jadi panggil fungsi tekan skill check milik game; hasil pencarian disimpan
			local presses = findGamePresses(line)
			local char = LocalPlayer.Character
			local info = string.format("mode=%s instant=%s after=%.3fs goal=%.1f offset=%d needle=%.1f gap=%.1f presses=%d healing=%s repairing=%s",
				mode(), tostring(instant == true), now - appearAt, goal.Rotation, offset, line.Rotation, remaining, #presses,
				tostring(char and char:FindFirstChild("CheckInterractable") and char.CheckInterractable:GetAttribute("isHealing")),
				tostring(char and char:FindFirstChild("CheckInterractable") and char.CheckInterractable:GetAttribute("isRepairing")))
			debugLog(info)
			task.delay(0.2, function()
				pcall(function()
					debugLog(string.format("  +0.2s visible=%s needle=%.1f goal=%.1f", tostring(check.Visible), line.Rotation, goal.Rotation))
				end)
			end)
			if #presses > 0 then
				-- put the needle exactly on the target so a slow or uneven frame does not miss the zone
				line.Rotation = line.Rotation + remaining
				if instant then
					snapped, retryAt = line.Rotation, now + 0.3
				end
				for _, press in ipairs(presses) do
					task.spawn(press)
				end
			else
				warn("[SkillCheck] game press function not found, using key press")
				pressKey(false)
			end
		end

		local function refresh()
			stopBeat()
			offset, pressed, previous, lastPress = nil, false, nil, 0
			if not check.Visible then
				unhide(gui)
				return
			end
			beat = RunService.Heartbeat:Connect(step)
		end

		track(own, { Disconnect = stopBeat })
		track(own, check:GetPropertyChangedSignal("Visible"):Connect(function()
			if not check.Visible and scourge.check == check then finishScourge() end
			refresh()
		end))
		track(own, check.Destroying:Connect(function()
			disconnectAll(own)
			watched[check] = nil
			hidden[gui] = nil
			if scourge.check == check then finishScourge() end
		end))
		refresh()
	end

	local function teardown()
		running = false
		disconnectAll(conns)
		for _, own in pairs(watched) do disconnectAll(own) end
		table.clear(watched)
		for gui in pairs(hidden) do
			if gui.Parent then gui.Enabled = true end
		end
		table.clear(hidden)
		finishScourge()
		restoreSoundIds()
	end

	local function start()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then return end
		running = true
		pcall(connectScourge)
		track(conns, RunService.Heartbeat:Connect(function()
			if not scourge.active or os.clock() <= scourge.expire then return end
			local check = scourge.check
			if check and check.Parent and check.Visible then
				scourge.expire = os.clock() + SCOURGE_HOLD_S
			else
				finishScourge()
			end
		end))
		track(conns, pg.ChildAdded:Connect(function(child)
			if GUI_NAMES[child.Name] then task.spawn(watch, child) end
		end))
		for name in pairs(GUI_NAMES) do
			local gui = pg:FindFirstChild(name)
			if gui then task.spawn(watch, gui) end
		end
		local nextSounds = 0
		track(conns, RunService.Heartbeat:Connect(function()
			if os.clock() < nextSounds then return end
			nextSounds = os.clock() + 1
			pcall(applySoundIds)
		end))
	end

	Rick.TestSkillSound = function()
		task.spawn(pcall, function()
			playSkillSound("appear", KINDS[1], LocalPlayer.Character, true)
			playSkillSound("hit", KINDS[1], LocalPlayer.Character, true)
		end)
	end

	local nextMaster = 0
	local master = RunService.Heartbeat:Connect(function()
		if os.clock() < nextMaster then return end
		nextMaster = os.clock() + 0.25
		local want = wanted()
		if want and not running then
			start()
		elseif not want and running then
			teardown()
		end
	end)

	genv.RickSkillCheckStop = function()
		master:Disconnect()
		teardown()
	end
	table.insert(Rick.Connections, { Disconnect = function() pcall(genv.RickSkillCheckStop) end })
end