--[[
	Seventh Cheats v18.0 — Glass Edition Payload (Solara Safe)
	Loaded by Vampauth loader. No key gate inside.
	Explicit pixel-height cards (no blank tabs), Home first, account card, 110+ features.
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local HttpService      = game:GetService("HttpService")
local StarterGui       = game:GetService("StarterGui")
local TweenService     = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera
while not camera do task.wait(); camera = workspace.CurrentCamera end

local DrawingLib   = Drawing or (getgenv and getgenv().Drawing)
local hookfunction = hookfunction or (getgenv and getgenv().hookfunction)
local newcclosure  = newcclosure or (getgenv and getgenv().newcclosure) or function(f) return f end
local protect_gui  = (syn and syn.protect_gui) or (getgenv and getgenv().protect_gui)

if getgenv().SeventhRunning then pcall(function() getgenv().SeventhUnload() end) end
getgenv().SeventhRunning = true
pcall(function() RunService:UnbindFromRenderStep("SeventhAimStep") end)
pcall(function() RunService:UnbindFromRenderStep("SeventhFlyStep") end)

local KILLED = false
local CONNECTIONS = {}
local function trackConn(c) table.insert(CONNECTIONS, c); return c end

local DEBUG_LOG, ERR_COUNT = {}, 0
local function dbg(msg, lvl)
	table.insert(DEBUG_LOG, string.format("[%s] %s", lvl or "INFO", tostring(msg)))
	if #DEBUG_LOG > 160 then table.remove(DEBUG_LOG, 1) end
end
local function dbgErr(tag, err)
	ERR_COUNT += 1
	if ERR_COUNT <= 30 then dbg(tag .. ": " .. tostring(err), "ERR") end
end

local mouseMover    = (getgenv and (getgenv().mousemoverel or getgenv().MouseMoveRel))
	or rawget(_G, "mousemoverel") or mousemoverel
local mouse1click   = (getgenv and getgenv().mouse1click) or mouse1click
local mouse1press   = (getgenv and getgenv().mouse1press) or mouse1press
local mouse1release = (getgenv and getgenv().mouse1release) or mouse1release
local hasMouseMove  = mouseMover ~= nil

dbg("Drawing: " .. tostring(DrawingLib ~= nil) .. " | mouse: " .. tostring(hasMouseMove)
	.. " | hook: " .. tostring(hookfunction ~= nil) .. " | protect: " .. tostring(protect_gui ~= nil))

local Whitelisted, refreshers = {}, {}
local window, backdrop, orbLayer, ToggleCosmicSky, STREAMPROOF = nil, nil, nil, nil, false
local streamBadge = nil

local T = {
	bg        = Color3.fromRGB(11, 11, 14),
	panel     = Color3.fromRGB(17, 17, 21),
	side      = Color3.fromRGB(26, 22, 32),
	sideGlass = Color3.fromRGB(20, 16, 26),
	card      = Color3.fromRGB(23, 23, 28),
	row       = Color3.fromRGB(29, 29, 35),
	stroke    = Color3.fromRGB(68, 60, 78),
	accent    = Color3.fromRGB(230, 116, 154),
	accent2   = Color3.fromRGB(255, 107, 74),
	text      = Color3.fromRGB(246, 244, 250),
	sub       = Color3.fromRGB(168, 160, 178),
	off       = Color3.fromRGB(62, 58, 72),
	glass     = Color3.fromRGB(14, 14, 18),
	risk      = Color3.fromRGB(255, 120, 90),
}

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(inst, r) return make("UICorner", { CornerRadius = UDim.new(0, r) }, inst) end
local function addStroke(inst, col, th, tr)
	return make("UIStroke", {
		Color = col or T.stroke, Thickness = th or 1,
		Transparency = tr or 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, inst)
end
local function healthColor(f) return Color3.fromRGB(255, 65, 95):Lerp(Color3.fromRGB(90, 235, 145), math.clamp(f, 0, 1)) end
local function notify(text, dur)
	pcall(function() StarterGui:SetCore("SendNotification", { Title = "Seventh Cheats", Text = text, Duration = dur or 3 }) end)
end
local function keyNameToEnum(n) return Enum.KeyCode[n] end
local function hsvToColor(h, s, v)
	local r, g, b
	local i = math.floor(h * 6)
	local f = h * 6 - i
	local p = v * (1 - s)
	local q = v * (1 - f * s)
	local t = v * (1 - (1 - f) * s)
	local m = i % 6
	if m == 0 then r,g,b = v,t,p
	elseif m == 1 then r,g,b = q,v,p
	elseif m == 2 then r,g,b = p,v,t
	elseif m == 3 then r,g,b = p,q,v
	elseif m == 4 then r,g,b = t,p,v
	else r,g,b = v,p,q end
	return Color3.new(r, g, b)
end

local CFG = {
	AimEnabled = false, AimKey = "MouseButton2", AimToggleType = "Hold",
	AimToggleKey = "RightShift", AimMethod = "Camera Teleport",
	AimHitPart = "Head", AimFOV = 160, AimDistance = 500,
	AimSmoothness = 4, AimPredictionX = 0.04, AimPredictionY = 0.04,
	AimTeamCheck = true, AimWallCheck = true, AimHealthCheck = true,
	AimFOVEnabled = true, AimSmoothCurve = "Linear", AimTargetSort = "Crosshair",
	AimCameraLock = false, AimMouseSens = 1.0, AimJitter = 0, AimAssistStrength = 0.6,

	SilentEnabled = false, SilentKey = "MouseButton2", SilentToggleType = "Hold",
	SilentHitPart = "Head", SilentDistance = 500, SilentFOV = 140,
	SilentSmoothness = 3, SilentPredictionX = 0.04, SilentPredictionY = 0.04,
	SilentFOVEnabled = true, SilentTeamCheck = true, SilentWallCheck = true,
	SilentJitter = 0, SilentHitChance = 100,

	TriggerEnabled = false, TriggerKey = "LeftShift", TriggerToggleType = "Toggle",
	TriggerFOV = 120, TriggerDelay = 40, TriggerRelease = 25,
	TriggerTeamCheck = true, TriggerWallCheck = true, AutoClicker = false,
	AutoClickerDelay = 80, TriggerHeadOnly = true, TriggerHealthCheck = true,
	TriggerMinHP = 1, TriggerMaxDelay = 90,

	ESPEnabled = false, ESPTeamCheck = true, ESPHealthCheck = true,
	ESPBox = true, ESPBoxThickness = 1, ESPName = true, ESPDistance = true,
	ESPSkeleton = true, ESPSkeletonThickness = 1, ESPTracer = false,
	ESPTracerThickness = 1, ESPTracerOrigin = "Bottom",
	ESPHealthBar = true, ESPHealthWidth = 3, ESPHeadDot = true, ESPHeadDotSize = 3,
	ESPItem = false, ESPMaxDistance = 800, ESPColor = Color3.fromRGB(230, 116, 154),
	ESPUpdateInterval = 1.0,
	Chams = false, ChamsTransparency = 0.45,
	Fullbright = false, RemoveFog = false, RemoveBloom = false,
	RemoveBlur = false, RemoveSunrays = false, RemoveAtmosphere = false,
	TimeOverride = false, TimeValue = 14,
	CustomCrosshair = false, CrosshairSize = 6, CrosshairThickness = 2,
	CrosshairColor = Color3.fromRGB(230, 116, 154), CrosshairStyle = "Cross",
	CameraFOV = 70, CameraFOVEnabled = false,

	WalkSpeed = 16, WalkSpeedEnabled = false,
	JumpPower = 50, JumpPowerEnabled = false,
	Freecam = false, AutoAFK = false, ClickTP = false,
	HitboxExpander = false, HitboxSize = 5,
	FlyEnabled = false, FlySpeed = 60, Noclip = false,
	GravityEnabled = false, GravityValue = 196.2,
	AutoRespawn = false, AutoJump = false, Spin = false, SpinSpeed = 12,

	CosmicSky = false, RCS = false, RCSStrength = 0.5, AntiFling = false,
	PauseOnOpen = true, ESPThrottle = true,
	MenuKey = "RightShift", PanicKey = "Delete", KillKey = "F9", StreamproofKey = "F10",
	Binds = {}, WhitelistedIds = {},
}
local DEFAULTS = {}
for k, v in pairs(CFG) do
	if k ~= "WhitelistedIds" and k ~= "Binds" then DEFAULTS[k] = v end
end

local function SaveConfig()
	local data = {}
	for k, v in pairs(CFG) do
		if k ~= "WhitelistedIds" and k ~= "Binds" then
			data[k] = typeof(v) == "Color3" and { R = v.R, G = v.G, B = v.B } or v
		end
	end
	data.Binds = CFG.Binds
	local wl = {}; for uid in pairs(CFG.WhitelistedIds) do table.insert(wl, uid) end
	data.Whitelist = wl
	local ok, enc = pcall(function() return HttpService:JSONEncode(data) end)
	if not ok then notify("Save failed", 3) return end
	if writefile then pcall(writefile, "SeventhConfig.json", enc); notify("Config saved", 3)
	else getgenv().SeventhConfig = enc; notify("Config saved (session)", 3) end
end

local function LoadConfig()
	local content
	if isfile and isfile("SeventhConfig.json") then
		local ok, c = pcall(readfile, "SeventhConfig.json")
		if ok and c and #c > 0 then content = c end
	end
	if not content and getgenv().SeventhConfig then content = getgenv().SeventhConfig end
	if not content then notify("No config", 3) return end
	local ok, dec = pcall(function() return HttpService:JSONDecode(content) end)
	if not ok or not dec then notify("Load failed", 3) return end
	for k, v in pairs(dec) do
		if k ~= "Whitelist" and k ~= "Binds" and CFG[k] ~= nil then
			CFG[k] = (type(v) == "table" and v.R) and Color3.new(v.R, v.G, v.B) or v
		end
	end
	if type(dec.Binds) == "table" then CFG.Binds = dec.Binds end
	CFG.WhitelistedIds = {}
	for _, uid in ipairs(dec.Whitelist or {}) do
		CFG.WhitelistedIds[uid] = true
		local p = Players:GetPlayerByUserId(uid)
		if p then Whitelisted[p] = true end
	end
	for _, r in ipairs(refreshers) do pcall(r) end
	ToggleCosmicSky(CFG.CosmicSky)
	notify("Config loaded", 3)
end

trackConn(Players.PlayerAdded:Connect(function(p)
	if p ~= localPlayer and CFG.WhitelistedIds[p.UserId] then Whitelisted[p] = true end
end))
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= localPlayer and CFG.WhitelistedIds[p.UserId] then Whitelisted[p] = true end
end

local OriginalState = {
	Sky = Lighting:FindFirstChildOfClass("Sky"),
	Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
	ExposureCompensation = Lighting.ExposureCompensation,
	FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
}
function ToggleCosmicSky(enable)
	for _, n in ipairs({"SeventhSky","SeventhAtmosphere","SeventhBloom","SeventhColor"}) do
		local o = Lighting:FindFirstChild(n); if o then o:Destroy() end
	end
	if enable then
		if OriginalState.Sky then OriginalState.Sky.Parent = nil end
		local Sky = Instance.new("Sky"); Sky.Name = "SeventhSky"
		Sky.SkyboxBk = "rbxassetid://159454299"; Sky.SkyboxDn = "rbxassetid://159454296"
		Sky.SkyboxFt = "rbxassetid://159454293"; Sky.SkyboxLf = "rbxassetid://159454286"
		Sky.SkyboxRt = "rbxassetid://159454300"; Sky.SkyboxUp = "rbxassetid://159454288"
		Sky.CelestialBodiesShown = true; Sky.MoonAngularSize = 30
		Sky.MoonTextureId = "rbxasset://sky/moon.jpg"; Sky.SunAngularSize = 0
		Sky.StarCount = 3000; Sky.Parent = Lighting
		local A = Instance.new("Atmosphere"); A.Name = "SeventhAtmosphere"
		A.Density = 0.25; A.Offset = 0.1; A.Color = Color3.fromRGB(150, 145, 255)
		A.Decay = Color3.fromRGB(35, 25, 100); A.Glare = 0.2; A.Haze = 1.5; A.Parent = Lighting
		local B = Instance.new("BloomEffect"); B.Name = "SeventhBloom"
		B.Intensity = 0.35; B.Size = 32; B.Threshold = 1.2; B.Parent = Lighting
		local Cc = Instance.new("ColorCorrectionEffect"); Cc.Name = "SeventhColor"
		Cc.Brightness = 0.02; Cc.Contrast = 0.15; Cc.Saturation = 0.2
		Cc.TintColor = Color3.fromRGB(195, 185, 255); Cc.Parent = Lighting
		Lighting.ClockTime = 0; Lighting.Brightness = 2; Lighting.ExposureCompensation = 0.1
	else
		if OriginalState.Sky then OriginalState.Sky.Parent = Lighting end
		Lighting.Ambient = OriginalState.Ambient; Lighting.OutdoorAmbient = OriginalState.OutdoorAmbient
		Lighting.Brightness = OriginalState.Brightness; Lighting.ClockTime = OriginalState.ClockTime
		Lighting.ExposureCompensation = OriginalState.ExposureCompensation
	end
end

-- ============================================================
-- ESP / ENGINE
-- ============================================================
local tracked = {}
local fovCircle, silentFovCircle
if DrawingLib then
	fovCircle = DrawingLib.new("Circle")
	fovCircle.Thickness = 1.5; fovCircle.Filled = false; fovCircle.NumSides = 72; fovCircle.Visible = false
	silentFovCircle = DrawingLib.new("Circle")
	silentFovCircle.Thickness = 1.5; silentFovCircle.Filled = false; silentFovCircle.NumSides = 72; silentFovCircle.Visible = false
end

local function trackPlayer(player)
	if player == localPlayer or not DrawingLib or tracked[player] then return end
	tracked[player] = {
		box = DrawingLib.new("Square"), nameText = DrawingLib.new("Text"),
		distText = DrawingLib.new("Text"), healthBg = DrawingLib.new("Square"),
		healthBar = DrawingLib.new("Square"), headDot = DrawingLib.new("Circle"),
		tracer = DrawingLib.new("Line"), itemText = DrawingLib.new("Text"),
		skeleton = {},
	}
	local t = tracked[player]
	t.box.Visible = false; t.box.Thickness = 1; t.box.Filled = false
	t.nameText.Visible = false; t.nameText.Center = true; t.nameText.Outline = true; t.nameText.Size = 13; t.nameText.Font = 2
	t.distText.Visible = false; t.distText.Center = true; t.distText.Outline = true; t.distText.Size = 12; t.distText.Font = 2
	t.itemText.Visible = false; t.itemText.Center = true; t.itemText.Outline = true; t.itemText.Size = 11; t.itemText.Font = 2
	t.healthBg.Visible = false; t.healthBg.Color = Color3.new(0, 0, 0); t.healthBg.Filled = true; t.healthBg.Transparency = 0.4
	t.healthBar.Visible = false; t.healthBar.Filled = true
	t.headDot.Visible = false; t.headDot.Filled = true; t.headDot.Radius = 3
	t.tracer.Visible = false; t.tracer.Thickness = 1
end
for _, p in ipairs(Players:GetPlayers()) do trackPlayer(p) end
trackConn(Players.PlayerAdded:Connect(trackPlayer))
trackConn(Players.PlayerRemoving:Connect(function(p)
	if tracked[p] then
		for _, obj in pairs(tracked[p]) do
			if typeof(obj) == "table" then for _, l in pairs(obj) do pcall(function() l:Remove() end) end
			else pcall(function() obj:Remove() end) end
		end
		tracked[p] = nil
	end
end))

local chams = {}
local function updateChams()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character then
			local isWL = Whitelisted[p] == true
			local skip = CFG.ESPTeamCheck and (p.Team == localPlayer.Team) and p.Team ~= nil and not isWL
			local want = CFG.ESPEnabled and CFG.Chams and not skip and not STREAMPROOF
			if want then
				local col = isWL and Color3.fromRGB(0, 255, 120) or CFG.ESPColor
				if not chams[p] or chams[p].Parent ~= p.Character then
					if chams[p] then chams[p]:Destroy() end
					local hl = Instance.new("Highlight")
					hl.FillColor = col; hl.OutlineColor = col
					hl.FillTransparency = CFG.ChamsTransparency
					hl.Parent = p.Character; chams[p] = hl
				else
					chams[p].FillColor = col; chams[p].OutlineColor = col
					chams[p].FillTransparency = CFG.ChamsTransparency
				end
			elseif chams[p] then
				chams[p]:Destroy(); chams[p] = nil
			end
		end
	end
end

local espLastTick = 0
local envApplied = {}
local function applyEnvironment()
	if CFG.Fullbright then
		Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
	elseif envApplied.full then
		Lighting.Brightness = OriginalState.Brightness
		Lighting.Ambient = OriginalState.Ambient; Lighting.OutdoorAmbient = OriginalState.OutdoorAmbient
	end
	envApplied.full = CFG.Fullbright
	Lighting.FogEnd = CFG.RemoveFog and 1e6 or OriginalState.FogEnd
	if CFG.TimeOverride then Lighting.ClockTime = CFG.TimeValue
	elseif envApplied.time then Lighting.ClockTime = OriginalState.ClockTime end
	envApplied.time = CFG.TimeOverride
	for _, fx in ipairs(Lighting:GetChildren()) do
		if fx:IsA("BloomEffect") and CFG.RemoveBloom then fx.Enabled = false
		elseif fx:IsA("BlurEffect") and CFG.RemoveBlur then fx.Enabled = false
		elseif fx:IsA("SunRaysEffect") and CFG.RemoveSunrays then fx.Enabled = false
		elseif fx:IsA("Atmosphere") and CFG.RemoveAtmosphere then fx.Density = 0 end
	end
end

local pulseT = 0
trackConn(RunService.RenderStepped:Connect(function(dt)
	if KILLED then return end
	local ok, err = pcall(function()
		pulseT = pulseT + dt
		updateChams()
		if DrawingLib then
			local vp = camera.ViewportSize
			if fovCircle then
				fovCircle.Visible = CFG.AimEnabled and CFG.AimFOVEnabled and not STREAMPROOF
				if fovCircle.Visible then
					fovCircle.Position = vp / 2
					fovCircle.Radius = CFG.AimFOV + math.sin(pulseT * 2.2) * 2.5
					fovCircle.Color = CFG.ESPColor
					fovCircle.Transparency = 0.42 + math.sin(pulseT * 3) * 0.08
				end
			end
			if silentFovCircle then
				silentFovCircle.Visible = CFG.SilentEnabled and CFG.SilentFOVEnabled and not STREAMPROOF
				if silentFovCircle.Visible then
					silentFovCircle.Position = vp / 2
					silentFovCircle.Radius = CFG.SilentFOV + math.sin(pulseT * 2.2 + 1) * 2.5
					silentFovCircle.Color = Color3.fromRGB(255, 255, 255)
					silentFovCircle.Transparency = 0.42 + math.sin(pulseT * 3 + 1) * 0.08
				end
			end
		end
		if CFG.ESPThrottle and (tick() - espLastTick) < CFG.ESPUpdateInterval then return end
		espLastTick = tick()
		applyEnvironment()
		if not DrawingLib then return end
		if not CFG.ESPEnabled or STREAMPROOF then
			for _, t in pairs(tracked) do
				t.box.Visible = false; t.nameText.Visible = false; t.distText.Visible = false
				t.healthBg.Visible = false; t.healthBar.Visible = false; t.headDot.Visible = false; t.tracer.Visible = false
				t.itemText.Visible = false
				for _, l in pairs(t.skeleton) do l.Visible = false end
			end
			return
		end
		local myChar = localPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then return end
		local vp = camera.ViewportSize

		for player, t in pairs(tracked) do
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head")
			local isWL = Whitelisted[player] == true
			local skip = (CFG.ESPTeamCheck and player.Team == localPlayer.Team and player.Team ~= nil and not isWL)
				or (CFG.ESPHealthCheck and (not hum or hum.Health <= 0))
			local dist = (hrp and myRoot) and (hrp.Position - myRoot.Position).Magnitude or 9999

			if not (char and hum and hrp and head) or skip or dist > CFG.ESPMaxDistance then
				t.box.Visible = false; t.nameText.Visible = false; t.distText.Visible = false
				t.healthBg.Visible = false; t.healthBar.Visible = false; t.headDot.Visible = false; t.tracer.Visible = false
				t.itemText.Visible = false
				for _, l in pairs(t.skeleton) do l.Visible = false end
				continue
			end

			local hrpPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
			local headPos = camera:WorldToViewportPoint(head.Position)
			if onScreen and hrpPos.Z > 0 then
				local hFrac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				local col = isWL and Color3.fromRGB(0, 255, 120) or CFG.ESPColor
				local height = math.abs(headPos.Y - hrpPos.Y) * 1.5
				if height < 18 then height = 18 end
				local width = height / 2
				local topY = headPos.Y - height / 4
				local cx = hrpPos.X

				t.box.Visible = CFG.ESPBox
				if CFG.ESPBox then
					t.box.Position = Vector2.new(cx - width / 2, topY)
					t.box.Size = Vector2.new(width, height)
					t.box.Color = col; t.box.Thickness = CFG.ESPBoxThickness
				end
				t.headDot.Visible = CFG.ESPHeadDot
				if CFG.ESPHeadDot then
					t.headDot.Position = Vector2.new(headPos.X, headPos.Y); t.headDot.Color = col
					t.headDot.Radius = CFG.ESPHeadDotSize
				end
				t.nameText.Visible = CFG.ESPName
				if CFG.ESPName then
					t.nameText.Text = player.Name; t.nameText.Color = col
					t.nameText.Position = Vector2.new(cx, topY - 16)
				end
				t.distText.Visible = CFG.ESPDistance
				if CFG.ESPDistance then
					t.distText.Text = string.format("[%dm]", math.floor(dist))
					t.distText.Color = Color3.fromRGB(230, 230, 235)
					t.distText.Position = Vector2.new(cx, topY + height + 4)
				end
				t.healthBg.Visible = CFG.ESPHealthBar; t.healthBar.Visible = CFG.ESPHealthBar
				if CFG.ESPHealthBar then
					t.healthBg.Size = Vector2.new(CFG.ESPHealthWidth + 2, height + 2)
					t.healthBg.Position = Vector2.new(cx - width / 2 - CFG.ESPHealthWidth - 4, topY - 1)
					t.healthBar.Size = Vector2.new(CFG.ESPHealthWidth, height * hFrac)
					t.healthBar.Position = Vector2.new(cx - width / 2 - CFG.ESPHealthWidth - 3, topY + height - (height * hFrac))
					t.healthBar.Color = healthColor(hFrac)
				end
				t.tracer.Visible = CFG.ESPTracer
				if CFG.ESPTracer then
					t.tracer.From = Vector2.new(vp.X / 2, vp.Y); t.tracer.To = Vector2.new(cx, hrpPos.Y)
					t.tracer.Color = col; t.tracer.Thickness = CFG.ESPTracerThickness
				end
				t.itemText.Visible = CFG.ESPItem
				if CFG.ESPItem then
					local tool = char:FindFirstChildOfClass("Tool")
					t.itemText.Text = tool and tool.Name or ""
					t.itemText.Color = col
					t.itemText.Position = Vector2.new(cx, topY + height + 18)
				end
				if CFG.ESPSkeleton then
					local isR6 = char:FindFirstChild("Torso") ~= nil
					local bones = isR6 and {
						{"Head","Torso"},{"Torso","Left Arm"},{"Left Arm","Left Leg"},
						{"Torso","Right Arm"},{"Right Arm","Right Leg"},{"Torso","Left Leg"},{"Torso","Right Leg"},
					} or {
						{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
						{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
						{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
						{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
						{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
					}
					for i, b in ipairs(bones) do
						if not t.skeleton[i] then
							t.skeleton[i] = DrawingLib.new("Line")
							t.skeleton[i].Thickness = CFG.ESPSkeletonThickness
						end
						local p1, p2 = char:FindFirstChild(b[1]), char:FindFirstChild(b[2])
						if p1 and p2 then
							local v1, v2 = camera:WorldToViewportPoint(p1.Position), camera:WorldToViewportPoint(p2.Position)
							t.skeleton[i].Visible = true
							t.skeleton[i].From = Vector2.new(v1.X, v1.Y); t.skeleton[i].To = Vector2.new(v2.X, v2.Y)
							t.skeleton[i].Color = col
						else t.skeleton[i].Visible = false end
					end
				else
					for _, l in pairs(t.skeleton) do l.Visible = false end
				end
			else
				t.box.Visible = false; t.nameText.Visible = false; t.distText.Visible = false
				t.healthBg.Visible = false; t.healthBar.Visible = false; t.headDot.Visible = false; t.tracer.Visible = false
				t.itemText.Visible = false
				for _, l in pairs(t.skeleton) do l.Visible = false end
			end
		end
	end)
	if not ok then dbgErr("ESP", err) end
end))

-- AIM ENGINE
local aimToggled, silentToggled = false, false
local rayParams = RaycastParams.new(); rayParams.FilterType = Enum.RaycastFilterType.Exclude
local silentTarget, origRaycast = nil, nil

local function smoothAlpha(smooth, dt)
	local base = 1 / math.max(smooth, 1)
	if CFG.AimSmoothCurve == "Exponential" then
		return 1 - math.pow(1 - base, math.max(dt * 60, 1))
	elseif CFG.AimSmoothCurve == "Snap" then
		return math.min(base * 2.5, 1)
	end
	return math.clamp(base, 0.02, 1)
end

local function getTarget(fov, hitPart, distLimit, teamCheck, wallCheck, healthCheck)
	local myChar = localPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end
	local mousePos = UserInputService:GetMouseLocation()
	local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local sortMode = CFG.AimTargetSort or "Crosshair"
	local refPos = (sortMode == "FOV") and screenCenter or mousePos
	local best, bestScore = nil, math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character and not Whitelisted[p] then
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			local part = p.Character:FindFirstChild(hitPart)
				or p.Character:FindFirstChild("Head")
				or p.Character:FindFirstChild("HumanoidRootPart")
			local pRoot = p.Character:FindFirstChild("HumanoidRootPart")
			if part and pRoot
				and not (teamCheck and p.Team == localPlayer.Team and p.Team ~= nil)
				and not (healthCheck and (not hum or hum.Health <= 0)) then
				local dist3D = (pRoot.Position - myRoot.Position).Magnitude
				if dist3D <= distLimit then
					local pred = part.Position + part.AssemblyLinearVelocity * Vector3.new(CFG.AimPredictionX, CFG.AimPredictionY, CFG.AimPredictionX)
					local sp, on = camera:WorldToViewportPoint(pred)
					if on and sp.Z > 0 then
						local d2 = (Vector2.new(sp.X, sp.Y) - refPos).Magnitude
						local score = (sortMode == "FOV") and dist3D or d2
						if d2 <= fov and score < bestScore then
							local visible = true
							if wallCheck then
								rayParams.FilterDescendantsInstances = { myChar, camera, p.Character }
								local ray = workspace:Raycast(camera.CFrame.Position, pred - camera.CFrame.Position, rayParams)
								if ray then visible = false end
							end
							if visible then
								bestScore = score
								best = { plr = p, part = part, pos = pred, screen = Vector2.new(sp.X, sp.Y) }
							end
						end
					end
				end
			end
		end
	end
	return best
end

local function enableSilentHook()
	if not hookfunction then return false end
	local ok = pcall(function()
		if not origRaycast then
			origRaycast = hookfunction(workspace.Raycast, newcclosure(function(self, origin, dir, params)
				if silentTarget and silentTarget.pos then
					return origRaycast(self, origin, silentTarget.pos - origin, params)
				end
				return origRaycast(self, origin, dir, params)
			end))
		end
	end)
	if not ok then dbg("silent hook failed", "WARN") end
	return ok
end

local freecamCF, origCamType = nil, nil
RunService:BindToRenderStep("SeventhAimStep", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if KILLED then return end
	local ok, err = pcall(function()
		if CFG.RCS and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and hasMouseMove then
			pcall(mouseMover, 0, CFG.RCSStrength)
		end
		local lmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		local rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)

		if CFG.SilentEnabled then
			local sActive = (CFG.SilentToggleType == "Hold" and rmb) or (CFG.SilentToggleType == "Toggle" and silentToggled)
			if sActive and lmb then
				silentTarget = getTarget(CFG.SilentFOV, CFG.SilentHitPart, CFG.SilentDistance, CFG.SilentTeamCheck, CFG.SilentWallCheck, true)
				if silentTarget and not origRaycast then
					local jitter = CFG.SilentJitter > 0 and Vector3.new(math.random(-CFG.SilentJitter, CFG.SilentJitter), math.random(-CFG.SilentJitter, CFG.SilentJitter), 0) / 100 or Vector3.zero
					camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, silentTarget.pos + jitter), smoothAlpha(CFG.SilentSmoothness, dt))
				end
			else
				silentTarget = nil
			end
		else
			silentTarget = nil
		end

		if CFG.AimEnabled then
			local isPressed = (CFG.AimKey == "MouseButton2" and rmb)
				or (CFG.AimKey == "MouseButton1" and lmb)
				or (CFG.AimKey == "LeftShift" and shift)
				or (CFG.AimKey == "E" and UserInputService:IsKeyDown(Enum.KeyCode.E))
				or (CFG.AimKey == "Q" and UserInputService:IsKeyDown(Enum.KeyCode.Q))
				or (CFG.AimKey == "C" and UserInputService:IsKeyDown(Enum.KeyCode.C))
			local active = (CFG.AimToggleType == "Hold" and isPressed) or (CFG.AimToggleType == "Toggle" and aimToggled)
			if active or CFG.AimCameraLock then
				local tgt = getTarget(CFG.AimFOV, CFG.AimHitPart, CFG.AimDistance, CFG.AimTeamCheck, CFG.AimWallCheck, CFG.AimHealthCheck)
				if tgt then
					local camCF = camera.CFrame
					local jx = CFG.AimJitter > 0 and math.random(-CFG.AimJitter, CFG.AimJitter) * 0.001 or 0
					local jy = CFG.AimJitter > 0 and math.random(-CFG.AimJitter, CFG.AimJitter) * 0.001 or 0
					if CFG.AimMethod == "Mouse" and hasMouseMove then
						local mp = UserInputService:GetMouseLocation()
						local dx = (tgt.screen.X - mp.X) * CFG.AimMouseSens
						local dy = (tgt.screen.Y - mp.Y) * CFG.AimMouseSens
						local a = smoothAlpha(CFG.AimSmoothness, dt) * CFG.AimAssistStrength
						pcall(mouseMover, dx * a + jx * 100, dy * a + jy * 100)
					else
						local aimCF = CFrame.new(camCF.Position, tgt.pos) * CFrame.Angles(jx, jy, 0)
						camera.CFrame = camCF:Lerp(aimCF, smoothAlpha(CFG.AimSmoothness, dt))
					end
				end
			end
		end

		if CFG.Freecam then
			if not freecamCF then
				freecamCF = camera.CFrame
				origCamType = camera.CameraType
				camera.CameraType = Enum.CameraType.Scriptable
				camera.CameraSubject = nil
			end
			local move = Vector3.new()
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
			camera.CFrame = (camera.CFrame + move * (45 * dt))
		elseif freecamCF then
			freecamCF = nil
			if origCamType then camera.CameraType = origCamType end
			local char = localPlayer.Character
			if char and char:FindFirstChild("Humanoid") then camera.CameraSubject = char:FindFirstChild("Humanoid") end
		end
	end)
	if not ok then dbgErr("Aim", err) end
end)

local function setFly(active)
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = active end
end
RunService:BindToRenderStep("SeventhFlyStep", Enum.RenderPriority.Character.Value + 1, function(dt)
	if KILLED then return end
	local ok, err = pcall(function()
		if not CFG.FlyEnabled then return end
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local move = Vector3.new()
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
		hrp.AssemblyLinearVelocity = move.Magnitude > 0 and (move.Unit * CFG.FlySpeed) or Vector3.zero
	end)
	if not ok then dbgErr("Fly", err) end
end)

local noclipSaved = {}
trackConn(RunService.Heartbeat:Connect(function()
	if KILLED then return end
	local ok, err = pcall(function()
		local char = localPlayer.Character
		if not char then return end
		if CFG.Noclip then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") and not noclipSaved[d] then
					noclipSaved[d] = d.CanCollide; d.CanCollide = false
				end
			end
		elseif next(noclipSaved) then
			for part, saved in pairs(noclipSaved) do
				if part and part.Parent then pcall(function() part.CanCollide = saved end) end
			end
			noclipSaved = {}
		end
	end)
	if not ok then dbgErr("Noclip", err) end
end))

trackConn(RunService.Heartbeat:Connect(function()
	if KILLED then return end
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if CFG.WalkSpeedEnabled and hum then hum.WalkSpeed = CFG.WalkSpeed end
	if CFG.JumpPowerEnabled and hum then hum.JumpPower = CFG.JumpPower end
	if CFG.CameraFOVEnabled then camera.FieldOfView = CFG.CameraFOV end
	if CFG.GravityEnabled then workspace.Gravity = CFG.GravityValue end
	if CFG.AutoRespawn and hum and hum.Health <= 0 then pcall(function() localPlayer:LoadCharacter() end) end
	if CFG.AutoJump and hum and hrp then hum.Jump = true end
	if CFG.Spin and hrp then hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(CFG.SpinSpeed), 0) end
	if CFG.AntiFling and hrp and hrp.AssemblyLinearVelocity.Magnitude > 150 then
		hrp.AssemblyLinearVelocity = Vector3.new(0, math.min(hrp.AssemblyLinearVelocity.Y, 50), 0)
	end
	if CFG.AutoAFK then
		local vu = game:GetService("VirtualUser")
		pcall(function() vu:CaptureController(); vu:ClickButton2(Vector2.new()) end)
	end
end))

local hitboxes = {}
trackConn(RunService.Heartbeat:Connect(function()
	if KILLED then return end
	if not CFG.HitboxExpander then
		for p, part in pairs(hitboxes) do
			if part and part.Parent then part:Destroy() end
			hitboxes[p] = nil
		end
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and p.Character then
			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			if hrp and not hitboxes[p] then
				local part = Instance.new("Part")
				part.Size = Vector3.new(CFG.HitboxSize, CFG.HitboxSize, CFG.HitboxSize)
				part.Transparency = 1; part.CanCollide = false; part.Massless = true
				part.Parent = p.Character
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = hrp; weld.Part1 = part; weld.Parent = part
				part.CFrame = hrp.CFrame
				hitboxes[p] = part
			elseif hitboxes[p] then
				hitboxes[p].Size = Vector3.new(CFG.HitboxSize, CFG.HitboxSize, CFG.HitboxSize)
			end
		end
	end
end))

local triggerLast, autoClickLast = 0, 0
trackConn(RunService.Heartbeat:Connect(function()
	if KILLED then return end
	local ok, err = pcall(function()
		if CFG.TriggerEnabled then
			local active = (CFG.TriggerToggleType == "Toggle" and true)
				or (CFG.TriggerKey == "LeftShift" and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift))
				or (CFG.TriggerKey == "MouseButton2" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
			if active and tick() - triggerLast >= (CFG.TriggerDelay / 1000) then
				local myChar = localPlayer.Character
				if myChar then
					rayParams.FilterDescendantsInstances = { myChar, camera }
					local ray = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * CFG.AimDistance, rayParams)
					if ray and ray.Instance then
						local model = ray.Instance:FindFirstAncestorOfClass("Model")
						local plr = Players:GetPlayerFromCharacter(model)
						if plr and plr ~= localPlayer and not Whitelisted[plr] then
							local hum = model:FindFirstChildOfClass("Humanoid")
							if hum and hum.Health > 0 and not (CFG.TriggerTeamCheck and plr.Team == localPlayer.Team and plr.Team ~= nil) then
								triggerLast = tick()
								pcall(function()
									if mouse1click then mouse1click()
									elseif mouse1press and mouse1release then mouse1press(); task.wait(CFG.TriggerRelease / 1000); mouse1release() end
								end)
							end
						end
					end
				end
			end
		end
		if CFG.AutoClicker and tick() - autoClickLast >= (CFG.AutoClickerDelay / 1000) then
			if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				autoClickLast = tick()
				pcall(function()
					if mouse1click then mouse1click()
					elseif mouse1press and mouse1release then mouse1press(); task.wait(0.01); mouse1release() end
				end)
			end
		end
	end)
	if not ok then dbgErr("Trigger", err) end
end))

local pauseStore = nil
local function setPaused(state)
	if not CFG.PauseOnOpen then return end
	local char = localPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if state and hum then
		if not pauseStore then
			pauseStore = { ws = hum.WalkSpeed, jp = hum.JumpPower }
			hum.WalkSpeed = 0; hum.JumpPower = 0
		end
	elseif not state and pauseStore and hum then
		hum.WalkSpeed = pauseStore.ws or 16
		hum.JumpPower = pauseStore.jp or 50
		pauseStore = nil
	end
end

local preStreamCfg, streamPrevVis = nil, true
local function hardHideAllVisuals()
	if fovCircle then pcall(function() fovCircle.Visible = false end) end
	if silentFovCircle then pcall(function() silentFovCircle.Visible = false end) end
	for _, t in pairs(tracked) do
		if t.box then t.box.Visible = false end
		if t.nameText then t.nameText.Visible = false end
		if t.distText then t.distText.Visible = false end
		if t.healthBg then t.healthBg.Visible = false end
		if t.healthBar then t.healthBar.Visible = false end
		if t.headDot then t.headDot.Visible = false end
		if t.tracer then t.tracer.Visible = false end
		if t.itemText then t.itemText.Visible = false end
		for _, l in pairs(t.skeleton) do pcall(function() l.Visible = false end) end
	end
	for p, hl in pairs(chams) do
		if hl then pcall(function() hl:Destroy() end) end
		chams[p] = nil
	end
end

local function setWindowVisible(v)
	if window then window.Visible = v end
	if backdrop then backdrop.Visible = v end
	if orbLayer then orbLayer.Visible = v end
	setPaused(v)
end

local function enterStreamproof()
	if STREAMPROOF then return end
	STREAMPROOF = true; preStreamCfg = {}
	for k, v in pairs(CFG) do
		if k ~= "WhitelistedIds" and k ~= "Binds" then preStreamCfg[k] = v end
	end
	CFG.ESPEnabled = false; CFG.Chams = false
	hardHideAllVisuals()
	if window then streamPrevVis = window.Visible; setWindowVisible(false) end
	if streamBadge then streamBadge.Text = "STREAMPROOF ON"; streamBadge.TextColor3 = Color3.fromRGB(255, 107, 74) end
	for _, r in ipairs(refreshers) do pcall(r) end
	notify("Streamproof ON — ESP/UI/chams hidden", 3)
end

local function exitStreamproof()
	if not STREAMPROOF then return end
	STREAMPROOF = false
	if preStreamCfg then for k, v in pairs(preStreamCfg) do CFG[k] = v end; preStreamCfg = nil end
	setWindowVisible(streamPrevVis)
	if streamBadge then streamBadge.Text = "LIVE"; streamBadge.TextColor3 = Color3.fromRGB(120, 225, 170) end
	for _, r in ipairs(refreshers) do pcall(r) end
	notify("Streamproof OFF", 3)
end

local function killScript()
	if KILLED then return end
	KILLED = true
	pcall(function() RunService:UnbindFromRenderStep("SeventhAimStep") end)
	pcall(function() RunService:UnbindFromRenderStep("SeventhFlyStep") end)
	pcall(function() if window and window.Parent then window.Parent:Destroy() end end)
	if backdrop and backdrop.Parent then pcall(function() backdrop:Destroy() end) end
	hardHideAllVisuals()
	setFly(false)
	CFG.Noclip = false
	if fovCircle then pcall(function() fovCircle:Remove() end) end
	if silentFovCircle then pcall(function() silentFovCircle:Remove() end) end
	for _, t in pairs(tracked) do
		for _, obj in pairs(t) do
			if typeof(obj) == "table" then for _, l in pairs(obj) do pcall(function() l:Remove() end) end
			else pcall(function() obj:Remove() end) end
		end
	end
	tracked = {}
	for p, hb in pairs(hitboxes) do if hb then pcall(function() hb:Destroy() end) end end
	hitboxes = {}
	pcall(function() ToggleCosmicSky(false) end)
	for _, c in ipairs(CONNECTIONS) do pcall(function() c:Disconnect() end) end
	CONNECTIONS = {}
	getgenv().SeventhRunning = nil; getgenv().SeventhUnload = nil
	notify("Seventh Cheats unloaded", 2)
end
getgenv().SeventhUnload = killScript

local function isInputMatchKey(input, keyName)
	local enum = keyNameToEnum(keyName)
	if enum and input.KeyCode == enum then return true end
	if keyName == "MouseButton1" and input.UserInputType == Enum.UserInputType.MouseButton1 then return true end
	if keyName == "MouseButton2" and input.UserInputType == Enum.UserInputType.MouseButton2 then return true end
	if keyName == "MouseButton3" and input.UserInputType == Enum.UserInputType.MouseButton3 then return true end
	return false
end
local function inputToKeyName(input)
	if input.KeyCode and input.KeyCode ~= Enum.KeyCode.Unknown then return input.KeyCode.Name end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then return "MouseButton1" end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then return "MouseButton2" end
	if input.UserInputType == Enum.UserInputType.MouseButton3 then return "MouseButton3" end
	return nil
end

local bindingKey, bindingRefresh = nil, nil
local function bindLabelName(k)
	if not k then return "None" end
	return k:gsub("MouseButton", "M"):gsub("LeftShift", "LShift"):gsub("RightShift", "RShift"):gsub("LeftControl", "LCtrl")
end

trackConn(UserInputService.InputBegan:Connect(function(input, proc)
	if KILLED or proc then return end
	if bindingKey then
		local kn = inputToKeyName(input)
		if kn then
			CFG.Binds[bindingKey] = kn
			dbg("Bound " .. tostring(bindingKey) .. " -> " .. kn)
			if bindingRefresh then pcall(bindingRefresh) end
			bindingKey = nil; bindingRefresh = nil
		end
		return
	end
	if isInputMatchKey(input, CFG.KillKey) then killScript() return end
	if isInputMatchKey(input, CFG.StreamproofKey) then
		if STREAMPROOF then exitStreamproof() else enterStreamproof() end; return
	end
	if isInputMatchKey(input, CFG.PanicKey) then
		setWindowVisible(false)
		CFG.ESPEnabled = false; CFG.AimEnabled = false; CFG.SilentEnabled = false; CFG.TriggerEnabled = false
		CFG.FlyEnabled = false; CFG.Noclip = false; setFly(false)
		hardHideAllVisuals()
		for _, r in ipairs(refreshers) do pcall(r) end; notify("Panic", 2); return
	end
	if isInputMatchKey(input, CFG.MenuKey) then
		if window and not STREAMPROOF then setWindowVisible(not window.Visible) end; return
	end
	for cfgKey, bound in pairs(CFG.Binds) do
		if bound and CFG[cfgKey] ~= nil and isInputMatchKey(input, bound) then
			CFG[cfgKey] = not CFG[cfgKey]
			if cfgKey == "FlyEnabled" then setFly(CFG[cfgKey]) end
			for _, r in ipairs(refreshers) do pcall(r) end
			break
		end
	end
	if CFG.AimEnabled and CFG.AimToggleType == "Toggle" then
		if isInputMatchKey(input, CFG.AimToggleKey) then aimToggled = not aimToggled end
	end
	if CFG.SilentEnabled and CFG.SilentToggleType == "Toggle" then
		if isInputMatchKey(input, CFG.SilentKey) then silentToggled = not silentToggled end
	end
end))

trackConn(UserInputService.InputBegan:Connect(function(input, proc)
	if KILLED or proc or not CFG.ClickTP then return end
	if bindingKey then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		rayParams.FilterDescendantsInstances = { char, camera }
		local ray = workspace:Raycast(camera.CFrame.Position, camera.CFrame.LookVector * 500, rayParams)
		if ray and ray.Instance then hrp.CFrame = CFrame.new(ray.Position + Vector3.new(0, 3, 0)) end
	end
end))

-- ============================================================
-- UI v18 — EXPLICIT HEIGHT CARDS
-- ============================================================
local parentUI = (gethui and gethui()) or localPlayer:WaitForChild("PlayerGui")
local oldUI = parentUI:FindFirstChild("SeventhUI")
if oldUI then oldUI:Destroy() end

local gui = make("ScreenGui", {
	Name = "SeventhUI", ResetOnSpawn = false, DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
}, parentUI)
pcall(function() if protect_gui then protect_gui(gui) end end)

backdrop = make("Frame", {
	Name = "Backdrop", Size = UDim2.fromOffset(1010, 660),
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(7, 7, 10), BackgroundTransparency = 0.5,
	BorderSizePixel = 0, ZIndex = 1,
}, gui); corner(backdrop, 20); addStroke(backdrop, T.accent, 1, 0.65)

window = make("Frame", {
	Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(980, 630),
	BackgroundColor3 = T.bg, BackgroundTransparency = 0.08,
	BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2,
}, gui); corner(window, 18); addStroke(window, T.stroke, 1, 0.25)

window.Size = UDim2.fromOffset(900, 590)
TweenService:Create(window, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(980, 630) }):Play()
backdrop.Size = UDim2.fromOffset(930, 620)
TweenService:Create(backdrop, TweenInfo.new(0.25), { Size = UDim2.fromOffset(1010, 660) }):Play()

orbLayer = make("Frame", {
	Name = "OrbLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	BorderSizePixel = 0, ZIndex = 1,
}, window)
local orbs = {}
for i = 1, 5 do
	local orb = make("Frame", {
		Size = UDim2.fromOffset(110 + i * 24, 110 + i * 24),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.12 + i * 0.18, 0, 0.18 + i * 0.14, 0),
		BackgroundColor3 = i % 2 == 0 and T.accent or T.accent2,
		BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 1,
	}, orbLayer); corner(orb, 999); orbs[i] = orb
end
trackConn(RunService.RenderStepped:Connect(function()
	if KILLED or not window or not window.Visible then return end
	local t = tick()
	for i, orb in ipairs(orbs) do
		if orb and orb.Parent then
			orb.Position = UDim2.new(0.12 + i * 0.18 + math.sin(t * 0.45 + i) * 0.04, 0,
				0.18 + i * 0.14 + math.cos(t * 0.4 + i) * 0.04, 0)
			orb.BackgroundTransparency = 0.84 + math.sin(t * 0.65 + i) * 0.05
		end
	end
end))

local sheen = make("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.94, BorderSizePixel = 0, ZIndex = 2,
}, window); corner(sheen, 18)
make("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
	}), Rotation = 135,
}, sheen)

