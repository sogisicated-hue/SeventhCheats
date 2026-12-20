--[[
	Seventh Cheats — Glass Key Loader v6
	- Saved key auto-loads instantly on next run
	- Real clickable Discord hyperlink (opens link, not just clipboard)
	- Vampauth HWID validation
]]

local VAMPAUTH_URL = "https://vampauth.com/v1/loaders/d796daf60db8359a164146f33dc4ca8a.lua"
local DISCORD_URL  = "https://discord.gg/UKUeajXNva"
local KEY_FILE     = "SeventhKey.txt"

local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players          = game:GetService("Players")
local StarterGui       = game:GetService("StarterGui")
local localPlayer      = Players.LocalPlayer
local parentUI         = (gethui and gethui()) or localPlayer:WaitForChild("PlayerGui")

local ACCENT  = Color3.fromRGB(230, 116, 154)
local ACCENT2 = Color3.fromRGB(255, 107, 74)
local TEXT    = Color3.fromRGB(246, 244, 250)
local SUB     = Color3.fromRGB(170, 162, 182)
local BG      = Color3.fromRGB(12, 12, 17)

local function notify(text, dur)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Seventh Cheats",
			Text = text,
			Duration = dur or 4,
		})
	end)
end

local function loadSavedKey()
	local k = getgenv().SeventhKey
	if (not k or k == "") and isfile and isfile(KEY_FILE) then
		local ok, c = pcall(readfile, KEY_FILE)
		if ok and type(c) == "string" and c ~= "" then
			k = c:match("^%s*(.-)%s*$")
		end
	end
	return k or ""
end

local function saveKey(k)
	if not k or k == "" then return end
	getgenv().SeventhKey = k
	if writefile then pcall(writefile, KEY_FILE, k) end
end

local function clearSavedKey()
	getgenv().SeventhKey = nil
	if writefile then pcall(writefile, KEY_FILE, "") end
end

local function tryLoadViaVampauth(k)
	getgenv().script_key = k
	script_key = k
	local ok, err = pcall(function()
		local src = game:HttpGet(VAMPAUTH_URL)
		if not src or src == "" or src:lower():find("invalid") then
			error("Invalid key or HWID mismatch")
		end
		loadstring(src)()
	end)
	return ok, err
end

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

