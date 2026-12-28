local E = ...
local Rick = E.Rick
local Palette = E.Palette
return function()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local G = (getgenv and getgenv()) or _G
if G.RickMoonButtonStop then pcall(G.RickMoonButtonStop) end

local gui = Instance.new("ScreenGui")
gui.Name = "RickMoonButton"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
local parented = pcall(function()
	gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not parented or not gui.Parent then
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local button = Instance.new("TextButton")
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.AutoButtonColor = false
button.BorderSizePixel = 0
button.Font = Enum.Font.GothamBold
button.Text = "MOON"
button.Visible = false
button.Parent = gui
Instance.new("UICorner", button).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke")
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = button

local function number(key, default, low, high)
	return math.clamp(tonumber(Rick.Settings[key]) or default, low, high)
end

local editing = nil

local function refresh()
	if Rick.Settings["Moonwalk_Enabled"] ~= true then Rick.MoonHeld = false end
	local visible = editing ~= nil or Rick.Settings["Moonwalk_Enabled"] == true
	button.Visible = visible
	if not visible then return end
	local size = number("Moonwalk Button_Size", 48, 30, 90)
	button.Size = UDim2.fromOffset(size, size)
	local x = editing and editing.x or number("Moonwalk Button_X", 85, 3, 97)
	local y = editing and editing.y or number("Moonwalk Button_Y", 50, 3, 97)
	button.Position = UDim2.fromScale(x / 100, y / 100)
	button.TextSize = math.floor(size * 0.24)
	local on = Rick.MoonHeld == true
	button.BackgroundColor3 = on and Palette.Accent or Palette.SidebarBg
	button.BackgroundTransparency = number("Moonwalk Button_Transparency", 15, 0, 85) / 100
	button.TextColor3 = on and Palette.TextActive or Palette.ButtonText
	stroke.Color = on and Palette.Accent or Palette.BorderActive
	stroke.Thickness = on and 2.5 or 1.5
	if editing then
		stroke.Color = Palette.Accent
		stroke.Thickness = 4
	end
end

local UserInputService = game:GetService("UserInputService")
local held, heldInput = false, nil

local function holdMode()
	return Rick.Settings["Moonwalk Button_Hold Mode"] ~= false
end

local function setMoon(on)
	Rick.MoonHeld = on
	refresh()
end

local function release()
	if held then
		held, heldInput = false, nil
		setMoon(false)
	end
end

local began = button.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if editing then
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
			editing.input, editing.start = input, input.Position
			editing.fromX, editing.fromY = editing.x, editing.y
		end
		return
	end
	if not holdMode() then return end
	if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
		held, heldInput = true, input
		setMoon(true)
	end
end)
local ended = button.InputEnded:Connect(function(input)
	if held and input == heldInput then
		release()
	end
end)
local clicked = button.Activated:Connect(function()
	if editing or holdMode() then return end
	Rick.MoonHeld = not Rick.MoonHeld
	refresh()
end)

local bar = Instance.new("Frame")
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.fromScale(0.5, 0.12)
bar.Size = UDim2.fromOffset(250, 72)
bar.BackgroundColor3 = Palette.SidebarBg
bar.BorderSizePixel = 0
bar.Visible = false
bar.Parent = gui
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 10)

local hint = Instance.new("TextLabel")
hint.BackgroundTransparency = 1
hint.Size = UDim2.new(1, 0, 0, 28)
hint.Font = Enum.Font.GothamBold
hint.TextSize = 13
hint.TextColor3 = Palette.ButtonText
hint.Text = "Drag the MOON button, then SAVE"
hint.Parent = bar

local function barButton(text, x, color, textColor)
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(x, 32)
	b.Size = UDim2.fromOffset(110, 32)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = textColor
	b.Text = text
	b.Parent = bar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	return b
end
local saveButton = barButton("SAVE", 10, Color3.fromRGB(38, 150, 80), Color3.new(1, 1, 1))
local cancelButton = barButton("CANCEL", 130, Color3.fromRGB(70, 70, 70), Color3.new(1, 1, 1))