local gradBorder = make("Frame", {
	Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0, ZIndex = 5,
}, window)
local grad = make("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, T.accent),
		ColorSequenceKeypoint.new(0.5, T.accent2),
		ColorSequenceKeypoint.new(1, T.accent),
	}),
}, gradBorder)
trackConn(RunService.RenderStepped:Connect(function()
	if KILLED or not grad or not grad.Parent then return end
	grad.Offset = Vector2.new(math.sin(tick() * 0.6) * 0.5, 0)
end))

local topBar = make("Frame", {
	Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = T.glass,
	BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 4,
}, window); corner(topBar, 18)

local logoDot = make("Frame", {
	Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(22, 23),
	BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 5,
}, topBar); corner(logoDot, 5)
trackConn(RunService.RenderStepped:Connect(function()
	if KILLED or not logoDot or not logoDot.Parent then return end
	logoDot.BackgroundTransparency = (0.75 + math.sin(tick() * 3) * 0.25) * 0.4
end))

make("TextLabel", {
	Size = UDim2.fromOffset(230, 56), Position = UDim2.fromOffset(40, 0),
	BackgroundTransparency = 1, Text = "Seventh Cheats",
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.text, ZIndex = 5,
}, topBar)
make("TextLabel", {
	Size = UDim2.fromOffset(110, 56), Position = UDim2.fromOffset(205, 0),
	BackgroundTransparency = 1, Text = "v18",
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.sub, ZIndex = 5,
}, topBar)

