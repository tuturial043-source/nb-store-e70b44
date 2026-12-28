local E = ...
local Rick = E.Rick
local RunService = E.RunService
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

return function()
local G = (getgenv and getgenv()) or _G
if G.VeilFxStop then pcall(G.VeilFxStop) end

local function isOn()
	return not Rick.Settings or Rick.Settings["Veil_Comet FX"] ~= false
end
local terrain = workspace.Terrain
local active = {}
local conns = {}

local NORMAL = { glow = Color3.fromRGB(30, 110, 255), core = Color3.fromRGB(190, 225, 255) }
local PIERCE = { glow = Color3.fromRGB(0, 220, 255), core = Color3.fromRGB(255, 255, 255) }

local LEVELS = {
	{ name = "Normal",  w = 1,   spark = 1,   rate = 70,  bolt = 0.09, ring = 1 },
	{ name = "Thick",   w = 1.8, spark = 1.5, rate = 110, bolt = 0.18, ring = 1.3 },
	{ name = "Heavy",   w = 2.8, spark = 2.2, rate = 160, bolt = 0.3,  ring = 1.7 },
	{ name = "Extreme", w = 4.2, spark = 3,   rate = 240, bolt = 0.48, ring = 2.3 },
}
local level = 2
local function readLevel()
	local name = Rick.Settings and Rick.Settings["Veil_FX Thickness"]
	for i, L in ipairs(LEVELS) do
		if L.name == name then return i end
	end
	return 2
end

local function style(st)
	local L = LEVELS[level]
	st.spark.Size = NumberSequence.new(0.35 * L.spark, 0)
	st.spark.Rate = L.rate
	for _, bolt in ipairs(st.bolts) do
		bolt[3].Width0, bolt[3].Width1 = L.bolt, L.bolt
	end
	st.head.Size = Vector3.one * 0.55 * L.w ^ 0.6
	st.light.Range = 10 + 4 * L.w
end

local GALAXY = { glow = Color3.fromRGB(130, 60, 255), core = Color3.fromRGB(120, 210, 255), galaxy = true }
local GALAXY_PIERCE = { glow = Color3.fromRGB(230, 80, 255), core = Color3.fromRGB(255, 255, 255), galaxy = true }

local function att()
	local a = Instance.new("Attachment")
	a.Parent = terrain
	return a
end

local function trail(st, color, life, fade)
	local a0, a1 = att(), att()
	local t = Instance.new("Trail")
	t.Attachment0, t.Attachment1 = a0, a1
	t.Color = ColorSequence.new(color)
	t.Transparency = NumberSequence.new(fade, 1)
	t.WidthScale = NumberSequence.new(1, 0)
	t.Lifetime = life
	t.LightEmission = 1
	t.LightInfluence = 0
	t.FaceCamera = true
	t.MinLength = 0.05
	t.Parent = a0
	table.insert(st.parts, a0)
	table.insert(st.parts, a1)
	return { a0, a1, t }
end

