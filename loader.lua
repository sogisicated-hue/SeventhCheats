--[[
	Seventh Cheats — Glass Key Loader v2
	Animated glass key prompt -> Vampauth HWID check -> payload
]]

local VAMPAUTH_URL = "https://vampauth.com/v1/loaders/d796daf60db8359a164146f33dc4ca8a.lua"

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local parentUI = (gethui and gethui()) or localPlayer:WaitForChild("PlayerGui")

local ACCENT  = Color3.fromRGB(230, 116, 154)
local ACCENT2 = Color3.fromRGB(255, 107, 74)
local TEXT    = Color3.fromRGB(246, 244, 250)
local SUB     = Color3.fromRGB(168, 160, 178)
local BG      = Color3.fromRGB(12, 12, 16)

local key = script_key or (getgenv and getgenv().script_key) or ""

local function make(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	i.Parent = parent
	return i
end
local function corner(i, r) return make("UICorner", { CornerRadius = UDim.new(0, r) }, i) end
local function stroke(i, col, th, tr)
	return make("UIStroke", {
		Color = col or ACCENT, Thickness = th or 1,
		Transparency = tr or 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, i)
end

local function askKey()
	local gui = make("ScreenGui", {
		Name = "SeventhLoader", ResetOnSpawn = false,
		DisplayOrder = 1001, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parentUI)

	-- Dim backdrop
	local dim = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45, BorderSizePixel = 0,
	}, gui)

	-- Panel
	local bg = make("Frame", {
		Size = UDim2.fromOffset(460, 290),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = BG, BackgroundTransparency = 0.06,
		BorderSizePixel = 0, ClipsDescendants = true,
	}, gui)
	corner(bg, 16)
	local mainStroke = stroke(bg, ACCENT, 1.5, 0.25)

	-- Animated gradient top bar
	local topLine = make("Frame", {
		Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, bg)
	local grad = make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, ACCENT),
			ColorSequenceKeypoint.new(0.5, ACCENT2),
			ColorSequenceKeypoint.new(1, ACCENT),
		}),
	}, topLine)

	-- Moving orbs inside panel
	local orbs = {}
	for i = 1, 3 do
		local orb = make("Frame", {
			Size = UDim2.fromOffset(90 + i * 26, 90 + i * 26),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.2 + i * 0.3, 0, 0.2 + i * 0.25, 0),
			BackgroundColor3 = i % 2 == 0 and ACCENT or ACCENT2,
			BackgroundTransparency = 0.88, BorderSizePixel = 0,
		}, bg)
		corner(orb, 999)
		orbs[i] = orb
	end

	-- Header row
	local badge = make("Frame", {
		Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(20, 20),
		BackgroundColor3 = ACCENT, BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, bg)
	corner(badge, 9)
	make("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "✦", Font = Enum.Font.GothamBold,
		TextSize = 14, TextColor3 = Color3.new(1, 1, 1),
	}, badge)

	make("TextLabel", {
		Size = UDim2.new(1, -80, 0, 24), Position = UDim2.fromOffset(58, 18),
		BackgroundTransparency = 1, Text = "Seventh Cheats",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = TEXT,
	}, bg)
	make("TextLabel", {
		Size = UDim2.new(1, -80, 0, 16), Position = UDim2.fromOffset(58, 41),
		BackgroundTransparency = 1, Text = "Key System  •  HWID locked",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = SUB,
	}, bg)

	-- Live status chip
	local chip = make("Frame", {
		Size = UDim2.fromOffset(96, 22), AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 22),
		BackgroundColor3 = Color3.fromRGB(22, 34, 26), BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, bg)
	corner(chip, 11); stroke(chip, Color3.fromRGB(90, 200, 130), 1, 0.55)
	local chipDot = make("Frame", {
		Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(10, 8),
		BackgroundColor3 = Color3.fromRGB(120, 225, 170),
		BorderSizePixel = 0,
	}, chip)
	corner(chipDot, 3)
	make("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(22, 0),
		BackgroundTransparency = 1, Text = "KEYAUTH",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 9,
		TextColor3 = Color3.fromRGB(120, 225, 170),
	}, chip)

	-- Input box
	local inputWrap = make("Frame", {
		Size = UDim2.new(1, -40, 0, 46), Position = UDim2.fromOffset(20, 82),
		BackgroundColor3 = Color3.fromRGB(24, 24, 30),
		BackgroundTransparency = 0.1, BorderSizePixel = 0,
	}, bg)
	corner(inputWrap, 10)
	local inputStroke = stroke(inputWrap, Color3.fromRGB(72, 64, 82), 1, 0.4)

	local input = make("TextBox", {
		Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1, Text = "",
		PlaceholderText = "PASTE-KEY-HERE",
		PlaceholderColor3 = Color3.fromRGB(118, 110, 132),
		TextColor3 = TEXT, Font = Enum.Font.GothamBold,
		TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, inputWrap)

	-- Paste + Copy buttons
	local pasteBtn = make("TextButton", {
		Size = UDim2.fromOffset(30, 26), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -46, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(38, 34, 46),
		Text = "P", Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = SUB, AutoButtonColor = false,
	}, inputWrap); corner(pasteBtn, 6)

	local copyBtn = make("TextButton", {
		Size = UDim2.fromOffset(30, 26), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(38, 34, 46),
		Text = "C", Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = SUB, AutoButtonColor = false,
	}, inputWrap); corner(copyBtn, 6)

	-- Status line
	local status = make("TextLabel", {
		Size = UDim2.new(1, -40, 0, 18), Position = UDim2.fromOffset(22, 136),
		BackgroundTransparency = 1, Text = "Waiting for license key...",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = SUB,
	}, bg)

	-- Progress track
	local progressTrack = make("Frame", {
		Size = UDim2.new(1, -40, 0, 3), Position = UDim2.fromOffset(20, 162),
		BackgroundColor3 = Color3.fromRGB(40, 36, 48), BorderSizePixel = 0,
	}, bg); corner(progressTrack, 2)
	local progressFill = make("Frame", {
		Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
	}, progressTrack); corner(progressFill, 2)

	-- Load button
	local btn = make("TextButton", {
		Size = UDim2.new(1, -40, 0, 44), Position = UDim2.fromOffset(20, 184),
		BackgroundColor3 = ACCENT, Text = "LOAD SEVENTH CHEATS",
		Font = Enum.Font.GothamBold, TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
	}, bg); corner(btn, 10)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(240, 130, 168)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 88, 132)),
		}),
		Rotation = 90,
	}, btn)

	-- Footer
	make("TextLabel", {
		Size = UDim2.new(1, -40, 0, 18), Position = UDim2.fromOffset(20, 246),
		BackgroundTransparency = 1,
		Text = "Paste key (P)  •  Copy (C)  •  Enter to load",
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = SUB,
	}, bg)

	-- Animation loop
	local conn
	conn = game:GetService("RunService").RenderStepped:Connect(function()
		if not gui.Parent then conn:Disconnect() return end
		local t = tick()
		grad.Offset = Vector2.new(math.sin(t * 0.9) * 0.4, 0)
		mainStroke.Transparency = 0.22 + math.sin(t * 2.2) * 0.08
		chipDot.BackgroundTransparency = 0.3 + math.sin(t * 4) * 0.3
		for i, orb in ipairs(orbs) do
			orb.Position = UDim2.new(
				0.2 + i * 0.3 + math.sin(t * 0.5 + i) * 0.05,
				0, 0.2 + i * 0.25 + math.cos(t * 0.4 + i) * 0.05, 0
			)
			orb.BackgroundTransparency = 0.86 + math.sin(t * 0.7 + i) * 0.05
		end
	end)

	input.Focused:Connect(function()
		inputStroke.Color = ACCENT
		inputStroke.Transparency = 0.15
	end)
	input.FocusLost:Connect(function()
		inputStroke.Color = Color3.fromRGB(72, 64, 82)
		inputStroke.Transparency = 0.4
	end)

	local function shake()
		local orig = bg.Position
		for i = 1, 6 do
			local off = (i % 2 == 0) and 8 or -8
			bg.Position = orig + UDim2.fromOffset(off, 0)
			task.wait(0.035)
		end
		bg.Position = orig
	end

	local function setProgress(a)
		TweenService:Create(progressFill, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
			Size = UDim2.new(a, 0, 1, 0),
		}):Play()
	end

	-- Drag
	local dragging, dragStart, startPos = false, nil, nil
	bg.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true; dragStart = inp.Position; startPos = bg.Position
		end
	end)
	local dragConn = game:GetService("UserInputService").InputChanged:Connect(function(inp)
		if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
			local d = inp.Position - dragStart
			bg.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	local endConn = game:GetService("UserInputService").InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)

	local result, waiting = nil, true

	local function submit()
		if not waiting then return end
		local v = input.Text:match("^%s*(.-)%s*$")
		if v == "" then
			status.Text = "Paste a license key first."
			status.TextColor3 = Color3.fromRGB(255, 120, 90)
			shake()
			return
		end
		status.Text = "Validating key with Vampauth..."
		status.TextColor3 = ACCENT
		setProgress(0.7)
		result = v
		waiting = false
	end

	btn.Activated:Connect(submit)
	input.FocusLost:Connect(function(enter) if enter then submit() end end)

	pasteBtn.Activated:Connect(function()
		local ok, clip = pcall(function() return getclipboard() end)
		if ok and clip and clip ~= "" then
			input.Text = clip
			status.Text = "Pasted from clipboard."
			status.TextColor3 = SUB
		else
			status.Text = "Clipboard empty / unavailable."
			status.TextColor3 = Color3.fromRGB(255, 120, 90)
		end
	end)

	copyBtn.Activated:Connect(function()
		local ok = pcall(function() setclipboard(input.Text) end)
		status.Text = ok and "Copied key to clipboard." or "Copy failed."
		status.TextColor3 = ok and SUB or Color3.fromRGB(255, 120, 90)
	end)

	while waiting do task.wait(0.03) end
	setProgress(1)
	status.Text = "Key accepted — loading..."
	status.TextColor3 = Color3.fromRGB(120, 225, 170)

	-- Fade out
	TweenService:Create(bg, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
		BackgroundTransparency = 1, Position = bg.Position + UDim2.fromOffset(0, -20),
	}):Play()
	TweenService:Create(dim, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
	task.wait(0.28)
	if conn then conn:Disconnect() end
	if dragConn then dragConn:Disconnect() end
	if endConn then endConn:Disconnect() end
	gui:Destroy()
	return result
end

if key == "" then
	key = askKey()
end

getgenv().script_key = key
script_key = key

local ok, err = pcall(function()
	local src = game:HttpGet(VAMPAUTH_URL)
	if not src or src == "" or src:lower():find("invalid") then
		error("Invalid key or HWID mismatch")
	end
	loadstring(src)()
end)

if not ok then
	warn("[Seventh] Key check failed: " .. tostring(err))
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Seventh Cheats",
			Text = "Invalid / expired key",
			Duration = 5,
		})
	end)
end