local searchBox = make("Frame", {
	Size = UDim2.fromOffset(300, 30), Position = UDim2.fromOffset(330, 13),
	BackgroundColor3 = T.row, BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 5,
}, topBar); corner(searchBox, 8); addStroke(searchBox, T.stroke, 1, 0.5)
local searchInput = make("TextBox", {
	Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
	BackgroundTransparency = 1, Text = "", PlaceholderText = "Search all features...",
	PlaceholderColor3 = T.sub, TextColor3 = T.text,
	Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false, ZIndex = 6,
}, searchBox)

streamBadge = make("TextLabel", {
	Size = UDim2.fromOffset(110, 22), AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -150, 0.5, 0), BackgroundColor3 = T.row,
	BackgroundTransparency = 0.2, Text = "LIVE", Font = Enum.Font.GothamBold,
	TextSize = 10, TextColor3 = Color3.fromRGB(120, 225, 170), ZIndex = 5,
}, topBar); corner(streamBadge, 11); addStroke(streamBadge, T.stroke, 1, 0.6)

local pagesRef, sidebarRef = {}, nil
local minimized = false
local activeTab = "Home"

local minBtn = make("TextButton", {
	Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -62, 0.5, 0), BackgroundColor3 = T.row,
	BackgroundTransparency = 0.15, Text = "—", Font = Enum.Font.GothamBold,
	TextSize = 14, TextColor3 = T.sub, AutoButtonColor = false, ZIndex = 5,
}, topBar); corner(minBtn, 15); addStroke(minBtn, T.stroke, 1, 0.5)
minBtn.MouseEnter:Connect(function() minBtn.BackgroundColor3 = T.accent; minBtn.TextColor3 = T.text end)
minBtn.MouseLeave:Connect(function() minBtn.BackgroundColor3 = T.row; minBtn.TextColor3 = T.sub end)
minBtn.Activated:Connect(function()
	minimized = not minimized
	for n, page in pairs(pagesRef) do page.Visible = (not minimized) and (n == activeTab) end
	if sidebarRef then sidebarRef.Visible = not minimized end
	if orbLayer then orbLayer.Visible = not minimized end
	window.Size = minimized and UDim2.fromOffset(980, 56) or UDim2.fromOffset(980, 630)
	backdrop.Size = minimized and UDim2.fromOffset(1010, 76) or UDim2.fromOffset(1010, 660)
end)