local function isPiercing(model)
	local aura = model:FindFirstChild("Aura")
	if not aura then return false end
	for _, d in ipairs(aura:GetDescendants()) do
		if (d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")) and d.Enabled then
			return true
		end
	end
	return false
end

local HOLE_PAL, holeFlight
local function palette(model)
	if Rick.Settings and Rick.Settings["Veil_FX Mode"] == "Black Hole" then return HOLE_PAL end
	local pierce = model ~= nil and isPiercing(model)
	if Rick.Settings and Rick.Settings["Veil_FX Mode"] == "Galaxy Vortex" then
		return pierce and GALAXY_PIERCE or GALAXY
	end
	return pierce and PIERCE or NORMAL
end

local function start(model)
	local pal = palette(model)
	local pos = model:GetPivot().Position
	local st = { model = model, parts = {}, pal = pal, last = pos, dir = Vector3.new(0, 0, -1), history = { pos }, t = 0, boltAt = 0, bolts = {} }
	st.glow = trail(st, pal.glow, 0.9, 0.2)
	st.core = trail(st, Color3.new(1, 1, 1), 0.5, 0)
	st.aura = trail(st, pal.glow, 0.75, 0.7)
	st.ribbons = { trail(st, pal.core, 0.6, 0.15), trail(st, pal.glow, 0.6, 0.15) }
	local head = Instance.new("Part")
	head.Shape, head.Material = Enum.PartType.Ball, Enum.Material.Neon
	head.Anchored, head.CanCollide, head.CanQuery, head.CanTouch = true, false, false, false
	head.CastShadow = false
	head.Color = pal.core
	head.CFrame = CFrame.new(pos)
	head.Parent = workspace.CurrentCamera
	st.head = head
	local light = Instance.new("PointLight")
	light.Color = pal.glow
	light.Brightness = 5
	light.Parent = head
	st.light = light
	table.insert(st.parts, head)
	st.sparkAtt = att()
	table.insert(st.parts, st.sparkAtt)
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	p.Color = ColorSequence.new(pal.core, pal.glow)
	p.Size = NumberSequence.new(0.35, 0)
	p.Lifetime = NumberRange.new(0.25, 0.5)
	p.Speed = NumberRange.new(1, 4)
	p.SpreadAngle = Vector2.new(180, 180)
	p.Rate = 70
	p.LightEmission = 1
	p.Parent = st.sparkAtt
	st.spark = p
	for i = 1, 5 do
		local a0, a1 = att(), att()
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = a0, a1
		b.Color = ColorSequence.new(pal.core)
		b.Width0, b.Width1 = 0.09, 0.09
		b.LightEmission = 1
		b.FaceCamera = true
		b.Segments = 1
		b.Enabled = false
		b.Parent = a0
		table.insert(st.parts, a0)
		table.insert(st.parts, a1)
		st.bolts[i] = { a0, a1, b }
	end
	if pal.galaxy then
		table.insert(st.ribbons, trail(st, Color3.fromRGB(255, 120, 230), 0.6, 0.15))
		st.spark.Color = ColorSequence.new(Color3.new(1, 1, 1), pal.glow)
		st.spark.Lifetime = NumberRange.new(0.6, 1.1)
		st.spark.Speed = NumberRange.new(3, 9)
	end
	style(st)
	if pal.hole then holeFlight(st) end
	active[model] = st
end

local function fractal(from, to, rough, depth)
	local pts = { from, to }
	local offset = (to - from).Magnitude * rough
	for _ = 1, depth do
		local nextPts = { pts[1] }
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local dir = (b - a).Unit
			local rand = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			rand -= dir * rand:Dot(dir)
			nextPts[#nextPts + 1] = a:Lerp(b, 0.35 + math.random() * 0.3) + rand * offset
			nextPts[#nextPts + 1] = b
		end
		pts, offset = nextPts, offset * 0.5
	end
	return pts
end

local function drawBolt(parts, pts, width, color)
	local atts = {}
	for i, p in ipairs(pts) do
		local a = att()
		a.WorldPosition = p
		atts[i], parts[#parts + 1] = a, a
	end
	local n = #pts - 1
	for i = 1, n do
		local w0, w1 = width * (1 - 0.7 * (i - 1) / n), width * (1 - 0.7 * i / n)
		for layer = 1, 2 do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = atts[i], atts[i + 1]
			local glow = layer == 1
			b.Color = ColorSequence.new(glow and color or Color3.fromRGB(235, 246, 255))
			b.Width0, b.Width1 = w0 * (glow and 4 or 1), w1 * (glow and 4 or 1)
			b.Transparency = NumberSequence.new(glow and 0.7 or 0)
			b.LightEmission, b.LightInfluence = 1, 0
			b.FaceCamera, b.Segments = true, 1
			b.Parent = atts[i]
		end
	end
end

local function destroyAll(parts)
	for _, a in ipairs(parts) do a:Destroy() end
end

---------------------------------------------------------------- mode Black Hole
local HOLE = { glow = Color3.fromRGB(120, 45, 210), core = Color3.fromRGB(4, 2, 8), hole = true }
local HOLE_BLACK = Color3.fromRGB(4, 2, 8)
local SMOKE_TEX = "rbxasset://textures/particles/smoke_main.dds"
local SPARK_TEX = "rbxasset://textures/particles/sparkles_main.dds"

HOLE_PAL = HOLE

local function holeEmitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightInfluence, e.LightEmission, e.Rate = 0, 0, 0
	e.Rotation = NumberRange.new(0, 360)
	for k, v in pairs(props) do e[k] = v end
	e.Parent = parent
	return e
end

-- asap hitam, serpihan hitam, dan percikan ungu tipis sebagai tepi supaya tetap terbaca
local function holeParticles(parent, scale, rate)
	return {
		holeEmitter(parent, { Texture = SMOKE_TEX, Color = ColorSequence.new(HOLE_BLACK), Rate = rate,
			Size = NumberSequence.new(1.1 * scale, 0.1), Transparency = NumberSequence.new(0.15, 1),
			Lifetime = NumberRange.new(0.5, 1.1), Speed = NumberRange.new(0.5, 2.5), SpreadAngle = Vector2.new(180, 180), Drag = 2 }),
		holeEmitter(parent, { Texture = SPARK_TEX, Color = ColorSequence.new(HOLE_BLACK), Rate = rate * 0.7,
			Size = NumberSequence.new(0.4 * scale, 0), Squash = NumberSequence.new(2),
			Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(0),
			Lifetime = NumberRange.new(0.25, 0.6), Speed = NumberRange.new(4, 11), SpreadAngle = Vector2.new(180, 180) }),
		holeEmitter(parent, { Texture = SPARK_TEX, Color = ColorSequence.new(HOLE.glow), Rate = rate * 0.35, LightEmission = 0.8,
			Size = NumberSequence.new(0.22 * scale, 0), Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(1, 4),
			SpreadAngle = Vector2.new(180, 180) }),
	}
end

-- ubah efek terbang jadi komet hitam berekor panjang
function holeFlight(st)
	local function dark(set, life, fade, color)
		local t = set[3]
		t.Lifetime, t.LightEmission = life, 0
		t.Color = ColorSequence.new(color or HOLE_BLACK)
		t.Transparency = NumberSequence.new(fade, 1)
	end
	dark(st.glow, 1.9, 0.05, HOLE.glow)
	st.glow[3].LightEmission = 1
	dark(st.core, 1.4, 0)
	dark(st.aura, 2.3, 0.55, HOLE.glow)
	for i, ribbon in ipairs(st.ribbons) do dark(ribbon, 1.3, 0.2, i == 1 and HOLE.glow or nil) end
	st.head.Color, st.head.Material = HOLE_BLACK, Enum.Material.Neon
	st.spark.Enabled = false
	st.extra = holeParticles(st.sparkAtt, LEVELS[level].spark ^ 0.5, LEVELS[level].rate * 0.6)
	for _, bolt in ipairs(st.bolts) do
		bolt[3].Color, bolt[3].LightEmission = ColorSequence.new(HOLE_BLACK), 0
		local rim = bolt[3]:Clone()
		rim.Color, rim.LightEmission = ColorSequence.new(HOLE.glow), 1
		rim.Transparency = NumberSequence.new(0.7)
		rim.Width0, rim.Width1 = rim.Width0 * 2.8, rim.Width1 * 2.8
		rim.Parent = bolt[1]
		bolt[4] = rim
	end
	st.pathLast = st.last
	if st.model then
		-- tombaknya sendiri disorot, tetap terlihat walau jauh, cepat, atau di balik tembok
		local hl = Instance.new("Highlight")
		hl.Adornee, hl.DepthMode = st.model, Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor, hl.FillTransparency = HOLE.glow, 0.35
		hl.OutlineColor, hl.OutlineTransparency = Color3.fromRGB(230, 200, 255), 0
		hl.Parent = workspace.CurrentCamera
		table.insert(st.parts, hl)
	end
end

-- pecah berserpihan
local function holeShatter(position)
	local k = LEVELS[level].ring
	local parts = {}
	local center = att()
	center.WorldPosition = position
	local function burst(count, props)
		holeEmitter(center, props):Emit(count)
	end
	burst(4, { Texture = SMOKE_TEX, Color = ColorSequence.new(Color3.new(1, 1, 1), HOLE.glow), LightEmission = 1, Brightness = 4,
		Size = NumberSequence.new(2 * k, 8 * k), Transparency = NumberSequence.new(0.1, 1), Lifetime = NumberRange.new(0.12),
		Speed = NumberRange.new(0), ZOffset = 2 })
	burst(90, { Texture = SPARK_TEX, Color = ColorSequence.new(HOLE_BLACK), Size = NumberSequence.new(1.1 * k, 0.1),
		Squash = NumberSequence.new(2.4), Orientation = Enum.ParticleOrientation.VelocityParallel, Rotation = NumberRange.new(0),
		Lifetime = NumberRange.new(0.35, 1), Speed = NumberRange.new(20 * k, 55 * k), SpreadAngle = Vector2.new(180, 180), Drag = 3 })
	burst(35, { Texture = SPARK_TEX, Color = ColorSequence.new(HOLE.glow), LightEmission = 1, Brightness = 3,
		Size = NumberSequence.new(0.35 * k, 0), Lifetime = NumberRange.new(0.4, 1.2), Speed = NumberRange.new(10, 34),
		SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -30, 0), Drag = 1.5 })
	burst(26, { Texture = SMOKE_TEX, Color = ColorSequence.new(HOLE_BLACK), Size = NumberSequence.new(2 * k, 5 * k),
		Transparency = NumberSequence.new(0.2, 1), Lifetime = NumberRange.new(0.8, 1.8), Speed = NumberRange.new(4, 16 * k),
		SpreadAngle = Vector2.new(180, 180), Drag = 3 })
	Debris:AddItem(center, 2.2)

	-- petir hitam menyebar ke segala arah
	local rng = Random.new()
	for _ = 1, 7 do
		local stop = position + rng:NextUnitVector() * rng:NextNumber(4, 8) * k
		local pts = fractal(position, stop, 0.24, 3)
		drawBolt(parts, pts, 0.16 * k, HOLE.glow)
	end
	for _, a in ipairs(parts) do
		for _, b in ipairs(a:GetChildren()) do
			if b:IsA("Beam") and b.Transparency.Keypoints[1].Value == 0 then
				b.Color, b.LightEmission = ColorSequence.new(HOLE_BLACK), 0
			end
		end
		Debris:AddItem(a, 0.22)
	end

	-- serpihan padat yang terlempar lalu jatuh
	local shards = {}
	for i = 1, 16 do
		local p = Instance.new("WedgePart")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material, p.Color = Enum.Material.Neon, i % 4 == 0 and HOLE.glow or HOLE_BLACK
		p.Size = Vector3.new(0.12, rng:NextNumber(0.3, 0.9), rng:NextNumber(0.4, 1.3)) * k ^ 0.5
		p.CFrame = CFrame.new(position)
		p.Parent = workspace.CurrentCamera
		local v = rng:NextUnitVector()
		shards[i] = { p = p, size = p.Size, vel = Vector3.new(v.X, math.abs(v.Y) + 0.2, v.Z) * rng:NextNumber(14, 34),
			spin = rng:NextUnitVector() * 12 }
		Debris:AddItem(p, 1.4)
	end
	local t, conn = 0, nil
	conn = RunService.RenderStepped:Connect(function(dt)
		t += dt
		if t > 1.3 then
			conn:Disconnect()
			return
		end
		for _, s in ipairs(shards) do
			local at = position + s.vel * t + Vector3.new(0, -30 * t * t, 0)
			s.p.CFrame = CFrame.new(at) * CFrame.Angles(s.spin.X * t, s.spin.Y * t, s.spin.Z * t)
			s.p.Size = s.size * math.max(1 - t / 1.3, 0.05)
		end
	end)
	table.insert(conns, conn)

	for _, cfg in ipairs({ { "9116410978", 1.8, 0.8 }, { "9125880974", 2, 0.3 }, { "9125402735", 1.6, 0.5 } }) do
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.PlaybackSpeed = "rbxassetid://" .. cfg[1], cfg[2], cfg[3]
		s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = 20, 250, center
		s:Play()
	end
end

local function impact(position, pal)
	if pal.hole then return holeShatter(position) end
	local anchor = Instance.new("Part")
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.CFrame = CFrame.lookAt(position, workspace.CurrentCamera.CFrame.Position)
	anchor.Parent = workspace
	local ring = Instance.new("CylinderHandleAdornment")
	ring.Adornee = anchor
	ring.Color3 = pal.glow
	local k = LEVELS[level].ring
	ring.Height = 0.1 * k
	ring.Radius, ring.InnerRadius = 0.8 * k, 0.5 * k
	ring.Parent = anchor
	local light = Instance.new("PointLight")
	light.Color = pal.glow
	light.Brightness, light.Range = 6 * k, 16 * k
	light.Parent = anchor
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ring, info, { Radius = 7 * k, InnerRadius = 7 * k - 0.2 * k * k, Transparency = 1 }):Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	local flash = Instance.new("Part")
	flash.Shape, flash.Material = Enum.PartType.Ball, Enum.Material.Neon
	flash.Anchored, flash.CanCollide, flash.CanQuery, flash.CanTouch = true, false, false, false
	flash.CastShadow = false
	flash.Color = pal.core
	flash.Size = Vector3.one * k
	flash.CFrame = CFrame.new(position)
	flash.Parent = anchor
	TweenService:Create(flash, info, { Size = Vector3.one * 6 * k, Transparency = 1 }):Play()
	if pal.galaxy then
		local outer = ring:Clone()
		outer.Adornee, outer.Color3 = anchor, pal.core
		outer.Radius, outer.InnerRadius = 0.5 * k, 0.3 * k
		outer.Transparency = 0
		outer.Parent = anchor
		TweenService:Create(outer, TweenInfo.new(0.6), { Radius = 11 * k, InnerRadius = 11 * k - 0.2, Transparency = 1 }):Play()
		local stars = Instance.new("ParticleEmitter")
		stars.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		stars.Color = ColorSequence.new(pal.core, pal.glow)
		stars.Size = NumberSequence.new(0.6 * k, 0)
		stars.Lifetime = NumberRange.new(0.4, 0.8)
		stars.Speed = NumberRange.new(10 * k, 22 * k)
		stars.SpreadAngle = Vector2.new(180, 180)
		stars.Drag, stars.Rate, stars.LightEmission = 3, 0, 1
		stars.Parent = anchor
		stars:Emit(60)
	end
	Debris:AddItem(anchor, 0.9)
end

local thunderId = "rbxassetid://18315629371"

local function thunder(root)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume = thunderId, 1
	s.RollOffMaxDistance = 250
	local anchor = att()
	anchor.WorldPosition = root.Position
	s.Parent = anchor
	Debris:AddItem(anchor, 3.2)
	s:Play()
	task.delay(2.5, function()
		TweenService:Create(s, TweenInfo.new(0.5), { Volume = 0 }):Play()
	end)
	Debris:AddItem(s, 3.1)
end

local function screenFlash(pos)
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - pos).Magnitude > 90 then return end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Brightness, cc.TintColor = 0.25, Color3.fromRGB(185, 215, 255)
	cc.Parent = cam
	TweenService:Create(cc, TweenInfo.new(0.25), { Brightness = 0, TintColor = Color3.new(1, 1, 1) }):Play()
	Debris:AddItem(cc, 0.3)
end

local function run(duration, step)
	local t = 0
	repeat
		t += RunService.RenderStepped:Wait()
		step(math.min(t / duration, 1))
	until t >= duration
end

-- kanal petir dibangun sekali, lalu hanya terang dan lebarnya yang diubah
local function channel(parts, segs, pts, width, branch)
	local atts = {}
	for i, p in ipairs(pts) do
		local a = att()
		a.WorldPosition = p
		atts[i], parts[#parts + 1] = a, a
	end
	local layers = {
		{ mul = 1, alpha = 0, color = Color3.fromRGB(255, 255, 255), bright = 5 },
		{ mul = 3.2, alpha = 0.55, color = Color3.fromRGB(175, 200, 255), bright = 2.5 },
		{ mul = 9, alpha = 0.88, color = Color3.fromRGB(70, 110, 255), bright = 1.5 },
	}
	local n = #pts - 1
	for i = 1, n do
		local w0, w1 = width * (1 - 0.6 * (i - 1) / n), width * (1 - 0.6 * i / n)
		for _, layer in ipairs(layers) do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = atts[i], atts[i + 1]
			b.Color = ColorSequence.new(layer.color)
			b.LightEmission, b.LightInfluence, b.Brightness = 1, 0, layer.bright
			b.FaceCamera, b.Segments, b.Enabled = true, 1, false
			b.Parent = atts[i]
			segs[#segs + 1] = { b = b, w0 = w0 * layer.mul, w1 = w1 * layer.mul, alpha = layer.alpha,
				at = i / n, branch = branch }
		end
	end
	return atts
end

local function show(segs, power, reveal, branchPower)
	for _, s in ipairs(segs) do
		local p = power * (s.branch and branchPower or 1)
		s.b.Enabled = p > 0.02 and s.at <= reveal
		s.b.Transparency = NumberSequence.new(1 - (1 - s.alpha) * math.min(p, 1))
		s.b.Width0, s.b.Width1 = s.w0 * (0.35 + 0.65 * p), s.w1 * (0.35 + 0.65 * p)
	end
end

local function groundHit(hit)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip = {}
	for _, pl in ipairs(game:GetService("Players"):GetPlayers()) do
		if pl.Character then skip[#skip + 1] = pl.Character end
	end
	params.FilterDescendantsInstances = skip
	local ray = workspace:Raycast(hit, Vector3.new(0, -12, 0), params)
	local floor = ray and ray.Position or hit - Vector3.new(0, 3, 0)

	local a = att()
	a.WorldPosition = floor + Vector3.new(0, 0.3, 0)
	local function emit(count, props)
		local e = Instance.new("ParticleEmitter")
		e.Rate = 0
		for k, v in pairs(props) do e[k] = v end
		e.Parent = a
		e:Emit(count)
	end
	-- percikan yang jatuh oleh gravitasi
	emit(45, { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(90, 150, 255)),
		LightEmission = 1, Brightness = 4, Size = NumberSequence.new(0.35, 0), Squash = NumberSequence.new(2),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Lifetime = NumberRange.new(0.3, 0.9), Speed = NumberRange.new(18, 48),
		SpreadAngle = Vector2.new(75, 75), Acceleration = Vector3.new(0, -70, 0), Drag = 1.5 })
	-- uap dan debu bekas sambaran
	emit(14, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(60, 62, 72)),
		LightInfluence = 1, Size = NumberSequence.new(1.5, 6), Transparency = NumberSequence.new(0.45, 1),
		Lifetime = NumberRange.new(1, 2.2), Speed = NumberRange.new(2, 9), SpreadAngle = Vector2.new(70, 70), Drag = 2.5,
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Acceleration = Vector3.new(0, 1.5, 0) })
	Debris:AddItem(a, 2.5)

	if ray then
		local scorch = Instance.new("Part")
		scorch.Shape, scorch.Material, scorch.Color = Enum.PartType.Cylinder, Enum.Material.SmoothPlastic, Color3.fromRGB(12, 12, 16)
		scorch.Anchored, scorch.CanCollide, scorch.CanQuery, scorch.CanTouch, scorch.CastShadow = true, false, false, false, false
		scorch.Size = Vector3.new(0.05, 6, 6)
		scorch.CFrame = CFrame.lookAt(floor, floor + ray.Normal) * CFrame.Angles(0, math.rad(90), 0)
		scorch.Transparency = 0.25
		scorch.Parent = workspace.CurrentCamera
		TweenService:Create(scorch, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		Debris:AddItem(scorch, 2.6)
	end
end

-- retakan tajam untuk yang dekat, gemuruh yang tertunda dan lebih pelan untuk yang jauh
local function thunderLayers(pos)
	local cam = workspace.CurrentCamera
	local dist = cam and (cam.CFrame.Position - pos).Magnitude or 0
	local far = math.clamp((dist - 25) / 200, 0, 1)
	local a = att()
	a.WorldPosition = pos
	local function play(id, volume, speed, delay)
		task.delay(delay, function()
			if not a.Parent then return end
			local s = Instance.new("Sound")
			s.SoundId, s.Volume, s.PlaybackSpeed = id, volume, speed
			s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = 30, 500, a
			s:Play()
		end)
	end
	if far < 0.6 then play("rbxassetid://9116410978", 2 * (1 - far), 1.25, 0) end
	play("rbxassetid://9125402735", 1.4, 0.45, 0.08 + math.min(dist / 350, 1))
	Debris:AddItem(a, 5)
end

local function strike(root)
	task.spawn(function()
		local hit = root.Position
		local sky = hit + Vector3.new(math.random(-18, 18), 85, math.random(-18, 18))
		local parts, segs = {}, {}
		local mainPts = fractal(sky, hit, 0.2, 5)
		local atts = channel(parts, segs, mainPts, 0.55, false)
		for _ = 1, 6 do
			local from = mainPts[math.random(3, #mainPts - 5)]
			local stop = from + Vector3.new(math.random(-16, 16), -math.random(6, 18), math.random(-16, 16))
			local fork = fractal(from, stop, 0.22, 3)
			channel(parts, segs, fork, 0.2, true)
			local twig = fork[math.random(3, #fork - 2)]
			channel(parts, segs, fractal(twig, twig + Vector3.new(math.random(-6, 6), -math.random(2, 7), math.random(-6, 6)), 0.25, 2), 0.08, true)
		end
		for _, a in ipairs(parts) do Debris:AddItem(a, 3) end

		local lightAtt = att()
		lightAtt.WorldPosition = hit + Vector3.new(0, 3, 0)
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness, light.Parent = Color3.fromRGB(160, 190, 255), 60, 0, lightAtt
		Debris:AddItem(lightAtt, 3)
		local function glow(power, reveal, branchPower)
			show(segs, power, reveal, branchPower)
			light.Brightness = 16 * power * power
		end

		-- 1. leader: samar, merambat dari langit
		run(0.13, function(u) glow(0.22, u, 0.8) end)
		-- 2. sambaran balik: puncak terang
		screenFlash(hit)
		thunder(root)
		thunderLayers(hit)
		impact(hit, { glow = Color3.fromRGB(70, 130, 255), core = Color3.new(1, 1, 1) })
		groundHit(hit)
		run(0.06, function() glow(1, 1, 0.85) end)
		run(0.07, function(u) glow(1 - 0.85 * u, 1, 0.6 * (1 - u)) end)
		-- 3. sambaran ulang di kanal yang sama, makin lemah
		for _, power in ipairs({ 0.75, 0.5 }) do
			task.wait(0.03 + math.random() * 0.04)
			for i = 2, #atts - 1 do
				atts[i].WorldPosition += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.6
			end
			run(0.04, function() glow(power, 1, 0.1) end)
			run(0.06, function(u) glow(power - (power - 0.15) * u, 1, 0) end)
		end
		-- 4. sisa kanal memudar
		run(0.35, function(u) glow(0.18 * (1 - u), 1, 0) end)
		for _, a in ipairs(parts) do a:Destroy() end
		lightAtt:Destroy()
	end)
end

local function addPath(st, position)
	local from = st.pathLast
	if not from or (position - from).Magnitude < 2 then return end
	st.pathLast = position
	local a0, a1 = att(), att()
	a0.WorldPosition, a1.WorldPosition = from, position
	local width = 0.22 * LEVELS[level].w ^ 0.6
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a0, a1
	beam.Color = ColorSequence.new(HOLE.glow)
	beam.Width0, beam.Width1 = width, width
	beam.Transparency = NumberSequence.new(0.15)
	beam.LightEmission, beam.LightInfluence, beam.FaceCamera, beam.Segments = 1, 0, true, 1
	beam.Parent = a0
	table.insert(st.parts, a0)
	table.insert(st.parts, a1)
end

local function finish(model, boom)
	local st = active[model]
	if not st then return end
	active[model] = nil
	st.spark.Enabled = false
	for _, e in ipairs(st.extra or {}) do e.Enabled = false end
	st.head.Transparency = 1
	st.light.Enabled = false
	for _, bolt in ipairs(st.bolts) do
		bolt[3].Enabled = false
		if bolt[4] then bolt[4].Enabled = false end
	end
	if boom then impact(st.last, st.pal) end
	-- Black Hole: sisa lintasan dibiarkan lebih lama supaya lemparan cepat tetap terbaca
	if st.pal.hole then addPath(st, st.last) end
	task.delay(st.pal.hole and 2.5 or 1.2, function()
		for _, a in ipairs(st.parts) do a:Destroy() end
	end)
end

local function setPair(pair, center, offset)
	pair[1].WorldPosition = center + offset
	pair[2].WorldPosition = center - offset
end

table.insert(conns, RunService.RenderStepped:Connect(function(dt)
	local newLevel = readLevel()
	if newLevel ~= level then
		level = newLevel
		for _, st in pairs(active) do style(st) end
	end
	for model, st in pairs(active) do
		if not model.Parent or not isOn() then
			finish(model, false)
		else
			local pos = model:GetPivot().Position
			local move = pos - st.last
			if move.Magnitude > 0.01 then st.dir = move.Unit end
			st.last = pos
			st.t += dt
			local ref = math.abs(st.dir.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis
			local side = st.dir:Cross(ref).Unit
			local up = side:Cross(st.dir).Unit
			local w = LEVELS[level].w
			setPair(st.glow, pos, side * 0.55 * w)
			setPair(st.core, pos, up * 0.14 * w)
			setPair(st.aura, pos, up * 0.8 * w)
			st.head.CFrame = CFrame.new(pos)
			if st.pal.hole then addPath(st, pos) end
			for i, ribbon in ipairs(st.ribbons) do
				local galaxy = st.pal.galaxy
				local a = st.t * (galaxy and 28 or 22) + i * math.pi * 2 / #st.ribbons
				local out = side * math.cos(a) + up * math.sin(a)
				local radius = galaxy and 1.3 or 0.6
				setPair(ribbon, pos + out * radius * w, out * (galaxy and 0.16 or 0.09) * w)
			end
			st.sparkAtt.WorldPosition = pos

			table.insert(st.history, 1, pos)
			st.history[7] = nil
			if st.t - st.boltAt > 0.05 then
				st.boltAt = st.t
				local prev = pos
				for i, bolt in ipairs(st.bolts) do
					local h = st.history[i + 1]
					if h then
						local nextPos = h + side * (math.random() - 0.5) * 1.6 + up * (math.random() - 0.5) * 1.6
						bolt[1].WorldPosition, bolt[2].WorldPosition = prev, nextPos
						bolt[3].Enabled = not st.pal.galaxy and math.random() > (st.pal.hole and 0.25 or 0.7)
						if bolt[4] then bolt[4].Enabled = bolt[3].Enabled end
						prev = nextPos
					else
						bolt[3].Enabled = false
						if bolt[4] then bolt[4].Enabled = false end
					end
				end
			end
		end
	end
end))

local function watch(model)
	if not model:IsA("Model") then return end
	task.defer(function()
		local phase = model:GetAttribute("VeilSpearPhase")
		if not isOn() or model:GetAttribute("VeilSpearId") == nil then return end
		if phase ~= "flight" then
			impact(model:GetPivot().Position, palette(nil))
			return
		end
		start(model)
		local c
		c = model:GetAttributeChangedSignal("VeilSpearPhase"):Connect(function()
			if model:GetAttribute("VeilSpearPhase") ~= "flight" then
				c:Disconnect()
				task.defer(function()
					if active[model] then active[model].last = model:GetPivot().Position end
					finish(model, true)
				end)
			end
		end)
	end)
end

local Players = game:GetService("Players")
local HELD_ARCS, HELD_STEPS = 4, 5
local held = {}
local scanAt, zapAt = 0, 0

local function visiblePart(spear)
	local best, size = nil, 0
	local list = spear:GetDescendants()
	table.insert(list, spear)
	for _, d in ipairs(list) do
		if d:IsA("BasePart") and d.Transparency < 1 and d.LocalTransparencyModifier < 1 and d.Size.Magnitude > size then
			best, size = d, d.Size.Magnitude
		end
	end
	return best
end

local function release(spear)
	local h = held[spear]
	if not h then return end
	held[spear] = nil
	for _, arc in ipairs(h.arcs) do
		for _, a in ipairs(arc.points) do a:Destroy() end
	end
	h.lightAtt:Destroy()
end

local function charge(spear, part)
	local h = { part = part, arcs = {}, lightAtt = att() }
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = NORMAL.glow, 10, 3
	light.Parent = h.lightAtt
	for i = 1, HELD_ARCS do
		local arc = { points = {}, beams = {} }
		for p = 1, HELD_STEPS + 1 do arc.points[p] = att() end
		for p = 1, HELD_STEPS do
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1 = arc.points[p], arc.points[p + 1]
			b.Color = ColorSequence.new(i % 2 == 0 and NORMAL.core or NORMAL.glow)
			b.Width0, b.Width1 = 0.09, 0.05
			b.LightEmission, b.LightInfluence = 1, 0
			b.FaceCamera, b.Segments = true, 1
			b.Parent = arc.points[p]
			arc.beams[p] = b
		end
		h.arcs[i] = arc
	end
	h.mode = Rick.Settings and Rick.Settings["Veil_FX Mode"]
	if h.mode == "Black Hole" then
		light.Color, light.Brightness = HOLE.glow, 1.5
		for _, arc in ipairs(h.arcs) do
			for p = 1, #arc.beams do
				local b = arc.beams[p]
				b.Color, b.LightEmission = ColorSequence.new(HOLE_BLACK), 0
				b.Width0, b.Width1 = 0.14, 0.08
				local rim = b:Clone()
				rim.Color, rim.LightEmission = ColorSequence.new(HOLE.glow), 1
				rim.Transparency = NumberSequence.new(0.72)
				rim.Width0, rim.Width1 = 0.36, 0.22
				rim.Parent = arc.points[p]
				table.insert(arc.beams, rim)
			end
		end
		holeParticles(h.lightAtt, 0.7, 26)
	end
	held[spear] = h
end

local function scan()
	local found = {}
	local function check(container)
		local spear = container and container:FindFirstChild("Spear")
		local part = spear and visiblePart(spear)
		if part then found[spear] = part end
	end
	for _, plr in ipairs(Players:GetPlayers()) do check(plr.Character) end
	local cam = workspace.CurrentCamera
	if cam then
		check(cam:FindFirstChild("VM") or cam:FindFirstChild("ViewModel") or cam:FindFirstChild("Viewmodel"))
	end
	for spear in pairs(held) do
		if not found[spear] or held[spear].part ~= found[spear]
			or held[spear].mode ~= (Rick.Settings and Rick.Settings["Veil_FX Mode"]) then release(spear) end
	end
	for spear, part in pairs(found) do
		if not held[spear] then charge(spear, part) end
	end
end

table.insert(conns, RunService.RenderStepped:Connect(function()
	if Rick.Settings and Rick.Settings["Veil_Held Lightning"] == false then
		for spear in pairs(held) do release(spear) end
		return
	end
	local now = os.clock()
	if now - scanAt > 0.2 then
		scanAt = now
		scan()
	end
	local zap = now - zapAt > 0.05
	if zap then zapAt = now end
	for _, h in pairs(held) do
		local cf, s = h.part.CFrame, h.part.Size
		local axis, u, v, length = cf.LookVector, cf.RightVector, cf.UpVector, s.Z
		if s.X > length then axis, u, length = cf.RightVector, cf.LookVector, s.X end
		if s.Y > length then axis, u, v, length = cf.UpVector, cf.RightVector, cf.LookVector, s.Y end
		h.lightAtt.WorldPosition = cf.Position
		for _, arc in ipairs(h.arcs) do
			if zap then
				arc.offsets = {}
				for p = 1, HELD_STEPS + 1 do
					arc.offsets[p] = Vector2.new(math.random() - 0.5, math.random() - 0.5) * 0.9
				end
				local visible = math.random() > 0.2
				for _, b in ipairs(arc.beams) do b.Enabled = visible end
			end
			for p, a in ipairs(arc.points) do
				local o = arc.offsets and arc.offsets[p] or Vector2.zero
				a.WorldPosition = cf.Position + axis * (((p - 1) / HELD_STEPS - 0.5) * length) + u * o.X + v * o.Y
			end
		end
	end
end))

table.insert(conns, workspace.ChildAdded:Connect(watch))

local function wallSegment(from, to, color, radius)
	local line = Instance.new("CylinderHandleAdornment")
	line.Adornee = terrain
	line.CFrame = CFrame.lookAt((from + to) / 2, to)
	line.Height, line.Radius = (to - from).Magnitude, radius
	line.Color3, line.Transparency = color, 0.25
	line.AlwaysOnTop, line.ZIndex = true, 1
	line.Parent = terrain
	game:GetService("TweenService"):Create(line, TweenInfo.new(1.2), { Transparency = 1, Radius = radius * 0.2 }):Play()
	Debris:AddItem(line, 1.25)
end

table.insert(conns, RunService.RenderStepped:Connect(function()
	if Rick.Settings and Rick.Settings["Veil_Trail Through Walls"] == false then return end
	for model, st in pairs(active) do
		if model.Parent then
			local position = model:GetPivot().Position
			local from = st.wallLast or st.history[1]
			local length = (position - from).Magnitude
			if length > 1.5 then
				if length < 60 then
					wallSegment(from, position, st.pal.glow, 0.1 * LEVELS[level].w ^ 0.6)
				end
				st.wallLast = position
			end
		end
	end
end))
for _, c in ipairs(conns) do table.insert(Rick.Connections, c) end

local VEIL_HIT_DEFAULT = "18315629371"

local function playVeilHit()
	local custom = string.match(tostring(Rick.Settings and Rick.Settings["Veil_Hit Sound ID"] or ""), "%d+")
	local snd = Instance.new("Sound")
	snd.SoundId = "rbxassetid://" .. (custom or VEIL_HIT_DEFAULT)
	snd.Volume = math.clamp(tonumber(Rick.Settings and Rick.Settings["Veil_Hit Volume"]) or 100, 0, 200) / 100
	snd.Parent = game:GetService("SoundService")
	snd:Play()
	Debris:AddItem(snd, 8)
	task.delay(2, function()
		if snd.Parent and not snd.IsLoaded then
			warn("[RICK-VEIL] hit sound " .. snd.SoundId .. " did not load (private or wrong ID)")
		end
	end)
end
G.RickVeilHitTest = playVeilHit

local function hitSurvivor(info)
	local Players = game:GetService("Players")
	local part = info.Part
	local pos = info.Position
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char and plr ~= Players.LocalPlayer and not (plr.Team and plr.Team.Name == "Killer") then
			if typeof(part) == "Instance" and part:IsDescendantOf(char) then
				return true
			end
			local root = char:FindFirstChild("HumanoidRootPart")
			if info.Reason ~= "wall" and root and typeof(pos) == "Vector3" and (root.Position - pos).Magnitude < 5 then
				return true
			end
		end
	end
	return false
end

task.spawn(function()
	local remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes", 30)
	local veil = remotes and remotes:FindFirstChild("Killers") and remotes.Killers:FindFirstChild("Veil")
	local spearState = veil and veil:WaitForChild("SpearState", 30)
	if not spearState then return end
	table.insert(Rick.Connections, spearState.OnClientEvent:Connect(function(action, info)
		if action ~= "stop" or type(info) ~= "table" then return end
		if info.Source ~= game:GetService("Players").LocalPlayer.Character then return end
		print("[RICK-VEIL] spear stop, reason=" .. tostring(info.Reason))
		if Rick.Settings and Rick.Settings["Veil_Hit Sound"] ~= false then
			playVeilHit()
		end
	end))
end)

G.VeilFxStop = function()
	for _, c in ipairs(conns) do c:Disconnect() end
	for model in pairs(active) do finish(model, false) end
	for spear in pairs(held) do release(spear) end
end
end