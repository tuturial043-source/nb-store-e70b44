local E = ...
local Rick = E.Rick
local isKiller = E.isKiller
return function()
local Engine = (function()
local Data = {}

Data.IgnoredAnimationIds = {
	['129669521834246'] = true,
	['71001061734896'] = true,
	['84404617799721'] = true,
	['101213085150090'] = true,
	['101443662521580'] = true,
	['70400864844827'] = true,
	['87436543050891'] = true,
	['130585295123651'] = true,
	['102489115945356'] = true,
	['128241974219045'] = true,
	['88658129956295'] = true,
	['112772470739971'] = true,
	['70489912882728'] = true,
	['119596435929738'] = true,
	['84678759985652'] = true,
	['125750702'] = true,
	['180436148'] = true,
	['180436334'] = true,
	['178130996'] = true,
	['180435571'] = true,
	['180435792'] = true,
	['182393478'] = true,
	['136962284480779'] = true,
	['111354281712103'] = true,
	['132353867344883'] = true,
	['107600098059627'] = true,
	['81486769001455'] = true,
	['112166042383605'] = true,
	['79965656177566'] = true,
	['83873880822918'] = true,
	['126081405469607'] = true,
	['95866729029878'] = true,
	['126751859125353'] = true,
	['71705121963639'] = true,
	['118019257172845'] = true,
	['90019569445276'] = true,
	['134008802601598'] = true,
	['130204431712716'] = true,
	['95496519823325'] = true,
	['90081592895693'] = true,
	['94178333159202'] = true,
	['106198561585840'] = true,
	['127223165212977'] = true,
	['108779263502039'] = true,
	['78719043959654'] = true,
	['126526181422628'] = true,
	['102273972677703'] = true,
	['100367586546968'] = true,
	['135388781922226'] = true,
	['123801171615428'] = true,
	['134088840518889'] = true,
	['137370559437980'] = true,
	['92303584765773'] = true,
	['92099126728275'] = true,
	['103299939715311'] = true,
	['97791520639443'] = true,
	['110413686590821'] = true,
	['98397448432071'] = true,
	['73255252744706'] = true,
	['76822757630703'] = true,
	['131249244284700'] = true,
	['182435998'] = true,
	['182491037'] = true,
	['182491065'] = true,
	['182436842'] = true,
	['182491248'] = true,
	['182491277'] = true,
	['182491368'] = true,
	['182491423'] = true,
	['182436935'] = true,
	['129423030'] = true,
	['128777973'] = true,
	['128853357'] = true,
	['129423131'] = true,
	['129967390'] = true,
	['129967478'] = true,
	['96930867285168'] = true,
	['77483048584074'] = true,
	['110392490296814'] = true,
	['108276889954601'] = true,
	['114470049776971'] = true,
	['110466971021611'] = true,
	['102055678391920'] = true,
	['137846825408335'] = true,
	['119227871808602'] = true,
	['88848807662765'] = true,
	['109928123357793'] = true,
	['73681849513551'] = true,
	['91021650846272'] = true,
	['117070354890871'] = true,
	['136365031119137'] = true,
	['110360975271091'] = true,
	['92125118598365'] = true,
	['111229698330816'] = true,
	['135029251763856'] = true,
	['75762828906633'] = true,
	['92431623965655'] = true,
	['123809268724645'] = true,
	['135598697094633'] = true,
	['88454826739191'] = true,
	['92098503722633'] = true,
	['93136435416899'] = true,
	['84093948968516'] = true,
	['86266790353635'] = true,
	['138045669415653'] = true,
	['125224839697689'] = true,
	['99210996402874'] = true,
	['92115952589709'] = true,
	['111223305405046'] = true,
	['102746205979822'] = true,
	['75857500533792'] = true,
	['121108316060822'] = true,
	['79390410596403'] = true,
	['104192089592095'] = true,
	['81963230963908'] = true,
	['79310600168078'] = true,
	['83333467665074'] = true,
	['127417297154354'] = true,
}

Data.AbilityByAnimationId = {
	['79310600168078'] = 'Killer',
	['104540716539347'] = 'Killer',
	['82666958311998'] = 'Killer',
	['98163597193511'] = 'Hidden',
	['106871536134254'] = 'Masked',
	['109402730355822'] = 'Masked',
	['100014992013740'] = 'Abysswalker',
	['80411309607666'] = 'Abysswalker',
}

Data.KnownAttackAnimationIds = {
	['78935059863801'] = true,
	['111920872708571'] = true,
	['74968262036854'] = true,
	['132817836308238'] = true,
	['78432063483146'] = true,
	['133963973694098'] = true,
	['95934119190708'] = true,
	['139369275981139'] = true,
	['117042998468241'] = true,
	['129918027564423'] = true,
	['122812055447896'] = true,
	['105374834496520'] = true,
	['113255068724446'] = true,
	['129784271201071'] = true,
	['118907603246885'] = true,
	['110355011987939'] = true,
	['98163597193511'] = true,
	['82666958311998'] = true,
	['80411309607666'] = true,
	['106871536134254'] = true,
	['109402730355822'] = true,
	['138720291317243'] = true,
	['135002183282873'] = true,
	['121216847022485'] = true,
	['101636125032002'] = true,
	['113691709436161'] = true,
	['100014992013740'] = true,
	['108114231850675'] = true,
	['115244153053858'] = true,
	['130593238885843'] = true,
	['77081789642514'] = true,
	['81963230963908'] = true,
	['79310600168078'] = true,
	['75618342544502'] = true,
	['83333467665074'] = true,
	['127417297154354'] = true,
}

Data.LungeHoldAnimationIds = {
	['127417297154354'] = true,
	['93902163029544'] = true,
	['104540716539347'] = true,
	['125430111937587'] = true,
	['84926129581106'] = true,
	['129626174716003'] = true,
	['117042998468241'] = true,
	['129918027564423'] = true,
	['122812055447896'] = true,
	['105374834496520'] = true,
	['113255068724446'] = true,
	['129784271201071'] = true,
	['118907603246885'] = true,
	['110355011987939'] = true,
	['135002183282873'] = true,
}

Data.DelayedWindows = { ['98163597193511'] = { From = 0.9, To = 1.3 } }
Data.AttackNamePatterns = { 'basicattack', 'basic_attack', 'basic attack', 'cureattack', 'cure_attack', 'cure attack', 'flaskattack', 'flask_attack', 'flask attack', 'swing', '^attack$', '_attack$', '%-attack$', 'slash', 'chop', 'hack', 'lunge', '^lungeattack', 'lunge_attack', 'melee', 'strike' }




local M = {}
M.IgnoredAnimationIds = Data.IgnoredAnimationIds
M.AbilityByAnimationId = Data.AbilityByAnimationId
M.KnownAttackAnimationIds = Data.KnownAttackAnimationIds
M.LungeHoldAnimationIds = Data.LungeHoldAnimationIds
M.DelayedWindows = Data.DelayedWindows
M.AttackNamePatterns = Data.AttackNamePatterns

M.StateDefaults = {
	AutoParryEnabled = false,
	AutoParryDistance = 16,
	AutoParryMode = "Animation",
	AutoParryHoldTime = 0.12,
	_LUNGE_EXTRA_RANGE = 12,
	_cachedIsSurvivor = false,
	_cachedHasDagger = true,
	_lastEventParry = 0,
	_lastConnManage = 0,
}

function M.newState()
	local state = {}
	for key, value in pairs(M.StateDefaults) do
		state[key] = value
	end
	state._killerAnimConns = {}
	state._killerLungeState = {}
	state._cachedKillerData = {}
	state._LungeHoldAnimIDs = {}
	for id in pairs(M.LungeHoldAnimationIds) do
		state._LungeHoldAnimIDs[id] = true
	end
	state._wallCheckParams = RaycastParams.new()
	state._wallCheckParams.FilterType = Enum.RaycastFilterType.Exclude
	state._wallCheckParams.FilterDescendantsInstances = {}
	return state
end

M.Controls = {
	{ Kind = "Toggle", Name = "AutoParry", Text = "Auto Parry", Tooltip = "automatically parry killer attacks when in range" },
	{ Kind = "KeyPicker", Name = "AutoParryKey", Text = "Auto Parry", Default = "None", Mode = "Toggle" },
	{ Kind = "ColorPicker", Name = "ParryRadiusFillColor" },
	{ Kind = "ColorPicker", Name = "ParryRadiusOutlineColor" },
	{ Kind = "Slider", Name = "AutoParryDistance", Text = "Parry Detection Range", Tooltip = "parry detection range", Min = 5, Max = 30, Default = 15 },
	{ Kind = "Dropdown", Name = "ParryKillerAbility", Text = "Parry Killer Ability", Tooltip = "choose abilities to parry: frenzy melee, hidden stab, chainsaw and sword slash." },
	{ Kind = "Dropdown", Name = "AutoParryMode", Tooltip = "choose whether to show the parry animation." },
	{ Kind = "Toggle", Name = "FakeHitGuard", Text = "Fake Hit Guard", Default = true, Tooltip = "ignore attacks that will miss; anticipate attackers moving into reach." },
	{ Kind = "Toggle", Name = "FaceKillerCheck", Text = "Face Killer", Default = true, Tooltip = "parry only when the killer faces you." },
	{ Kind = "ColorPicker", Name = "FaceKillerColor" },
	{ Kind = "Slider", Name = "FaceKillerSensitivity", Text = "Face Killer Sensitivity", Min = -1, Max = 1, Default = 0.5, Tooltip = "adjust how closely the killer must face you." },
	{ Kind = "Toggle", Name = "FakeParry", Text = "Fake Parry", Default = false, Tooltip = "pretend to parry on demand" },
	{ Kind = "KeyPicker", Name = "FakeParryKey", Text = "Fake Parry", Default = "None", Mode = "Toggle" },
	{ Kind = "Toggle", Name = "ParryStunIndicator", Text = "Parry Stun Indicator", Default = false, Tooltip = "shows the stun icon above a killer stunned by your parry." },
	{ Kind = "Toggle", Name = "RadiusWarning", Text = "Radius Warning", Default = false, Tooltip = "warn when nearby killer attacks threaten you." },
	{ Kind = "ColorPicker", Name = "RadiusWarningColor" },
}

M.SwingTimeout = 0.25
M.HoldDuration = 0.6
M.ReachBase = 6
M.LungeSpeed = 27
M.FacingMaxAngle = 0.6108652381980153
M.FacingReach = 3.5
M.DefaultLead = 0.15
-- Legit: animasi yang sudah ada data rekamannya (Slasher, 1 sesi, sampel masih sedikit)
M.Tuned = { ["129626174716003"] = "hold", ["113691709436161"] = "swing" }
M.TunedHorizon = 0.2 -- detik: jarak diprediksi sejauh ini untuk lunge yang mendekat
M.TunedFace = 45 -- derajat tiap sisi; rekaman: kena di 34, terbuang di 56
M.NetHeader, M.NetMagic, M.NetStride = 11, 6, 36


M.Installers = {}

function M.new(D)
	local S = D.settings
	local helpers = D.helpers
	local Players = D.Players
	local LocalPlayer = D.LocalPlayer
	local F = {}

	local timing = { netLead = 0, historyGrace = 0.05, lunge = M.DefaultLead }

	local trackStates = setmetatable({}, { __mode = "k" })
	local netStates = {}
	local positionHistory = {}
	local historyOwner = nil
	local velocityCache = setmetatable({}, { __mode = "k" })
	F.trackStates = trackStates
	F.netStates = netStates
	F.positionHistory = positionHistory
	F.velocityCache = velocityCache
	F.timing = timing

	function F.normalizeAnimationId(value)
		if value then
			return (tostring(value):match("%d+"))
		end
		return nil
	end

	function F.matchesAttackName(name)
		if name and name ~= "" and name ~= "animation" then
			for _, pattern in ipairs(M.AttackNamePatterns) do
				if name:find(pattern) then
					return true
				end
			end
		end
		return false
	end

	F.registry = { Entries = {} }
	function F.registry.EntryFor(char)
		for _, entry in pairs(S._killerAnimConns) do
			if entry.Active and entry.char == char then
				return entry
			end
		end
		return nil
	end

	function F.parryReady()
		local client = helpers.GetParryClient()
		return client ~= nil and client.isParryOnCooldown == false and client.isParryResolving == false
	end

	function F.hasClearLine(myRoot, killerRoot, myChar, killerChar)
		if S.WallCheck == false then
			return true
		end
		local ignore = { myChar, killerChar }
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p.Character
			if c and c ~= myChar and c ~= killerChar then
				table.insert(ignore, c)
			end
		end
		S._wallCheckParams.FilterDescendantsInstances = ignore
		S._wallCheckParams.RespectCanCollide = true
		-- setinggi badan DAN kepala harus bersih
		for _, lift in ipairs({ 0, 1.5 }) do
			local offset = Vector3.new(0, lift, 0)
			local origin = myRoot.Position + offset
			if workspace:Raycast(origin, killerRoot.Position + offset - origin, S._wallCheckParams) then
				return false
			end
		end
		return true
	end

	function F.isBehindMe(myRoot, killerRoot)
		local look = myRoot.CFrame.LookVector
		local look2 = Vector3.new(look.X, 0, look.Z)
		local to = Vector3.new(killerRoot.Position.X - myRoot.Position.X, 0, killerRoot.Position.Z - myRoot.Position.Z)
		if look2.Magnitude < 0.01 or to.Magnitude < 0.01 then
			return false
		end
		return look2.Unit:Dot(to.Unit) < -0.35
	end

	function F.recordPosition(char, root, now)
		if historyOwner ~= char then
			table.clear(positionHistory)
			historyOwner = char
		end
		local last = positionHistory[#positionHistory]
		if not last or now - last.T >= 1 / 120 then
			positionHistory[#positionHistory + 1] = { T = now, Pos = root.Position }
		end
		while positionHistory[1] and now - positionHistory[1].T > 0.4 do
			table.remove(positionHistory, 1)
		end
	end

	function F.myVelocity(now)
		local newest = positionHistory[#positionHistory]
		for i = #positionHistory - 1, 1, -1 do
			local older = positionHistory[i]
			if now - older.T >= 0.05 then
				local dt = newest.T - older.T
				if dt > 0 then
					return (newest.Pos - older.Pos) / dt
				end
				break
			end
		end
		return Vector3.new(0, 0, 0)
	end

	function F.relativeVelocity(killerRoot, myRoot, now)
		local offset = killerRoot.Position - myRoot.Position
		local record = velocityCache[killerRoot]
		if not record or record.MyRoot ~= myRoot or now - record.Time > 0.2 then
			record = { MyRoot = myRoot, Time = now, Offset = offset, Velocity = Vector3.new(0, 0, 0) }
			velocityCache[killerRoot] = record
			return record.Velocity
		end
		local dt = now - record.Time
		if dt >= 1 / 240 then
			record.Velocity = (offset - record.Offset) / dt
			record.Time = now
			record.Offset = offset
		end
		return record.Velocity
	end

	function F.turnRateRelative(killerPos, myPos, rate, killerVel, now)
		local delta = Vector3.new(myPos.X - killerPos.X, 0, myPos.Z - killerPos.Z)
		local sq = delta.X * delta.X + delta.Z * delta.Z
		if sq < 0.001 then
			return 0
		end
		local relative = F.myVelocity(now) - (killerVel or Vector3.new(0, 0, 0))
		local cross = delta.Z * relative.X - delta.X * relative.Z
		return rate - cross / sq
	end

	function F.fakeHitGuard(_, killerRoot, myRoot, now, distance)
		local rv = F.relativeVelocity(killerRoot, myRoot, now)
		if distance <= (S.SwingReach or M.ReachBase) then
			return true
		end
		local delta = killerRoot.Position - myRoot.Position
		local speedSq = rv:Dot(rv)
		local closing = -delta:Dot(rv)
		if speedSq <= 0.001 then
			return false
		end
		if closing <= 0 then
			return false
		end
		local t = math.min(closing / speedSq, timing.lunge)
		return (delta + rv * t).Magnitude <= (S.SwingReach or M.ReachBase)
	end

	function F.approachSpeed(player, killerRoot, targetPos)
		local net = netStates[player.UserId]
		local toward = Vector3.new(targetPos.X - killerRoot.Position.X, 0, targetPos.Z - killerRoot.Position.Z)
		if not net or not net.Vel or toward.Magnitude < 0.001 then
			return M.LungeSpeed
		end
		return math.max(M.LungeSpeed, net.Vel:Dot(toward.Unit))
	end

	function F.killerPose(player, char, root)
		local net = netStates[player.UserId]
		if net and net.T and not net.Attached and char:GetAttribute("NetGeneration") == net.Generation then
			local age = workspace:GetServerTimeNow() - net.T
			if age >= -0.05 and age <= 0.3 then
				local a = math.max(age, 0)
				local rate = a <= math.max(net.Period * 3, 0.1) and net.Rate or 0
				local predictedYaw = net.Yaw + math.clamp(rate * math.min(a + timing.netLead, 0.15), -math.pi / 2, math.pi / 2)
				return net.Pos + net.Vel * math.min(a, 0.1),
					Vector3.new(math.sin(net.Yaw), 0, math.cos(net.Yaw)),
					Vector3.new(math.sin(predictedYaw), 0, math.cos(predictedYaw)),
					rate,
					net.Vel
			end
		end
		return root.Position, root.CFrame.LookVector, nil, nil, nil
	end

	function F.insideFacingCone(killerPos, look, target)
		local toTarget = Vector3.new(target.X - killerPos.X, 0, target.Z - killerPos.Z)
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude < 0.001 then
			return false
		end
		flatLook = flatLook.Unit
		if S.FaceKillerCheck ~= false then
			local distance = toTarget.Magnitude
			if distance > M.FacingReach then
				local angle = math.acos(math.clamp(S.FaceKillerSensitivity or 0.5, -1, 1)) + math.asin(M.FacingReach / distance)
				if angle < math.pi then
					if flatLook:Dot(toTarget / distance) < math.cos(angle) then
						return false
					end
				end
			end
		end
		return true
	end

	function F.killerFacesMe(killerPos, look, predictedLook, myPos, now)
		local ok = F.insideFacingCone(killerPos, look, myPos)
		if not ok then
			for i = #positionHistory, 1, -1 do
				local sample = positionHistory[i]
				if now - sample.T > timing.historyGrace then
					break
				end
				if F.insideFacingCone(killerPos, look, sample.Pos) then
					ok = true
					break
				end
			end
			if not ok and not (predictedLook and F.insideFacingCone(killerPos, predictedLook, myPos)) then
				return false
			end
		end
		if predictedLook then
			if not F.insideFacingCone(killerPos, predictedLook, myPos) then
				local toMe = Vector3.new(myPos.X - killerPos.X, 0, myPos.Z - killerPos.Z)
				if toMe.Magnitude > 0.001 then
					toMe = toMe.Unit
					if predictedLook:Dot(toMe) < Vector3.new(look.X, 0, look.Z).Unit:Dot(toMe) then
						return false
					end
				end
			end
		end
		return true
	end

	function F.isKillerFacingPlayer(killerRoot, myRoot)
		return F.insideFacingCone(killerRoot.Position, killerRoot.CFrame.LookVector, myRoot.Position)
	end

	function F.canParryInRound(char)
		local lp = Players.LocalPlayer
		local character, team = lp.Character, lp.Team
		if D.lifecycle.Unloaded or not character or (char and character ~= char) then
			return false
		end
		if not character:IsDescendantOf(workspace) then
			return false
		end
		if not team or team.Name:lower() ~= "survivors" then
			return false
		end
		if not workspace:FindFirstChild("Map") then
			return false
		end
		if lp:GetAttribute("IsDead") then
			return false
		end
		if character:GetAttribute("RoundScriptsActive") == false then
			return false
		end
		if not game:GetService("CollectionService"):HasTag(character, "PlayingRound") then
			return false
		end
		local dagger = character:FindFirstChild("Parrying Dagger")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		return dagger ~= nil and (dagger:IsA("Model") or dagger:IsA("Tool")) and dagger.Parent == character and humanoid ~= nil and humanoid.Health > 0
	end

	function F.triggerParry(lookPosition)
		local character = Players.LocalPlayer.Character
		if not helpers.CanParryInRound(character) then
			return false
		end
		if character then
			if character:GetAttribute("IsHooked") or character:GetAttribute("IsCarried") or character:GetAttribute("Trapped") then
				return false
			elseif Players.LocalPlayer:GetAttribute("IsDead") then
				return false
			end
		end
		if not character then
			return false
		end
		if not character:FindFirstChild("Parrying Dagger") then
			return false
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return false
		end
		if game:GetService("CollectionService"):HasTag(character, "Silenced") then
			return false
		end
		if helpers.IsInVaultOrPalletTransition() then
			return false
		end
		if character then
			local interact = character:FindFirstChild("CheckInterractable")
			if interact and interact:GetAttribute("isUnhooking") then
				return false
			end
		end
		local busy = helpers.IsDoingAction()

		local function attempt()
			if not helpers.CanParryInRound(character) then
				return false
			end
			local mode = S.AutoParryMode or "Animation"
			local client = helpers.GetParryClient()
			if not client then
				return false
			end
			local okUse, usable = pcall(client.CanUse, client)
			if not okUse or not usable then
				-- aturan game sendiri (bukan script) yang menolak; tercatat kalau Debug Log nyala
				if Rick.Settings["Auto Parry_Debug Log"] == true then
					local h = character:FindFirstChildOfClass("Humanoid")
					warn("[Parry Guard] game CanUse menolak parry, health=" .. tostring(h and h.Health))
				end
				return false
			end
			if typeof(lookPosition) == "Vector3" then
				local root = client.character and client.character:FindFirstChild("HumanoidRootPart")
				-- Parry 360: arah badan dipertahankan, tidak diputar ke killer
				rawset(client, "_faceLookDirection", S.Parry360 and root and function() end or D.lookVector(lookPosition))
			end
			task.spawn(client.Parry, client)
			rawset(client, "_faceLookDirection", nil)
			if not client.isParryResolving then
				return false
			end
			_G.LastParryExecuted = tick()
			-- jarak sangat dekat: animasi game bisa tidak muncul / tertimpa animasi lain. Pastikan tetap terlihat.
			task.delay(0.08, function()
				pcall(function()
					local hum = character:FindFirstChildOfClass("Humanoid")
					local animator = hum and hum:FindFirstChildOfClass("Animator")
					if not animator then
						return
					end
					local skins = M.ParrySkinAnimations
					local digits = tostring(rawget(client, "animationId") or ""):match("%d+")
					local animId = digits and ("rbxassetid://" .. digits)
						or skins[Players.LocalPlayer:GetAttribute("EquippedSkin_Parrying_Dagger")] or skins.Default
					local want = animId:match("%d+")
					for _, playing in ipairs(animator:GetPlayingAnimationTracks()) do
						if playing.Animation and tostring(playing.Animation.AnimationId):match("%d+") == want then
							playing.Priority = Enum.AnimationPriority.Action4 -- sudah diputar game: angkat prioritasnya
							return
						end
					end
					local animation = Instance.new("Animation")
					animation.AnimationId = animId
					local track = animator:LoadAnimation(animation)
					animation:Destroy()
					track.Priority = Enum.AnimationPriority.Action4
					track.Looped = false
					track:Play(0.03)
					task.delay(0.7, function()
						track:Stop(0.15)
					end)
				end)
			end)
			return true
		end

		if busy and S.Human then
			return false -- orang tidak membatalkan repair/heal secepat bot
		end
		if busy then
			pcall(helpers.CancelAction)
			local result = attempt()
			task.delay(0.12, function()
				if not helpers.CanParryInRound(character) then
					return
				end
				pcall(helpers.FireNeutralizeBody)
				pcall(helpers.CleanupActionState)
			end)
			return result
		end
		return (attempt())
	end

	function F.ingestNetBuffer(buf)
		local header, magic, stride, fullTurn = M.NetHeader, M.NetMagic, M.NetStride, 2 * math.pi
		if typeof(buf) ~= "buffer" then
			return
		end
		local length = buffer.len(buf)
		if length < header then
			return
		elseif buffer.readu8(buf, 0) ~= magic then
			return
		end
		local count, serverTime = buffer.readu16(buf, 9), buffer.readf64(buf, 1)
		if length ~= header + count * stride then
			return
		elseif serverTime ~= serverTime then
			return
		end
		for i = 0, count - 1 do
			local at = header + i * stride
			local userId, generation, yaw =
				buffer.readf64(buf, at), buffer.readu32(buf, at + 8), buffer.readu16(buf, at + 29) / 65536 * fullTurn
			local record = netStates[userId]
			if not record or record.Generation ~= generation then
				record = { Generation = generation, Rate = 0 }
				netStates[userId] = record
			elseif serverTime > record.T then
				local dt = serverTime - record.T
				record.Rate = dt <= 0.25 and ((yaw - record.Yaw + math.pi) % fullTurn - math.pi) / dt or 0
			else
				record = nil
			end
			if record then
				record.T = serverTime
				record.Yaw = yaw
				record.Attached = bit32.band(buffer.readu8(buf, at + 16), 1) ~= 0
				record.Pos = Vector3.new(buffer.readf32(buf, at + 17), buffer.readf32(buf, at + 21), buffer.readf32(buf, at + 25))
				record.Vel = Vector3.new(buffer.readi16(buf, at + 31) / 100, 0, buffer.readi16(buf, at + 33) / 100)
				record.Period = buffer.readu8(buf, at + 35) / 1000
			end
		end
	end

	function F.classifyAttack(track, killerType, killerChar)
		if not track.Animation then
			return nil
		end
		local id = F.normalizeAnimationId(tostring(track.Animation.AnimationId or ""))
		if S.AbilityOnly and not (id and M.AbilityByAnimationId[id]) then
			return nil
		end
		if killerType == "Butcher" then
			if id == "83333467665074" then
				return "swing"
			end
			if id == "127417297154354" then
				return "hold"
			end
			return nil
		end
		local name = (track.Name or ""):lower()
		local label = name .. " " .. tostring(track.Animation.Name or ""):lower()
		if label:find("pallet", 1, true) or label:find("break", 1, true) or label:find("destroy", 1, true) then
			return nil
		end
		if id and M.IgnoredAnimationIds[id] then
			return nil
		end
		local ability = id and M.AbilityByAnimationId[id]
		if ability then
			if S.ParryKillerAbilities then
				if not S.ParryKillerAbilities[ability] then
					return nil
				end
			else
				return nil
			end
		end
		if id and S._LungeHoldAnimIDs[id] then
			return "hold"
		elseif name:find("lungehold", 1, true) then
			return "hold"
		end
		if id and M.DelayedWindows[id] then
			return "delayed", M.DelayedWindows[id]
		end
		if id and M.KnownAttackAnimationIds[id] then
			return "swing"
		end
		local entry = killerChar and F.registry.EntryFor(killerChar)
		local cataloged = entry and id and entry.Catalog[id]
		if cataloged then
			return cataloged
		end
		if F.matchesAttackName(name) then
			return "swing"
		end
		return nil
	end

	function F.decide(track, killerChar, killerPlayer, myChar, myRoot, now)
		local record = trackStates[track]
		if not record then
			local cached = S._cachedKillerData[killerPlayer.Name]
			local kind, delayed = F.classifyAttack(
				track,
				cached and cached.char == killerChar and cached.killerType or D.detectKillerType(killerChar),
				killerChar
			)
			local id = track.Animation and F.normalizeAnimationId(track.Animation.AnimationId)
			record = {
				Kind = kind,
				Delayed = delayed,
				Id = id,
				Ability = id and M.AbilityByAnimationId[id],
				Start = now - math.max(track.TimePosition, 0) / math.max(track.Speed, 0.01),
			}
			trackStates[track] = record
		end
		if record.Kind then
			if record.Fired then
				return false
			end
		else
			return false
		end
		if record.Ability then
			if S.ParryKillerAbilities then
				if not S.ParryKillerAbilities[record.Ability] then
					return false
				end
			else
				return false
			end
		end
		if record.Kind == "hold" then
			S._killerLungeState[killerPlayer.Name] = now
		end
		local killerRoot = killerChar:FindFirstChild("HumanoidRootPart")
		if not killerRoot then
			return false
		end
		local elapsed, distance = now - record.Start, (killerRoot.Position - myRoot.Position).Magnitude
		if record.Kind == "swing" then
			if elapsed > M.SwingTimeout then
				record.Kind = false
				return false
			end
			local lungeAt = S._killerLungeState[killerPlayer.Name]
			if lungeAt then
				if record.Start - lungeAt < 0.3 then
					if distance > M.ReachBase + M.LungeSpeed * timing.lunge then
						return false
					end
				end
			end
		elseif record.Kind == "hold" then
			if elapsed > M.HoldDuration * (tonumber(killerChar:GetAttribute("lungeboost")) or 1) + 0.35 then
				record.Kind = false
				return false
			end
		elseif elapsed < record.Delayed.From then
			return false
		elseif elapsed > record.Delayed.To then
			record.Kind = false
			return false
		end
		record.Seen, record.Owner = record.Kind, killerPlayer.Name
		if killerChar:GetAttribute("IsStunned") then
			record.Why, record.ReadySince = "killer stunned", nil
			return false
		end
		local function deny(reason)
			record.Why, record.ReadySince = reason, nil
			return false
		end
		if distance > S.AutoParryDistance then
			return deny("out of radius")
		end
		record.Near = true
		if math.abs(killerRoot.Position.Y - myRoot.Position.Y) > 6 then
			return deny("different floor")
		end
		-- animasi serangan yang sedang dibatalkan (fade out) = tipuan
		if S.AntiFake and (not track.IsPlaying or track.WeightTarget <= 0.05) then
			return deny("attack cancelled")
		end
		-- hampir menempel: tidak perlu menunggu cek jangkauan, hadap, atau posisi
		local contact = S.FastClose ~= nil and distance <= S.FastClose
		local special = S.ReachFor and S.ReachFor(record.Id)
		S.SwingReach = special and math.max(special, M.ReachBase) or nil
		if not contact and S.FakeHitGuardEnabled ~= false then
			if not F.fakeHitGuard(killerPlayer, killerRoot, myRoot, now, distance) then
				return deny("will not reach me")
			end
		end
		local pos, look, predictedLook, rate, velocity = F.killerPose(killerPlayer, killerChar, killerRoot)
		if not contact and not F.killerFacesMe(pos, look, predictedLook, myRoot.Position, now) then
			record.FacingSince = nil
			return deny("killer not facing me")
		end
		record.FacingSince = record.FacingSince or now
		if record.Kind == "hold" then
			if S.FakeHitGuardEnabled == false then
				local eta = math.max(distance - M.ReachBase, 0) / F.approachSpeed(killerPlayer, killerRoot, myRoot.Position)
				if eta > timing.lunge then
					return deny("lunge not close yet")
				end
			elseif rate then
				if math.abs(F.turnRateRelative(pos, myRoot.Position, rate, velocity, now)) * timing.lunge > M.FacingMaxAngle then
					return deny("killer turning away")
				end
			end
		end
		if not F.hasClearLine(myRoot, killerRoot, myChar, killerChar) then
			return deny("wall in between")
		end
		if not contact and S.BehindMode == 1 and F.isBehindMe(myRoot, killerRoot) then
			return deny("killer behind me")
		end
		-- jeda konfirmasi: serangan harus tetap valid selama sekian detik
		local wait = S.ConfirmDelay or 0
		if record.Kind == "hold" then
			wait = wait * 2
		end
		local human = S.Human
		if human then
			-- hanya menangkis yang terlihat di layar
			local camera = workspace.CurrentCamera
			local to = killerRoot.Position - myRoot.Position
			local look = camera and camera.CFrame.LookVector
			if look then
				local flatTo, flatLook = Vector3.new(to.X, 0, to.Z), Vector3.new(look.X, 0, look.Z)
				if flatTo.Magnitude > 3 and flatLook.Magnitude > 0.01
					and flatLook.Unit:Dot(flatTo.Unit) < math.cos(math.rad(human.viewAngle)) then
					return deny("killer not on screen")
				end
			end
			-- diacak sekali per serangan
			if record.HumanFor ~= record.Start then
				record.HumanFor = record.Start
				record.HumanDelay = (human.min + (human.max - human.min) * (math.random() + math.random()) / 2) / 1000
			end
			wait = record.HumanDelay
		end
		local tuned = S.LegitLunge and record.Id and M.Tuned[record.Id]
		if tuned and not contact then
			-- kerucut hadap ketat (tanpa toleransi FacingReach)
			local need = math.cos(math.rad(M.TunedFace))
			local to = Vector3.new(myRoot.Position.X - pos.X, 0, myRoot.Position.Z - pos.Z)
			local function facing(v)
				local flat = v and Vector3.new(v.X, 0, v.Z)
				return flat ~= nil and flat.Magnitude > 0.001 and to.Magnitude > 0.001 and flat.Unit:Dot(to.Unit) >= need
			end
			if S.FaceKillerCheck ~= false and not facing(look) and not facing(predictedLook) then
				return deny("legit: killer angle")
			end
		end
		if tuned then
			local rv = F.relativeVelocity(killerRoot, myRoot, now)
			local closing = math.max(0, -(killerRoot.Position - myRoot.Position):Dot(rv) / math.max(distance, 0.1))
			-- ayunan: tidak ada waktu untuk jeda reaksi (damage 0.1-0.22 s setelah animasi)
			local horizon = tuned == "swing" and M.TunedHorizon or M.TunedHorizon * 0.5
			if tuned ~= "swing" then
				-- jeda reaksi berjalan selama killer mendekat, jadi ikut diprediksi
				horizon = math.max(horizon, S.LegitReact * 1.15 + 0.05)
			end
			if not contact and distance - closing * horizon > S.LegitLunge then
				return deny("legit: not in reach yet")
			end
			if tuned == "swing" or distance <= 3.5 then
				wait = 0
			else
				if record.LegitFor ~= record.Start then
					record.LegitFor = record.Start
					record.LegitDelay = S.LegitReact * (0.85 + math.random() * 0.3)
				end
				wait = record.LegitDelay
			end
		-- Legit: lunge baru ditangkis saat killer sudah masuk jarak yang diatur, dengan jeda reaksi (bukan instant)
		elseif S.LegitLunge then
			local lungedAt = S._killerLungeState[killerPlayer.Name]
			local isLunge = record.Kind == "hold"
				or (record.Kind == "swing" and lungedAt ~= nil and record.Start - lungedAt < 0.3)
			if isLunge then
				local rv = F.relativeVelocity(killerRoot, myRoot, now)
				local closing = math.max(0, -(killerRoot.Position - myRoot.Position):Dot(rv) / math.max(distance, 0.1))
				local limit = S.LegitLunge + (record.Kind == "swing" and 1 or 0)
				-- mulai hitung reaksi lebih awal supaya tekanannya jatuh di sekitar jarak limit
				if distance - closing * (S.LegitReact * 1.15 + 0.05) > limit then
					return deny("lunge belum dalam jarak")
				end
				if record.LegitFor ~= record.Start then
					record.LegitFor = record.Start
					record.LegitDelay = S.LegitReact * (0.85 + math.random() * 0.3)
				end
				wait = distance <= 3.5 and math.min(record.LegitDelay, 0.02) or record.LegitDelay
			end
		end
		if S.FakeCount and S.FakeCount(killerPlayer.Name) >= (S.FakeMemoryAt or 2) and record.Kind == "hold" then
			wait = wait + 0.08
		end
		if wait > 0 then
			record.ReadySince = record.ReadySince or now
			local lastChance = record.Kind == "swing" and elapsed > M.SwingTimeout - 0.04
			if now - record.ReadySince < wait and not lastChance then
				return false
			end
		end
		if Rick.Settings["Auto Parry_Debug Log"] == true then
			warn(string.format("[Parry Guard] trigger anim=%s track=%s name=%s killer=%s distance=%.1f", tostring(record.Id),
				tostring(track.Name), tostring(track.Animation and track.Animation.Name), killerPlayer.Name, distance))
		end
		F.fireFromAnimation(myChar, killerChar, killerPlayer, record)
		return true
	end

	function F.fireFromAnimation(myChar, killerChar, killerPlayer, record)
		S._parryDispatchPending = true
		record.Fired = true
		local entry = F.registry.EntryFor(killerChar)
		local function run()
			local ok, fired = pcall(function()
				if D.lifecycle.Unloaded then
					return false
				elseif S.AutoParryEnabled then
					if LocalPlayer.Character ~= myChar then
						return false
					elseif killerPlayer.Character ~= killerChar then
						return false
					elseif not helpers.CanParryInRound(myChar) then
						return false
					end
				else
					return false
				end
				if entry then
					if not entry.Active then
						return false
					end
				end
				if record.Ability then
					if S.ParryKillerAbilities then
						if not S.ParryKillerAbilities[record.Ability] then
							return false
						end
					else
						return false
					end
				end
				local killerRoot, myRoot = killerChar:FindFirstChild("HumanoidRootPart"), myChar:FindFirstChild("HumanoidRootPart")
				if not killerRoot or not myRoot then
					return false
				end
				local distance = (killerRoot.Position - myRoot.Position).Magnitude
				if distance > S.AutoParryDistance then
					return false
				end
				if S.FakeHitGuardEnabled ~= false then
					if not F.fakeHitGuard(killerPlayer, killerRoot, myRoot, tick(), distance) then
						return false
					end
				end
				if not F.hasClearLine(myRoot, killerRoot, myChar, killerChar) then
					return false
				end
				if S.BehindMode == 2 and F.isBehindMe(myRoot, killerRoot) then
					local p, k = myRoot.Position, killerRoot.Position
					myRoot.CFrame = CFrame.lookAt(p, Vector3.new(k.X, p.Y, k.Z))
				end
				return helpers.TriggerParry(killerRoot and killerRoot.Position)
			end)
			S._parryDispatchPending = false
			if ok then
				if fired ~= true then
					record.Fired = false
					return
				end
			else
				record.Fired = false
				return
			end
			local now = tick()
			S._lastEventParry = now
			_G.LastParryExecuted = now
		end
		if D.isMobile then
			task.defer(run)
		else
			run()
		end
	end

	function F.refreshKillerCache()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		S._cachedMyRoot = root
		S._cachedIsSurvivor = D.getRole() == "Survivor"
		S._cachedHasDagger = char and char:FindFirstChild("Parrying Dagger") ~= nil or false
		if root then
			if not S._cachedIsSurvivor then
				S._cachedKillerData = {}
				return
			end
		else
			S._cachedKillerData = {}
			return
		end
		local killers = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				if D.isKiller(player) then
					if player.Character then
						local killerChar = player.Character
						local killerRoot = killerChar:FindFirstChild("HumanoidRootPart")
						if killerRoot then
							F.relativeVelocity(killerRoot, root, tick())
							killers[player.Name] = { char = killerChar, killerType = D.detectKillerType(killerChar) }
						end
					end
				end
			end
		end
		S._cachedKillerData = killers
	end

	function F.preflight()
		if S.AutoParryEnabled then
			if S._parryDispatchPending then
				return nil
			elseif not helpers.CanParryInRound() then
				return nil
			end
		else
			return nil
		end
		if helpers.IsInVaultOrPalletTransition() then
			return nil
		elseif D.getRole() ~= "Survivor" then
			return nil
		elseif not F.parryReady() then
			return nil
		end
		local now, char = tick(), LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			if not char:FindFirstChild("Parrying Dagger") then
				return nil
			end
		else
			return nil
		end
		local ok, ping = pcall(LocalPlayer.GetNetworkPing, LocalPlayer)
		ping = ok and type(ping) == "number" and ping or 0
		timing.netLead = math.clamp(ping * 0.5, 0, 0.1)
		timing.historyGrace = math.clamp(ping + 0.05, 0.05, 0.3)
		timing.lunge = math.clamp(ping + 0.08, 0.1, 0.3)
		F.recordPosition(char, root, now)
		return char, root, now
	end

	function F.scan()
		for track, record in pairs(trackStates) do
			if not track.IsPlaying then
				if S.OnTrackEnd then
					S.OnTrackEnd(record)
				end
				trackStates[track] = nil
			end
		end
		local myChar, myRoot, now = F.preflight()
		if not myChar then
			return
		end
		for _, player in ipairs(Players:GetPlayers()) do
			local killerChar = player ~= LocalPlayer and D.isKiller(player) and player.Character
			local killerRoot = killerChar and killerChar:FindFirstChild("HumanoidRootPart")
			local humanoid = killerRoot and killerChar:FindFirstChildOfClass("Humanoid")
			local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
			if animator and (killerRoot.Position - myRoot.Position).Magnitude <= S.AutoParryDistance then
				local conn = S._killerAnimConns[player.Name]
				if conn and conn.char == killerChar and conn.FixedMelee then
					for track in pairs(conn.Tracks) do
						if track.IsPlaying then
							if F.decide(track, killerChar, player, myChar, myRoot, now) then
								return
							end
						else
							conn.Tracks[track] = nil
						end
					end
				else
					for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
						if F.decide(track, killerChar, player, myChar, myRoot, now) then
							return
						end
					end
				end
			end
		end
	end

	function F.step(hooks)
		hooks = hooks or F.hooks
		if not S.AutoParryEnabled or not helpers.CanParryInRound() then
			hooks.disconnectAll()
			hooks.setNetListener(false)
			table.clear(velocityCache)
			S._cachedKillerData = {}
			S._cachedIsSurvivor = false
			S._cachedHasDagger = false
			return
		end
		pcall(F.refreshKillerCache)
		if tick() - S._lastConnManage >= 0.3 then
			S._lastConnManage = tick()
			pcall(hooks.manageConnections)
			pcall(hooks.setNetListener, true)
			if S._cachedHasDagger then
				pcall(helpers.GetParryClient)
			end
		end
		F.scan()
	end

	F.callbacks = {}
	function F.callbacks.AutoParry(v)
		S.AutoParryEnabled = v
		if v then
			if not S.ToF_SilentAim then
				local found = false
				pcall(function()
					local remotes = D.ReplicatedStorage:FindFirstChild("Remotes")
					local items = remotes and remotes:FindFirstChild("Items")
					local dagger = items and items:FindFirstChild("Parrying Dagger")
					if dagger and dagger:FindFirstChild("parry") then
						found = true
					end
				end)
				if found then
					D.Library:Notify("auto parry: enabled", 2)
				end
			end
		end
	end
	function F.callbacks.ParryRadiusFillColor(v) S.ParryRadiusFillColor = v end
	function F.callbacks.ParryRadiusOutlineColor(v) S.ParryRadiusOutlineColor = v end
	function F.callbacks.AutoParryDistance(v) S.AutoParryDistance = v end
	function F.callbacks.AutoParryMode(v)
		S.AutoParryMode = v
		D.Library:Notify("parry mode: " .. v, 2)
	end
	function F.callbacks.FakeHitGuard(v) S.FakeHitGuardEnabled = v end
	function F.callbacks.FaceKillerCheck(v)
		S.FaceKillerCheck = v
		local sensitivity = D.Options and D.Options.FaceKillerSensitivity
		if sensitivity then
			sensitivity:SetVisible(v)
		end
	end
	function F.callbacks.FaceKillerSensitivity(v) S.FaceKillerSensitivity = v end
	function F.callbacks.FaceKillerColorTransparency()
		S.FaceKillerTransparency = D.Options.FaceKillerColor.Transparency
	end
	function F.callbacks.ParryRadiusFillTransparency()
		S.ParryRadiusFillTransparency = D.Options.ParryRadiusFillColor.Transparency
	end
	function F.callbacks.ParryRadiusOutlineTransparency()
		S.ParryRadiusOutlineTransparency = D.Options.ParryRadiusOutlineColor.Transparency
	end
	function F.callbacks.FakeParry(v)
		S.FakeParryEnabled = v
		if v then
			D.Library:Notify("fake parry: on (press keybind to trigger)", 2)
		else
			helpers.StopFakeParry()
			D.Library:Notify("fake parry: off", 2)
		end
	end
	function F.callbacks.FakeParryKey(pressed)
		if S.FakeParryEnabled and pressed then
			if helpers.FakeParry then
				helpers.FakeParry()
			end
		end
	end
	function F.callbacks.ParryKillerAbility(value)
		local chosen = {}
		if type(value) == "table" then
			for key, entry in pairs(value) do
				if type(key) == "number" and entry then
					if type(entry) == "string" then
						chosen[entry] = true
					end
				elseif entry then
					if type(key) == "string" then
						chosen[key] = true
					end
				end
			end
		end
		S.ParryKillerAbilities = {
			Killer = chosen.Jeff == true,
			Hidden = chosen.Hidden == true,
			Masked = chosen.Masked == true,
			Abysswalker = chosen.Abysswalker == true,
		}
		if S._RefreshParryAbilityTracks then
			S._RefreshParryAbilityTracks()
		end
	end

	for _, install in ipairs(M.Installers) do
		install(F, D)
	end

	return F
end



M.KillerAttributeNames = { "Butcher", "Veil", "Abysswalker", "Slasher", "Masked", "Cure", "Stalker", "Hidden", "Killer" }
M.IgnoredAnimationNames = { "wipe", "wallhit", "parried", "stun", "recover", "break", "idle", "equip", "vault", "walk", "run" }

table.insert(M.Installers, function(F, D)
	local S = D.settings
	local helpers = D.helpers
	local Players = D.Players
	local LocalPlayer = D.LocalPlayer
	local trackStates = F.trackStates
	local registry = F.registry

	local function detect(char)
		local RS = D.ReplicatedStorage
		local killers = RS:FindFirstChild("Killers")
		local morphed = char:GetAttribute("MorphedKiller")
		if type(morphed) == "string" and killers and killers:FindFirstChild(morphed) then
			return morphed
		end
		for _, name in ipairs(M.KillerAttributeNames) do
			if char:GetAttribute(name) == true then
				return name
			end
		end
		local owner = Players:GetPlayerFromCharacter(char)
		local selected = owner and owner:GetAttribute("SelectedKiller")
		if type(selected) == "string" and killers then
			if killers:FindFirstChild(selected) and killers[selected]:FindFirstChild("Frame") then
				return selected
			end
		end
		if char:GetAttribute("Butcher") == true then
			return "Butcher"
		end
		if char:GetAttribute("spearmode") ~= nil then
			return "Veil"
		elseif char:GetAttribute("Spears") ~= nil then
			return "Veil"
		elseif char:GetAttribute("BloodBetweenWorlds") ~= nil then
			return "Veil"
		elseif char:GetAttribute("Mask") ~= nil then
			return "Masked"
		elseif char:GetAttribute("Wep") ~= nil then
			return "Masked"
		elseif char:GetAttribute("oneshot") ~= nil then
			return "Masked"
		end
		local lowered = char.Name:lower()
		if char:GetAttribute("Hidden") ~= nil then
			if char:GetAttribute("IsStunned") ~= nil and char:GetAttribute("isMoving") ~= nil then
				if lowered:find("stalk", 1, true) then
					return "Stalker"
				end
				return "Hidden"
			end
			return "Stalker"
		end
		local byName = {
			{ "abyss", "Abysswalker" }, { "veil", "Veil" }, { "mask", "Masked" }, { "hidden", "Hidden" },
			{ "stalk", "Stalker" }, { "jason", "Slasher" }, { "slasher", "Slasher" }, { "jeff", "Killer" },
			{ "mayer", "Mayers" }, { "cure", "Cure" }, { "butcher", "Butcher" },
		}
		for _, pair in ipairs(byName) do
			if lowered:find(pair[1], 1, true) then
				return pair[2]
			end
		end
		local ownerNow = Players:GetPlayerFromCharacter(char)
		if ownerNow then
			local pick = tostring(ownerNow:GetAttribute("SelectedKiller") or ""):lower()
			local selectedByName = {
				{ "jason", "Slasher" }, { "slasher", "Slasher" }, { "jeff", "Killer" },
			}
			for _, pair in ipairs(selectedByName) do
				if pick:find(pair[1], 1, true) then
					return pair[2]
				end
			end
			if pick == "killer" then
				return "Killer"
			end
			local rest = {
				{ "veil", "Veil" }, { "mask", "Masked" }, { "stalk", "Stalker" }, { "hidden", "Hidden" },
				{ "abyss", "Abysswalker" }, { "mayer", "Mayers" }, { "cure", "Cure" }, { "butcher", "Butcher" },
			}
			for _, pair in ipairs(rest) do
				if pick:find(pair[1], 1, true) then
					return pair[2]
				end
			end
		end
		return "Unknown"
	end

	function F.detectKillerType(char)
		if not char then
			return "Unknown"
		end
		local ok, result = pcall(detect, char)
		if ok and result then
			return result
		end
		return "Unknown"
	end
	D.detectKillerType = D.detectKillerType or F.detectKillerType

	registry.IgnoredNames = M.IgnoredAnimationNames

	function registry.Kind(name)
		local lowered = tostring(name or ""):lower()
		if lowered:find("vm", 1, true) then
			return nil
		elseif lowered:find("firstperson", 1, true) then
			return nil
		end
		for _, ignored in ipairs(registry.IgnoredNames) do
			if lowered:find(ignored, 1, true) then
				return nil
			end
		end
		if lowered:find("lunge", 1, true) or lowered:find("charge", 1, true) then
			return "hold"
		elseif lowered:find("attack", 1, true) or lowered:find("swing", 1, true) or lowered:find("slash", 1, true) then
			return "swing"
		end
		return nil
	end

	function registry.Observe(entry, instance)
		if entry.FixedMelee then
			return
		end
		if instance.Name ~= "Animations" and instance:IsA("Animation") then
			local id = F.normalizeAnimationId(instance.AnimationId)
			local kind = registry.Kind(instance.Name)
			if id and kind then
				entry.Catalog[id] = kind
			end
		end
	end

	function registry.CatalogReady(entry)
		local humanoid = entry.char:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
		if not animator then
			return
		end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local record = trackStates[track]
			if record and not record.Kind then
				trackStates[track] = nil
			end
		end
	end

	function F.refreshAbilityTracks()
		for track, record in pairs(trackStates) do
			local animation = track.Animation
			if animation then
				local id = F.normalizeAnimationId(animation.AnimationId)
				if id and M.AbilityByAnimationId[id] and not record.Fired then
					trackStates[track] = nil
				end
			end
		end
	end

	function F.onAnimationPlayed(track, char, player)
		trackStates[track] = nil
		if player.Character ~= char then
			return
		end
		local id = track.Animation and F.normalizeAnimationId(tostring(track.Animation.AnimationId or ""))
		local entry = S._killerAnimConns[player.Name]
		if entry and entry.FixedMelee then
			if F.classifyAttack(track, "Butcher", char) then
				entry.Tracks[track] = true
			end
		end
		if id and S._LungeHoldAnimIDs[id] or (track.Name or ""):lower():find("lungehold", 1, true) then
			S._killerLungeState[player.Name] = tick()
		end
		local myChar, myRoot, now = F.preflight()
		if not myChar then
			return
		end
		F.decide(track, char, player, myChar, myRoot, now)
	end

	function F.connectKiller(player)
		local conns = S._killerAnimConns
		if conns[player.Name] then
			return
		end
		local char = player.Character
		if not char then
			return
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return
		end
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then
			return
		end
		local connection = animator.AnimationPlayed:Connect(function(track)
			pcall(F.onAnimationPlayed, track, char, player)
		end)
		local entry = {
			conn = connection,
			char = char,
			Player = player,
			Active = true,
			Catalog = {},
			Sources = setmetatable({}, { __mode = "k" }),
			Extra = {},
			FixedMelee = D.detectKillerType(char) == "Butcher",
			Tracks = {},
		}
		conns[player.Name] = entry
		if entry.FixedMelee then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				if F.classifyAttack(track, "Butcher", char) then
					entry.Tracks[track] = true
				end
			end
		else
			for _, descendant in ipairs(char:GetDescendants()) do
				registry.Observe(entry, descendant)
			end
			entry.Extra[1] = char.DescendantAdded:Connect(function(descendant)
				registry.Observe(entry, descendant)
			end)
		end
	end

	function F.disconnectKiller(name)
		local entry = S._killerAnimConns[name]
		if entry then
			entry.Active = false
			for _, connection in ipairs(entry.Extra) do
				connection:Disconnect()
			end
			pcall(function()
				entry.conn:Disconnect()
			end)
			S._killerAnimConns[name] = nil
		end
	end

	function F.disconnectAll()
		local names = {}
		for name in pairs(S._killerAnimConns) do
			table.insert(names, name)
		end
		for _, name in ipairs(names) do
			F.disconnectKiller(name)
		end
	end

	function F.manageConnections()
		if not (S.AutoParryEnabled and helpers.CanParryInRound()) then
			F.disconnectAll()
			return
		end
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then
			F.disconnectAll()
			return
		end
		if D.getRole() ~= "Survivor" then
			F.disconnectAll()
			return
		end
		local near = {}
		local range = S.AutoParryDistance + S._LUNGE_EXTRA_RANGE + 10
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and D.isKiller(player) then
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root and (root.Position - myRoot.Position).Magnitude <= range then
					near[player.Name] = true
				end
			end
		end
		local stale = {}
		for name, entry in pairs(S._killerAnimConns) do
			if near[name] then
				local player = Players:FindFirstChild(name)
				if player and entry.char ~= player.Character then
					table.insert(stale, name)
				end
			else
				table.insert(stale, name)
			end
		end
		for _, name in ipairs(stale) do
			F.disconnectKiller(name)
		end
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and D.isKiller(player) and near[player.Name] and not S._killerAnimConns[player.Name] then
				F.connectKiller(player)
			end
		end
	end

	local netConnection = nil
	function F.setNetListener(enable)
		if not enable then
			if netConnection then
				netConnection:Disconnect()
			end
			netConnection = nil
			table.clear(F.netStates)
			return
		end
		if netConnection and netConnection.Connected then
			return
		end
		local remotes = D.ReplicatedStorage:FindFirstChild("Remotes")
		local mechanics = remotes and remotes:FindFirstChild("Mechanics")
		local remote = mechanics and mechanics:FindFirstChild("SnapshotRemote")
		if remote and remote:IsA("RemoteEvent") then
			netConnection = remote.OnClientEvent:Connect(F.ingestNetBuffer)
		end
	end
	F.stopServerPoseTracking = function() F.setNetListener(false) end

	F.hooks = {
		disconnectAll = F.disconnectAll,
		setNetListener = F.setNetListener,
		manageConnections = F.manageConnections,
	}
end)


table.insert(M.Installers, function(F, D)
	local S = D.settings
	local LocalPlayer = D.LocalPlayer
	local Players = D.Players
	local helpers = D.helpers

	function F.isParryClient(candidate, character)
		if type(candidate) ~= "table" then
			return false
		end
		if rawget(candidate, "player") ~= LocalPlayer then
			return false
		end
		if rawget(candidate, "character") ~= character then
			return false
		end
		local tool = rawget(candidate, "tool")
		if typeof(tool) ~= "Instance" or not tool:IsDescendantOf(character) then
			return false
		end
		if typeof(rawget(candidate, "parryEvent")) ~= "Instance" then
			return false
		end
		if type(candidate.Parry) ~= "function" then
			return false
		end
		return type(candidate.CanUse) == "function"
	end

	local clientState = {}
	local nextScan = 0
	F.clientState = clientState

	function F.getParryClient()
		local character = LocalPlayer.Character
		if not character then
			return nil
		end
		local cached = clientState.Client
		if cached and F.isParryClient(cached, character) then
			return cached
		end
		clientState.Client = nil
		local now = os.clock()
		if type(getgc) ~= "function" then
			return nil
		end
		-- tanpa dagger tidak ada client: jangan scan (hemat lag) dan mulai lagi begitu dagger muncul
		local dagger = character:FindFirstChild("Parrying Dagger")
		if not dagger then
			clientState.ScanTool = nil
			return nil
		end
		if clientState.ScanTool ~= dagger then
			clientState.ScanTool, clientState.ScanFails, nextScan = dagger, 0, 0
		end
		if now < nextScan then
			return nil
		end
		-- dulu tiap 1 dtk selama client tidak ketemu (mis. saat ult) -> patah-patah. Sekarang 2, 4, 8, lalu 15 dtk.
		clientState.ScanFails = (clientState.ScanFails or 0) + 1
		nextScan = now + math.min(6, 2 ^ (clientState.ScanFails - 1))
		local ok, objects = pcall(getgc, true)
		if not ok or type(objects) ~= "table" then
			return nil
		end
		for _, object in pairs(objects) do
			if type(object) == "table" and rawget(object, "parryResult") ~= nil and F.isParryClient(object, character) then
				clientState.Client = object
				clientState.ScanFails = 0
				return object
			end
		end
		return nil
	end

	function F.lookVector(position)
		return function(state)
			local root = state.rootPart
			if not root then
				return
			end
			if not root.Parent then
				return
			end
			local direction = Vector3.new(position.X - root.Position.X, 0, position.Z - root.Position.Z)
			if direction.Magnitude <= 0 then
				return
			end
			local unit = direction.Unit
			state.faceToken = (state.faceToken or 0) + 1
			local token = state.faceToken
			local tween = (D.TweenService or game:GetService("TweenService")):Create(
				root,
				TweenInfo.new(0.2, Enum.EasingStyle.Linear),
				{ CFrame = CFrame.lookAt(root.Position, root.Position + unit) }
			)
			state.faceTween = tween
			tween:Play()
			tween.Completed:Connect(function()
				if state.faceToken ~= token then
					return
				end
				if state.humanoid and state.humanoid.Parent then
					state.humanoid.AutoRotate = true
					local started = tick()
					local connection
					connection = (D.RunService or game:GetService("RunService")).Heartbeat:Connect(function()
						if state.faceToken ~= token then
							connection:Disconnect()
							return
						elseif tick() - started >= (state.lockDuration or 0.8) then
							connection:Disconnect()
							return
						elseif not root.Parent then
							connection:Disconnect()
							return
						end
						root.CFrame = CFrame.lookAt(root.Position, root.Position + unit)
					end)
				end
			end)
		end
	end
	D.lookVector = D.lookVector or F.lookVector

	function F.applyNativeParrySlow()
		local state = S
		if not state then
			return
		end
		if state.SurvivorNoSlowdownEnabled then
			return
		end
		if state.FakeKnockEnabled then
			return
		end
		if state._setSpeedLock and state._clearSpeedLock then
			if state._isSpeedLocked and state._isSpeedLocked() then
				return
			end
			local token = (state._parrySlowToken or 0) + 1
			state._parrySlowToken = token
			state._setSpeedLock(0)
			task.delay(1, function()
				if state._parrySlowToken ~= token then
					return
				end
				if state._speedLockTarget ~= 0 then
					return
				end
				state._clearSpeedLock()
			end)
		end
	end

	function F.isInVaultOrPalletTransition()
		local character = Players.LocalPlayer.Character
		if not character then
			return false
		end
		local interact = character:FindFirstChild("CheckInterractable")
		if interact then
			if interact:GetAttribute("isVaulting") then
				return true
			end
			if interact:GetAttribute("isSliding") then
				return true
			end
			if interact:GetAttribute("isDroppingPallet") then
				return true
			end
		end
		if character:GetAttribute("isVaulting") then
			return true
		elseif character:GetAttribute("Vaulting") then
			return true
		end
		if character:GetAttribute("isSliding") then
			return true
		elseif character:GetAttribute("Sliding") then
			return true
		end
		if character:GetAttribute("isDroppingPallet") then
			return true
		elseif character:GetAttribute("DroppingPallet") then
			return true
		end
		return false
	end

	function F.isDoingAction()
		local character = Players.LocalPlayer.Character
		if not character then
			return false
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		if not root then
			return false
		end
		local tagged = false
		pcall(function()
			tagged = game:GetService("CollectionService"):HasTag(root, "doing action")
		end)
		if tagged then
			return true
		end
		if character:GetAttribute("IsCarried") then
			return true
		elseif character:GetAttribute("IsHooked") then
			return true
		end
		if character:GetAttribute("Interacting") then
			return true
		end
		if character:GetAttribute("IsBeingHealed") then
			return true
		elseif character:GetAttribute("Healing") then
			return true
		end
		local interact = character:FindFirstChild("CheckInterractable")
		if interact then
			for _, name in ipairs({ "isVaulting", "isSliding", "isDroppingPallet", "isRepairing", "isHealing", "isUnhooking", "isExiting" }) do
				if interact:GetAttribute(name) then
					return true
				end
			end
		end
		return false
	end
end)


M.ParrySkinAnimations = {
	Default = "rbxassetid://110355011987939",
	Bloodshield = "rbxassetid://75939529748815",
	Enten = "rbxassetid://127096285501517",
	Feedbacker = "rbxassetid://126894569253341",
	StopWatch = "rbxassetid://81793464499285",
	Fih = "rbxassetid://123307242865945",
}

table.insert(M.Installers, function(F, D)
	local LocalPlayer = D.LocalPlayer
	local helpers = D.helpers

	local fake = { track = nil, connection = nil }
	F.fakeParryState = fake

	function F.stopFakeParry()
		local connection = fake.connection
		if connection then
			connection:Disconnect()
			fake.connection = nil
		end
		local track = fake.track
		if track then
			fake.track = nil
			pcall(function()
				track:Stop()
				track:Destroy()
			end)
		end
	end

	function F.fakeParry()
		local character = LocalPlayer.Character
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return
		end
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then
			return
		end
		if humanoid.Health <= 0 then
			return
		end
		if character:GetAttribute("Knocked") then
			return
		end
		if character:GetAttribute("IsKnocked") then
			return
		end
		if character:GetAttribute("IsCarried") then
			return
		end
		if character:GetAttribute("IsHooked") then
			return
		end

		helpers.StopFakeParry()
		local animation = Instance.new("Animation")
		local client = helpers.GetParryClient()

		local digits = nil
		if client then
			digits = tostring(rawget(client, "animationId") or ""):match("%d+")
		end
		if digits then
			animation.AnimationId = "rbxassetid://" .. digits
		else
			local skins = M.ParrySkinAnimations
			local skin = LocalPlayer:GetAttribute("EquippedSkin_Parrying_Dagger")
			animation.AnimationId = skins[skin] or skins.Default
		end

		local ok, track = pcall(function()
			return animator:LoadAnimation(animation)
		end)
		animation:Destroy()
		if not ok then
			warn("[Parry Guard] Fake Parry: " .. tostring(track))
			return
		end
		fake.track = track
		track.Priority = Enum.AnimationPriority.Action
		track.Looped = false
		fake.connection = track.Stopped:Connect(function()
			if fake.track == track then
				helpers.StopFakeParry()
			end
		end)
		track:Play()
	end

	function F.hookCharacterRemoving(onUnload)
		local connection = LocalPlayer.CharacterRemoving:Connect(helpers.StopFakeParry)
		if onUnload then
			onUnload(function()
				connection:Disconnect()
				helpers.StopFakeParry()
			end)
		end
		return connection
	end
end)


M.Visuals = {
	FolderName = "RickParryGuardVisuals",
	DashLength = 1,
	DashGap = 0.7,
	LineThickness = 0.06,
	LineWidth = 0.12,
	FadeTime = 0.3,
	GroundDepth = 20,
	FilterRefreshInterval = 0.5,
	FacePadding = 5,
}

table.insert(M.Installers, function(F, D)
	local S = D.settings
	local helpers = D.helpers
	local Players = D.Players
	local LocalPlayer = D.LocalPlayer
	local V = M.Visuals
	local TAU = 6.283185307179586
	local HALF_PI = 1.5707963267948966
	local ALMOST_PI = 3.1405926535897932

	local ring = { Folder = nil, Radius = nil, Faces = {}, Seen = {}, LastUpdate = nil, FilterRefresh = 0 }
	F.ringState = ring
	local groundParams
	local function getGroundParams()
		if not groundParams then
			groundParams = RaycastParams.new()
			groundParams.FilterType = Enum.RaycastFilterType.Exclude
		end
		return groundParams
	end
	local fillRotation

	function F.newRingRecord()
		return { Parts = {}, Sizes = {}, Frames = {}, Moving = {}, Progress = 0 }
	end

	function F.destroyRingRecord(record)
		for _, part in ipairs(record.Parts) do
			part:Destroy()
		end
		if record.Fill then
			record.Fill:Destroy()
		end
	end

	function F.destroyVisuals()
		if ring.Folder then
			pcall(function()
				ring.Folder:Destroy()
			end)
		end
		ring.Folder = nil
		ring.Radius = nil
		ring.LastUpdate = nil
		table.clear(ring.Faces)
	end

	function F.makeRingPart(shape)
		local folder = ring.Folder
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = V.FolderName
			folder.Parent = workspace
			ring.Folder = folder
			ring.FilterRefresh = 0
		end
		local part = Instance.new("Part")
		part.Shape = shape or Enum.PartType.Block
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Transparency = 1
		part.Parent = folder
		return part
	end

	function F.groundHeight(position)
		local params = getGroundParams()
		local ignore = params.FilterDescendantsInstances
		local original, hit = #ignore, nil
		for _ = 1, 6 do
			hit = workspace:Raycast(position, Vector3.new(0, -V.GroundDepth, 0), params)
			if not hit then break end
			local node, pallet = hit.Instance, nil
			while node and node ~= workspace do
				if string.find(string.lower(node.Name), "pallet", 1, true) then pallet = node end
				node = node.Parent
			end
			if not pallet then break end
			-- tembus pallet, cari lantai di bawahnya
			table.insert(ignore, pallet)
			params.FilterDescendantsInstances = ignore
		end
		if #ignore > original then
			while #ignore > original do table.remove(ignore) end
			params.FilterDescendantsInstances = ignore
		end
		return hit and hit.Position.Y or position.Y - 3
	end

	local function addSegment(layout, x, z, dirX, dirZ, length)
		local index = #layout + 1
		local segment = { X = x, Z = z, Length = length }
		segment.Rotation, layout[index] = CFrame.Angles(0, -math.atan2(dirZ, dirX), 0), segment
	end
	F.addSegment = addSegment

	function F.dashLine(layout, x0, z0, x1, z1)
		local dx, dz = x1 - x0, z1 - z0
		local length = math.sqrt(dx * dx + dz * dz)
		if length < 0.05 then
			return
		end
		local count = math.max(1, math.floor((length + V.DashGap) / (V.DashLength + V.DashGap) + 0.5))
		local dash = length * V.DashLength / (count * V.DashLength + (count - 1) * V.DashGap)
		local step = dash * (V.DashLength + V.DashGap) / V.DashLength
		for index = 0, count - 1 do
			local t = (index * step + dash * 0.5) / length
			addSegment(layout, x0 + dx * t, z0 + dz * t, dx, dz, dash)
		end
	end

	function F.dashArc(layout, radius, a0, a1, closed)
		local sweep = a1 - a0
		local length = radius * math.abs(sweep)
		if length < 0.05 then
			return
		end
		local count, spacing, dashAngle
		if closed then
			count = math.max(8, math.floor(length / (V.DashLength + V.DashGap) + 0.5))
			spacing = sweep / count
			dashAngle = spacing * V.DashLength / (V.DashLength + V.DashGap)
		else
			count = math.max(1, math.floor((length + V.DashGap) / (V.DashLength + V.DashGap) + 0.5))
			dashAngle = sweep * V.DashLength / (count * V.DashLength + (count - 1) * V.DashGap)
			spacing = dashAngle * (V.DashLength + V.DashGap) / V.DashLength
		end
		local chord = 2 * radius * math.sin(math.abs(dashAngle) / 2)
		local inner = radius * math.cos(dashAngle / 2)
		for index = 0, count - 1 do
			local angle = a0 + index * spacing + dashAngle / 2
			local c, s = math.cos(angle), math.sin(angle)
			addSegment(layout, c * inner, s * inner, -s, c, chord)
		end
	end

	function F.easeProgress(record, fadingIn, dt)
		record.Progress = math.clamp(record.Progress + (fadingIn and dt or -dt) / V.FadeTime, 0, 1)
		local left = 1 - record.Progress
		return 1 - left * left * left
	end

	function F.drawRing(record, layout, origin, scale, color, transparency)
		local parts, sizes, frames, moving, wanted = record.Parts, record.Sizes, record.Frames, record.Moving, #layout
		local restyle = record.Count ~= wanted or record.Color ~= color or record.Transparency ~= transparency
		if record.Count ~= wanted then
			local first = #parts + 1
			for index = first, wanted do
				parts[index] = F.makeRingPart()
			end
			table.clear(moving)
			table.clear(frames)
			for index = 1, wanted do
				moving[index] = parts[index]
			end
			for index = wanted + 1, #parts do
				parts[index].Transparency = 1
			end
		end
		for index = 1, wanted do
			local segment = layout[index]
			local length = segment.Length * scale
			if sizes[index] ~= length then
				sizes[index] = length
				parts[index].Size = Vector3.new(length, V.LineThickness, V.LineWidth)
			end
			frames[index] = origin * CFrame.new(segment.X * scale, 0, segment.Z * scale) * segment.Rotation
			if restyle then
				parts[index].Color = color
				parts[index].Transparency = transparency
			end
		end
		record.Count = wanted
		record.Color = color
		record.Transparency = transparency
		if wanted > 0 then
			workspace:BulkMoveTo(moving, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end

	function F.updateFaceCone(record, player, character, root, near, dt)
		local fade = F.easeProgress(record, near, dt)
		if record.Progress <= 0 then
			return false
		end
		local reach = S._ParryHitReach or 6
		local sensitivity = math.clamp(S.FaceKillerSensitivity or 0.5, -1, 1)
		if record.LayoutRange ~= reach or record.LayoutSensitivity ~= sensitivity then
			-- gambar cone selebar yang dipakai deteksi: sudut + toleransi FacingReach stud
			local layout, angle = {}, math.acos(sensitivity) + math.asin(math.min(M.FacingReach / reach, 1))
			if angle >= ALMOST_PI then
				F.dashArc(layout, reach, 0, TAU, true)
			else
				local from, to = -HALF_PI - angle, -HALF_PI + angle
				F.dashLine(layout, 0, 0, math.cos(from) * reach, math.sin(from) * reach)
				F.dashArc(layout, reach, from, to, false)
				F.dashLine(layout, math.cos(to) * reach, math.sin(to) * reach, 0, 0)
			end
			record.Layout = layout
			record.LayoutRange = reach
			record.LayoutSensitivity = sensitivity
		end
		local look = root.CFrame.LookVector
		if S._KillerAim then
			local _, aimed = S._KillerAim(player, character, root)
			look = aimed or look
		end
		local yaw = math.atan2(look.X, look.Z)
		record.Yaw = record.Yaw and record.Yaw + ((yaw - record.Yaw + 3.141592653589793) % TAU - 3.141592653589793) * (1 - math.exp(-25 * dt))
			or yaw
		local position = root.Position
		local floorY = F.groundHeight(position)
		-- tinggi dihaluskan supaya cone tidak meloncat
		if record.GroundY and math.abs(floorY - record.GroundY) < 6 then
			floorY = record.GroundY + (floorY - record.GroundY) * 0.2
		end
		record.GroundY = floorY
		local origin = CFrame.new(position.X, floorY + 0.06, position.Z) * CFrame.Angles(0, record.Yaw + 3.141592653589793, 0)
		F.drawRing(record, record.Layout, origin, 1, S.FaceKillerColor, 1 - (1 - (S.FaceKillerTransparency or 0)) * fade)
		return true
	end

	function F.updateParryRadius()
		local now = tick()
		local dt = math.clamp(now - (ring.LastUpdate or now), 0, 0.1)
		ring.LastUpdate = now
		if ring.Folder then
			if not ring.Folder.Parent then
				F.destroyVisuals()
			end
		end
		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local active, radius = S.AutoParryEnabled and root ~= nil and helpers.CanParryInRound() and D.getRole() == "Survivor", ring.Radius
		if active then
		elseif radius then
			if not root then
				if radius then
					F.destroyVisuals()
				end
				return
			end
		else
			if radius then
				F.destroyVisuals()
			end
			return
		end
		if radius then
		else
			radius = F.newRingRecord()
			radius.Fill = F.makeRingPart(Enum.PartType.Cylinder)
			ring.Radius = radius
		end
		local fade = F.easeProgress(radius, active, dt)
		if radius.Progress <= 0 then
			if not active then
				F.destroyVisuals()
				return
			end
		end
		if now >= ring.FilterRefresh then
			ring.FilterRefresh = now + V.FilterRefreshInterval
			local filter = { ring.Folder }
			for _, player in ipairs(Players:GetPlayers()) do
				if player.Character then
					filter[#filter + 1] = player.Character
				end
			end
			getGroundParams().FilterDescendantsInstances = filter
		end
		local range = S.AutoParryDistance or 15
		if radius.LayoutRange ~= range then
			local layout = {}
			F.dashArc(layout, range, 0, TAU, true)
			radius.Layout = layout
			radius.LayoutRange = range
		end
		local shown = radius.ShownRange
		shown = shown and shown + (range - shown) * (1 - math.exp(-12 * dt)) or range
		radius.ShownRange = shown
		local scale, position = (0.35 + 0.65 * fade) * shown / range, root.Position
		local ground = F.groundHeight(position)
		F.drawRing(
			radius,
			radius.Layout,
			CFrame.new(position.X, ground + 0.05, position.Z),
			scale,
			S.ParryRadiusOutlineColor,
			1 - (1 - S.ParryRadiusOutlineTransparency) * fade
		)
		local fill, fillTransparency = radius.Fill, 1 - (1 - S.ParryRadiusFillTransparency) * fade
		if radius.FillTransparency ~= fillTransparency then
			radius.FillTransparency = fillTransparency
			fill.Transparency = fillTransparency
		end
		if fillTransparency < 1 then
			local diameter = range * 2 * scale
			if radius.FillDiameter ~= diameter then
				radius.FillDiameter = diameter
				fill.Size = Vector3.new(0.05, diameter, diameter)
			end
			if radius.FillColor ~= S.ParryRadiusFillColor then
				radius.FillColor = S.ParryRadiusFillColor
				fill.Color = S.ParryRadiusFillColor
			end
			fillRotation = fillRotation or CFrame.Angles(0, 0, HALF_PI)
			fill.CFrame = CFrame.new(position.X, ground + 0.04, position.Z) * fillRotation
		end
		local faces, seen = ring.Faces, ring.Seen
		table.clear(seen)
		local coneOn = active and S.FaceKillerCheck
		if coneOn or next(faces) then
			local reach = range * 2 + V.FacePadding
			for _, other in ipairs(Players:GetPlayers()) do
				local otherCharacter = other ~= LocalPlayer and D.isKiller(other) and other.Character
				local otherRoot = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
				if otherRoot then
					local record, near = faces[other], coneOn and (otherRoot.Position - position).Magnitude <= reach
					if near then
						if record then
							if record.Character ~= otherCharacter then
								F.destroyRingRecord(record)
								record = nil
							else
							end
						else
						end
					else
					end
					if near then
						if record then
						else
							local created = F.newRingRecord()
							created.Character = otherCharacter
							faces[other] = created
							record = created
						end
					else
					end
					if record then
						if F.updateFaceCone(record, other, otherCharacter, otherRoot, near, dt) then
							seen[other] = true
						end
					end
				end
			end
		end
		for player, record in pairs(faces) do
			if not seen[player] then
				F.destroyRingRecord(record)
				faces[player] = nil
			end
		end
	end
end)


M.Warning = {
	Size = 36,
	OutlineSize = 38,
	PulseSpeed = 10,
	LiftStuds = 2.2,
	LungeMemory = 1.5,
}

table.insert(M.Installers, function(F, D)
	local S = D.settings
	local Players = D.Players
	local LocalPlayer = D.LocalPlayer
	local W = M.Warning

	local main, outline = nil, nil
	F.warningDrawings = function()
		return main, outline
	end

	local function ensureDrawings()
		if main then
			return
		end
		outline = Drawing.new("Text")
		outline.Center = true
		outline.Outline = true
		outline.Font = 2
		outline.Size = W.OutlineSize
		outline.Color = Color3.new(0, 0, 0)
		outline.Text = "!"
		outline.Visible = false
		main = Drawing.new("Text")
		main.Center = true
		main.Outline = true
		main.Font = 2
		main.Size = W.Size
		main.Color = S.RadiusWarningColor
		main.Text = "!"
		main.Visible = false
	end

	local function hideDrawings()
		if main then
			main.Visible = false
			if outline then
				outline.Visible = false
			end
		else
			if outline then
				outline.Visible = false
			end
		end
	end

	function F.destroyWarning()
		if main then
			pcall(function()
				main:Remove()
			end)
			main = nil
			if outline then
				pcall(function()
					outline:Remove()
				end)
				outline = nil
			end
		else
			if outline then
				pcall(function()
					outline:Remove()
				end)
				outline = nil
			end
		end
	end

	function F.killerIsAttacking(character, name)
		local function scan()
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
			if not animator then
				return false
			end
			local found = false
			pcall(function()
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					if track.IsPlaying then
						local animation = track.Animation
						if animation then
							local id = S._ExtractAnimID and S._ExtractAnimID(tostring(animation.AnimationId or "")) or nil
							if id then
								if S._KnownAttackAnimIDs and S._KnownAttackAnimIDs[id] then
									found = true
									return
								end
								if S._LungeHoldAnimIDs and S._LungeHoldAnimIDs[id] then
									found = true
									return
								end
							end
							local lowered = (track.Name or ""):lower()
							if S._MatchesAttackName and S._MatchesAttackName(lowered) then
								found = true
								return
							end
						end
					end
				end
			end)
			return found
		end
		if name then
			local lunges = S._killerLungeState
			if lunges and lunges[name] then
				if not (tick() - lunges[name] < W.LungeMemory) then
					return scan()
				else
					return true
				end
			end
		end
		return scan()
	end

	function F.updateRadiusWarning()
		if not S.RadiusWarningEnabled then
			hideDrawings()
			return
		end
		if D.getRole() ~= "Survivor" then
			hideDrawings()
			return
		end
		local character = LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local head = character and (character:FindFirstChild("Head") or root)
		if root then
			if not head then
				hideDrawings()
				return
			end
		else
			hideDrawings()
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then
			hideDrawings()
			return
		end
		local range, threatened = (S.AutoParryDistance or 16) + (S._LUNGE_EXTRA_RANGE or 12), false
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and D.isKiller(player) and player.Character then
				local killerRoot = player.Character:FindFirstChild("HumanoidRootPart")
				if killerRoot then
					local distance = (killerRoot.Position - root.Position).Magnitude
					if distance <= range then
						local facing = false
						if S._IsKillerFacingPlayer then
							local ok, result = pcall(S._IsKillerFacingPlayer, killerRoot, root)
							facing = ok and result or false
						else
						end
						facing = F.killerIsAttacking(player.Character, player.Name) or facing
						if facing then
							threatened = true
							break
						end
					end
				end
			end
		end
		if not threatened then
			hideDrawings()
			return
		end
		ensureDrawings()
		local screen = camera:WorldToViewportPoint((head.CFrame * CFrame.new(0, W.LiftStuds, 0)).Position)
		if screen.Z <= 0 then
			hideDrawings()
			return
		end
		local size = W.Size * (1 + 0.12 * math.sin(tick() * W.PulseSpeed))
		main.Color = S.RadiusWarningColor
		main.Size = size
		main.Position = Vector2.new(screen.X, screen.Y - size)
		main.Visible = true
		outline.Size = size + 2
		outline.Position = Vector2.new(screen.X, screen.Y - size)
		outline.Visible = true
	end

	function F.heartbeat()
		local ok, err = pcall(F.step)
		if not ok then
			warn("[Parry Guard] AutoParry: " .. tostring(err))
		end
		if S._UpdateParryRadius then
			pcall(S._UpdateParryRadius)
		end
	end
end)


M.ParryHitReach = 6

table.insert(M.Installers, function(F, D)
	local S = D.settings
	local helpers = D.helpers

	function F.installHelpers(force)
		local implementations = {
			CanParryInRound = F.canParryInRound,
			IsDoingAction = F.isDoingAction,
			IsInVaultOrPalletTransition = F.isInVaultOrPalletTransition,
			GetParryClient = F.getParryClient,
			StopFakeParry = F.stopFakeParry,
			FakeParry = F.fakeParry,
			TriggerParry = F.triggerParry,
			_ApplyNativeParrySlow = F.applyNativeParrySlow,
		}
		for name, implementation in pairs(implementations) do
			if force or helpers[name] == nil then
				helpers[name] = implementation
			end
		end
	end

	function F.publish()
		S.AutoParryFn = F.step
		S._ExtractAnimID = F.normalizeAnimationId
		S._AutoParryIgnoreAnimIDs = M.IgnoredAnimationIds
		S._ParryAbilityAnimIDs = M.AbilityByAnimationId
		S._KnownAttackAnimIDs = M.KnownAttackAnimationIds
		S._MatchesAttackName = F.matchesAttackName
		S._ClassifyAttackTrack = F.classifyAttack
		S._DetectKillerType = F.detectKillerType
		S._DisconnectAllKillerAnims = F.disconnectAll
		S._StopServerPoseTracking = F.stopServerPoseTracking
		S._KillerAim = F.killerPose
		S._ParryHitReach = M.ParryHitReach
		S._UpdateParryCacheRef = F.refreshKillerCache
		S._RefreshParryAbilityTracks = F.refreshAbilityTracks
		S._IsKillerFacingPlayer = F.isKillerFacingPlayer
		S._UpdateParryRadius = F.updateParryRadius
		S._DestroyParryVisuals = F.destroyVisuals
		S._UpdateLungeIndicator = F.updateRadiusWarning
		S._DestroyLungeIndicator = F.destroyWarning
		return F
	end

	function F.unload()
		F.disconnectAll()
		F.setNetListener(false)
		F.stopFakeParry()
		F.destroyVisuals()
		F.destroyWarning()
	end
end)

return M

end)()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local G = (getgenv and getgenv()) or _G
if G.RickParryGuardStop then pcall(G.RickParryGuardStop) end

local settings = Engine.newState()
settings.ParryRadiusFillColor = Color3.fromRGB(255, 255, 255)
settings.ParryRadiusFillTransparency = 0.85
settings.ParryRadiusOutlineColor = Color3.fromRGB(170, 235, 255)
settings.ParryRadiusOutlineTransparency = 0.2
settings.FaceKillerColor = Color3.fromRGB(255, 255, 255)
settings.FaceKillerTransparency = 0.85
local FACE_SENSITIVITY = 0.08
settings.FaceKillerSensitivity = FACE_SENSITIVITY
settings.RadiusWarningColor = Color3.fromRGB(255, 80, 80)

local lifecycle = { Unloaded = false }
local D = {
	settings = settings,
	helpers = {},
	Players = Players,
	LocalPlayer = LocalPlayer,
	ReplicatedStorage = game:GetService("ReplicatedStorage"),
	RunService = RunService,
	TweenService = game:GetService("TweenService"),
	lifecycle = lifecycle,
	Library = { Notify = function(_, message) print("[Parry Guard] " .. tostring(message)) end },
	isKiller = function(player) return isKiller(player) end,
	isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled,
	getRole = function()
		local team = LocalPlayer.Team
		return (team and team.Name:lower() == "survivors") and "Survivor" or "Killer"
	end,
}
local F = Engine.new(D)
D.lookVector = F.lookVector
F.installHelpers()
F.publish()
F.updateParryRadius = function() end
settings._UpdateParryRadius = nil -- heartbeat masih memegang fungsi aslinya: putuskan
pcall(F.destroyVisuals)

local ABILITIES = { Killer = "Jeff", Hidden = "Hidden", Masked = "Masked", Abysswalker = "Abysswalker" }
local abilityState = nil
local function syncAbilities()
	local chosen, key = {}, ""
	for kind, label in pairs(ABILITIES) do
		chosen[kind] = true
	end
	for _, kind in ipairs({ "Killer", "Hidden", "Masked", "Abysswalker" }) do
		key = key .. (chosen[kind] and "1" or "0")
	end
	if key == abilityState then return end
	abilityState = key
	settings.ParryKillerAbilities = chosen
	pcall(F.refreshAbilityTracks)
end

for _, id in ipairs({
	"110355011987939", "105374834496520", "115244153053858", "135002183282873", "122812055447896",
	"118907603246885", "113255068724446", "132817836308238", "117042998468241", "138720291317243",
	"84926129581106", "129626174716003", "93902163029544", "125430111937587", "127417297154354",
	"104540716539347", "139369275981139", "111920872708571", "130593238885843", "135029251763856",
	"121216847022485", "78935059863801", "78432063483146", "74968262036854", "129784271201071",
	"133963973694098", "81963230963908", "113691709436161", "75618342544502", "101636125032002",
	"83333467665074", "79310600168078", "98833771436786", "71621077730103", "88848807662765",
	"123809268724645", "110360975271091", "74532620598483", "96199016084581", "75762828906633",
	"111229698330816", "92125118598365", "119367394383893", "134595759785108", "85030641905220",
	"121571390309073", "80411309607666", "99472251587670", "130585295123651", "123047897844134",
}) do
	if not (Engine.IgnoredAnimationIds[id] or Engine.AbilityByAnimationId[id] or Engine.DelayedWindows[id]) then
		Engine.KnownAttackAnimationIds[id] = true
	end
end

local active = false
local function deactivate()
	if not active then return end
	active = false
	settings.AutoParryEnabled = false
	pcall(F.hooks.disconnectAll)
	pcall(F.setNetListener, false)
	pcall(F.stopFakeParry)
	pcall(F.destroyVisuals)
	pcall(F.destroyWarning)
end

-- satu mesin, dua profil (Legit dan Agresif). Angka jeda dan sudut belum dikalibrasi.
local X = {
	profiles = {
		-- deteksi ketiga mode sama; bedanya hanya jeda konfirmasi dan sedikit jangkauan
		["Legit"] = { delayScale = 0.25, fakeAt = 3, extraReach = 1.5, specDelay = true, weaponReach = true, fastClose = 1.8, aggroReach = 9 },
		["Agresif"] = { delayScale = 0, fakeAt = 3, extraReach = 1.5, specDelay = true, weaponReach = true, fastClose = 1.8, aggroReach = 9 },
	},
	fakes = {}, lastHealth = nil, lastStatus = 0, mode = "Legit",
}

local function option(name, default)
	local v = Rick.Settings["Auto Parry_" .. name]
	if v == nil then
		return default
	end
	return v
end

-- daftar abaikan/serangan terbaru dari script referensi; menimpa daftar lama
for _, id in ipairs({ "84093948968516", "93136435416899", "75258958842388", "134595759785108", "72742711718023",
	"134758728973154", "77477445889320", "76744850905644", "74532620598483", "138720291317243",
	"95306456929543", "130451907624313", "93916891177609", "110719912556676", "121332705762895", "134450878841800" }) do
	Engine.IgnoredAnimationIds[id] = true
	Engine.KnownAttackAnimationIds[id] = nil
end
for _, id in ipairs({ "135002183282873", "121216847022485", "81963230963908", "79310600168078", "75618342544502", "83333467665074" }) do
	Engine.KnownAttackAnimationIds[id] = true
	Engine.IgnoredAnimationIds[id] = nil
end
Engine.IgnoredAnimationIds["127417297154354"] = nil
Engine.KnownAttackAnimationIds["127417297154354"] = nil
-- dari rekaman: stun setelah parry, dan animasi setelah hit
Engine.IgnoredAnimationIds["70835133748914"] = true
Engine.IgnoredAnimationIds["77647134875637"] = true

-- data dari AUTO_PARRY_LOGIKA_LENGKAP (rekonstruksi SS7 vd_lite2-20260912F)
for _, id in ipairs({
	"110355011987939", "105374834496520", "115244153053858", "135002183282873", "122812055447896",
	"118907603246885", "113255068724446", "132817836308238", "117042998468241", "138720291317243",
	"84926129581106", "129626174716003", "93902163029544", "125430111937587", "127417297154354",
	"104540716539347", "139369275981139", "111920872708571", "130593238885843", "135029251763856",
	"121216847022485", "78935059863801", "78432063483146", "74968262036854", "129784271201071",
	"133963973694098", "81963230963908", "113691709436161", "75618342544502", "101636125032002",
	"83333467665074", "79310600168078", "98833771436786", "71621077730103", "88848807662765",
	"123809268724645", "110360975271091", "74532620598483", "96199016084581", "75762828906633",
	"111229698330816", "92125118598365", "119367394383893", "134595759785108", "85030641905220",
	"121571390309073", "80411309607666", "99472251587670", "130585295123651", "123047897844134",
}) do
	if not (Engine.IgnoredAnimationIds[id] or Engine.AbilityByAnimationId[id] or Engine.DelayedWindows[id]
		or Engine.LungeHoldAnimationIds[id]) then
		Engine.KnownAttackAnimationIds[id] = true
	end
end
local SPEC_DELAY = { ["80411309607666"] = 0.6, ["100014992013740"] = 0.6, ["106871536134254"] = 0.7 }
local WEAPON_REACH = { ["118907603246885"] = 7.6, ["110355011987939"] = 6.7 }
local AGGRO_IDS = {
	["84926129581106"] = true,
	["129626174716003"] = true,
	["117042998468241"] = true,
	["93902163029544"] = true,
	["113255068724446"] = true,
	["125430111937587"] = true,
	["105374834496520"] = true,
	["135002183282873"] = true,
	["127417297154354"] = true,
	["104540716539347"] = true,
	["81963230963908"] = true,
	["113691709436161"] = true,
	["133963973694098"] = true,
	["75618342544502"] = true,
	["74968262036854"] = true,
}

local lastLog = 0
local function log(msg)
	local now = os.clock()
	if now - lastLog < 0.5 then
		return
	end
	lastLog = now
	print("[RICK Parry] " .. tostring(msg))
end

settings.FakeCount = function(name)
	local f = X.fakes[name]
	if not f or os.clock() - f.at > 20 then
		return 0
	end
	return f.count
end

settings.OnTrackEnd = function(record)
	if not record.Seen or record.Fired then
		return
	end
	-- lunge yang dilepas sangat cepat = tipuan; diingat per killer
	if record.Seen == "hold" and tick() - record.Start < 0.35 then
		local count = settings.FakeCount(record.Owner) + 1
		X.fakes[record.Owner] = { count = count, at = os.clock() }
	end
	if record.Near and record.Why and option("Debug Log", false) == true then
		log("skipped " .. tostring(record.Seen) .. " from " .. tostring(record.Owner) .. ": " .. record.Why)
	end
end

local function applySettings()
	local mode = option("Engine", "Legit")
	local profile = X.profiles[mode]
	if not profile then
		mode, profile = "Legit", X.profiles["Legit"]
	end
	X.mode = mode
	for id, delay in pairs(SPEC_DELAY) do
		Engine.DelayedWindows[id] = profile.specDelay and { From = delay, To = delay + 0.3 } or nil
	end
	settings.FastClose = profile.fastClose
	settings.ReachFor = function(id)
		local reach = profile.weaponReach and WEAPON_REACH[id] or nil
		if profile.aggroReach and AGGRO_IDS[id] then
			reach = profile.aggroReach
		end
		return reach
	end
	local antiFake = option("Fake Hit Guard", true) == true
	local angle = math.clamp(tonumber(option("Face Angle", 60)) or 60, 60, 120) -- derajat tiap sisi, dipakai semua mode
	settings.AutoParryEnabled = true
	settings.AbilityOnly = false
	settings.AutoParryMode = "Animation" -- semua mode memakai animasi parry
	settings.AutoParryDistance = math.clamp(tonumber(option("Parry Radius", 12)) or 12, 5, 30)
	settings.Human = nil
	settings.LegitLunge = mode == "Legit" and 6 or nil -- jarak lunge tetap, tidak diatur dari UI
	settings.LegitReact = math.clamp(tonumber(option("Legit React", 70)) or 70, 20, 160) / 1000
	settings.FaceKillerCheck = option("Face Check", true) == true
	settings.FaceKillerSensitivity = math.cos(math.rad(angle))
	settings.FakeHitGuardEnabled = antiFake
	settings.AntiFake = antiFake
	settings.ConfirmDelay = antiFake and (math.clamp(tonumber(option("Anti Fake Delay", 60)) or 60, 0, 150) / 1000) * profile.delayScale or 0
	settings.FakeMemoryAt = antiFake and profile.fakeAt or math.huge
	settings.WallCheck = option("Wall Check", true) == true
	settings.Parry360 = option("360", true) == true
	-- 360: killer di belakang tidak ditolak; karakter diputar ke killer saat parry
	settings.BehindMode = settings.Parry360 and 0 or (tonumber(option("Behind Mode", 1)) or 1)
	Engine.ReachBase = math.clamp(tonumber(option("Fake Hit Reach", 7)) or 7, 4, 10) + profile.extraReach
	local ringColor = option("Radius Color_Color", Color3.fromRGB(255, 255, 255))
	if type(ringColor) == "table" then
		ringColor = Color3.new(ringColor[1], ringColor[2], ringColor[3])
	end
	if ringColor == Color3.fromRGB(0, 255, 255) then ringColor = Color3.new(1, 1, 1) end -- warna bawaan lama
	settings.ParryRadiusOutlineColor = ringColor
	settings.ParryRadiusFillColor = ringColor
end

-- kalau kena pukul tanpa parry: catat animasi killer yang belum dikenal (Agresif langsung memakainya)
local function learnFromHit(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local health = hum and hum.Health
	local hit = health and X.lastHealth and X.lastChar == char and health < X.lastHealth - 5
	X.lastHealth, X.lastChar = health, char
	if not hit or option("Learn Attacks", true) ~= true then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		local kroot = p ~= LocalPlayer and isKiller(p) and c and c:FindFirstChild("HumanoidRootPart")
		local khum = kroot and c:FindFirstChildOfClass("Humanoid")
		local animator = khum and khum:FindFirstChildOfClass("Animator")
		if root and animator and (kroot.Position - root.Position).Magnitude <= 14 then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				local id = track.Animation and tostring(track.Animation.AnimationId):match("%d+")
				local priority = track.Priority.Value
				if id and not track.Looped and priority >= 2 and priority <= 5 and track.TimePosition < 1.5
					and not (Engine.IgnoredAnimationIds[id] or Engine.AbilityByAnimationId[id] or Engine.DelayedWindows[id]
						or Engine.KnownAttackAnimationIds[id] or Engine.LungeHoldAnimationIds[id]) then
					log("hit by unknown animation " .. id .. " (" .. track.Name .. ") from " .. p.Name)
					if X.mode == "Agresif" then
						Engine.KnownAttackAnimationIds[id] = true
					end
				end
			end
		end
	end
end

-- kenapa parry sama sekali tidak siap (dicetak tiap 3 detik saat killer dekat)
local function reportStatus(char)
	if option("Debug Log", false) ~= true or os.clock() - X.lastStatus < 3 then
		return
	end
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or D.getRole() ~= "Survivor" then
		return
	end
	local near = false
	for _, p in ipairs(Players:GetPlayers()) do
		local kroot = p ~= LocalPlayer and isKiller(p) and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if kroot and (kroot.Position - root.Position).Magnitude <= settings.AutoParryDistance then
			near = true
		end
	end
	if not near then
		return
	end
	X.lastStatus = os.clock()
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not char:FindFirstChild("Parrying Dagger") then
		log("not ready: Parrying Dagger is not on the character")
	elseif not D.helpers.GetParryClient() then
		log("not ready: parry client not found (executor needs getgc)")
	end
end

local connection = RunService.Heartbeat:Connect(function()
	if Rick.Settings["Auto Parry_Enabled"] ~= true then
		deactivate()
		return
	end
	if not active then
		active = true
		if type(getgc) ~= "function" then
			warn("[Parry Guard] executor has no getgc, the parry client will not be found")
		end
	end
	applySettings()
	syncAbilities()
	F.heartbeat()
	learnFromHit(LocalPlayer.Character)
	reportStatus(LocalPlayer.Character)
end)

-- Agresif: cek kedua di tiap frame, sebelum simulasi fisika
local extra = RunService.Stepped:Connect(function()
	if active and X.mode == "Agresif" then
		pcall(F.scan)
	end
end)

local input = UIS.InputBegan:Connect(function(key, processed)
	if processed or option("Fake Parry", false) ~= true then
		return
	end
	local name = ({ false, "G", "V", "B" })[tonumber(option("Fake Key", 1)) or 1]
	if name and key.KeyCode == Enum.KeyCode[name] then
		pcall(F.fakeParry)
	end
end)

Rick.ParryFake = function()
	pcall(F.fakeParry)
end

G.RickParryGuardStop = function()
	lifecycle.Unloaded = true
	connection:Disconnect()
	extra:Disconnect()
	input:Disconnect()
	deactivate()
end
end