local closeBtn = make("TextButton", {
	Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -16, 0.5, 0), BackgroundColor3 = Color3.fromRGB(34, 26, 42),
	Text = "", AutoButtonColor = false, ZIndex = 6,
}, topBar); corner(closeBtn, 17)
local closeStroke = addStroke(closeBtn, T.accent, 1.5, 0.25)
make("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 32, 58)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 20, 34)),
	}), Rotation = 135,
}, closeBtn)
local ring = make("Frame", {
	Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1,
	BorderSizePixel = 0, ZIndex = 5,
}, closeBtn); corner(ring, 20); addStroke(ring, T.accent, 1.5, 0.55)
local bar1 = make("Frame", {
	Size = UDim2.fromOffset(14, 2), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = T.text,
	BorderSizePixel = 0, Rotation = 45, ZIndex = 7,
}, closeBtn); corner(bar1, 1)
local bar2 = make("Frame", {
	Size = UDim2.fromOffset(14, 2), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = T.text,
	BorderSizePixel = 0, Rotation = -45, ZIndex = 7,
}, closeBtn); corner(bar2, 1)
closeBtn.MouseEnter:Connect(function()
	closeStroke.Color = T.accent2; closeStroke.Transparency = 0.1
	TweenService:Create(bar1, TweenInfo.new(0.15), { Rotation = 135 }):Play()
	TweenService:Create(bar2, TweenInfo.new(0.15), { Rotation = 45 }):Play()
	TweenService:Create(closeBtn, TweenInfo.new(0.15), { Size = UDim2.fromOffset(38, 38) }):Play()
end)
closeBtn.MouseLeave:Connect(function()
	closeStroke.Color = T.accent; closeStroke.Transparency = 0.25
	TweenService:Create(bar1, TweenInfo.new(0.15), { Rotation = 45 }):Play()
	TweenService:Create(bar2, TweenInfo.new(0.15), { Rotation = -45 }):Play()
	TweenService:Create(closeBtn, TweenInfo.new(0.15), { Size = UDim2.fromOffset(34, 34) }):Play()
end)
closeBtn.Activated:Connect(function() setWindowVisible(false) end)
trackConn(RunService.RenderStepped:Connect(function()
	if KILLED or not ring or not ring.Parent then return end
	ring.Rotation = math.sin(tick() * 1.8) * 14
	ring.UIStroke.Transparency = 0.5 + math.sin(tick() * 3) * 0.12
end))

