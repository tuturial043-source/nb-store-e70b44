local E = ...
local Rick = E.Rick
local LocalPlayer = E.LocalPlayer
local isKiller = E.isKiller

return function()
	local PathfindingService = game:GetService("PathfindingService")
	local HttpService = game:GetService("HttpService")
	local Players = game:GetService("Players")

	local KEY_ON = "Auto Farm Gift_Enabled"
	local genv = (getgenv and getgenv()) or _G
	if genv.RickGiftStop then pcall(genv.RickGiftStop) end

	local function targets(kind)
		local map = workspace:FindFirstChild("Map")
		local xmas = map and map:FindFirstChild("Christmas")
		local folder = xmas and xmas:FindFirstChild(kind == "gift" and "Gifts" or "Christmas Trees")
		local list = {}
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if kind == "gift" then
					if child:FindFirstChild("GiftHandle") then list[#list + 1] = child end
				else
					local tree = child:FindFirstChild("ChristmasTree") or (child.Name == "ChristmasTree" and child)
					if tree then list[#list + 1] = tree end
				end
			end
		end
		return list
	end

	local function notify(msg)
		print("[AutoGift] " .. msg)
		if _G.Notif then pcall(_G.Notif, "Auto Farm Gift", msg, "info") end
	end

	local function body()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then return char, hum, hrp end
	end

	local function active()
		local team = LocalPlayer.Team
		return Rick.Settings[KEY_ON] == true and not Rick._Unloaded
			and not isKiller(LocalPlayer) and (not team or team.Name == "Survivors") and body() ~= nil
	end

	local skip = setmetatable({}, { __mode = "k" })

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true

	local function refreshFilter()
		local ignore = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then ignore[#ignore + 1] = p.Character end
		end
		rayParams.FilterDescendantsInstances = ignore
	end

	local function freeDistance(from, dir, length)
		local side = Vector3.new(-dir.Z, 0, dir.X) * 1.3
		local best = length
		for _, offset in ipairs({ Vector3.zero, side, -side }) do
			local hit = workspace:Raycast(from + offset, dir * length, rayParams)
			if hit then best = math.min(best, (hit.Position - from - offset).Magnitude) end
		end
		return best
	end

	local function flat(v)
		return Vector3.new(v.X, 0, v.Z)
	end

	local function steer(pos, dir, length)
		for _, deg in ipairs({ 0, 25, -25, 50, -50, 75, -75, 100, -100 }) do
			local d = CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(dir)
			if freeDistance(pos, d, length) >= length then return d end
		end
		return dir
	end

	local function killers()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local root = p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root and (isKiller(p) or (p.Team and p.Team.Name == "Killer")) then list[#list + 1] = root end
		end
		return list
	end

	local function avoidOn()
		return Rick.Settings["Auto Farm Gift_Avoid Killer"] ~= false
	end

	local function dangerRange()
		return tonumber(Rick.Settings["Auto Farm Gift_Danger Range"]) or 45
	end

	local function killerDistance(pos)
		local best, root = math.huge, nil
		for _, k in ipairs(killers()) do
			local d = (k.Position - pos).Magnitude
			if d < best then best, root = d, k end
		end
		return best, root
	end

	local rng = Random.new()

	local function legit()
		return Rick.Settings["Auto Farm Gift_Legit Movement"] ~= false
	end

	local function pause(minimum, maximum)
		if legit() then task.wait(rng:NextNumber(minimum, maximum)) end
	end

	local heading, headingAt, noiseSeed = nil, 0, rng:NextNumber(0, 1000)

	local function drive(hum, hrp, dir, distance, urgent)
		local pos = hrp.Position
		if not legit() or distance < 5 then
			heading = nil
			hum:MoveTo(pos + dir * distance)
			return
		end
		local now = os.clock()
		if not heading or now - headingAt > 0.4 then
			local look = flat(hrp.CFrame.LookVector)
			heading = look.Magnitude > 0.1 and look.Unit or dir
			headingAt = now - 0.05
		end
		local dt = math.min(now - headingAt, 0.1)
		headingAt = now
		local rate = math.rad((urgent or distance < 4) and 720 or 360)
		local angle = math.atan2(heading.Z * dir.X - heading.X * dir.Z, heading:Dot(dir))
		heading = CFrame.Angles(0, math.clamp(angle, -rate * dt, rate * dt), 0):VectorToWorldSpace(heading)
		local out = heading
		if not urgent and distance > 5 then
			out = CFrame.Angles(0, math.noise(now * 0.6, noiseSeed) * math.rad(14), 0):VectorToWorldSpace(heading)
		end
		if freeDistance(pos, out, 2.5) < 2.5 then out, heading = dir, dir end
		hum:MoveTo(pos + out * distance)
	end

	local function threatFrom(k, pos)
		local eye = k.Position + Vector3.new(0, 1.8, 0)
		local distance = (pos - k.Position).Magnitude
		local toMe = flat(pos - k.Position)
		local dir = toMe.Magnitude > 0.1 and toMe.Unit or Vector3.zero
		local closing = math.max(0, flat(k.AssemblyLinearVelocity):Dot(dir))
		local facing = flat(k.CFrame.LookVector):Dot(dir)
		local sees = not workspace:Raycast(eye, pos - eye, rayParams)
		local range = dangerRange() * (sees and 1 or 0.6)
		if facing > 0.5 then range *= 1.15 elseif facing < -0.3 then range *= 0.8 end
		range += closing * (sees and 0.9 or 0.4)
		local level = range / math.max(distance, 1)
		if distance < 12 then level = math.max(level, 1.2) end
		return level
	end

	local alarmed, calmSince, noticeAt = false, nil, nil
	local function killerClose()
		local _, _, hrp = body()
		if not avoidOn() or not hrp then
			alarmed = false
			return false, 0
		end
		refreshFilter()
		local level = 0
		for _, k in ipairs(killers()) do level = math.max(level, threatFrom(k, hrp.Position)) end
		if level < 1 then noticeAt = nil end
		if level >= 1 then
			calmSince = nil
			if not alarmed and legit() and level < 2 then
				if not noticeAt then
					local _, k = killerDistance(hrp.Position)
					local behind = k and flat(hrp.CFrame.LookVector):Dot(flat(k.Position - hrp.Position)) < 0
					noticeAt = os.clock() + (behind and rng:NextNumber(0.35, 0.7) or rng:NextNumber(0.2, 0.45))
				end
				alarmed = os.clock() >= noticeAt
			else
				alarmed = true
			end
		elseif alarmed then
			if level < 0.7 then
				calmSince = calmSince or os.clock()
				if os.clock() - calmSince > 1.5 then alarmed = false end
			else
				calmSince = nil
			end
		end
		return alarmed, level
	end

	local function seenByKiller(point)
		for _, k in ipairs(killers()) do
			local eye = k.Position + Vector3.new(0, 1.8, 0)
			local look = flat(point - eye)
			local side = look.Magnitude > 0.1 and Vector3.new(-look.Unit.Z, 0, look.Unit.X) * 1.3 or Vector3.zero
			for _, offset in ipairs({ Vector3.zero, side, -side }) do
				if not workspace:Raycast(eye, point + offset - eye, rayParams) then return true end
			end
		end
		return false
	end

	local function risk(points)
		if not avoidOn() then return 0 end
		local total, limit = 0, dangerRange()
		for _, wp in ipairs(points) do
			local d = killerDistance(wp.Position)
			if d < limit then total += (limit - d) * 1.5 end
		end
		return total
	end

	local function singlePath(from, to, radius)
		local path = PathfindingService:CreatePath({ AgentRadius = radius, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 3 })
		local ok = pcall(path.ComputeAsync, path, from, to)
		if ok and path.Status == Enum.PathStatus.Success then return path:GetWaypoints() end
	end

	local function length(points)
		local len = 0
		for i = 2, #points do len += (points[i].Position - points[i - 1].Position).Magnitude end
		return len
	end

	local function computePath(from, to)
		refreshFilter()
		local best, bestScore = nil, math.huge
		local function consider(points, bias)
			if not points then return end
			local score = length(points) * bias + risk(points)
			if score < bestScore then best, bestScore = points, score end
		end
		consider(singlePath(from, to, 2.4), 1)
		consider(singlePath(from, to, 1.5), 1.08)
		if best and risk(best) > 0 then
			local _, k = killerDistance((from + to) / 2)
			local line = flat(to - from)
			if k and line.Magnitude > 1 then
				local side = Vector3.new(-line.Unit.Z, 0, line.Unit.X)
				for _, offset in ipairs({ 45, -45, 75, -75 }) do
					local via = Vector3.new(k.Position.X, from.Y, k.Position.Z) + side * offset
					local first, second = singlePath(from, via, 2), nil
					if first then second = singlePath(via, to, 2) end
					if second then
						local joined = table.clone(first)
						for _, wp in ipairs(second) do joined[#joined + 1] = wp end
						consider(joined, 1)
					end
				end
			end
		end
		if not best then
			local distance = (to - from).Magnitude
			for _, radius in ipairs({ 3, 6 }) do
				for i = 0, 7 do
					local a = i * math.pi / 4
					best = singlePath(from, to + Vector3.new(math.cos(a) * radius, 0, math.sin(a) * radius), 1.5)
					if best then return best end
				end
			end
			if distance > 60 then
				for _, part in ipairs({ 0.66, 0.45, 0.3, 0.18 }) do
					local mid = from + (to - from) * part
					local top = math.max(from.Y, to.Y) + 8
					local hit = workspace:Raycast(Vector3.new(mid.X, top, mid.Z), Vector3.new(0, -(top - math.min(from.Y, to.Y)) - 30, 0), rayParams)
					if hit then
						local points = singlePath(from, hit.Position + Vector3.new(0, 3, 0), 1.5)
						if points and #points >= 3 then return points end
					end
				end
			end
		end
		return best
	end

	local trail, trailMap = {}, nil

	local function memoryOn()
		return Rick.Settings["Auto Farm Gift_Killer Memory"] ~= false and avoidOn()
	end

	local function remember()
		local map = workspace:FindFirstChild("Map")
		if map ~= trailMap then trail, trailMap = {}, map end
		for _, k in ipairs(killers()) do
			trail[#trail + 1] = { p = k.Position, t = os.clock() }
		end
		while #trail > 240 or (trail[1] and os.clock() - trail[1].t > 120) do
			table.remove(trail, 1)
		end
	end

	local function heatAt(point)
		if not memoryOn() then return 0 end
		local heat, now = 0, os.clock()
		for _, sample in ipairs(trail) do
			local d = (sample.p - point).Magnitude
			if d < 30 then heat += (1 - d / 30) * math.exp(-(now - sample.t) / 45) end
		end
		return math.min(heat * 6, 60)
	end

	local function dangerAt(point)
		if not avoidOn() then return 0 end
		local d, k = killerDistance(point)
		if not k then return 0 end
		d = math.min(d, (k.Position + k.AssemblyLinearVelocity * 1.5 - point).Magnitude)
		local limit = dangerRange()
		return d < limit and (limit - d) * 6 or 0
	end

	local function contested(point, myDist)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and p.Team and p.Team.Name == "Survivors" then
				local char = p.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				if root and not char:GetAttribute("IsCarryingGift") then
					local d = (root.Position - point).Magnitude
					if d < 20 and d < myDist * 0.6 then return 40 end
				end
			end
		end
		return 0
	end

	local function taken(gift)
		local node = gift.Parent
		while node and node ~= workspace do
			if node:FindFirstChildOfClass("Humanoid") then return true end
			node = node.Parent
		end
		local at = gift:GetPivot().Position
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= LocalPlayer and p.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and char:GetAttribute("IsCarryingGift") and (root.Position - at).Magnitude < 5 then return true end
		end
		return false
	end

	local function choose(kind, from)
		local trees = kind == "gift" and targets("tree") or nil
		local list = {}
		for _, item in ipairs(targets(kind)) do
			if item:IsDescendantOf(workspace) and (skip[item] or 0) < os.clock() and not (kind == "gift" and taken(item)) then
				local point = item:GetPivot().Position
				if kind == "tree" then point = Vector3.new(point.X, from.Y, point.Z) end
				local dist = (point - from).Magnitude
				local danger = dangerAt(point)
				local score = dist + danger + heatAt(point)
				if trees then
					local home = math.huge
					for _, tree in ipairs(trees) do
						local tp = tree:GetPivot().Position
						home = math.min(home, (tp - point).Magnitude + dangerAt(tp) * 0.3)
					end
					if home < math.huge then score += home * 0.6 end
					score += contested(point, dist)
				end
				list[#list + 1] = { item = item, point = point, dist = dist, danger = danger, score = score }
			end
		end
		table.sort(list, function(a, b) return a.score < b.score end)
		refreshFilter()
		local best, bestScore, second, secondScore = nil, math.huge, nil, math.huge
		for i = 1, math.min(3, #list) do
			local c = list[i]
			local path = singlePath(from, c.point, 2.4) or singlePath(from, c.point, 1.5)
			if path then
				local score = c.score - c.dist + length(path) + risk(path) * 2
				for j = 4, #path, 4 do score += heatAt(path[j].Position) * 0.25 end
				if score < bestScore then
					second, secondScore = best, bestScore
					best, bestScore = c, score
				elseif score < secondScore then
					second, secondScore = c, score
				end
			end
		end
		-- jangan kejar gift yang tidak punya jalur: lewati dulu, coba yang lain
		if not best and kind == "gift" then
			for i = 1, math.min(3, #list) do
				if computePath(from, list[i].point) then
					best = list[i]
					break
				end
				skip[list[i].item] = os.clock() + 20
			end
		else
			best = best or list[1]
		end
		if legit() and second and second.danger == 0 and secondScore - bestScore < 8 and rng:NextNumber() < 0.3 then
			best = second
		end
		if best then return best.item, best.danger end
	end

	local function walkTo(goal, reach, done)
		local _, hum, hrp = body()
		if not hrp then return false end
		local points = computePath(hrp.Position, goal)
		if not points then
			-- tanpa jalur hanya jalan lurus kalau dekat dan tidak terhalang, selain itu menyerah (bukan muter)
			local line = flat(goal - hrp.Position)
			refreshFilter()
			if line.Magnitude > 14 or (line.Magnitude > 1 and freeDistance(hrp.Position, line.Unit, line.Magnitude) < line.Magnitude - 1) then
				return false
			end
			points = { { Position = goal } }
		end
		local bestDist, bestIndex, progressAt = flat(goal - hrp.Position).Magnitude, 1, os.clock()
		local index, lastPos, lastCheck, stuck = 1, hrp.Position, os.clock(), 0
		local deadline = os.clock() + 60
		local lastPlan, planning = os.clock(), false
		while active() and hum.Parent and os.clock() < deadline do
			if done and done() then break end
			local pos = hrp.Position
			if flat(goal - pos).Magnitude <= reach and math.abs(goal.Y - pos.Y) < 8 then break end
			refreshFilter()
			while index < #points and flat(points[index].Position - pos).Magnitude < 3 do index += 1 end
			local left = flat(goal - pos).Magnitude
			if index > bestIndex or left < bestDist - 3 then
				bestIndex, bestDist, progressAt = math.max(index, bestIndex), math.min(left, bestDist), os.clock()
			elseif os.clock() - progressAt > 5 then
				break
			end
			local aim = index
			for j = math.min(#points, index + 10), index + 1, -1 do
				local d = flat(points[j].Position - pos)
				if d.Magnitude > 0.5 and math.abs(points[j].Position.Y - points[index].Position.Y) < 1.5
					and freeDistance(pos, d.Unit, d.Magnitude) >= d.Magnitude then
					aim = j
					break
				end
			end
			local point = points[aim]
			if point.Action == Enum.PathWaypointAction.Jump and flat(point.Position - pos).Magnitude < 4 then hum.Jump = true end
			local d = flat(point.Position - pos)
			if d.Magnitude > 0.2 then
				local dir = steer(pos, d.Unit, math.min(4, d.Magnitude))
				drive(hum, hrp, dir, math.min(8, math.max(d.Magnitude, 2)), alarmed)
			end
			if not planning and os.clock() - lastPlan > 1.5 then
				lastPlan = os.clock()
				if risk(table.move(points, index, #points, 1, {})) > 0 then
					planning = true
					task.spawn(function()
						local ok, fresh = pcall(computePath, hrp.Position, goal)
						if ok and fresh then points, index = fresh, 1 end
						planning = false
					end)
				end
			end
			if os.clock() - lastCheck > 0.8 then
				if flat(pos - lastPos).Magnitude < 1 then
					stuck += 1
					if stuck > 4 then break end
					hum.Jump = true
					local side = hrp.CFrame.RightVector * (stuck % 2 == 0 and 5 or -5)
					hum:MoveTo(pos + side - hrp.CFrame.LookVector * 2)
					task.wait(0.5)
					points, index = computePath(hrp.Position, goal) or { { Position = goal } }, 1
				end
				lastPos, lastCheck = hrp.Position, os.clock()
			end
			task.wait(0.05)
		end
		hum:MoveTo(hrp.Position)
		return (done and done()) or flat(goal - hrp.Position).Magnitude <= reach + 1
	end

	local function carryingGift()
		local char = LocalPlayer.Character
		return char ~= nil and char:GetAttribute("IsCarryingGift") == true
	end

	local function pickUp(gift)
		local handle = gift:FindFirstChild("GiftHandle")
		local events = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
		events = events and events:FindFirstChild("Events")
		local xmas = events and events:FindFirstChild("Christmas")
		local remote = xmas and xmas:FindFirstChild("gift")
		if handle and remote then remote:FireServer(handle) end
	end

	local function waitCarrying(want, seconds)
		local stop = os.clock() + seconds
		while carryingGift() ~= want and os.clock() < stop and active() do task.wait(0.1) end
		return carryingGift() == want
	end

	local function remote(...)
		local node = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
		for _, name in ipairs({ ... }) do node = node and node:FindFirstChild(name) end
		return node
	end

	local crouching, sprinting = false, false
	local function setCrouch(on)
		if crouching == on then return end
		crouching = on
		local char = LocalPlayer.Character
		if not char then return end
		char:SetAttribute("Crouching", on)
		local change = remote("Mechanics", "ChangeAttribute")
		if change then change:FireServer("Crouchingserver", on) end
	end

	local function setSprint(on)
		if sprinting == on then return end
		sprinting = on
		local char = LocalPlayer.Character
		if not char then return end
		char:SetAttribute("Sprinting", on)
		local run = remote("Chase", "Runevent")
		if run then run:FireServer(char, on) end
		pcall(function()
			game:GetService("VirtualInputManager"):SendKeyEvent(on, Enum.KeyCode.LeftShift, false, game)
		end)
	end

	local function wallsAround(point)
		local count = 0
		for i = 0, 7 do
			local angle = i * math.pi / 4
			if workspace:Raycast(point, Vector3.new(math.cos(angle), 0, math.sin(angle)) * 5, rayParams) then count += 1 end
		end
		return count
	end

	local burned = {}

	local function findHide()
		local _, _, hrp = body()
		if not hrp then return end
		refreshFilter()
		local pos, now = hrp.Position, killerDistance(hrp.Position)
		local list = {}
		for _, radius in ipairs({ 10, 18, 28, 40, 55 }) do
			for i = 0, 15 do
				local angle = i * math.pi / 8
				local p = pos + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
				local floor = workspace:Raycast(p + Vector3.new(0, 3, 0), Vector3.new(0, -10, 0), rayParams)
				if floor then
					p = floor.Position + Vector3.new(0, 2.5, 0)
					local far = killerDistance(p)
					local walls = wallsAround(p)
					if far > math.max(20, now * 0.8) and walls < 8 and not seenByKiller(p - Vector3.new(0, 1, 0)) then
						local score = far - radius * 0.6 + ((walls >= 3 and walls <= 5) and 20 or walls * 2)
						local _, k = killerDistance(pos)
						if k then
							local away, move = flat(pos - k.Position), flat(p - pos)
							if away.Magnitude > 0.1 and move.Magnitude > 0.1 then score += away.Unit:Dot(move.Unit) * 15 end
						end
						for _, b in ipairs(burned) do
							if os.clock() - b.t < 60 and (b.p - p).Magnitude < 12 then score -= 40 end
						end
						list[#list + 1] = { point = p, score = score - heatAt(p) * 0.5 }
					end
				end
			end
		end
		table.sort(list, function(a, b) return a.score > b.score end)
		local best, bestScore = nil, -math.huge
		for i = 1, math.min(4, #list) do
			local path = singlePath(pos, list[i].point, 2)
			if path then
				local score = list[i].score - risk(path) * 0.5
				if score > bestScore then best, bestScore = list[i].point, score end
			end
		end
		return best
	end

	local palletList, palletAt = {}, -10
	local function pallets()
		if os.clock() - palletAt > 5 then
			palletAt, palletList = os.clock(), {}
			local map = workspace:FindFirstChild("Map")
			if map then
				for _, d in ipairs(map:GetDescendants()) do
					if d.Name == "PalletPointSlide" and d:IsA("BasePart") then palletList[#palletList + 1] = d end
				end
			end
		end
		return palletList
	end

	local badPallet = setmetatable({}, { __mode = "k" })

	local function bestPallet(pos)
		local best, bestScore = nil, math.huge
		for _, p in ipairs(pallets()) do
			if p:IsDescendantOf(workspace) and (badPallet[p] or 0) < os.clock() then
				local mine = (p.Position - pos).Magnitude
				local theirs = killerDistance(p.Position)
				if mine < 60 and theirs > mine * 0.9 then
					local score = mine - (p.Parent.Name == "Intact" and 15 or 0)
					local _, k = killerDistance(pos)
					if k then
						local toPallet, toKiller = flat(p.Position - pos), flat(k.Position - pos)
						if toPallet.Magnitude > 1 and toKiller.Magnitude > 1 and toPallet.Unit:Dot(toKiller.Unit) > 0.6 then score += 30 end
					end
					if score < bestScore then best, bestScore = p, score end
				end
			end
		end
		return best
	end

	local function contour(center, height)
		local ring = {}
		local base = Vector3.new(center.X, height, center.Z)
		for i = 0, 23 do
			local angle = i * math.pi / 12
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
			local hit = workspace:Raycast(base + out * 12, -out * 12, rayParams)
			local radius = 5
			if hit then radius = math.clamp(flat(hit.Position - base).Magnitude + 1.8, 4, 12) end
			ring[#ring + 1] = base + out * radius
		end
		return ring
	end

	local dropped = setmetatable({}, { __mode = "k" })
	local dropAt = nil
	local function tryDrop(point)
		if dropped[point] or point.Parent.Name ~= "Intact" then return end
		local _, _, hrp = body()
		if (point.Position - hrp.Position).Magnitude > 6 then return end
		local _, k = killerDistance(point.Position)
		if not k then return end
		local future = k.Position + k.AssemblyLinearVelocity * 0.2
		local near = (future - point.Position).Magnitude
		local opposite = flat(hrp.Position - point.Position):Dot(flat(future - point.Position)) < 0
		local across = false
		for _, other in ipairs(pallets()) do
			if other ~= point and other.Parent == point.Parent and (other.Position - k.Position).Magnitude <= 3 then across = true end
		end
		if not (across or near <= 6 or (near <= 9 and opposite)) then
			dropAt = nil
			return
		end
		if legit() then
			dropAt = dropAt or (os.clock() + rng:NextNumber(0.06, 0.16))
			if os.clock() < dropAt then return end
		end
		dropAt = nil
		local event = remote("Pallet", "PalletDropEvent")
		if event then
			dropped[point] = true
			event:FireServer(point, nil, nil, string.lower(HttpService:GenerateGUID(false)), LocalPlayer.Character)
		end
	end

	local function loopPallet()
		if Rick.Settings["Auto Farm Gift_Loop Pallet"] == false then return false end
		local _, _, hrp = body()
		refreshFilter()
		local point = bestPallet(hrp.Position)
		if not point then return false end
		setCrouch(false)
		setSprint(true)
		if (point.Position - hrp.Position).Magnitude > 9 and not walkTo(point.Position, 6) then return false end
		local _, hum = body()
		if not hum then return false end
		local ring = contour(point.Position, hrp.Position.Y)
		local RunService = game:GetService("RunService")
		local stopAt, lastPos, lastCheck = os.clock() + 40, hrp.Position, os.clock()
		local chasedAt = os.clock()
		local center, lostAt, detour = point.Position, nil, 0
		local TAU = math.pi * 2
		local function angleOf(pos)
			return math.atan2(pos.Z - center.Z, pos.X - center.X)
		end
		local function wrap(x)
			return (x + math.pi) % TAU - math.pi
		end
		notify("looping around a pallet")
		local closeCalls, wasClose = 0, false
		local heldGoal, nextThink = nil, 0
		while active() and avoidOn() and os.clock() < stopAt do
			if killerDistance(hrp.Position) > dangerRange() + 8 then
				lostAt = lostAt or os.clock()
				if os.clock() - lostAt > 3 then break end
			else
				lostAt = nil
			end
			local distance, k = killerDistance(hrp.Position)
			if not k then break end
			local toMe = flat(hrp.Position - k.Position)
			if distance < 18 or (toMe.Magnitude > 0.1 and flat(k.AssemblyLinearVelocity):Dot(toMe.Unit) > 4) then
				chasedAt = os.clock()
			elseif os.clock() - chasedAt > 3 then
				break
			end
			refreshFilter()
			local future = k.Position + k.AssemblyLinearVelocity * 0.25
			local a, b = angleOf(hrp.Position), angleOf(future)
			local diff = wrap(b + math.pi - a)
			local turn = diff >= 0 and 1 or -1
			local toKiller = (turn * (b - a)) % TAU
			if toKiller < math.abs(diff) then turn, diff = -turn, TAU - math.abs(diff) end
			if detour > os.clock() then turn, diff = -turn, 1 end
			local goal
			if distance < 6 then
				local away = flat(hrp.Position - k.Position)
				goal = hrp.Position + (away.Magnitude > 0.1 and away.Unit or hrp.CFrame.LookVector) * 8
			elseif math.abs(diff) > 0.12 then
				local angle = a + turn * math.min(math.abs(diff), 0.6)
				goal = ring[math.floor((angle % TAU) / (TAU / #ring) + 0.5) % #ring + 1]
			end
			if legit() and distance >= 6 then
				if os.clock() >= nextThink then
					heldGoal, nextThink = goal, os.clock() + rng:NextNumber(0.1, 0.18)
				end
				goal = heldGoal
			end
			if goal then
				local d = flat(goal - hrp.Position)
				if d.Magnitude > 0.2 then
					drive(hum, hrp, steer(hrp.Position, d.Unit, 3), 6, true)
				end
			else
				hum:MoveTo(hrp.Position)
			end
			if not point:IsDescendantOf(workspace) then break end
			tryDrop(point)
			if distance < 5 then
				if not wasClose then closeCalls += 1 end
				wasClose = true
				if closeCalls >= 3 then
					badPallet[point] = os.clock() + 25
					break
				end
			elseif distance > 7 then
				wasClose = false
			end
			if os.clock() - lastCheck > 0.5 then
				if goal and flat(hrp.Position - lastPos).Magnitude < 0.8 then
					detour, hum.Jump = os.clock() + 0.7, true
				end
				lastPos, lastCheck = hrp.Position, os.clock()
			end
			RunService.Heartbeat:Wait()
		end
		badPallet[point] = math.max(badPallet[point] or 0, os.clock() + 12)
		return true
	end

	local function escape()
		notify("killer nearby, looking for cover")
		local stopAt = os.clock() + 180
		while active() and killerClose() and os.clock() < stopAt do
			setCrouch(false)
			setSprint(true)
			local looped = loopPallet()
			local spot = not looped and findHide() or nil
			if looped then
				task.wait(0.1)
			elseif not spot then
				local _, _, hrp = body()
				local _, k = killerDistance(hrp.Position)
				if not k then break end
				local away = flat(hrp.Position - k.Position)
				local dir = steer(hrp.Position, away.Magnitude > 0.1 and away.Unit or hrp.CFrame.LookVector, 10)
				walkTo(hrp.Position + dir * 30, 4)
			elseif walkTo(spot, 2.5) then
				setSprint(false)
				setCrouch(true)
				local hideUntil = os.clock() + (legit() and rng:NextNumber(9, 17) or 15)
				while active() and killerClose() and os.clock() < hideUntil do
					local _, _, hrp = body()
					refreshFilter()
					if killerDistance(hrp.Position) < 25 and seenByKiller(hrp.Position) then
						table.insert(burned, { p = spot, t = os.clock() })
						if #burned > 8 then table.remove(burned, 1) end
						break
					end
					task.wait(0.15)
				end
				setCrouch(false)
				setSprint(true)
			end
			task.wait(0.1)
		end
		setCrouch(false)
		setSprint(true)
		task.delay(rng:NextNumber(2.5, 5), function() setSprint(false) end)
	end

	local alive, warned = true, false
	local fails = setmetatable({}, { __mode = "k" })

	local function fail(target, msg)
		fails[target] = (fails[target] or 0) + 1
		if fails[target] >= 2 then
			skip[target], fails[target] = os.clock() + 60, 0
			notify(msg .. " " .. target.Name .. ", skipped for 60s")
		end
	end

	local function watch()
		local alarm, level = killerClose()
		if alarm or level < 0.6 then
			setCrouch(false)
		elseif level >= 0.75 and level < 1 then
			setCrouch(true)
		end
		return alarm
	end

	local STILL_SECONDS, STILL_RADIUS, HEAL_RANGE = 9, 2, 120
	local still = {}

	local function hasFlag(char, names)
		local interact = char:FindFirstChild("CheckInterractable")
		for _, name in ipairs(names) do
			if char:GetAttribute(name) == true or (interact and interact:GetAttribute(name) == true) then return true end
		end
		return false
	end

	local function injured(char)
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 or hum.Health >= hum.MaxHealth - 0.5 then return false end
		return not (char:GetAttribute("Knocked") or char:GetAttribute("IsHooked") or char:GetAttribute("IsCarried"))
	end

	local function repairing(char)
		return hasFlag(char, { "isRepairing", "Repairing", "repairing" })
	end

	local campedSince, campLimit = nil, 25

	local function step()
		if not active() then return end
		local char = LocalPlayer.Character
		if char:GetAttribute("Knocked") or char:GetAttribute("IsHooked") or char:GetAttribute("IsCarried") then return end
		if killerClose() then return escape() end
		local carrying = carryingGift()
		local _, _, hrp = body()
		local target, danger = choose(carrying and "tree" or "gift", hrp.Position)
		if not target then
			if not warned then warned = true notify("no gifts or trees on this map yet") end
			return
		end
		if danger > dangerRange() * 3 then
			if not campedSince then
				campedSince = os.clock()
				campLimit = legit() and rng:NextNumber(18, 30) or 25
				notify("killer is camping the target, waiting")
			end
			if os.clock() - campedSince < campLimit then
				refreshFilter()
				if seenByKiller(hrp.Position) then
					local spot = findHide()
					if spot then walkTo(spot, 2.5, killerClose) end
				else
					setCrouch(true)
				end
				task.wait(0.5)
				return
			end
		else
			campedSince = nil
		end
		local goal = target:GetPivot().Position
		if carrying then
			goal = Vector3.new(goal.X, hrp.Position.Y, goal.Z)
			local function delivered() return not carryingGift() end
			local reached = walkTo(goal, 7, function() return delivered() or watch() end)
			setCrouch(false)
			if not reached then
				if active() then fail(target, "no path to") end
				return
			end
			if not delivered() and killerClose() then return escape() end
			if not waitCarrying(false, 1.5) then walkTo(goal, 4, delivered) end
			if not waitCarrying(false, 3) then
				if active() then fail(target, "could not deliver at") end
				return
			end
			pause(0.3, 1.0)
			local _, level = killerClose()
			if level < 0.5 and rng:NextNumber() < 0.15 then pause(0.6, 1.4) end
		else
			local spawnedAt = target:GetPivot().Position
			local function gone()
				return not target:IsDescendantOf(workspace) or target:FindFirstChild("GiftHandle") == nil
					or (target:GetPivot().Position - spawnedAt).Magnitude > 6 or taken(target)
			end
			local reach = legit() and rng:NextNumber(2, 2.8) or 2.5
			local reached = walkTo(goal, reach, function() return gone() or watch() end)
			setCrouch(false)
			if gone() then return end
			if killerClose() then return escape() end
			if not reached then
				if active() then fail(target, "no path to") end
				return
			end
			pause(0.25, 0.7)
			if gone() then return end
			if killerClose() then return escape() end
			pickUp(target)
			if not waitCarrying(true, 4) then
				if active() then fail(target, "could not pick up") end
				return
			end
			pause(0.2, 0.6)
		end
	end

	local host = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
	local old = host:FindFirstChild("RickGiftEsp")
	if old then old:Destroy() end
	local folder = Instance.new("Folder")
	folder.Name = "RickGiftEsp"
	folder.Parent = host
	local marks = {}
	local STYLE = {
		gift = { text = "Gift", shade = 0 },
		tree = { text = "Tree", shade = 0.5 },
	}

	local function removeMark(model)
		marks[model].highlight:Destroy()
		marks[model].label:Destroy()
		marks[model] = nil
	end

	-- label layar yang sama seperti Survivor ESP (bukan BillboardGui)
	local function addMark(model, style)
		local hl = Instance.new("Highlight")
		hl.Adornee, hl.DepthMode, hl.Enabled = model, Enum.HighlightDepthMode.AlwaysOnTop, false
		hl.Parent = folder
		local label = Instance.new("TextLabel")
		label.Name = "GiftTag"
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.BackgroundTransparency, label.BorderSizePixel = 1, 0
		label.TextStrokeTransparency, label.RichText, label.ZIndex = 0.1, true, 2
		label.Visible = false
		label.Parent = Rick.EspContainer
		marks[model] = { highlight = hl, label = label, text = style.text }
	end

	local function updateList()
		local wanted = {}
		if Rick.Settings["ESP Gift_Enabled"] == true and not Rick._Unloaded and Rick.EspStyle and Rick.EspContainer then
			for kind, style in pairs(STYLE) do
				for _, model in ipairs(targets(kind)) do
					if model:IsDescendantOf(workspace) then wanted[model] = style end
				end
			end
		end
		for model in pairs(marks) do
			if not wanted[model] then removeMark(model) end
		end
		for model, style in pairs(wanted) do
			if not marks[model] then addMark(model, style) end
		end
	end

	local function drawMarks()
		if not next(marks) then return end
		local look = Rick.EspStyle()
		local camera = workspace.CurrentCamera
		local size = look.size
		for model, m in pairs(marks) do
			if model.Parent then
				local hl, label = m.highlight, m.label
				hl.Enabled = look.highlight
				hl.FillColor, hl.FillTransparency = look.fill, look.fillTrans
				hl.OutlineColor, hl.OutlineTransparency = look.outline, look.outlineTrans
				local position = model:GetPivot().Position
				local screen, onScreen = camera:WorldToViewportPoint(position + Vector3.new(0, 1.5, 0))
				label.Visible = onScreen and not look.hideText
				if label.Visible then
					label.Font, label.TextSize = look.font, size
					label.TextColor3, label.TextStrokeColor3 = look.text, look.stroke
					label.Size = UDim2.fromOffset(math.floor(size * 14.5), math.floor(size * 3.2))
					label.Position = UDim2.fromOffset(screen.X, screen.Y)
					local text = m.text
					if look.distance then
						text = text .. " [" .. math.floor((position - camera.CFrame.Position).Magnitude * 0.28) .. "m]"
					end
					text = string.upper(text)
					if label.Text ~= text then label.Text = text end
				end
			end
		end
	end

	local espFrame = game:GetService("RunService").RenderStepped:Connect(function()
		local ok, err = pcall(drawMarks)
		if not ok then warn("[AutoGift] ESP " .. tostring(err)) end
	end)

	task.spawn(function()
		while alive do
			local ok, err = pcall(updateList)
			if not ok then warn("[AutoGift] ESP " .. tostring(err)) end
			task.wait(0.5)
		end
		espFrame:Disconnect()
		for model in pairs(marks) do removeMark(model) end
		folder:Destroy()
	end)

	task.spawn(function()
		while alive do
			local ok, err = pcall(step)
			if not ok then warn("[AutoGift] " .. tostring(err)) end
			task.wait(0.1)
		end
	end)

	task.spawn(function()
		while alive do
			if active() then
				local ok, err = pcall(remember)
				if not ok then warn("[AutoGift] memory " .. tostring(err)) end
			end
			task.wait(0.5)
		end
	end)

	genv.RickGiftStop = function() alive = false setCrouch(false) setSprint(false) end
	table.insert(Rick.Connections, { Disconnect = function() alive = false end })
	Rick.MarkGift = function() notify("marking is no longer needed") end
	Rick.MarkGiftTree = Rick.MarkGift
end