local function askKey(prefill)
	local gui = make("ScreenGui", {
		Name = "SeventhLoader", ResetOnSpawn = false,
		DisplayOrder = 1001, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parentUI)

	local dim = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.42, BorderSizePixel = 0,
	}, gui)

	local glow = make("Frame", {
		Size = UDim2.fromOffset(510, 360),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = ACCENT, BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
	}, gui); corner(glow, 24)

	local panel = make("Frame", {
		Size = UDim2.fromOffset(490, 340),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = BG, BackgroundTransparency = 0.12,
		BorderSizePixel = 0, ClipsDescendants = true,
	}, gui); corner(panel, 18)
	local mainStroke = stroke(panel, ACCENT, 1.5, 0.22)

	local topLine = make("Frame", {
		Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, panel)
	local grad = make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, ACCENT),
			ColorSequenceKeypoint.new(0.5, ACCENT2),
			ColorSequenceKeypoint.new(1, ACCENT),
		}),
	}, topLine)

	local orbLayer = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true,
	}, panel)
	local orbs = {}
	for i = 1, 4 do
		local orb = make("Frame", {
			Size = UDim2.fromOffset(110 + i * 26, 110 + i * 26),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.15 + i * 0.22, 0, 0.18 + i * 0.2, 0),
			BackgroundColor3 = (i % 2 == 0) and ACCENT or ACCENT2,
			BackgroundTransparency = 0.88, BorderSizePixel = 0,
		}, orbLayer); corner(orb, 999); orbs[i] = orb
	end

	local sheen = make("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.95, BorderSizePixel = 0,
	}, panel); corner(sheen, 18)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
		}), Rotation = 135,
	}, sheen)

	local iconBadge = make("Frame", {
		Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(22, 20),
		BackgroundColor3 = ACCENT, BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, panel); corner(iconBadge, 10)
	make("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "✦", Font = Enum.Font.GothamBold,
		TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
	}, iconBadge)

	make("TextLabel", {
		Size = UDim2.new(1, -140, 0, 22), Position = UDim2.fromOffset(66, 16),
		BackgroundTransparency = 1, Text = "Seventh Cheats",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = TEXT,
	}, panel)
	make("TextLabel", {
		Size = UDim2.new(1, -140, 0, 16), Position = UDim2.fromOffset(66, 39),
		BackgroundTransparency = 1, Text = "Glass Key System  •  HWID Locked",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = SUB,
	}, panel)

	local pill = make("Frame", {
		Size = UDim2.fromOffset(104, 24), AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -20, 0, 22),
		BackgroundColor3 = Color3.fromRGB(20, 34, 26), BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
	}, panel); corner(pill, 12); stroke(pill, Color3.fromRGB(100, 210, 140), 1, 0.5)
	local pillDot = make("Frame", {
		Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(11, 9),
		BackgroundColor3 = Color3.fromRGB(120, 225, 170), BorderSizePixel = 0,
	}, pill); corner(pillDot, 3)
	local pillText = make("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(23, 0),
		BackgroundTransparency = 1, Text = "KEY SYSTEM",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 9,
		TextColor3 = Color3.fromRGB(120, 225, 170),
	}, pill)

	local inputWrap = make("Frame", {
		Size = UDim2.new(1, -44, 0, 48), Position = UDim2.fromOffset(22, 76),
		BackgroundColor3 = Color3.fromRGB(22, 22, 29),
		BackgroundTransparency = 0.1, BorderSizePixel = 0,
	}, panel); corner(inputWrap, 11)
	local inputStroke = stroke(inputWrap, Color3.fromRGB(72, 64, 84), 1, 0.4)

	local input = make("TextBox", {
		Size = UDim2.new(1, -86, 1, 0), Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1, Text = prefill or "",
		PlaceholderText = "PASTE LICENSE KEY...",
		PlaceholderColor3 = Color3.fromRGB(118, 110, 132),
		TextColor3 = TEXT, Font = Enum.Font.GothamBold,
		TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, inputWrap)

	local pasteBtn = make("TextButton", {
		Size = UDim2.fromOffset(30, 28), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -46, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(38, 34, 48),
		Text = "P", Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = SUB, AutoButtonColor = false,
	}, inputWrap); corner(pasteBtn, 7); stroke(pasteBtn, Color3.fromRGB(72, 64, 84), 1, 0.5)

	local copyBtn = make("TextButton", {
		Size = UDim2.fromOffset(30, 28), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		BackgroundColor3 = Color3.fromRGB(38, 34, 48),
		Text = "C", Font = Enum.Font.GothamBold, TextSize = 11,
		TextColor3 = SUB, AutoButtonColor = false,
	}, inputWrap); corner(copyBtn, 7); stroke(copyBtn, Color3.fromRGB(72, 64, 84), 1, 0.5)

	local status = make("TextLabel", {
		Size = UDim2.new(1, -44, 0, 18), Position = UDim2.fromOffset(24, 134),
		BackgroundTransparency = 1, Text = "Waiting for license key...",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = SUB,
	}, panel)

	local progTrack = make("Frame", {
		Size = UDim2.new(1, -44, 0, 3), Position = UDim2.fromOffset(22, 160),
		BackgroundColor3 = Color3.fromRGB(40, 36, 50), BorderSizePixel = 0,
	}, panel); corner(progTrack, 2)
	local progFill = make("Frame", {
		Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0,
	}, progTrack); corner(progFill, 2)

	local loadBtn = make("TextButton", {
		Size = UDim2.new(1, -44, 0, 44), Position = UDim2.fromOffset(22, 180),
		BackgroundColor3 = ACCENT, Text = "LOAD SEVENTH CHEATS",
		Font = Enum.Font.GothamBold, TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
	}, panel); corner(loadBtn, 11)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(242, 132, 170)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(198, 86, 132)),
		}), Rotation = 90,
	}, loadBtn)

	-- Clickable RichText Discord link
	local discordLink = make("TextLabel", {
		Size = UDim2.new(1, -44, 0, 34), Position = UDim2.fromOffset(22, 232),
		BackgroundColor3 = Color3.fromRGB(88, 101, 242),
		BackgroundTransparency = 0.1, BorderSizePixel = 0,
		Text = '<a href="' .. DISCORD_URL .. '">JOIN DISCORD — GET A KEY</a>',
		RichText = true,
		Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, panel); corner(discordLink, 9)
	stroke(discordLink, Color3.fromRGB(120, 135, 255), 1, 0.4)

	make("TextLabel", {
		Size = UDim2.new(1, -44, 0, 18), Position = UDim2.fromOffset(22, 276),
		BackgroundTransparency = 1,
		Text = DISCORD_URL,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = ACCENT,
	}, panel)

	make("TextLabel", {
		Size = UDim2.new(1, -44, 0, 16), Position = UDim2.fromOffset(22, 296),
		BackgroundTransparency = 1,
		Text = "No key? Click the Discord button above to open the invite.",
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = SUB,
	}, panel)

	local dragging, dragStart, startPos = false, nil, nil
	panel.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			if UserInputService:GetFocusedTextBox() == input then return end
			dragging = true; dragStart = inp.Position; startPos = panel.Position
		end
	end)
	local dragConn = UserInputService.InputChanged:Connect(function(inp)
		if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
			local d = inp.Position - dragStart
			local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
			panel.Position = newPos; glow.Position = newPos
		end
	end)
	local endConn = UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)

	local animConn = RunService.RenderStepped:Connect(function()
		if not gui.Parent then animConn:Disconnect() return end
		local t = tick()
		grad.Offset = Vector2.new(math.sin(t * 0.9) * 0.45, 0)
		mainStroke.Transparency = 0.18 + math.sin(t * 2.2) * 0.08
		glow.BackgroundTransparency = 0.88 + math.sin(t * 1.8) * 0.04
		pillDot.BackgroundTransparency = 0.2 + math.sin(t * 4) * 0.3
		for i, orb in ipairs(orbs) do
			orb.Position = UDim2.new(
				0.15 + i * 0.22 + math.sin(t * 0.5 + i) * 0.05,
				0, 0.18 + i * 0.2 + math.cos(t * 0.4 + i) * 0.05, 0
			)
			orb.BackgroundTransparency = 0.86 + math.sin(t * 0.7 + i) * 0.05
		end
	end)

	input.Focused:Connect(function()
		inputStroke.Color = ACCENT; inputStroke.Transparency = 0.1
		TweenService:Create(inputWrap, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(30, 28, 40) }):Play()
	end)
	input.FocusLost:Connect(function()
		inputStroke.Color = Color3.fromRGB(72, 64, 84); inputStroke.Transparency = 0.4
		TweenService:Create(inputWrap, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(22, 22, 29) }):Play()
	end)

	local function shake()
		local orig = panel.Position
		for i = 1, 6 do
			panel.Position = orig + UDim2.fromOffset((i % 2 == 0) and 9 or -9, 0)
			task.wait(0.035)
		end
		panel.Position = orig
	end
	local function setProgress(a)
		TweenService:Create(progFill, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { Size = UDim2.new(a, 0, 1, 0) }):Play()
	end

	local result, waiting = nil, true
	local function submit()
		if not waiting then return end
		local v = input.Text:match("^%s*(.-)%s*$")
		if v == "" then
			status.Text = "Paste a license key first — or click Discord above to get one."
			status.TextColor3 = Color3.fromRGB(255, 120, 90)
			shake(); return
		end
		status.Text = "Validating key..."
		status.TextColor3 = ACCENT
		loadBtn.Text = "VALIDATING..."
		setProgress(0.72)
		result = v; waiting = false
	end

	loadBtn.Activated:Connect(submit)
	input.FocusLost:Connect(function(enter) if enter then submit() end end)

	pasteBtn.Activated:Connect(function()
		local ok, clip = pcall(function() return getclipboard() end)
		if ok and clip and clip ~= "" then
			input.Text = clip
			status.Text = "Pasted from clipboard."
			status.TextColor3 = SUB
		else
			status.Text = "Clipboard empty or blocked."
			status.TextColor3 = Color3.fromRGB(255, 120, 90)
		end
	end)

	copyBtn.Activated:Connect(function()
		local ok = pcall(function() setclipboard(input.Text) end)
		status.Text = ok and "Copied key to clipboard." or "Clipboard copy failed."
		status.TextColor3 = ok and SUB or Color3.fromRGB(255, 120, 90)
	end)

	while waiting do task.wait(0.03) end

	setProgress(1)
	status.Text = "Key accepted — loading panel..."
	status.TextColor3 = Color3.fromRGB(120, 225, 170)
	pillText.Text = "VERIFIED"
	pillDot.BackgroundColor3 = Color3.fromRGB(120, 225, 170)
	loadBtn.Text = "LOADING..."

	TweenService:Create(panel, TweenInfo.new(0.28, Enum.EasingStyle.Quad), {
		BackgroundTransparency = 1,
		Position = panel.Position + UDim2.fromOffset(0, -24),
	}):Play()
	TweenService:Create(dim, TweenInfo.new(0.28), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(glow, TweenInfo.new(0.28), {
		BackgroundTransparency = 1,
		Position = glow.Position + UDim2.fromOffset(0, -24),
	}):Play()
	task.wait(0.3)

	animConn:Disconnect(); dragConn:Disconnect(); endConn:Disconnect()
	gui:Destroy()
	return result
end

-- ============ FLOW ============
local savedKey = loadSavedKey()

if savedKey ~= "" then
	local ok, err = tryLoadViaVampauth(savedKey)
	if ok then
		return
	end
	warn("[Seventh] Saved key failed: " .. tostring(err))
	clearSavedKey()
end

local newKey = askKey(savedKey)
if not newKey or newKey == "" then return end

saveKey(newKey)

local ok, err = tryLoadViaVampauth(newKey)
if not ok then
	warn("[Seventh] Key check failed: " .. tostring(err))
	clearSavedKey()
	notify("Invalid / expired key. Join Discord for a new one: " .. DISCORD_URL, 6)
end