local dragging, dragStart, startPos = false, nil, nil
local function clampPos(pos)
	local vp = camera.ViewportSize
	local w, h = 980, minimized and 56 or 630
	local minX = -(w / 2) + 60
	local maxX = vp.X + (w / 2) - 60
	local minY = -(h / 2) + 40
	local maxY = vp.Y + (h / 2) - 40
	local x = math.clamp(pos.X.Offset, minX, maxX)
	local y = math.clamp(pos.Y.Offset, minY, maxY)
	return UDim2.new(pos.X.Scale, x, pos.Y.Scale, y)
end
topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		if UserInputService:GetFocusedTextBox() then return end
		dragging = true; dragStart = input.Position; startPos = window.Position
	end
end)
trackConn(UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		window.Position = clampPos(UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y))
		backdrop.Position = window.Position
	end
end))
trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))

sidebarRef = make("Frame", {
	Name = "Sidebar", Size = UDim2.new(0, 188, 1, -56), Position = UDim2.fromOffset(0, 56),
	BackgroundColor3 = T.sideGlass, BackgroundTransparency = 0.05,
	BorderSizePixel = 0, ZIndex = 4, ClipsDescendants = false,
}, window); corner(sidebarRef, 14)
make("Frame", {
	Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
	BackgroundColor3 = T.accent, BackgroundTransparency = 0.45,
	BorderSizePixel = 0, ZIndex = 6,
}, sidebarRef)
make("TextLabel", {
	Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(12, 10),
	BackgroundTransparency = 1, Text = "NAVIGATION",
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = T.accent, ZIndex = 6,
}, sidebarRef)

local contentArea = make("Frame", {
	Size = UDim2.new(1, -188, 1, -56), Position = UDim2.fromOffset(188, 56),
	BackgroundTransparency = 1, ZIndex = 3,
}, window)

local pages, tabs = {}, {}
local navIndex = 0
local searchEntries = {}

local function selectTab(name)
	activeTab = name
	for n, page in pairs(pages) do page.Visible = (n == name) and not minimized end
	for n, btn in pairs(tabs) do
		local on = (n == name)
		btn.BackgroundColor3 = on and T.accent or T.side
		btn.BackgroundTransparency = on and 0.15 or 0.25
		local lbl = btn:FindFirstChild("Label")
		local ic = btn:FindFirstChild("Icon")
		if lbl then lbl.TextColor3 = on and Color3.new(1,1,1) or T.text end
		if ic then ic.TextColor3 = on and Color3.new(1,1,1) or T.accent end
		local st = btn:FindFirstChildOfClass("UIStroke")
		if st then st.Transparency = on and 0.2 or 0.5; st.Color = on and T.accent or T.stroke end
		local bar = btn:FindFirstChild("ActiveBar")
		if bar then bar.Visible = on end
	end
end

local function addTab(name, iconText)
	navIndex += 1
	local yPos = 36 + (navIndex - 1) * 42
	local btn = make("TextButton", {
		Size = UDim2.new(0, 168, 0, 34), Position = UDim2.fromOffset(10, yPos),
		BackgroundColor3 = T.side, BackgroundTransparency = 0.25,
		BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 5,
	}, sidebarRef); corner(btn, 10); addStroke(btn, T.stroke, 1, 0.5)
	make("TextLabel", {
		Name = "Icon", Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(10, 5),
		BackgroundTransparency = 1, Text = iconText,
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.accent, ZIndex = 6,
	}, btn)
	make("TextLabel", {
		Name = "Label", Size = UDim2.new(1, -42, 1, 0), Position = UDim2.fromOffset(38, 0),
		BackgroundTransparency = 1, Text = name,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text, ZIndex = 6,
	}, btn)
	local bar = make("Frame", {
		Name = "ActiveBar", Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(3, 9),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Visible = false, ZIndex = 7,
	}, btn); corner(bar, 2)
	btn.Activated:Connect(function() selectTab(name) end)
	btn.MouseEnter:Connect(function()
		if activeTab ~= name then btn.BackgroundTransparency = 0.05; btn.BackgroundColor3 = T.row end
	end)
	btn.MouseLeave:Connect(function()
		if activeTab ~= name then btn.BackgroundTransparency = 0.25; btn.BackgroundColor3 = T.side end
	end)
	tabs[name] = btn

	local page = make("ScrollingFrame", {
		Name = name .. "Page", Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
		ScrollBarImageColor3 = T.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 3,
	}, contentArea)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
	}, page)
	pages[name] = page; pagesRef[name] = page
	return page
end

-- Account card bottom-left
local accountCard = make("Frame", {
	Size = UDim2.new(0, 168, 0, 52), Position = UDim2.new(0, 10, 1, -114),
	BackgroundColor3 = T.card, BackgroundTransparency = 0.15,
	BorderSizePixel = 0, ZIndex = 6,
}, sidebarRef); corner(accountCard, 10); addStroke(accountCard, T.accent, 1, 0.5)
make("ImageLabel", {
	Size = UDim2.fromOffset(38, 38), Position = UDim2.new(0, 6, 0.5, -19),
	BackgroundTransparency = 1,
	Image = "rbxthumb://type=AvatarHeadShot&id=" .. localPlayer.UserId .. "&w=150&h=150",
	ZIndex = 7,
}, accountCard)
make("TextLabel", {
	Size = UDim2.new(1, -50, 0, 16), Position = UDim2.new(0, 48, 0, 6),
	BackgroundTransparency = 1, Text = localPlayer.DisplayName,
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.text, ZIndex = 7,
}, accountCard)
make("TextLabel", {
	Size = UDim2.new(1, -50, 0, 14), Position = UDim2.new(0, 48, 0, 22),
	BackgroundTransparency = 1, Text = "@" .. localPlayer.Name,
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = T.sub, ZIndex = 7,
}, accountCard)
make("TextLabel", {
	Size = UDim2.new(1, -50, 0, 12), Position = UDim2.new(0, 48, 0, 35),
	BackgroundTransparency = 1, Text = "Age: " .. localPlayer.AccountAge .. "d",
	TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = T.sub, ZIndex = 7,
}, accountCard)

local riskLabel = make("TextLabel", {
	Size = UDim2.new(0, 168, 0, 44), Position = UDim2.new(0, 10, 1, -56),
	BackgroundColor3 = Color3.fromRGB(34, 20, 22), BackgroundTransparency = 0.25,
	Text = "BAN RISK in shooters:\nFly, Noclip, Speed, Hitbox",
	TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = T.risk, ZIndex = 6,
}, sidebarRef); corner(riskLabel, 8)

-- EXPLICIT HEIGHT ENGINE
local order = 0
local function nextOrder() order += 1; return order end

local function updateCol(col)
	local row = col._row
	row["_h" .. col._idx] = col._height
	row.Size = UDim2.new(1, 0, 0, math.max(row._h1 or 10, row._h2 or 10))