local function finishEdit(save)
	if not editing then return end
	local x, y = editing.x, editing.y
	editing = nil
	bar.Visible = false
	gui.DisplayOrder = 50
	if save then
		Rick.SetOptOnly("Moonwalk Button_X", math.floor(x * 10 + 0.5) / 10)
		Rick.SetOptOnly("Moonwalk Button_Y", math.floor(y * 10 + 0.5) / 10)
		Rick.ApplyOpt("Moonwalk Button_Enabled", true)
		if Rick.ConfigManager then pcall(Rick.ConfigManager.PersistToDisk) end
	end
	refresh()
end

Rick.EditMoonButton = function()
	if editing then return end
	release()
	editing = { x = number("Moonwalk Button_X", 85, 3, 97), y = number("Moonwalk Button_Y", 50, 3, 97) }
	bar.Visible = true
	gui.DisplayOrder = 10000
	refresh()
end

local saved = saveButton.Activated:Connect(function() finishEdit(true) end)
local cancelled = cancelButton.Activated:Connect(function() finishEdit(false) end)

local dragged = UserInputService.InputChanged:Connect(function(input)
	if not editing or not editing.input then return end
	local mouse = editing.input.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement
	if input ~= editing.input and not mouse then return end
	local screen = gui.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then return end
	local delta = input.Position - editing.start
	editing.x = math.clamp(editing.fromX + delta.X / screen.X * 100, 3, 97)
	editing.y = math.clamp(editing.fromY + delta.Y / screen.Y * 100, 3, 97)
	refresh()
end)
local dropped = UserInputService.InputEnded:Connect(function(input)
	if not editing or not editing.input then return end
	if input == editing.input or input.UserInputType == Enum.UserInputType.MouseButton1 then
		editing.input = nil
	end
end)

local elapsed = 0
local heartbeat
local function stop()
	if heartbeat then heartbeat:Disconnect() end
	release()
	began:Disconnect()
	ended:Disconnect()
	clicked:Disconnect()
	saved:Disconnect()
	cancelled:Disconnect()
	dragged:Disconnect()
	dropped:Disconnect()
	editing = nil
	Rick.EditMoonButton = nil
	gui:Destroy()
end
heartbeat = RunService.Heartbeat:Connect(function(dt)
	if Rick._Unloaded then
		stop()
		return
	end
	if held then
		if (heldInput and heldInput.UserInputState == Enum.UserInputState.End) or not holdMode() then
			release()
		end
	end
	elapsed += dt
	if elapsed >= 0.1 then
		elapsed = 0
		refresh()
	end
end)
-- PC: moonwalk aktif selama tombol ditahan (tombol bisa diganti di menu, kosong = mati)
local UIS = game:GetService("UserInputService")
local heldKey = nil
local digits = { ["0"] = "Zero", ["1"] = "One", ["2"] = "Two", ["3"] = "Three", ["4"] = "Four", ["5"] = "Five", ["6"] = "Six", ["7"] = "Seven", ["8"] = "Eight", ["9"] = "Nine" }
local function wantedKey()
	local name = (tostring(Rick.Settings["Moonwalk_Hold Key"] or "H"):gsub("%s", ""))
	if name == "" then return nil end
	name = digits[name] or (#name == 1 and string.upper(name)) or name
	local ok, code = pcall(function() return Enum.KeyCode[name] end)
	return ok and code or nil
end
local function setMoonKey(on)
	if (Rick.Settings["Moonwalk_Enabled"] == true) ~= on then
		Rick.ApplyOpt("Moonwalk_Enabled", on)
	end
end
local function releaseKey()
	if heldKey then
		heldKey = nil
		setMoonKey(false)
	end
end
local keyConns = {
	UIS.InputBegan:Connect(function(input)
		if UIS:GetFocusedTextBox() then return end
		local code = wantedKey()
		if code and input.KeyCode == code then
			heldKey = code
			setMoonKey(true)
		end
	end),
	UIS.InputEnded:Connect(function(input)
		if heldKey and input.KeyCode == heldKey then releaseKey() end
	end),
	UIS.WindowFocusReleased:Connect(releaseKey),
}
local buttonStop = stop
stop = function()
	releaseKey()
	for _, c in ipairs(keyConns) do c:Disconnect() end
	buttonStop()
end
G.RickMoonButtonStop = stop
refresh()
end