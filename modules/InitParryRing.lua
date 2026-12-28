local E = ...
local Rick, LocalPlayer, Players = E.Rick, E.LocalPlayer, E.Players
local RunService, isKiller = E.RunService, E.isKiller
return function()
local cached, scannedAt = {}, 0
local function getCachedKillers()
	if os.clock() - scannedAt < 0.5 then
		return cached
	end
	scannedAt = os.clock()
	table.clear(cached)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and (isKiller(p) or p:GetAttribute("Role") == "Killer"
			or p.Character:FindFirstChild("Lookscriptkiller", true)) then
			table.insert(cached, p.Character)
		end
	end
	return cached
end
Rick.GetCachedKillers = getCachedKillers

-- ring radius parry di tanah
local SEGMENTS, DUTY, LIFT = 28, 0.55, 0.35
local ring, beams, atts, groundY = nil, {}, {}, nil
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true

local function destroy()
	if ring then ring:Destroy() end
	ring, groundY = nil, nil
	table.clear(beams)
	table.clear(atts)
	Rick.HRParryRing = nil
end

local function build()
	ring = Instance.new("Folder")
	ring.Name = "HR_ParryRadiusRing"
	local anchor = Instance.new("Part")
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
	anchor.Transparency, anchor.Size, anchor.CFrame = 1, Vector3.new(0.1, 0.1, 0.1), CFrame.new()
	anchor.Parent = ring
	for i = 1, SEGMENTS do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Parent, a1.Parent = anchor, anchor
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = a0, a1
		beam.Width0, beam.Width1 = 0.14, 0.14
		beam.Transparency = NumberSequence.new(0.1)
		beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Segments = 1, 0, true, 1
		beam.Parent = ring
		atts[i], beams[i] = { a0, a1 }, beam
	end
	ring.Parent = workspace
	Rick.HRParryRing = ring
end

local function ringColor(position, radius)
	if Rick.Settings["Auto Parry_View Radius In-Range"] == true then
		for _, killer in ipairs(getCachedKillers()) do
			local root = killer:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - position).Magnitude <= radius then
				return Color3.fromRGB(255, 40, 40)
			end
		end
	end
	local color = Rick.Settings["Auto Parry_Radius Color_Color"]
	if typeof(color) == "Color3" then return color end
	if type(color) == "table" then return Color3.new(color[1], color[2], color[3]) end
	return Color3.fromRGB(255, 255, 255)
end

local connection
connection = RunService.Heartbeat:Connect(function(dt)
	if Rick._Unloaded then
		destroy()
		connection:Disconnect()
		return
	end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if Rick.Settings["Auto Parry_Enabled"] ~= true or not root or isKiller(LocalPlayer) then
		destroy()
		return
	end
	if not ring or not ring.Parent then destroy() build() end
	local position = root.Position
	params.FilterDescendantsInstances = { char }
	local hit = workspace:Raycast(position, Vector3.new(0, -14, 0), params)
	if hit then
		local y = hit.Position.Y + LIFT
		if not groundY or math.abs(y - groundY) > 8 then
			groundY = y
		else
			groundY = groundY + (y - groundY) * math.clamp(dt * 8, 0, 1)
		end
	end
	local y = groundY or (position.Y - 2.9 + LIFT)
	local radius = math.clamp(tonumber(Rick.Settings["Auto Parry_Parry Radius"]) or 12, 5, 30)
	local color = ColorSequence.new(ringColor(position, radius))
	local step = math.pi * 2 / SEGMENTS
	for i = 1, SEGMENTS do
		local a, b = (i - 1) * step, (i - 1 + DUTY) * step
		atts[i][1].WorldPosition = Vector3.new(position.X + math.sin(a) * radius, y, position.Z + math.cos(a) * radius)
		atts[i][2].WorldPosition = Vector3.new(position.X + math.sin(b) * radius, y, position.Z + math.cos(b) * radius)
		beams[i].Color = color
	end
end)
table.insert(Rick.Connections, connection)
end