end
local function addColHeight(col, delta)
	col._height = col._height + delta
	col.Size = UDim2.new(col._w, -6, 0, col._height)
	updateCol(col)
end
local function growCard(card, delta)
	card._height = card._height + delta
	card.Size = UDim2.new(1, 0, 0, card._height)
	if card._col then addColHeight(card._col, delta) end
end

local function addColumns(page, widths)
	local row = make("Frame", {
		Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1,
		LayoutOrder = nextOrder(), ZIndex = 3,
	}, page)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	row._h1, row._h2 = 10, 10
	local cols = {}
	for i, w in ipairs(widths) do
		local col = make("Frame", {
			Size = UDim2.new(w, -6, 0, 20), BackgroundColor3 = T.card,
			BackgroundTransparency = 0.18, BorderSizePixel = 0,
			LayoutOrder = i, ZIndex = 3,
		}, row); corner(col, 12); addStroke(col, T.stroke, 1, 0.5)
		col._isCol = true
		col._height = 10
		col._w = w
		col._row = row
		col._idx = i
		cols[i] = col
	end
	return cols
end

local function addCard(parent, title)
	local initH = 10 + (title and 24 or 0) + 10
	local card = make("Frame", {
		Size = UDim2.new(1, 0, 0, initH), BackgroundColor3 = T.card,
		BackgroundTransparency = 0.18, BorderSizePixel = 0,
		LayoutOrder = nextOrder(), ZIndex = 3,
	}, parent); corner(card, 12); addStroke(card, T.stroke, 1, 0.5)
	card._height = initH
	if parent._isCol then
		card._col = parent
		addColHeight(parent, initH)
	end
	if title then
		make("TextLabel", {
			Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(10, 8),
			BackgroundTransparency = 1, Text = title,
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.accent, ZIndex = 4,
		}, card)
	end
	return card
end

local function newRow(parent, height)
	local yPos = parent._height - 10
	if parent:FindFirstChildOfClass("TextLabel") then yPos = yPos + 8 end
	local row = make("Frame", {
		Size = UDim2.new(1, -20, 0, height), Position = UDim2.fromOffset(10, yPos),
		BackgroundColor3 = T.row, BackgroundTransparency = 0.28,
		BorderSizePixel = 0, ZIndex = 4,
	}, parent); corner(row, 8)
	local stroke = addStroke(row, T.stroke, 1, 1)
	row.MouseEnter:Connect(function() row.BackgroundTransparency = 0.12; stroke.Transparency = 0.35 end)
	row.MouseLeave:Connect(function() row.BackgroundTransparency = 0.28; stroke.Transparency = 1 end)
	growCard(parent, height + 6)
	return row
end

local function addButton(parent, text, color, cb)
	local yPos = parent._height - 10
	if parent:FindFirstChildOfClass("TextLabel") then yPos = yPos + 8 end
	local btn = make("TextButton", {
		Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, yPos),
		BackgroundColor3 = color or T.accent, Text = text,
		Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false, ZIndex = 5,
	}, parent); corner(btn, 7)
	btn.MouseEnter:Connect(function() btn.BackgroundTransparency = 0.15 end)
	btn.MouseLeave:Connect(function() btn.BackgroundTransparency = 0 end)
	growCard(parent, 34)
	if cb then btn.Activated:Connect(cb) end
	return btn
end

local function rowLabel(row, text)
	return make("TextLabel", {
		Size = UDim2.new(0.56, -8, 0, 28), Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1, Text = text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, ZIndex = 5,
	}, row)
end

local function addBindButton(row, cfgKey)
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(42, 20), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -50, 0.5, 0), BackgroundColor3 = T.off,
		Text = bindLabelName(CFG.Binds[cfgKey]),
		Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = T.text,
		AutoButtonColor = false, ZIndex = 5,
	}, row); corner(btn, 5); addStroke(btn, T.stroke, 1, 0.5)
	local resetBtn = make("TextButton", {
		Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -29, 0.5, 0), BackgroundColor3 = T.off,
		Text = "×", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.sub,
		AutoButtonColor = false, Visible = false, ZIndex = 7,
	}, row); corner(resetBtn, 5)
	local function refresh()
		if bindingKey == cfgKey then btn.Text = "..."
		else btn.Text = bindLabelName(CFG.Binds[cfgKey]) end
		resetBtn.Visible = CFG.Binds[cfgKey] ~= nil
	end
	btn.Activated:Connect(function()
		bindingKey = cfgKey; bindingRefresh = refresh; refresh()
		notify("Press a key to bind " .. tostring(cfgKey), 2)
	end)
	resetBtn.Activated:Connect(function()
		CFG.Binds[cfgKey] = nil
		refresh(); notify("Reset bind", 2)
	end)
	table.insert(refreshers, refresh)
	return btn
end

local function addToggle(parent, text, key, cb, allowBind)
	if CFG[key] == nil then CFG[key] = false end
	local row = newRow(parent, 30); rowLabel(row, text)
	table.insert(searchEntries, { row = row, text = text, key = key })
	if allowBind ~= false then addBindButton(row, key) end
	local sw = make("TextButton", {
		Size = UDim2.fromOffset(34, 16), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = T.off,
		Text = "", AutoButtonColor = false, ZIndex = 5,
	}, row); corner(sw, 8)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6,
	}, sw); corner(knob, 6)
	local function refresh()
		local on = CFG[key] == true
		sw.BackgroundColor3 = on and T.accent or T.off
		knob.Position = on and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
	end
	sw.Activated:Connect(function()
		CFG[key] = not CFG[key]; refresh()
		if key == "FlyEnabled" then setFly(CFG[key]) end
		if cb then pcall(cb, CFG[key]) end
	end)
	refresh(); table.insert(refreshers, refresh)
	return row
end

local function addSlider(parent, text, key, min, max, step, format, cb)
	if CFG[key] == nil then CFG[key] = min end
	local row = newRow(parent, 44); rowLabel(row, text)
	table.insert(searchEntries, { row = row, text = text, key = key })
	local val = make("TextLabel", {
		Size = UDim2.new(0.38, -10, 0, 26), AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 0), BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.sub, ZIndex = 5,
	}, row)
	local track = make("Frame", {
		Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 32),
		BackgroundColor3 = T.off, BorderSizePixel = 0, ZIndex = 5,
	}, row); corner(track, 2)
	local fill = make("Frame", { BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 6 }, track); corner(fill, 2)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 7,
	}, track); corner(knob, 5)
	local function refresh()
		local v = CFG[key]; local a = math.clamp((v - min) / (max - min), 0, 1)
		fill.Size = UDim2.fromScale(a, 1); knob.Position = UDim2.new(a, 0, 0.5, 0)
		val.Text = format and format(v) or tostring(v)
	end
	local function setX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local v = min + a * (max - min)
		CFG[key] = math.clamp(math.floor(v / step + 0.5) * step, min, max)
		refresh(); if cb then pcall(cb, CFG[key]) end
	end
	local sliderDrag = false
	row.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliderDrag = true; setX(inp.Position.X) end
	end)
	trackConn(UserInputService.InputChanged:Connect(function(inp)
		if sliderDrag and inp.UserInputType == Enum.UserInputType.MouseMovement then setX(inp.Position.X) end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliderDrag = false end
	end))
	refresh(); table.insert(refreshers, refresh)
end

local function addDropdown(parent, text, key, opts, cb)
	if CFG[key] == nil and opts[1] then CFG[key] = opts[1].value end
	local row = newRow(parent, 30); rowLabel(row, text)
	table.insert(searchEntries, { row = row, text = text, key = key })
	local btn = make("TextButton", {
		Size = UDim2.fromOffset(118, 22), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = T.off,
		Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.text, ZIndex = 5,
	}, row); corner(btn, 5)
	local function idx()
		for i, o in ipairs(opts) do if o.value == CFG[key] then return i end end
		return 1
	end
	local function refresh() btn.Text = opts[idx()].label end
	btn.Activated:Connect(function()
		CFG[key] = opts[idx() % #opts + 1].value; refresh(); if cb then pcall(cb, CFG[key]) end
	end)
	refresh(); table.insert(refreshers, refresh)
end

local function opts(...)
	local l = {}
	for _, v in ipairs({ ... }) do table.insert(l, { label = tostring(v), value = v }) end
	return l
end
local function fmt(s) return function(v) return string.format(s, v) end end

local function openColorPicker(cfgKey)
	local popup = make("Frame", {
		Size = UDim2.fromOffset(260, 220), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = T.panel,
		BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 20,
	}, gui); corner(popup, 12); addStroke(popup, T.accent, 1.5, 0.3)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1, Text = "Color Picker",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.accent, ZIndex = 21,
	}, popup)
	local cur = CFG[cfgKey] or Color3.new(1, 1, 1)
	local h, s, v = cur:ToHSV()
	local preview = make("Frame", {
		Size = UDim2.fromOffset(220, 30), Position = UDim2.fromOffset(20, 44),
		BackgroundColor3 = cur, BorderSizePixel = 0, ZIndex = 21,
	}, popup); corner(preview, 6); addStroke(preview, T.stroke, 1, 0.4)
	local function applyColor()
		local c = hsvToColor(h, s, v)
		CFG[cfgKey] = c
		preview.BackgroundColor3 = c
		for _, r in ipairs(refreshers) do pcall(r) end
	end
	local box = make("Frame", {
		Size = UDim2.new(1, -40, 0, 20), Position = UDim2.fromOffset(20, 86),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 21,
	}, popup); corner(box, 5)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		}),
	}, box)
	local marker = make("Frame", {
		Size = UDim2.fromOffset(4, 20), Position = UDim2.new(h, -2, 0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 22,
	}, box)
	local hDrag = false
	local function setH(x)
		h = math.clamp((x - box.AbsolutePosition.X) / math.max(box.AbsoluteSize.X, 1), 0, 1)
		marker.Position = UDim2.new(h, -2, 0, 0)
		applyColor()
	end
	box.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then hDrag = true; setH(inp.Position.X) end
	end)
	trackConn(UserInputService.InputChanged:Connect(function(inp)
		if hDrag and inp.UserInputType == Enum.UserInputType.MouseMovement then setH(inp.Position.X) end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then hDrag = false end
	end))

	local function makeSV(label, y, getVal, setVal)
		make("TextLabel", {
			Size = UDim2.new(0, 60, 0, 20), Position = UDim2.fromOffset(20, y),
			BackgroundTransparency = 1, Text = label,
			Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.sub, ZIndex = 21,
		}, popup)
		local svBox = make("Frame", {
			Size = UDim2.new(1, -100, 0, 20), Position = UDim2.fromOffset(80, y),
			BackgroundColor3 = T.off, BorderSizePixel = 0, ZIndex = 21,
		}, popup); corner(svBox, 5)
		local fill = make("Frame", {
			Size = UDim2.fromScale(getVal(), 1), BackgroundColor3 = T.accent,
			BorderSizePixel = 0, ZIndex = 22,
		}, svBox); corner(fill, 5)
		local d = false
		local function setX(x)
			local a = math.clamp((x - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
			fill.Size = UDim2.fromScale(a, 1)
			setVal(a); applyColor()
		end
		svBox.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then d = true; setX(inp.Position.X) end
		end)
		trackConn(UserInputService.InputChanged:Connect(function(inp)
			if d and inp.UserInputType == Enum.UserInputType.MouseMovement then setX(inp.Position.X) end
		end))
		trackConn(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 then d = false end
		end))
	end
	makeSV("Saturation", 116, function() return s end, function(n) s = n end)
	makeSV("Value", 142, function() return v end, function(n) v = n end)

	local closeP = make("TextButton", {
		Size = UDim2.fromOffset(80, 26), Position = UDim2.new(0.5, -40, 1, -36),
		BackgroundColor3 = T.accent, Text = "Done", Font = Enum.Font.GothamBold,
		TextSize = 12, TextColor3 = Color3.new(1,1,1), ZIndex = 21,
	}, popup); corner(closeP, 6)
	closeP.Activated:Connect(function() popup:Destroy() end)
end

