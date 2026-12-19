--[[
	Seventh Cheats — Key Menu Loader
	Asks for key -> validates -> loads cheat payload
]]

local PAYLOAD_URL = "https://raw.githubusercontent.com/sogisicated-hue/SeventhCheats/main/seventhcheats.lua"
local VAMPAUTH_URL = "https://vampauth.com/v1/loaders/d796daf60db8359a164146f33dc4ca8a.lua"

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local parentUI = (gethui and gethui()) or localPlayer:WaitForChild("PlayerGui")

local key = script_key or (getgenv and getgenv().script_key) or ""

local function askKey()
	local gui = Instance.new("ScreenGui")
	gui.Name = "SeventhLoader"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 1001
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parentUI

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromOffset(420, 230)
	bg.AnchorPoint = Vector2.new(0.5, 0.5)
	bg.Position = UDim2.fromScale(0.5, 0.5)
	bg.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
	bg.BorderSizePixel = 0
	bg.Parent = gui
	local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 14); c1.Parent = bg
	local s1 = Instance.new("UIStroke"); s1.Color = Color3.fromRGB(230, 116, 154); s1.Thickness = 1.5; s1.Transparency = 0.25; s1.Parent = bg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -30, 0, 28)
	title.Position = UDim2.fromOffset(15, 14)
	title.BackgroundTransparency = 1
	title.Text = "Seventh Cheats — Key System"
	title.Font = Enum.Font.GothamBold
	title.TextSize = 15
	title.TextColor3 = Color3.fromRGB(246, 244, 250)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = bg

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -30, 0, 18)
	sub.Position = UDim2.fromOffset(15, 44)
	sub.BackgroundTransparency = 1
	sub.Text = "Enter your license key to load the menu"
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 11
	sub.TextColor3 = Color3.fromRGB(168, 160, 178)
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.Parent = bg

	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -30, 0, 42)
	box.Position = UDim2.fromOffset(15, 74)
	box.BackgroundColor3 = Color3.fromRGB(29, 29, 35)
	box.BorderSizePixel = 0
	box.Parent = bg
	local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 8); c2.Parent = box

	local input = Instance.new("TextBox")
	input.Size = UDim2.new(1, -20, 1, 0)
	input.Position = UDim2.fromOffset(10, 0)
	input.BackgroundTransparency = 1
	input.Text = ""
	input.PlaceholderText = "PASTE-KEY-HERE"
	input.PlaceholderColor3 = Color3.fromRGB(168, 160, 178)
	input.TextColor3 = Color3.fromRGB(246, 244, 250)
	input.Font = Enum.Font.GothamBold
	input.TextSize = 14
	input.TextXAlignment = Enum.TextXAlignment.Left
	input.ClearTextOnFocus = false
	input.Parent = box

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -30, 0, 20)
	status.Position = UDim2.fromOffset(15, 124)
	status.BackgroundTransparency = 1
	status.Text = "Key is HWID locked to this PC"
	status.Font = Enum.Font.Gotham
	status.TextSize = 11
	status.TextColor3 = Color3.fromRGB(168, 160, 178)
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = bg

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -30, 0, 40)
	btn.Position = UDim2.fromOffset(15, 164)
	btn.BackgroundColor3 = Color3.fromRGB(230, 116, 154)
	btn.Text = "LOAD MENU"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.AutoButtonColor = false
	btn.Parent = bg
	local c3 = Instance.new("UICorner"); c3.CornerRadius = UDim.new(0, 8); c3.Parent = btn

	local result = nil
	local waiting = true

	local function submit()
		local v = input.Text:match("^%s*(.-)%s*$")
		if v == "" then
			status.Text = "Paste a key first"
			status.TextColor3 = Color3.fromRGB(255, 120, 90)
			return
		end
		result = v
		waiting = false
	end

	btn.Activated:Connect(submit)
	input.FocusLost:Connect(function(enter) if enter then submit() end end)

	while waiting do task.wait(0.05) end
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
			Text = "Invalid/expired key",
			Duration = 5,
		})
	end)
	return
end

local ok2, err2 = pcall(function()
	local payload = game:HttpGet(PAYLOAD_URL .. "?t=" .. tostring(os.time()))
	if not payload or payload == "" then error("Payload empty") end
	loadstring(payload)()
end)

if not ok2 then
	warn("[Seventh] Payload failed: " .. tostring(err2))
end