-- Global search
local searchResultPage = make("ScrollingFrame", {
	Name = "SearchResults", Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
	ScrollBarImageColor3 = T.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 3,
}, contentArea)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, searchResultPage)
make("UIPadding", {
	PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
	PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
}, searchResultPage)

local function buildSearchResults(query)
	for _, child in ipairs(searchResultPage:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	if query == "" then
		searchResultPage.Visible = false
		for n, page in pairs(pages) do page.Visible = (n == activeTab) and not minimized end
		return
	end
	for n, page in pairs(pages) do page.Visible = false end
	searchResultPage.Visible = not minimized
	local lower = query:lower()
	for _, e in ipairs(searchEntries) do
		if string.find(e.text:lower(), lower, 1, true) then
			local card = make("TextButton", {
				Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.row,
				BackgroundTransparency = 0.2, Text = "", AutoButtonColor = false,
				LayoutOrder = nextOrder(),
			}, searchResultPage); corner(card, 8); addStroke(card, T.stroke, 1, 0.6)
			make("TextLabel", {
				Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0),
				BackgroundTransparency = 1, Text = e.text,
				TextXAlignment = Enum.TextXAlignment.Left,
				Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text,
			}, card)
			make("TextLabel", {
				Size = UDim2.fromOffset(100, 24), AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = T.accent,
				BackgroundTransparency = 0.5, Text = "JUMP",
				Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = T.text,
			}, card)
			card.Activated:Connect(function()
				searchInput.Text = ""
				if e.page and tabs[e.page] then selectTab(e.page)
				else selectTab(activeTab) end
			end)
		end
	end
end
trackConn(searchInput:GetPropertyChangedSignal("Text"):Connect(function()
	buildSearchResults(searchInput.Text)
end))

local KEY_LIST = {"MouseButton1","MouseButton2","MouseButton3","Q","E","R","F","C","X","Z",
	"LeftShift","RightShift","LeftControl","RightControl","LeftAlt","RightAlt","Tab",
	"Delete","Insert","F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12"}
local KEY_OPTS = {}; for _, k in ipairs(KEY_LIST) do table.insert(KEY_OPTS, { label = k, value = k }) end

local homePage     = addTab("Home", "⌂")
local aimPage      = addTab("Aimbot", "◎")
local silentPage   = addTab("Silent", "◉")
local triggerPage  = addTab("Trigger", "⚡")
local visualPage   = addTab("Visuals", "◈")
local movePage     = addTab("Movement", "»")
local playerPage   = addTab("Players", "●")
local settingsPage = addTab("Settings", "⚙")
local debugPage    = addTab("Debug", "☰")

-- HOME
do
	local card = addCard(homePage, "Welcome to Seventh Cheats")
	local hdr = make("Frame", {
		Size = UDim2.new(1, -20, 0, 112), Position = UDim2.fromOffset(10, card._height - 10),
		BackgroundTransparency = 1, ZIndex = 4,
	}, card); growCard(card, 118)
	make("ImageLabel", {
		Size = UDim2.fromOffset(96, 96), Position = UDim2.fromOffset(6, 8),
		BackgroundTransparency = 1, ZIndex = 5,
		Image = "rbxthumb://type=AvatarHeadShot&id=" .. localPlayer.UserId .. "&w=150&h=150",
	}, hdr)
	local infoBox = make("Frame", {
		Size = UDim2.new(1, -120, 0, 96), Position = UDim2.fromOffset(112, 8),
		BackgroundColor3 = T.row, BackgroundTransparency = 0.2,
		BorderSizePixel = 0, ZIndex = 5,
	}, hdr); corner(infoBox, 10); addStroke(infoBox, T.stroke, 1, 0.6)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(12, 8),
		BackgroundTransparency = 1, Text = localPlayer.DisplayName,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.text, ZIndex = 6,
	}, infoBox)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 34),
		BackgroundTransparency = 1, Text = "@" .. localPlayer.Name .. "  •  ID: " .. localPlayer.UserId,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.sub, ZIndex = 6,
	}, infoBox)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 52),
		BackgroundTransparency = 1, Text = "Account Age: " .. localPlayer.AccountAge .. " days",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.sub, ZIndex = 6,
	}, infoBox)
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.fromOffset(12, 70),
		BackgroundTransparency = 1, Text = "Version: v18.0  |  Solara Safe",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.accent, ZIndex = 6,
	}, infoBox)

	local quick = addCard(homePage, "Quick Status")
	local statusText = make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 66), Position = UDim2.fromOffset(10, 38),
		BackgroundTransparency = 1, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code, TextSize = 12, TextColor3 = T.text, ZIndex = 4,
	}, quick); growCard(quick, 74)
	local function refreshStatus()
		if not statusText or not statusText.Parent then return end
		statusText.Text = string.format(
			"Aimbot: %s   Silent: %s   Trigger: %s\nESP: %s   Fly: %s   Noclip: %s\nStreamproof: %s   Paused: %s",
			CFG.AimEnabled and "ON" or "off", CFG.SilentEnabled and "ON" or "off", CFG.TriggerEnabled and "ON" or "off",
			CFG.ESPEnabled and "ON" or "off", CFG.FlyEnabled and "ON" or "off", CFG.Noclip and "ON" or "off",
			STREAMPROOF and "ON" or "off", pauseStore and "yes" or "no"
		)
	end
	trackConn(RunService.Heartbeat:Connect(refreshStatus))
	refreshStatus()

	local keysCard = addCard(homePage, "Keybinds Summary")
	local keysText = make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 64), Position = UDim2.fromOffset(10, 38),
		BackgroundTransparency = 1, Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Code, TextSize = 12, TextColor3 = T.text, ZIndex = 4,
	}, keysCard); growCard(keysCard, 72)
	local function refreshKeysText()
		if not keysText or not keysText.Parent then return end
		keysText.Text = string.format(
			"Menu: %s  |  Panic: %s\nKill: %s  |  Streamproof: %s\nCustom binds: click 'None' on any toggle to set a key",
			CFG.MenuKey, CFG.PanicKey, CFG.KillKey, CFG.StreamproofKey
		)
	end
	refreshKeysText()
	table.insert(refreshers, refreshKeysText)
end

-- AIMBOT
do
	local cols = addColumns(aimPage, { 0.52, 0.48 })
	local left = addCard(cols[1], "Aimbot Settings")
	addToggle(left, "Enabled", "AimEnabled")
	addToggle(left, "Team Check", "AimTeamCheck")
	addToggle(left, "Wall Check", "AimWallCheck")
	addToggle(left, "Health Check", "AimHealthCheck")
	addDropdown(left, "Hit Part", "AimHitPart", opts("Head", "Torso", "HumanoidRootPart", "UpperTorso"))
	addDropdown(left, "Aim Method", "AimMethod", opts("Camera Teleport", "Mouse"))
	addSlider(left, "Distance", "AimDistance", 50, 1000, 50, fmt("%d"))
	addSlider(left, "Prediction X", "AimPredictionX", 0, 0.2, 0.01, fmt("%.2f"))
	addSlider(left, "Prediction Y", "AimPredictionY", 0, 0.2, 0.01, fmt("%.2f"))
	addSlider(left, "Aimbot FOV", "AimFOV", 20, 400, 10, fmt("%d"))
	addSlider(left, "Aim Jitter", "AimJitter", 0, 10, 1, fmt("%d"))
	addSlider(left, "Aim Assist Strength", "AimAssistStrength", 0.1, 1.0, 0.05, fmt("%.2f"))

	local colorRow = newRow(left, 30); rowLabel(colorRow, "Aim FOV Color")
	table.insert(searchEntries, { row = colorRow, text = "Aim FOV Color" })
	local colorBtn = make("TextButton", {
		Size = UDim2.fromOffset(80, 22), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = CFG.ESPColor,
		Text = "Pick", Font = Enum.Font.GothamBold, TextSize = 10,
		TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, ZIndex = 5,
	}, colorRow); corner(colorBtn, 5)
	colorBtn.Activated:Connect(function() openColorPicker("ESPColor") end)
	table.insert(refreshers, function() colorBtn.BackgroundColor3 = CFG.ESPColor end)

	local right = addCard(cols[2], "Aim Assist")
	addToggle(right, "FOV Circle", "AimFOVEnabled")
	addToggle(right, "Camera Lock (always)", "AimCameraLock")
	addSlider(right, "Smoothness", "AimSmoothness", 1, 20, 1, fmt("%d"))
	addDropdown(right, "Smooth Curve", "AimSmoothCurve", opts("Linear", "Exponential", "Snap"))
	addDropdown(right, "Target Sort", "AimTargetSort", opts("Crosshair", "FOV"))
	addSlider(right, "Mouse Sens Mult", "AimMouseSens", 0.1, 3, 0.1, fmt("%.1f"))
	addSlider(right, "RCS Strength", "RCSStrength", 0.1, 2, 0.1, fmt("%.1f"))
	addToggle(right, "RCS Enabled", "RCS")

	local kb = addCard(aimPage, "Aimbot Keybinds")
	addDropdown(kb, "Activation Key", "AimKey", opts("MouseButton2", "MouseButton1", "LeftShift", "E", "Q", "C"))
	addDropdown(kb, "Toggle Type", "AimToggleType", opts("Hold", "Toggle"))
	addDropdown(kb, "Toggle Hotkey", "AimToggleKey", KEY_OPTS)
	addDropdown(kb, "Target Sort Mode", "AimTargetSort", opts("Crosshair", "FOV"))
end

-- SILENT
do
	local cols = addColumns(silentPage, { 0.52, 0.48 })
	local left = addCard(cols[1], "Silent Aim")
	addToggle(left, "Enabled", "SilentEnabled")
	addToggle(left, "Team Check", "SilentTeamCheck")
	addToggle(left, "Wall Check", "SilentWallCheck")
	addDropdown(left, "Hit Part", "SilentHitPart", opts("Head", "Body", "HumanoidRootPart"))
	addSlider(left, "Distance", "SilentDistance", 50, 1000, 50, fmt("%d"))
	addSlider(left, "Silent Prediction X", "SilentPredictionX", 0, 0.2, 0.01, fmt("%.2f"))
	addSlider(left, "Silent Prediction Y", "SilentPredictionY", 0, 0.2, 0.01, fmt("%.2f"))
	addSlider(left, "Silent Jitter", "SilentJitter", 0, 10, 1, fmt("%d"))
	addSlider(left, "Hit Chance %", "SilentHitChance", 0, 100, 5, fmt("%d"))

	local right = addCard(cols[2], "Silent FOV & Smoothness")
	addToggle(right, "Silent FOV", "SilentFOVEnabled")
	addSlider(right, "Silent FOV Size", "SilentFOV", 20, 400, 10, fmt("%d"))
	addSlider(right, "Smoothness", "SilentSmoothness", 1, 15, 1, fmt("%d"))
	addDropdown(right, "Activation Key", "SilentKey", opts("MouseButton2", "MouseButton1", "LeftShift", "E"))
	addDropdown(right, "Toggle Type", "SilentToggleType", opts("Hold", "Toggle"))
end

-- TRIGGER
do
	local cols = addColumns(triggerPage, { 0.5, 0.5 })
	local left = addCard(cols[1], "Trigger Bot")
	addToggle(left, "Enabled", "TriggerEnabled")
	addToggle(left, "Team Check", "TriggerTeamCheck")
	addToggle(left, "Wall Check", "TriggerWallCheck")
	addToggle(left, "Health Check", "TriggerHealthCheck")
	addToggle(left, "Head Only", "TriggerHeadOnly")
	addDropdown(left, "Trigger Key", "TriggerKey", opts("LeftShift", "MouseButton2", "E"))
	addDropdown(left, "Toggle Type", "TriggerToggleType", opts("Toggle", "Hold"))

	local right = addCard(cols[2], "Timing & Extras")
	addSlider(right, "Trigger FOV", "TriggerFOV", 10, 300, 10, fmt("%d"))
	addSlider(right, "Delay (ms)", "TriggerDelay", 10, 300, 5, fmt("%d"))
	addSlider(right, "Max Delay (ms)", "TriggerMaxDelay", 10, 500, 5, fmt("%d"))
	addSlider(right, "Release (ms)", "TriggerRelease", 10, 200, 5, fmt("%d"))
	addSlider(right, "Min HP", "TriggerMinHP", 1, 100, 1, fmt("%d"))
	addToggle(right, "Auto-Clicker", "AutoClicker")
	addSlider(right, "Auto-Click Delay", "AutoClickerDelay", 20, 300, 10, fmt("%d ms"))
	addToggle(right, "Anti-Fling", "AntiFling")
end

-- VISUALS
do
	local cols = addColumns(visualPage, { 0.58, 0.42 })
	local left = addCard(cols[1], "ESP & Chams")
	addToggle(left, "ESP Master", "ESPEnabled")
	addToggle(left, "Team Check", "ESPTeamCheck")
	addToggle(left, "Health Check", "ESPHealthCheck")
	addToggle(left, "Box ESP", "ESPBox")
	addSlider(left, "Box Thickness", "ESPBoxThickness", 1, 5, 1, fmt("%d"))
	addToggle(left, "Skeleton ESP", "ESPSkeleton")
	addSlider(left, "Skeleton Thickness", "ESPSkeletonThickness", 1, 5, 1, fmt("%d"))
	addToggle(left, "Health Bar", "ESPHealthBar")
	addSlider(left, "Health Bar Width", "ESPHealthWidth", 2, 8, 1, fmt("%d"))
	addToggle(left, "Name", "ESPName")
	addToggle(left, "Distance", "ESPDistance")
	addToggle(left, "Tracers", "ESPTracer")
	addSlider(left, "Tracer Thickness", "ESPTracerThickness", 1, 5, 1, fmt("%d"))
	addToggle(left, "Head Dot", "ESPHeadDot")
	addSlider(left, "Head Dot Size", "ESPHeadDotSize", 2, 8, 1, fmt("%d"))
	addToggle(left, "Held Item", "ESPItem")
	addToggle(left, "Chams", "Chams")
	addSlider(left, "Chams Transparency", "ChamsTransparency", 0, 1, 0.05, fmt("%.2f"))
	addSlider(left, "Max Distance", "ESPMaxDistance", 100, 2000, 50, fmt("%d"))
	addSlider(left, "ESP Update Interval", "ESPUpdateInterval", 0.1, 3, 0.1, fmt("%.1fs"))
	addToggle(left, "Throttle ESP Updates", "ESPThrottle")

	local espColorRow = newRow(left, 30); rowLabel(espColorRow, "ESP Color")
	table.insert(searchEntries, { row = espColorRow, text = "ESP Color" })
	local espColorBtn = make("TextButton", {
		Size = UDim2.fromOffset(80, 22), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), BackgroundColor3 = CFG.ESPColor,
		Text = "Pick", Font = Enum.Font.GothamBold, TextSize = 10,
		TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, ZIndex = 5,
	}, espColorRow); corner(espColorBtn, 5)
	espColorBtn.Activated:Connect(function() openColorPicker("ESPColor") end)
	table.insert(refreshers, function() espColorBtn.BackgroundColor3 = CFG.ESPColor end)

	local right = addCard(cols[2], "Environment")
	addToggle(right, "Fullbright", "Fullbright")
	addToggle(right, "Remove Fog", "RemoveFog")
	addToggle(right, "Remove Bloom", "RemoveBloom")
	addToggle(right, "Remove Blur", "RemoveBlur")
	addToggle(right, "Remove Sunrays", "RemoveSunrays")
	addToggle(right, "Remove Atmosphere", "RemoveAtmosphere")
	addToggle(right, "Time Override", "TimeOverride")
	addSlider(right, "Time", "TimeValue", 0, 24, 1, fmt("%d"))
	addToggle(right, "Custom Crosshair", "CustomCrosshair")
	addDropdown(right, "Crosshair Style", "CrosshairStyle", opts("Cross", "Dot", "Circle"))
	addSlider(right, "Crosshair Size", "CrosshairSize", 2, 30, 1, fmt("%d"))
	addSlider(right, "Crosshair Thickness", "CrosshairThickness", 1, 5, 1, fmt("%d"))
	addToggle(right, "Camera FOV Override", "CameraFOVEnabled")
	addSlider(right, "Camera FOV", "CameraFOV", 40, 130, 5, fmt("%d"))
end

-- MOVEMENT
do
	local cols = addColumns(movePage, { 0.5, 0.5 })
	local l = addCard(cols[1], "Movement")
	addToggle(l, "WalkSpeed Override", "WalkSpeedEnabled")
	addSlider(l, "WalkSpeed", "WalkSpeed", 8, 200, 2, fmt("%d"))
	addToggle(l, "JumpPower Override", "JumpPowerEnabled")
	addSlider(l, "JumpPower", "JumpPower", 50, 400, 5, fmt("%d"))
	addToggle(l, "Fly (WASD + Space/Ctrl)", "FlyEnabled")
	addSlider(l, "Fly Speed", "FlySpeed", 20, 200, 5, fmt("%d"))
	addToggle(l, "Noclip", "Noclip")
	addToggle(l, "Freecam (WASD + Space/Ctrl)", "Freecam")
	addToggle(l, "Gravity Override", "GravityEnabled")
	addSlider(l, "Gravity Value", "GravityValue", 0, 500, 10, fmt("%d"))
	addToggle(l, "Auto-Jump", "AutoJump")
	addToggle(l, "Auto-Respawn", "AutoRespawn")
	addToggle(l, "Auto-Spin", "Spin")
	addSlider(l, "Spin Speed", "SpinSpeed", 4, 40, 2, fmt("%d"))

	local r = addCard(cols[2], "Utility")
	addToggle(r, "Auto-AFK", "AutoAFK")
	addToggle(r, "Click TP", "ClickTP")
	addToggle(r, "Hitbox Expander", "HitboxExpander")
	addSlider(r, "Hitbox Size", "HitboxSize", 2, 20, 1, fmt("%d studs"))

	local warnCard = addCard(movePage, "Risk Notice")
	make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 44), Position = UDim2.fromOffset(10, 36),
		BackgroundTransparency = 1,
		Text = "BAN RISK in shooter games: Fly, Noclip, WalkSpeed, JumpPower, Hitbox Expander and Click TP can trigger anti-cheat / staff review.",
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.risk, ZIndex = 4,
	}, warnCard); growCard(warnCard, 50)
end

-- PLAYERS
do
	local card = addCard(playerPage, "Player Modifications (Click to Whitelist)")
	local function refreshPlayers()
		for _, c in ipairs(card:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		card._height = 10 + 24 + 10
		card.Size = UDim2.new(1, 0, 0, card._height)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer then
				local isWL = Whitelisted[p] == true
				local yPos = card._height - 10
				if card:FindFirstChildOfClass("TextLabel") then yPos = yPos + 8 end
				local btn = make("TextButton", {
					Size = UDim2.new(1, -20, 0, 44), Position = UDim2.fromOffset(10, yPos),
					BackgroundColor3 = isWL and T.accent or T.row,
					BackgroundTransparency = isWL and 0.35 or 0.2,
					Text = "", AutoButtonColor = false, ZIndex = 4,
				}, card); corner(btn, 8); addStroke(btn, T.stroke, 1, 0.6)
				make("ImageLabel", {
					Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(6, 5),
					BackgroundTransparency = 1, ZIndex = 5,
					Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150",
				}, btn)
				make("TextLabel", {
					Size = UDim2.new(1, -48, 0, 18), Position = UDim2.fromOffset(44, 3),
					BackgroundTransparency = 1, Text = p.DisplayName,
					TextXAlignment = Enum.TextXAlignment.Left,
					Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.text, ZIndex = 5,
				}, btn)
				make("TextLabel", {
					Size = UDim2.new(1, -48, 0, 14), Position = UDim2.fromOffset(44, 21),
					BackgroundTransparency = 1, Text = "@" .. p.Name .. " • " .. p.AccountAge .. "d",
					TextXAlignment = Enum.TextXAlignment.Left,
					Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.sub, ZIndex = 5,
				}, btn)
				btn.Activated:Connect(function()
					if Whitelisted[p] then Whitelisted[p] = nil; CFG.WhitelistedIds[p.UserId] = nil
					else Whitelisted[p] = true; CFG.WhitelistedIds[p.UserId] = true end
					btn.BackgroundColor3 = Whitelisted[p] and T.accent or T.row
					btn.BackgroundTransparency = Whitelisted[p] and 0.35 or 0.2
				end)
				growCard(card, 48)
			end
		end
	end
	refreshPlayers()
	trackConn(Players.PlayerAdded:Connect(function() task.wait(0.5); refreshPlayers() end))
	trackConn(Players.PlayerRemoving:Connect(function() task.wait(0.5); refreshPlayers() end))
end

-- SETTINGS
do
	local cols = addColumns(settingsPage, { 0.5, 0.5 })
	local l = addCard(cols[1], "Client & Effects")
	addToggle(l, "Cosmic Sky", "CosmicSky", function(v) ToggleCosmicSky(v) end, false)
	addToggle(l, "Pause Game on Open", "PauseOnOpen", false)
	addButton(l, "Toggle Streamproof (F10)", T.accent, function()
		if STREAMPROOF then exitStreamproof() else enterStreamproof() end
	end)
	addButton(l, "KILL SCRIPT (F9)", T.accent2, killScript)

	local r = addCard(cols[2], "Config & Keybinds")
	addButton(r, "Save Config", T.accent, SaveConfig)
	addButton(r, "Load Config", T.row, LoadConfig)
	addButton(r, "Reset All Settings", T.accent2, function()
		for k, v in pairs(DEFAULTS) do CFG[k] = v end
		CFG.Binds = {}; setFly(false)
		for _, rf in ipairs(refreshers) do pcall(rf) end
		ToggleCosmicSky(false); notify("Settings reset", 2)
	end)
	addDropdown(r, "Menu Key", "MenuKey", KEY_OPTS)
	addDropdown(r, "Panic Key", "PanicKey", KEY_OPTS)
	addDropdown(r, "Kill Key", "KillKey", KEY_OPTS)
	addDropdown(r, "Streamproof Key", "StreamproofKey", KEY_OPTS)
end

-- DEBUG
do
	local card = addCard(debugPage, "Runtime Diagnostics")
	local logBox = make("TextLabel", {
		Size = UDim2.new(1, -20, 0, 260), Position = UDim2.fromOffset(10, 38),
		BackgroundColor3 = T.row, BackgroundTransparency = 0.28, Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.Code,
		TextSize = 11, TextColor3 = T.sub, TextWrapped = true, ZIndex = 4,
	}, card); corner(logBox, 8); growCard(card, 268)
	local function refreshDebug()
		local tc = 0; for _ in pairs(tracked) do tc += 1 end
		local lines = {
			"Drawing API : " .. tostring(DrawingLib ~= nil),
			"mousemoverel : " .. tostring(hasMouseMove),
			"hookfunction: " .. tostring(hookfunction ~= nil),
			"protect_gui : " .. tostring(protect_gui ~= nil),
			"Streamproof  : " .. tostring(STREAMPROOF),
			"Errors      : " .. ERR_COUNT,
			"Tracked     : " .. tc .. " players",
			"Connections : " .. #CONNECTIONS,
			"Aim method  : " .. tostring(CFG.AimMethod) .. (hasMouseMove and " (mouse ready)" or " (camera fallback)"),
			"--- LOG ---",
		}
		for _, m in ipairs(DEBUG_LOG) do table.insert(lines, m) end
		logBox.Text = table.concat(lines, "\n")
	end
	addButton(card, "Refresh Diagnostics", T.accent, refreshDebug)
	refreshDebug()
	table.insert(refreshers, refreshDebug)
end

-- Attach page refs to search entries so JUMP works
for pageName, page in pairs(pages) do
	for _, e in ipairs(searchEntries) do
		if e.page == nil then
			local p = e.row
			while p and p.Parent do
				if p.Parent == page then e.page = pageName; break end
				p = p.Parent
			end
		end
	end
end

selectTab("Home")
setPaused(true)
dbg("Seventh Cheats v18 loaded — Home active")
notify("Seventh Cheats v18 loaded", 3)
