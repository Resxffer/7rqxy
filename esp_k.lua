local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ONYX_URL = "https://raw.githubusercontent.com/Resxffer/7rqxy/main/onyx.lua"
local ONYX_CACHE = "7rqxy_OnyxCache_v32.lua"
local ConfigFileName = "7rqxy_Config_V35.json"

local ValidKey = "8848"
local KeyFileName = "7rqxy_Key.txt"
local KeyLink = "https://links.lootlabs.gg/s?zEdGMBQ2"
local KEY_API_URL = ""

local function HttpGet(url)
	local res = request({ Url = url, Method = "GET" })
	if res and res.StatusCode == 200 and type(res.Body) == "string" then
		return res.Body
	end
	return nil
end

local function CopyToClipboard(text)
	if setclipboard then
		return pcall(setclipboard, text)
	elseif toclipboard then
		return pcall(toclipboard, text)
	elseif syn and syn.write_clipboard then
		return pcall(syn.write_clipboard, text)
	end
	return false
end

local function VerifyKey(inputKey)
	inputKey = tostring(inputKey or ""):gsub("^%s*(.-)%s*$", "%1")
	if inputKey == "" then return false, "Key cannot be empty." end

	if KEY_API_URL ~= "" then
		local hwid = "Unknown"
		pcall(function() hwid = game:GetService("RbxAnalyticsService"):GetClientId() end)
		local url = string.format(KEY_API_URL, HttpService:UrlEncode(inputKey), HttpService:UrlEncode(hwid))
		local ok, res = pcall(request, { Url = url, Method = "GET" })
		if ok and res and res.StatusCode == 200 then
			local jOk, body = pcall(HttpService.JSONDecode, HttpService, res.Body)
			if jOk and type(body) == "table" and body.valid == true then
				return true, "Verified"
			end
			return false, (jOk and type(body) == "table" and body.message) or "Invalid or expired key."
		end
		return false, "Key server unreachable."
	end

	if inputKey == ValidKey then
		return true, "Verified"
	end
	return false, "Invalid key entered."
end

local function CreateAlienLogo(parent, size, bgColor, pulse)
	size = size or 28
	bgColor = bgColor or Color3.fromRGB(25, 28, 36)
	if pulse == nil then pulse = true end

	local white = Color3.fromRGB(255, 255, 255)
	local baseZ = (parent and parent:IsA("GuiObject") and parent.ZIndex) or 1
	local wrap = Instance.new("Frame")
	wrap.Name = "AlienLogo"
	wrap.Size = UDim2.fromOffset(size, size)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = baseZ + 1
	wrap.Parent = parent

	local glowLayers = {}

	local function addLayer(parentObj, sz, pos, rot, col, trans, z)
		local f = Instance.new("Frame", parentObj)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = pos or UDim2.fromScale(0.5, 0.5)
		f.Size = sz
		f.Rotation = rot or 0
		f.BackgroundColor3 = col
		f.BackgroundTransparency = trans
		f.BorderSizePixel = 0
		f.ZIndex = z
		Instance.new("UICorner", f).CornerRadius = UDim.new(0.5, 0)
		return f
	end

	for _, g in ipairs({
		{ pad = 12, trans = 0.94 },
		{ pad = 8,  trans = 0.88 },
		{ pad = 5,  trans = 0.80 },
		{ pad = 2,  trans = 0.68 }
	}) do
		local f = addLayer(wrap, UDim2.new(0.78, g.pad, 0.92, g.pad), nil, 0, white, g.trans, baseZ + 1)
		table.insert(glowLayers, { obj = f, base = g.trans })
	end

	local strokePx = math.max(1.8, size * 0.085)
	local headOuter = addLayer(wrap, UDim2.fromScale(0.78, 0.92), nil, 0, white, 0, baseZ + 2)
	addLayer(headOuter, UDim2.new(1, -strokePx * 2, 1, -strokePx * 2), nil, 0, bgColor, 0, baseZ + 3)

	local eyeStroke = math.max(1.4, size * 0.065)
	local function makeEye(posX, rot)
		local pos = UDim2.fromScale(posX, 0.46)
		for _, g in ipairs({ { pad = 5, trans = 0.84 }, { pad = 2, trans = 0.68 } }) do
			local gf = addLayer(wrap, UDim2.new(0.30, g.pad, 0.19, g.pad), pos, rot, white, g.trans, baseZ + 4)
			table.insert(glowLayers, { obj = gf, base = g.trans })
		end
		local eyeOuter = addLayer(wrap, UDim2.fromScale(0.30, 0.19), pos, rot, white, 0, baseZ + 5)
		addLayer(eyeOuter, UDim2.new(1, -eyeStroke * 2, 1, -eyeStroke * 2), nil, 0, bgColor, 0, baseZ + 6)
	end
	makeEye(0.33, 28)
	makeEye(0.67, -28)

	local dotSize = math.max(2, math.round(size * 0.09))
	for _, posX in ipairs({ 0.43, 0.57 }) do
		local pos = UDim2.fromScale(posX, 0.71)
		local ng = addLayer(wrap, UDim2.fromOffset(dotSize + 5, dotSize + 5), pos, 0, white, 0.76, baseZ + 4)
		table.insert(glowLayers, { obj = ng, base = 0.76 })
		addLayer(wrap, UDim2.fromOffset(dotSize, dotSize), pos, 0, white, 0, baseZ + 5)
	end

	if pulse then
		task.spawn(function()
			local ti = TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			while wrap and wrap.Parent do
				for _, t in ipairs(glowLayers) do
					TweenService:Create(t.obj, ti, { BackgroundTransparency = math.max(0.35, t.base - 0.12) }):Play()
				end
				task.wait(1.2)
				if not (wrap and wrap.Parent) then break end
				for _, t in ipairs(glowLayers) do
					TweenService:Create(t.obj, ti, { BackgroundTransparency = math.min(0.97, t.base + 0.06) }):Play()
				end
				task.wait(1.2)
			end
		end)
	end

	return wrap
end

local function InjectTitleLogo(winObj)
	for _, child in ipairs(winObj.Instance:GetChildren()) do
		if child:IsA("Frame") and child.ZIndex == 1 then
			for _, sub in ipairs(child:GetChildren()) do
				if sub:IsA("Frame") and sub.Size == UDim2.new(1, 0, 0, 52) then
					for _, item in ipairs(sub:GetChildren()) do
						if item:IsA("TextLabel") and item.Position.X.Offset == 42 then
							item.Position = UDim2.fromOffset(50, item.Position.Y.Offset)
						elseif item:IsA("Frame") and item.Size == UDim2.fromOffset(18, 18) then
							item.AnchorPoint = Vector2.new(1, 0.5)
							item.Position = UDim2.new(1, -88, 0.5, 0)
						end
					end
					local icon = CreateAlienLogo(sub, 26, Color3.fromRGB(30, 33, 42), true)
					icon.AnchorPoint = Vector2.new(0, 0.5)
					icon.Position = UDim2.new(0, 14, 0.5, 0)
					break
				end
			end
			break
		end
	end
end

local function CreateLoader()
	local host = (gethui and gethui()) or CoreGui
	local ok = pcall(function()
		local old = host:FindFirstChild("7rqxy_Loader")
		if old then old:Destroy() end
	end)
	if not ok then host = LocalPlayer:WaitForChild("PlayerGui") end

	local gui = Instance.new("ScreenGui")
	gui.Name = "7rqxy_Loader"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 10000
	gui.Parent = host

	local fontBold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
	local fontMed = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)

	local card = Instance.new("Frame", gui)
	card.Size = UDim2.fromOffset(340, 126)
	card.Position = UDim2.new(0.5, -170, 0.5, -63)
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.BorderSizePixel = 0
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)

	local bgGrad = Instance.new("UIGradient", card)
	bgGrad.Rotation = 135
	bgGrad.Color = ColorSequence.new(Color3.fromRGB(32, 35, 44), Color3.fromRGB(20, 22, 28))

	local stroke = Instance.new("UIStroke", card)
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Thickness = 1.3
	local strokeGrad = Instance.new("UIGradient", stroke)
	strokeGrad.Rotation = 135
	strokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 57, 72)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(24, 26, 33)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 15))
	})

	local loaderAlien = CreateAlienLogo(card, 30, Color3.fromRGB(29, 32, 40), true)
	loaderAlien.Position = UDim2.fromOffset(18, 18)

	local title = Instance.new("TextLabel", card)
	title.Position = UDim2.fromOffset(58, 16)
	title.Size = UDim2.new(1, -118, 0, 18)
	title.BackgroundTransparency = 1
	title.FontFace = fontBold
	title.TextSize = 14
	title.TextColor3 = Color3.fromRGB(240, 244, 255)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "7RQXY UNIVERSAL"

	local statusLbl = Instance.new("TextLabel", card)
	statusLbl.Position = UDim2.fromOffset(58, 35)
	statusLbl.Size = UDim2.new(1, -74, 0, 16)
	statusLbl.BackgroundTransparency = 1
	statusLbl.FontFace = fontMed
	statusLbl.TextSize = 11
	statusLbl.TextColor3 = Color3.fromRGB(148, 156, 178)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.Text = "Initializing..."

	local pctLbl = Instance.new("TextLabel", card)
	pctLbl.Position = UDim2.new(1, -64, 0, 16)
	pctLbl.Size = UDim2.fromOffset(48, 18)
	pctLbl.BackgroundTransparency = 1
	pctLbl.FontFace = fontBold
	pctLbl.TextSize = 12
	pctLbl.TextColor3 = Color3.fromRGB(240, 244, 255)
	pctLbl.TextXAlignment = Enum.TextXAlignment.Right
	pctLbl.Text = "0%"

	local track = Instance.new("Frame", card)
	track.Position = UDim2.fromOffset(16, 78)
	track.Size = UDim2.new(1, -32, 0, 8)
	track.BackgroundColor3 = Color3.fromRGB(13, 14, 18)
	track.BorderSizePixel = 0
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame", track)
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BorderSizePixel = 0
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local fillGrad = Instance.new("UIGradient", fill)
	fillGrad.Color = ColorSequence.new(Color3.fromRGB(96, 165, 250), Color3.fromRGB(29, 78, 216))

	local baseText = "Initializing"
	local alive = true
	task.spawn(function()
		local dots = 0
		while alive and gui.Parent do
			dots = (dots % 3) + 1
			statusLbl.Text = baseText .. string.rep(".", dots)
			task.wait(0.25)
		end
	end)

	local loader = {}
	function loader:Set(progress, text, isError)
		baseText = text
		statusLbl.Text = text
		pctLbl.Text = math.round(progress * 100) .. "%"
		if isError then
			alive = false
			statusLbl.TextColor3 = Color3.fromRGB(239, 68, 68)
		elseif progress >= 1 then
			alive = false
		end
		TweenService:Create(fill, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
		}):Play()
	end

	function loader:Close()
		alive = false
		TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, -170, 0.5, -48),
			BackgroundTransparency = 1
		}):Play()
		task.wait(0.2)
		if gui.Parent then gui:Destroy() end
	end

	return loader
end

local Loader = CreateLoader()
Loader:Set(0.15, "Checking cached UI library")

local Onyx
if getgenv and getgenv().Onyx then
	Onyx = getgenv().Onyx
	Loader:Set(0.75, "Loaded Onyx from memory")
else
	local source
	local usedCache = false

	if isfile and readfile and isfile(ONYX_CACHE) then
		Loader:Set(0.35, "Loading cached Onyx UI")
		local ok, cached = pcall(readfile, ONYX_CACHE)
		if ok and type(cached) == "string" and #cached > 500 then
			source = cached
			usedCache = true
		end
	end

	if not source then
		Loader:Set(0.30, "Downloading Onyx UI library")
		local ok, fetched = pcall(HttpGet, ONYX_URL)
		if not ok or type(fetched) ~= "string" or #fetched < 500 then
			Loader:Set(0.30, "Download failed - check ONYX_URL", true)
			task.wait(3)
			Loader:Close()
			return
		end
		source = fetched
		if writefile then
			pcall(writefile, ONYX_CACHE, source)
		end
	end

	Loader:Set(0.70, "Compiling UI modules")
	local fn, err = loadstring(source)
	if not fn then
		if delfile and isfile and isfile(ONYX_CACHE) then pcall(delfile, ONYX_CACHE) end
		Loader:Set(0.70, "Compile error: " .. tostring(err), true)
		task.wait(3)
		Loader:Close()
		return
	end
	Onyx = fn()

	if usedCache and writefile then
		task.spawn(function()
			local ok, latest = pcall(HttpGet, ONYX_URL)
			if ok and type(latest) == "string" and #latest > 500 and latest ~= source then
				pcall(writefile, ONYX_CACHE, latest)
			end
		end)
	end
end

local function LoadESP()
	local function DefaultConfig()
		return {
			Enabled = true,
			TeamCheck = true,
			UseTeamColors = false,
			BoxESP = true,
			BoxStyle = "Corner",
			BoxOutline = true,
			Chams = true,
			Skeleton = false,
			HeadCircle = true,
			Health = true,
			InfoTags = { "Names", "Health", "Distance", "Tool" },
			VisCheck = false,
			Tracers = false,
			TracerOrigin = "Bottom",
			LookTracers = false,
			ProximityLine = false,
			DistanceFade = true,
			NearDistance = 50,
			LineThickness = 1.5,
			NameSize = 13,
			MaxDistance = 250,
			BaseColor = Color3.fromRGB(59, 130, 246),
			TeamColor = Color3.fromRGB(34, 211, 238),
			VisColor = Color3.fromRGB(16, 185, 129),
			NearColor = Color3.fromRGB(245, 158, 11),
			Spectating = false,
			Noclip = false,
			NoclipKey = Enum.KeyCode.N,
			FlyEnabled = false,
			FlySpeed = 60,
			FlyKey = Enum.KeyCode.F,
			Freecam = false,
			FreecamSpeed = 55,
			FreecamKey = Enum.KeyCode.G,
			SpeedEnabled = false,
			WalkSpeed = 16,
			InfJump = false,
			CameraFOV = 70,
			Fullbright = false,
			ShowFloatBtn = true,
			Whitelist = {},
			MenuKey = Enum.KeyCode.RightShift
		}
	end

	local CONFIG = DefaultConfig()

	local BONE_LINKS_R15 = {
		{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
		{"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
		{"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
		{"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
		{"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"}
	}

	local BONE_LINKS_R6 = {
		{"Head", "Torso"},
		{"Torso", "Left Arm"}, {"Torso", "Right Arm"},
		{"Torso", "Left Leg"}, {"Torso", "Right Leg"}
	}

	local BOX3D_EDGES = {
		{1,2}, {2,3}, {3,4}, {4,1},
		{5,6}, {6,7}, {7,8}, {8,5},
		{1,5}, {2,6}, {3,7}, {4,8}
	}

	local NON_SAVED = { Spectating = true, FlyEnabled = true, Freecam = true }

	local function SerializeColor(c)
		return { R = math.round(c.R * 255), G = math.round(c.G * 255), B = math.round(c.B * 255) }
	end

	local function DeserializeColor(t, fallback)
		if type(t) == "table" and t.R and t.G and t.B then
			return Color3.fromRGB(t.R, t.G, t.B)
		end
		return fallback
	end

	local function SaveConfig()
		if not writefile then return end
		local out = {}
		for k, v in pairs(CONFIG) do
			if not NON_SAVED[k] then
				if typeof(v) == "Color3" then
					out[k] = SerializeColor(v)
				elseif typeof(v) == "EnumItem" then
					out[k] = v.Name
				else
					out[k] = v
				end
			end
		end
		pcall(writefile, ConfigFileName, HttpService:JSONEncode(out))
	end

	local function LoadConfig()
		if not (readfile and isfile and isfile(ConfigFileName)) then return end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(ConfigFileName)) end)
		if not ok or type(data) ~= "table" then return end
		for k, v in pairs(data) do
			if CONFIG[k] ~= nil and not NON_SAVED[k] then
				if typeof(CONFIG[k]) == "Color3" then
					CONFIG[k] = DeserializeColor(v, CONFIG[k])
				elseif typeof(CONFIG[k]) == "EnumItem" then
					if type(v) == "string" and Enum.KeyCode[v] then
						CONFIG[k] = Enum.KeyCode[v]
					end
				elseif type(v) == type(CONFIG[k]) then
					CONFIG[k] = v
				end
			end
		end
		CONFIG.MaxDistance = math.clamp(CONFIG.MaxDistance, 100, 3000)
	end
	LoadConfig()

	local ActiveTags = {}
	local function rebuildTagMap()
		ActiveTags = {}
		for _, tag in ipairs(CONFIG.InfoTags) do ActiveTags[tag] = true end
	end
	rebuildTagMap()

	local Unloaded = false
	local Connections = {}
	local function TrackConn(c)
		table.insert(Connections, c)
		return c
	end

	local OriginalLighting = {
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		GlobalShadows = Lighting.GlobalShadows,
		FogEnd = Lighting.FogEnd
	}
	local OriginalFOV = Camera and Camera.FieldOfView or 70

	local function applyFullbright(state)
		if state then
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 100000
		else
			Lighting.Brightness = OriginalLighting.Brightness
			Lighting.ClockTime = OriginalLighting.ClockTime
			Lighting.GlobalShadows = OriginalLighting.GlobalShadows
			Lighting.FogEnd = OriginalLighting.FogEnd
		end
	end
	if CONFIG.Fullbright then applyFullbright(true) end
	if Camera then Camera.FieldOfView = CONFIG.CameraFOV end

	local RootGui = Onyx.GetRoot()
	local HighlightFolder = Instance.new("Folder")
	HighlightFolder.Name = "7rqxyHighlights"
	pcall(function() HighlightFolder.Parent = (gethui and gethui()) or CoreGui end)
	if not HighlightFolder.Parent then HighlightFolder.Parent = RootGui end

	local espStore, charCache = {}, {}
	local SpectateTarget = nil
	local Console, TargetDropdown, Win, FloatPill, FloatDot, FloatSub
	local GlobalRaycastParams = RaycastParams.new()
	GlobalRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
	GlobalRaycastParams.IgnoreWater = true

	local function IsTeammate(player, cache)
		if player == LocalPlayer then return true end

		local char = (cache and cache.Char) or player.Character
		local root = (cache and cache.Root) or (char and char:FindFirstChild("HumanoidRootPart"))
		local head = (cache and cache.Head) or (char and char:FindFirstChild("Head"))

		if root and root:FindFirstChild("TeammateLabel") then return true end
		if head and head:FindFirstChild("TeammateLabel") then return true end
		if char and char:FindFirstChild("TeammateLabel") then return true end

		local lpTeamId = LocalPlayer:GetAttribute("TeamID")
		if lpTeamId ~= nil and player:GetAttribute("TeamID") == lpTeamId then
			return true
		end

		local lpTeamAttr = LocalPlayer:GetAttribute("Team")
		if lpTeamAttr ~= nil and player:GetAttribute("Team") == lpTeamAttr then
			return true
		end

		local lpChar = LocalPlayer.Character
		if lpChar and char then
			local lpCharTeamId = lpChar:GetAttribute("TeamID")
			if lpCharTeamId ~= nil and char:GetAttribute("TeamID") == lpCharTeamId then
				return true
			end
			local lpCharTeam = lpChar:GetAttribute("Team")
			if lpCharTeam ~= nil and char:GetAttribute("Team") == lpCharTeam then
				return true
			end
		end

		if player.Team ~= nil and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then
			return true
		end

		return false
	end

	local function getDrawing(esp, key, class, props)
		local d = esp[key]
		if not d then
			d = Drawing.new(class)
			d.Visible = false
			if props then
				for k, v in pairs(props) do d[k] = v end
			end
			esp[key] = d
		end
		return d
	end

	local function getPoolLine(pool, index)
		local l = pool[index]
		if not l then
			l = Drawing.new("Line")
			l.Visible = false
			l.Thickness = CONFIG.LineThickness
			pool[index] = l
		end
		return l
	end

	local function hidePool(pool)
		for _, l in pairs(pool) do l.Visible = false end
	end

	local function createESP(player)
		if espStore[player] then return end
		espStore[player] = {
			lines = {},
			corners = {},
			box3d = {},
			lastVisCheck = 0,
			lastBoundCheck = 0,
			boundSize = Vector3.new(3.6, 5.5, 2.4),
			boundYOffset = 0,
			isVisible = false,
			smoothHp = 1
		}
	end

	local function hideAll(esp)
		hidePool(esp.lines)
		hidePool(esp.corners)
		hidePool(esp.box3d)
		if esp.boxOutline then esp.boxOutline.Visible = false end
		if esp.box then esp.box.Visible = false end
		if esp.tracer then esp.tracer.Visible = false end
		if esp.lookTracer then esp.lookTracer.Visible = false end
		if esp.proxLine then esp.proxLine.Visible = false end
		if esp.headCircle then esp.headCircle.Visible = false end
		if esp.nameText then esp.nameText.Visible = false end
		if esp.healthBg then esp.healthBg.Visible = false end
		if esp.healthFill then esp.healthFill.Visible = false end
		if esp.chams then esp.chams.Enabled = false end
	end

	local function removeESP(player)
		local esp = espStore[player]
		if esp then
			for _, l in pairs(esp.lines) do l:Remove() end
			for _, l in pairs(esp.corners) do l:Remove() end
			for _, l in pairs(esp.box3d) do l:Remove() end
			for _, key in ipairs({ "boxOutline", "box", "tracer", "lookTracer", "proxLine", "headCircle", "nameText", "healthBg", "healthFill" }) do
				if esp[key] then esp[key]:Remove() end
			end
			if esp.chams then esp.chams:Destroy() end
			espStore[player] = nil
		end
		charCache[player] = nil
	end

	local function updateCache(player)
		local char = player.Character
		if not char then
			charCache[player] = nil
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
		local head = char:FindFirstChild("Head")
		local isR15 = hum and hum.RigType == Enum.HumanoidRigType.R15
		local links = isR15 and BONE_LINKS_R15 or BONE_LINKS_R6
		local bones = {}
		for _, pair in ipairs(links) do
			local p1 = char:FindFirstChild(pair[1])
			local p2 = char:FindFirstChild(pair[2])
			if p1 and p2 then
				table.insert(bones, { p1, p2 })
			end
		end
		charCache[player] = {
			Char = char,
			Root = root,
			Head = head,
			Hum = hum,
			Bones = bones
		}
	end

	local function IsValidTarget(player, cache)
		if CONFIG.Whitelist[player.Name] then return false end
		if not cache or not cache.Char or not cache.Root or not cache.Hum then return false end
		if cache.Hum.Health <= 0 then return false end
		if CONFIG.TeamCheck and IsTeammate(player, cache) then return false end
		return true
	end

	local lpOriginalCollide = {}
	local function refreshLPParts(char)
		lpOriginalCollide = {}
		if not char then return end
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then lpOriginalCollide[p] = p.CanCollide end
		end
		TrackConn(char.DescendantAdded:Connect(function(p)
			if p:IsA("BasePart") then lpOriginalCollide[p] = p.CanCollide end
		end))
	end
	local function restoreLPCollision()
		for p, orig in pairs(lpOriginalCollide) do
			if p and p.Parent then
				p.CanCollide = orig
			end
		end
	end
	if LocalPlayer.Character then refreshLPParts(LocalPlayer.Character) end
	TrackConn(LocalPlayer.CharacterAdded:Connect(refreshLPParts))

	local function setFlightState(enabled)
		CONFIG.FlyEnabled = enabled
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum then hum.PlatformStand = enabled end
		if root and not enabled then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end
	end

	local freecamCF = CFrame.new()
	local freecamYaw, freecamPitch = 0, 0
	local savedRootAnchored = false

	local function setFreecamState(enabled)
		CONFIG.Freecam = enabled
		Camera = workspace.CurrentCamera
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if enabled then
			if Camera then
				freecamCF = Camera.CFrame
				local rx, ry = freecamCF:ToEulerAnglesYXZ()
				freecamPitch, freecamYaw = rx, ry
				Camera.CameraType = Enum.CameraType.Scriptable
			end
			if root then
				savedRootAnchored = root.Anchored
				root.Anchored = true
			end
		else
			if Camera then
				Camera.CameraType = Enum.CameraType.Custom
				if char and char:FindFirstChildOfClass("Humanoid") then
					Camera.CameraSubject = char:FindFirstChildOfClass("Humanoid")
				end
			end
			if root then
				root.Anchored = savedRootAnchored
			end
		end
	end

	TrackConn(RunService.Stepped:Connect(function()
		if CONFIG.Noclip then
			for p in pairs(lpOriginalCollide) do
				if p and p.Parent and p.CanCollide then
					p.CanCollide = false
				end
			end
		end
		if CONFIG.SpeedEnabled and not CONFIG.Freecam and LocalPlayer.Character then
			local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = CONFIG.WalkSpeed end
		end
	end))

	TrackConn(RunService.Heartbeat:Connect(function(dt)
		if CONFIG.FlyEnabled and not CONFIG.Freecam then
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not root or not hum or not Camera then return end
			if not hum.PlatformStand then hum.PlatformStand = true end

			local moveDir = Vector3.zero
			local camCF = Camera.CFrame
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0, 1, 0) end

			local mult = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 2 or 1
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			if moveDir.Magnitude > 0 then
				local nextPos = root.Position + (moveDir.Unit * CONFIG.FlySpeed * mult * dt)
				root.CFrame = CFrame.new(nextPos, nextPos + camCF.LookVector)
			else
				root.CFrame = CFrame.new(root.Position, root.Position + camCF.LookVector)
			end
		end
	end))

	TrackConn(UserInputService.JumpRequest:Connect(function()
		if CONFIG.InfJump and not CONFIG.Freecam and LocalPlayer.Character then
			local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
	end))

	RunService:BindToRenderStep("7rqxyVision_Main", Enum.RenderPriority.Camera.Value + 1, function(dt)
		Camera = workspace.CurrentCamera
		if not Camera then return end

		if CONFIG.Freecam then
			Camera.CameraType = Enum.CameraType.Scriptable
			if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
				local delta = UserInputService:GetMouseDelta()
				freecamYaw -= delta.X * 0.004
				freecamPitch = math.clamp(freecamPitch - delta.Y * 0.004, -1.52, 1.52)
			end
			local rot = CFrame.fromEulerAnglesYXZ(freecamPitch, freecamYaw, 0)
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rot.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rot.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rot.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rot.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
			local boost = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 2.5 or 1
			if move.Magnitude > 0 then
				freecamCF = CFrame.new(freecamCF.Position + move.Unit * CONFIG.FreecamSpeed * boost * dt) * rot
			else
				freecamCF = CFrame.new(freecamCF.Position) * rot
			end
			Camera.CFrame = freecamCF
		else
			if CONFIG.Spectating and SpectateTarget and SpectateTarget.Character and SpectateTarget.Character:FindFirstChildOfClass("Humanoid") then
				Camera.CameraSubject = SpectateTarget.Character:FindFirstChildOfClass("Humanoid")
			elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
				local lpHum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if Camera.CameraSubject ~= lpHum then
					Camera.CameraSubject = lpHum
				end
			end
		end

		local camCFrame = Camera.CFrame
		local camPos = camCFrame.Position
		local viewportSize = Camera.ViewportSize
		local tickNow = tick()

		local tracerOrigin = Vector2.new(viewportSize.X / 2, viewportSize.Y)
		if CONFIG.TracerOrigin == "Center" then
			tracerOrigin = viewportSize / 2
		elseif CONFIG.TracerOrigin == "Mouse" then
			tracerOrigin = UserInputService:GetMouseLocation()
		end

		GlobalRaycastParams.FilterDescendantsInstances = { LocalPlayer.Character, Camera }

		for player, esp in pairs(espStore) do
			local cache = charCache[player]
			if not cache or cache.Char ~= player.Character or not cache.Root or not cache.Root.Parent then
				updateCache(player)
				cache = charCache[player]
			end

			local valid = CONFIG.Enabled and IsValidTarget(player, cache)
			local root = cache and cache.Root
			local dist = root and (camPos - root.Position).Magnitude or math.huge
			if dist > CONFIG.MaxDistance then valid = false end

			if not valid then
				hideAll(esp)
				continue
			end

			local char, head, hum = cache.Char, cache.Head, cache.Hum
			local rootPos, onScreen = Camera:WorldToViewportPoint(root.Position)
			local isBehind = rootPos.Z < 0
			local isNear = dist <= CONFIG.NearDistance

			local color = CONFIG.BaseColor
			if CONFIG.UseTeamColors then
				if player.Team then
					color = player.Team.TeamColor.Color
				elseif IsTeammate(player, cache) then
					color = CONFIG.TeamColor
				end
			end
			if isNear then
				color = CONFIG.NearColor
			end

			if CONFIG.VisCheck and onScreen and not isBehind then
				if tickNow - esp.lastVisCheck > 0.15 then
					esp.lastVisCheck = tickNow
					local targetPos = (head and head.Position) or root.Position
					local ray = workspace:Raycast(camPos, targetPos - camPos, GlobalRaycastParams)
					esp.isVisible = (ray and ray.Instance and ray.Instance:IsDescendantOf(char)) and true or false
				end
				if esp.isVisible then
					color = CONFIG.VisColor
				end
			end

			local alpha = CONFIG.DistanceFade and math.clamp(1 - (dist / CONFIG.MaxDistance), 0.25, 1) or 1

			if CONFIG.Chams then
				if not esp.chams then
					local h = Instance.new("Highlight")
					h.FillTransparency = 0.55
					h.OutlineTransparency = 0.15
					h.Parent = HighlightFolder
					esp.chams = h
				end
				esp.chams.Adornee = char
				esp.chams.FillColor = color
				esp.chams.OutlineColor = color
				esp.chams.DepthMode = CONFIG.VisCheck and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
				esp.chams.Enabled = true
			elseif esp.chams then
				esp.chams.Enabled = false
			end

			if not onScreen or isBehind then
				hideAll(esp)
				if CONFIG.Chams and esp.chams then esp.chams.Enabled = true end
				continue
			end

			if tickNow - esp.lastBoundCheck > 0.15 then
				esp.lastBoundCheck = tickNow
				local okB, bCF, bSize = pcall(char.GetBoundingBox, char)
				if okB and bCF and bSize then
					esp.boundSize = Vector3.new(
						math.clamp(bSize.X, 2.0, 6.2),
						math.clamp(bSize.Y, 2.4, 7.2),
						math.clamp(bSize.Z, 1.5, 5.5)
					)
					esp.boundYOffset = math.clamp(bCF.Position.Y - root.Position.Y, -2.5, 2.5)
				end
			end

			local halfSize = esp.boundSize * 0.5
			local centerWorld = root.Position + Vector3.new(0, esp.boundYOffset, 0)
			local topScreen = Camera:WorldToViewportPoint(centerWorld + Vector3.new(0, halfSize.Y, 0))
			local botScreen = Camera:WorldToViewportPoint(centerWorld - Vector3.new(0, halfSize.Y, 0))

			local boxHeight = math.max(math.abs(botScreen.Y - topScreen.Y), 12)
			local aspect = math.clamp(esp.boundSize.X / math.max(esp.boundSize.Y, 1), 0.42, 0.85)
			local boxWidth = math.max(boxHeight * aspect, 8)
			local boxPos = Vector2.new(rootPos.X - boxWidth / 2, topScreen.Y)

			if CONFIG.BoxESP then
				if CONFIG.BoxStyle == "2D Full" then
					hidePool(esp.corners)
					hidePool(esp.box3d)
					local box = getDrawing(esp, "box", "Square", { Filled = false })
					box.Size = Vector2.new(boxWidth, boxHeight)
					box.Position = boxPos
					box.Color = color
					box.Thickness = CONFIG.LineThickness
					box.Transparency = alpha
					box.Visible = true

					if CONFIG.BoxOutline then
						local out = getDrawing(esp, "boxOutline", "Square", { Filled = false, Color = Color3.new(0, 0, 0) })
						out.Size = box.Size
						out.Position = box.Position
						out.Thickness = CONFIG.LineThickness + 2
						out.Transparency = alpha * 0.85
						out.Visible = true
					elseif esp.boxOutline then
						esp.boxOutline.Visible = false
					end
				elseif CONFIG.BoxStyle == "Corner" then
					if esp.box then esp.box.Visible = false end
					if esp.boxOutline then esp.boxOutline.Visible = false end
					hidePool(esp.box3d)

					local x, y, w, h = boxPos.X, boxPos.Y, boxWidth, boxHeight
					local lw, lh = w * 0.28, h * 0.22
					local segs = {
						{ Vector2.new(x, y), Vector2.new(x + lw, y) },
						{ Vector2.new(x, y), Vector2.new(x, y + lh) },
						{ Vector2.new(x + w, y), Vector2.new(x + w - lw, y) },
						{ Vector2.new(x + w, y), Vector2.new(x + w, y + lh) },
						{ Vector2.new(x, y + h), Vector2.new(x + lw, y + h) },
						{ Vector2.new(x, y + h), Vector2.new(x, y + h - lh) },
						{ Vector2.new(x + w, y + h), Vector2.new(x + w - lw, y + h) },
						{ Vector2.new(x + w, y + h), Vector2.new(x + w, y + h - lh) }
					}
					for i = 1, 8 do
						local l = getPoolLine(esp.corners, i)
						l.From = segs[i][1]
						l.To = segs[i][2]
						l.Color = color
						l.Thickness = CONFIG.LineThickness
						l.Transparency = alpha
						l.Visible = true
					end
				elseif CONFIG.BoxStyle == "3D Box" then
					if esp.box then esp.box.Visible = false end
					if esp.boxOutline then esp.boxOutline.Visible = false end
					hidePool(esp.corners)

					local cf = root.CFrame * CFrame.new(0, esp.boundYOffset, 0)
					local hx, hy, hz = halfSize.X, halfSize.Y, halfSize.Z
					local corners = {
						Vector3.new(-hx,  hy, -hz), Vector3.new( hx,  hy, -hz),
						Vector3.new( hx,  hy,  hz), Vector3.new(-hx,  hy,  hz),
						Vector3.new(-hx, -hy, -hz), Vector3.new( hx, -hy, -hz),
						Vector3.new( hx, -hy,  hz), Vector3.new(-hx, -hy,  hz)
					}
					local pts = {}
					for i = 1, 8 do
						pts[i] = Camera:WorldToViewportPoint((cf * CFrame.new(corners[i])).Position)
					end
					for i = 1, 12 do
						local e = BOX3D_EDGES[i]
						local a, b = pts[e[1]], pts[e[2]]
						local l = getPoolLine(esp.box3d, i)
						if a.Z > 0 and b.Z > 0 then
							l.From = Vector2.new(a.X, a.Y)
							l.To = Vector2.new(b.X, b.Y)
							l.Color = color
							l.Thickness = CONFIG.LineThickness
							l.Transparency = alpha
							l.Visible = true
						else
							l.Visible = false
						end
					end
				end
			else
				if esp.box then esp.box.Visible = false end
				if esp.boxOutline then esp.boxOutline.Visible = false end
				hidePool(esp.corners)
				hidePool(esp.box3d)
			end

			if CONFIG.Health and hum then
				local targetHp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				esp.smoothHp = esp.smoothHp + (targetHp - esp.smoothHp) * 0.25
				local fillH = math.max((boxHeight - 2) * esp.smoothHp, 1)

				local hpBg = getDrawing(esp, "healthBg", "Square", { Filled = true, Color = Color3.new(0, 0, 0) })
				hpBg.Size = Vector2.new(4, boxHeight)
				hpBg.Position = Vector2.new(boxPos.X - 6, boxPos.Y)
				hpBg.Transparency = alpha * 0.85
				hpBg.Visible = true

				local hpFill = getDrawing(esp, "healthFill", "Square", { Filled = true })
				hpFill.Size = Vector2.new(2, fillH)
				hpFill.Position = Vector2.new(boxPos.X - 5, boxPos.Y + (boxHeight - 1) - fillH)
				hpFill.Color = Color3.fromHSV(esp.smoothHp * 0.33, 0.9, 1)
				hpFill.Transparency = alpha
				hpFill.Visible = true
			else
				if esp.healthBg then esp.healthBg.Visible = false end
				if esp.healthFill then esp.healthFill.Visible = false end
			end

			if CONFIG.Tracers then
				local tr = getDrawing(esp, "tracer", "Line")
				tr.From = tracerOrigin
				tr.To = Vector2.new(rootPos.X, botScreen.Y)
				tr.Color = color
				tr.Thickness = CONFIG.LineThickness
				tr.Transparency = alpha
				tr.Visible = true
			elseif esp.tracer then
				esp.tracer.Visible = false
			end

			if CONFIG.LookTracers and head then
				local headCenter = Camera:WorldToViewportPoint(head.Position)
				local lookEnd, lookOn = Camera:WorldToViewportPoint(head.Position + head.CFrame.LookVector * 8)
				if lookOn and lookEnd.Z > 0 then
					local lt = getDrawing(esp, "lookTracer", "Line", { Thickness = 1.5 })
					lt.From = Vector2.new(headCenter.X, headCenter.Y)
					lt.To = Vector2.new(lookEnd.X, lookEnd.Y)
					lt.Color = color
					lt.Transparency = alpha * 0.75
					lt.Visible = true
				elseif esp.lookTracer then
					esp.lookTracer.Visible = false
				end
			elseif esp.lookTracer then
				esp.lookTracer.Visible = false
			end

			if CONFIG.ProximityLine and isNear then
				local pl = getDrawing(esp, "proxLine", "Line", { Thickness = 2 })
				pl.From = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
				pl.To = Vector2.new(rootPos.X, rootPos.Y)
				pl.Color = CONFIG.NearColor
				pl.Transparency = 0.85
				pl.Visible = true
			elseif esp.proxLine then
				esp.proxLine.Visible = false
			end

			if CONFIG.Skeleton then
				local bones = cache.Bones
				for i = 1, #bones do
					local pair = bones[i]
					local line = getPoolLine(esp.lines, i)
					if pair[1].Parent and pair[2].Parent then
						local pA, onA = Camera:WorldToViewportPoint(pair[1].Position)
						local pB, onB = Camera:WorldToViewportPoint(pair[2].Position)
						if onA and onB and pA.Z > 0 and pB.Z > 0 then
							line.From = Vector2.new(pA.X, pA.Y)
							line.To = Vector2.new(pB.X, pB.Y)
							line.Color = color
							line.Thickness = CONFIG.LineThickness
							line.Transparency = alpha
							line.Visible = true
						else
							line.Visible = false
						end
					else
						line.Visible = false
					end
				end
				for i = #bones + 1, #esp.lines do
					esp.lines[i].Visible = false
				end
			elseif next(esp.lines) then
				hidePool(esp.lines)
			end

			if CONFIG.HeadCircle and head then
				local sh, vH = Camera:WorldToViewportPoint(head.Position)
				if vH and sh.Z > 0 then
					local hc = getDrawing(esp, "headCircle", "Circle", { Thickness = 1.5, Filled = false })
					hc.Radius = math.clamp(1000 / dist, 3, 22)
					hc.Position = Vector2.new(sh.X, sh.Y)
					hc.Color = color
					hc.Transparency = alpha
					hc.Visible = true
				elseif esp.headCircle then
					esp.headCircle.Visible = false
				end
			elseif esp.headCircle then
				esp.headCircle.Visible = false
			end

			if ActiveTags.Names or ActiveTags.Health or ActiveTags.Distance or ActiveTags.Tool then
				local parts = {}
				if ActiveTags.Names then table.insert(parts, player.DisplayName or player.Name) end
				if ActiveTags.Health and hum then table.insert(parts, string.format("[%dHP]", math.floor(hum.Health))) end
				if ActiveTags.Distance then table.insert(parts, string.format("[%dm]", math.floor(dist))) end
				local textStr = table.concat(parts, " ")
				if ActiveTags.Tool then
					local tool = char:FindFirstChildOfClass("Tool")
					if tool then
						textStr = textStr ~= "" and (textStr .. "\n[" .. tool.Name .. "]") or ("[" .. tool.Name .. "]")
					end
				end
				if textStr ~= "" then
					local nt = getDrawing(esp, "nameText", "Text", { Center = true, Outline = true })
					nt.Position = Vector2.new(boxPos.X + boxWidth / 2, boxPos.Y - 18)
					nt.Text = textStr
					nt.Size = CONFIG.NameSize
					nt.Color = color
					nt.Transparency = math.max(alpha, 0.85)
					nt.Visible = true
				elseif esp.nameText then
					esp.nameText.Visible = false
				end
			elseif esp.nameText then
				esp.nameText.Visible = false
			end
		end
	end)

	local function GetPlayerNames()
		local list = { "None" }
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then table.insert(list, p.Name) end
		end
		return list
	end

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			createESP(p)
			updateCache(p)
			TrackConn(p.CharacterAdded:Connect(function() task.wait(0.1) updateCache(p) end))
		end
	end

	TrackConn(Players.PlayerAdded:Connect(function(p)
		if p ~= LocalPlayer then
			createESP(p)
			TrackConn(p.CharacterAdded:Connect(function() task.wait(0.1) updateCache(p) end))
			if TargetDropdown then TargetDropdown:SetOptions(GetPlayerNames()) end
			if Console then Console:Log(p.Name .. " joined the server.") end
		end
	end))

	TrackConn(Players.PlayerRemoving:Connect(function(p)
		removeESP(p)
		if SpectateTarget == p then
			SpectateTarget = nil
			if TargetDropdown then TargetDropdown:SetValue("None", false) end
		end
		if TargetDropdown then TargetDropdown:SetOptions(GetPlayerNames()) end
		if Console then Console:Warn(p.Name .. " left the server.") end
	end))

	Win = Onyx.Window({
		Title = "7RQXY Universal",
		Subtitle = "ONYX V3",
		Size = UDim2.fromOffset(455, 630),
		ToggleKey = "Disabled"
	})
	Win:SetActiveLED(CONFIG.Enabled)
	InjectTitleLogo(Win)

	local function ToggleMenu()
		if not Win or not Win.Instance or not Win.Instance.Parent then return end
		Win.Instance.Visible = not Win.Instance.Visible
		if Win.Instance.Visible then
			Win:SetActiveLED(CONFIG.Enabled)
		else
			Onyx.CloseAllLayers()
		end
	end

	do
		FloatPill = Instance.new("Frame", RootGui)
		FloatPill.Name = "7rqxyFloatBtn"
		FloatPill.Size = UDim2.fromOffset(122, 48)
		FloatPill.Position = UDim2.new(0, 18, 0.5, -24)
		FloatPill.BackgroundTransparency = 1
		FloatPill.Visible = CONFIG.ShowFloatBtn
		FloatPill.ZIndex = 400

		local halo = Instance.new("Frame", FloatPill)
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.Size = UDim2.new(1, 8, 1, 8)
		halo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		halo.BackgroundTransparency = 0.86
		halo.BorderSizePixel = 0
		halo.ZIndex = 400
		Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)

		local pillBtn = Instance.new("TextButton", FloatPill)
		pillBtn.Size = UDim2.fromScale(1, 1)
		pillBtn.BackgroundColor3 = Color3.new(1, 1, 1)
		pillBtn.BorderSizePixel = 0
		pillBtn.Text = ""
		pillBtn.AutoButtonColor = false
		pillBtn.ZIndex = 401
		Instance.new("UICorner", pillBtn).CornerRadius = UDim.new(1, 0)

		local fGrad = Instance.new("UIGradient", pillBtn)
		fGrad.Rotation = 135
		fGrad.Color = ColorSequence.new(Color3.fromRGB(34, 37, 47), Color3.fromRGB(16, 18, 24))

		local fStroke = Instance.new("UIStroke", pillBtn)
		fStroke.Color = Color3.fromRGB(235, 240, 255)
		fStroke.Thickness = 1.4
		fStroke.Transparency = 0.55

		local alienIcon = CreateAlienLogo(pillBtn, 28, Color3.fromRGB(28, 31, 40), true)
		alienIcon.AnchorPoint = Vector2.new(0, 0.5)
		alienIcon.Position = UDim2.new(0, 12, 0.5, 0)

		local brandLbl = Instance.new("TextLabel", pillBtn)
		brandLbl.Position = UDim2.fromOffset(48, 8)
		brandLbl.Size = UDim2.fromOffset(64, 16)
		brandLbl.BackgroundTransparency = 1
		brandLbl.Text = "7RQXY"
		brandLbl.FontFace = Onyx.Fonts.Bold
		brandLbl.TextSize = 12
		brandLbl.TextColor3 = Onyx.Theme.Text
		brandLbl.TextXAlignment = Enum.TextXAlignment.Left
		brandLbl.ZIndex = 402

		FloatDot = Instance.new("Frame", pillBtn)
		FloatDot.Size = UDim2.fromOffset(7, 7)
		FloatDot.Position = UDim2.fromOffset(48, 29)
		FloatDot.BackgroundColor3 = CONFIG.Enabled and Onyx.Theme.Success or Onyx.Theme.Danger
		FloatDot.BorderSizePixel = 0
		FloatDot.ZIndex = 402
		Instance.new("UICorner", FloatDot).CornerRadius = UDim.new(1, 0)

		FloatSub = Instance.new("TextLabel", pillBtn)
		FloatSub.Position = UDim2.fromOffset(59, 25)
		FloatSub.Size = UDim2.fromOffset(56, 14)
		FloatSub.BackgroundTransparency = 1
		FloatSub.Text = CONFIG.Enabled and "ACTIVE" or "PAUSED"
		FloatSub.FontFace = Onyx.Fonts.Bold
		FloatSub.TextSize = 9
		FloatSub.TextColor3 = CONFIG.Enabled and Onyx.Theme.Success or Onyx.Theme.TextDim
		FloatSub.TextXAlignment = Enum.TextXAlignment.Left
		FloatSub.ZIndex = 402

		task.spawn(function()
			while not Unloaded and FloatPill and FloatPill.Parent do
				TweenService:Create(halo, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					BackgroundTransparency = 0.80,
					Size = UDim2.new(1, 12, 1, 12)
				}):Play()
				task.wait(1.2)
				if Unloaded or not FloatPill.Parent then break end
				TweenService:Create(halo, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					BackgroundTransparency = 0.92,
					Size = UDim2.new(1, 6, 1, 6)
				}):Play()
				task.wait(1.2)
			end
		end)

		pillBtn.MouseEnter:Connect(function()
			TweenService:Create(fStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.2 }):Play()
		end)
		pillBtn.MouseLeave:Connect(function()
			TweenService:Create(fStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(235, 240, 255), Transparency = 0.55 }):Play()
		end)

		local dragging, moved, dStart, sPos = false, false, nil, nil
		TrackConn(pillBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				moved = false
				dStart = Vector2.new(input.Position.X, input.Position.Y)
				sPos = Vector2.new(FloatPill.AbsolutePosition.X, FloatPill.AbsolutePosition.Y)
			end
		end))
		TrackConn(UserInputService.InputChanged:Connect(function(input)
			if not dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - dStart
				if delta.Magnitude > 5 then
					moved = true
					local vs = Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
					FloatPill.Position = UDim2.fromOffset(
						math.clamp(sPos.X + delta.X, 6, math.max(6, vs.X - 128)),
						math.clamp(sPos.Y + delta.Y, 6, math.max(6, vs.Y - 54))
					)
				end
			end
		end))
		TrackConn(UserInputService.InputEnded:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
			end
		end))
		pillBtn.Activated:Connect(function()
			if not moved then ToggleMenu() end
		end)
	end

	local TabVisuals = Win:Tab("Visuals")
	local TabTarget = Win:Tab("Target")
	local TabMove = Win:Tab("Move")
	local TabMisc = Win:Tab("Misc")

	local Telemetry, StatHP, StatDist, StatTool, StatTeam, StatWL

	local function UnloadScript()
		Unloaded = true
		RunService:UnbindFromRenderStep("7rqxyVision_Main")
		for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
		for _, p in ipairs(Players:GetPlayers()) do removeESP(p) end
		restoreLPCollision()
		if CONFIG.FlyEnabled then setFlightState(false) end
		if CONFIG.Freecam then setFreecamState(false) end
		if CONFIG.Fullbright then applyFullbright(false) end
		if Camera then
			Camera.FieldOfView = OriginalFOV
			Camera.CameraType = Enum.CameraType.Custom
			if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
				Camera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			end
		end
		if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
			LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
		end
		if HighlightFolder then HighlightFolder:Destroy() end
		if RootGui then RootGui:Destroy() end
	end

	do
		Telemetry = TabVisuals:Telemetry({ Text = "Initializing telemetry..." })

		local CardMaster = TabVisuals:Card({ Title = "Master Controls" })
		CardMaster:Switch({
			Label = "Enable ESP Master",
			Value = CONFIG.Enabled,
			OnChanged = function(v)
				CONFIG.Enabled = v
				Win:SetActiveLED(v)
				if FloatDot then FloatDot.BackgroundColor3 = v and Onyx.Theme.Success or Onyx.Theme.Danger end
				if FloatSub then
					FloatSub.Text = v and "ACTIVE" or "PAUSED"
					FloatSub.TextColor3 = v and Onyx.Theme.Success or Onyx.Theme.TextDim
				end
				SaveConfig()
			end
		})
		CardMaster:Switch({
			Label = "Team Check (RIVALS + Universal)",
			Value = CONFIG.TeamCheck,
			OnChanged = function(v) CONFIG.TeamCheck = v SaveConfig() end
		})
		CardMaster:Switch({
			Label = "Use Team Colors",
			Value = CONFIG.UseTeamColors,
			OnChanged = function(v) CONFIG.UseTeamColors = v SaveConfig() end
		})
		CardMaster:Switch({
			Label = "Visibility Raycast Check",
			Value = CONFIG.VisCheck,
			OnChanged = function(v) CONFIG.VisCheck = v SaveConfig() end
		})
		CardMaster:Switch({
			Label = "Distance Opacity Fade",
			Value = CONFIG.DistanceFade,
			OnChanged = function(v) CONFIG.DistanceFade = v SaveConfig() end
		})

		local CardElements = TabVisuals:Card({ Title = "ESP Elements" })
		CardElements:Switch({
			Label = "Chams Highlight",
			Value = CONFIG.Chams,
			OnChanged = function(v) CONFIG.Chams = v SaveConfig() end
		})
		CardElements:Switch({
			Label = "Dynamic Bounding Box",
			Value = CONFIG.BoxESP,
			OnChanged = function(v) CONFIG.BoxESP = v SaveConfig() end
		})
		CardElements:ModeSelector({
			Label = "Box Style",
			Options = { "2D Full", "Corner", "3D Box" },
			Value = CONFIG.BoxStyle,
			OnChanged = function(mode) CONFIG.BoxStyle = mode SaveConfig() end
		})
		CardElements:Switch({
			Label = "2D Box Outline",
			Value = CONFIG.BoxOutline,
			OnChanged = function(v) CONFIG.BoxOutline = v SaveConfig() end
		})
		CardElements:Switch({
			Label = "Skeleton Bones",
			Value = CONFIG.Skeleton,
			OnChanged = function(v) CONFIG.Skeleton = v SaveConfig() end
		})
		CardElements:Switch({
			Label = "Head Circle",
			Value = CONFIG.HeadCircle,
			OnChanged = function(v) CONFIG.HeadCircle = v SaveConfig() end
		})
		CardElements:Switch({
			Label = "Smooth Health Bar",
			Value = CONFIG.Health,
			OnChanged = function(v) CONFIG.Health = v SaveConfig() end
		})
		CardElements:MultiSelect({
			Label = "Info Labels",
			Options = { "Names", "Health", "Distance", "Tool" },
			Values = CONFIG.InfoTags,
			OnChanged = function(list)
				CONFIG.InfoTags = list
				rebuildTagMap()
				SaveConfig()
			end
		})

		local CardTracers = TabVisuals:Card({ Title = "Tracers & Alerts" })
		CardTracers:Switch({
			Label = "Snapline Tracers",
			Value = CONFIG.Tracers,
			OnChanged = function(v) CONFIG.Tracers = v SaveConfig() end
		})
		CardTracers:Select({
			Label = "Tracer Origin",
			Options = { "Bottom", "Center", "Mouse" },
			Value = CONFIG.TracerOrigin,
			OnChanged = function(v) CONFIG.TracerOrigin = v SaveConfig() end
		})
		CardTracers:Switch({
			Label = "Look Direction Tracers",
			Value = CONFIG.LookTracers,
			OnChanged = function(v) CONFIG.LookTracers = v SaveConfig() end
		})
		CardTracers:Switch({
			Label = "Proximity Alert Line",
			Value = CONFIG.ProximityLine,
			OnChanged = function(v) CONFIG.ProximityLine = v SaveConfig() end
		})

		local CardStyle = TabVisuals:Card({ Title = "Style & Limits" })
		CardStyle:Slider({
			Label = "Max Distance",
			Min = 100, Max = 3000, Step = 50, Suffix = "m",
			Value = CONFIG.MaxDistance,
			OnChanged = function(v) CONFIG.MaxDistance = v SaveConfig() end
		})
		CardStyle:Slider({
			Label = "Proximity Radius",
			Min = 15, Max = 200, Step = 5, Suffix = "m",
			Value = CONFIG.NearDistance,
			OnChanged = function(v) CONFIG.NearDistance = v SaveConfig() end
		})
		CardStyle:Slider({
			Label = "Line Thickness",
			Min = 1, Max = 4, Step = 0.5, Suffix = "px",
			Value = CONFIG.LineThickness,
			OnChanged = function(v) CONFIG.LineThickness = v SaveConfig() end
		})
		CardStyle:Slider({
			Label = "Label Text Size",
			Min = 10, Max = 22, Step = 1, Suffix = "pt",
			Value = CONFIG.NameSize,
			OnChanged = function(v) CONFIG.NameSize = v SaveConfig() end
		})
		CardStyle:ColorPicker({
			Label = "Primary ESP Color",
			Value = CONFIG.BaseColor,
			OnChanged = function(c) CONFIG.BaseColor = c SaveConfig() end
		})
		CardStyle:ColorPicker({
			Label = "Teammate Color",
			Value = CONFIG.TeamColor,
			OnChanged = function(c) CONFIG.TeamColor = c SaveConfig() end
		})
		CardStyle:ColorPicker({
			Label = "Visible Target Color",
			Value = CONFIG.VisColor,
			OnChanged = function(c) CONFIG.VisColor = c SaveConfig() end
		})
		CardStyle:ColorPicker({
			Label = "Proximity Warning Color",
			Value = CONFIG.NearColor,
			OnChanged = function(c) CONFIG.NearColor = c SaveConfig() end
		})
	end

	do
		local function CycleTarget(dir)
			local list = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then table.insert(list, p) end
			end
			if #list == 0 then
				Onyx.Notify({ Title = "Target", Text = "No other players in server.", Type = "Warning", Duration = 2 })
				return
			end
			local curIdx = table.find(list, SpectateTarget) or 0
			local nextIdx = ((curIdx - 1 + dir) % #list) + 1
			SpectateTarget = list[nextIdx]
			TargetDropdown:SetValue(SpectateTarget.Name, false)
		end

		local CardTarget = TabTarget:Card({ Title = "Target Selection" })
		TargetDropdown = CardTarget:Select({
			Label = "Select Player (Auto-Syncs)",
			Options = GetPlayerNames(),
			Value = "None",
			OnChanged = function(val)
				SpectateTarget = (val ~= "None") and Players:FindFirstChild(val) or nil
			end
		})

		local CycleRow = CardTarget:Row({ Gap = 8 })
		CycleRow:Button({
			Text = "< PREV PLAYER",
			Size = UDim2.new(0.5, -4, 0, 32),
			OnClick = function() CycleTarget(-1) end
		})
		CycleRow:Button({
			Text = "NEXT PLAYER >",
			Size = UDim2.new(0.5, -4, 0, 32),
			OnClick = function() CycleTarget(1) end
		})

		CardTarget:Button({
			Text = "TOGGLE WHITELIST FOR TARGET",
			OnClick = function()
				if not SpectateTarget then
					Onyx.Notify({ Title = "Whitelist", Text = "Select a player first.", Type = "Warning", Duration = 2 })
					return
				end
				local name = SpectateTarget.Name
				CONFIG.Whitelist[name] = not CONFIG.Whitelist[name] and true or nil
				SaveConfig()
				local state = CONFIG.Whitelist[name] and "whitelisted (hidden)" or "removed from whitelist"
				Onyx.Notify({ Title = "Whitelist", Text = name .. " " .. state, Type = "Success", Duration = 2.2 })
				if Console then Console:Log(name .. " " .. state) end
			end
		})

		local CardInspector = TabTarget:Card({ Title = "Live Target Inspector" })
		StatHP = CardInspector:StatRow({ Label = "HEALTH", Value = "N/A" })
		StatDist = CardInspector:StatRow({ Label = "DISTANCE", Value = "N/A" })
		StatTool = CardInspector:StatRow({ Label = "EQUIPPED", Value = "None" })
		StatTeam = CardInspector:StatRow({ Label = "RELATION", Value = "N/A" })
		StatWL = CardInspector:StatRow({ Label = "WHITELISTED", Value = "No" })

		local CardTargetActions = TabTarget:Card({ Title = "Target Actions" })
		CardTargetActions:Switch({
			Label = "Spectate Target",
			Value = false,
			OnChanged = function(v) CONFIG.Spectating = v end
		})
		CardTargetActions:Button({
			Text = "TELEPORT TO TARGET",
			Accent = true,
			OnClick = function()
				local tRoot = SpectateTarget and SpectateTarget.Character and SpectateTarget.Character:FindFirstChild("HumanoidRootPart")
				local lpRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				if tRoot and lpRoot then
					lpRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
					Onyx.Notify({ Title = "Teleport", Text = "Teleported to " .. SpectateTarget.Name, Type = "Success", Duration = 2.5 })
					if Console then Console:Success("Teleported to " .. SpectateTarget.Name) end
				else
					Onyx.Notify({ Title = "Teleport", Text = "Invalid or missing target.", Type = "Warning", Duration = 2.5 })
				end
			end
		})
	end

	do
		local CardMove = TabMove:Card({ Title = "Character Movement" })
		local NoclipSwitch = CardMove:Switch({
			Label = "Enable Noclip",
			Value = CONFIG.Noclip,
			OnChanged = function(v)
				CONFIG.Noclip = v
				if not v then restoreLPCollision() end
				SaveConfig()
			end
		})
		CardMove:Keybind({
			Label = "Noclip Hotkey",
			Value = CONFIG.NoclipKey,
			OnChanged = function(k) CONFIG.NoclipKey = k SaveConfig() end,
			OnPressed = function()
				local nextVal = not CONFIG.Noclip
				NoclipSwitch:SetValue(nextVal, true)
				Onyx.Notify({ Title = "Noclip", Text = nextVal and "Enabled" or "Disabled", Type = "Success", Duration = 1.5 })
			end
		})
		CardMove:Switch({
			Label = "Infinite Jump",
			Value = CONFIG.InfJump,
			OnChanged = function(v) CONFIG.InfJump = v SaveConfig() end
		})

		local CardFly = TabMove:Card({ Title = "Flight & Speed" })
		local FlySwitch = CardFly:Switch({
			Label = "Flight (WASD + Space/Ctrl + Shift)",
			Value = false,
			OnChanged = function(v) setFlightState(v) end
		})
		CardFly:Keybind({
			Label = "Flight Hotkey",
			Value = CONFIG.FlyKey,
			OnChanged = function(k) CONFIG.FlyKey = k SaveConfig() end,
			OnPressed = function()
				local nextVal = not CONFIG.FlyEnabled
				FlySwitch:SetValue(nextVal, true)
				Onyx.Notify({ Title = "Flight", Text = nextVal and "Enabled" or "Disabled", Type = "Success", Duration = 1.5 })
			end
		})
		CardFly:Slider({
			Label = "Fly Speed",
			Min = 20, Max = 200, Step = 5,
			Value = CONFIG.FlySpeed,
			OnChanged = function(v) CONFIG.FlySpeed = v SaveConfig() end
		})
		CardFly:Switch({
			Label = "Override WalkSpeed",
			Value = CONFIG.SpeedEnabled,
			OnChanged = function(v)
				CONFIG.SpeedEnabled = v
				if not v and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
					LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
				end
				SaveConfig()
			end
		})
		CardFly:Slider({
			Label = "WalkSpeed Value",
			Min = 16, Max = 150, Step = 1,
			Value = CONFIG.WalkSpeed,
			OnChanged = function(v) CONFIG.WalkSpeed = v SaveConfig() end
		})

		local CardFreecam = TabMove:Card({ Title = "Freecam (Scout Mode)" })
		local FreecamSwitch = CardFreecam:Switch({
			Label = "Enable Freecam (Hold RMB to Look)",
			Value = false,
			OnChanged = function(v) setFreecamState(v) end
		})
		CardFreecam:Keybind({
			Label = "Freecam Hotkey",
			Value = CONFIG.FreecamKey,
			OnChanged = function(k) CONFIG.FreecamKey = k SaveConfig() end,
			OnPressed = function()
				local nextVal = not CONFIG.Freecam
				FreecamSwitch:SetValue(nextVal, true)
				Onyx.Notify({ Title = "Freecam", Text = nextVal and "Enabled" or "Disabled", Type = "Success", Duration = 1.5 })
			end
		})
		CardFreecam:Slider({
			Label = "Freecam Speed",
			Min = 15, Max = 200, Step = 5,
			Value = CONFIG.FreecamSpeed,
			OnChanged = function(v) CONFIG.FreecamSpeed = v SaveConfig() end
		})
	end

	do
		local function ServerHop()
			if Console then Console:Log("Searching for an open server...") end
			Onyx.Notify({ Title = "Server Hop", Text = "Searching for a new server...", Duration = 2 })
			task.spawn(function()
				local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
				local ok, raw = pcall(HttpGet, url)
				if not ok or type(raw) ~= "string" then
					Onyx.Notify({ Title = "Server Hop", Text = "Failed to fetch server list.", Type = "Danger", Duration = 3 })
					return
				end
				local decOk, data = pcall(HttpService.JSONDecode, HttpService, raw)
				if not decOk or type(data) ~= "table" or type(data.data) ~= "table" then
					Onyx.Notify({ Title = "Server Hop", Text = "Invalid server response.", Type = "Danger", Duration = 3 })
					return
				end
				local candidates = {}
				for _, srv in ipairs(data.data) do
					if type(srv) == "table" and srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 0) and (srv.playing or 0) > 0 then
						table.insert(candidates, srv.id)
					end
				end
				if #candidates == 0 then
					Onyx.Notify({ Title = "Server Hop", Text = "No open servers found.", Type = "Warning", Duration = 3 })
					return
				end
				local chosen = candidates[math.random(1, #candidates)]
				Onyx.Notify({ Title = "Server Hop", Text = "Joining new server...", Type = "Success", Duration = 2.5 })
				local tpOk, tpErr = pcall(function()
					TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen, LocalPlayer)
				end)
				if not tpOk then
					Onyx.Notify({ Title = "Server Hop", Text = "Teleport failed: " .. tostring(tpErr), Type = "Danger", Duration = 3 })
				end
			end)
		end

		local CardInterface = TabMisc:Card({ Title = "Interface & Controls" })
		CardInterface:Keybind({
			Label = "Menu Toggle Hotkey",
			Value = CONFIG.MenuKey,
			OnChanged = function(k) CONFIG.MenuKey = k SaveConfig() end,
			OnPressed = ToggleMenu
		})
		CardInterface:Switch({
			Label = "Floating Alien Toggle",
			Value = CONFIG.ShowFloatBtn,
			OnChanged = function(v)
				CONFIG.ShowFloatBtn = v
				if FloatPill then FloatPill.Visible = v end
				SaveConfig()
			end
		})

		local CardWorld = TabMisc:Card({ Title = "World & Camera" })
		CardWorld:Slider({
			Label = "Camera FOV",
			Min = 70, Max = 120, Step = 1, Suffix = "°",
			Value = CONFIG.CameraFOV,
			OnChanged = function(v)
				CONFIG.CameraFOV = v
				if Camera then Camera.FieldOfView = v end
				SaveConfig()
			end
		})
		CardWorld:Switch({
			Label = "Fullbright / No Fog",
			Value = CONFIG.Fullbright,
			OnChanged = function(v)
				CONFIG.Fullbright = v
				applyFullbright(v)
				SaveConfig()
			end
		})

		local CardLogs = TabMisc:Card({ Title = "Event Console" })
		Console = CardLogs:LogConsole({ Height = 120 })
		Console:Success("7rqxy Universal initialized.")

		local CardUtils = TabMisc:Card({ Title = "Server & Utilities" })
		CardUtils:Button({
			Text = "ENABLE ANTI-AFK",
			OnClick = function()
				Onyx.EnableAntiAFK(false)
				Onyx.Notify({ Title = "Anti-AFK", Text = "Anti-AFK protection active.", Type = "Success", Duration = 2.5 })
				Console:Success("Anti-AFK enabled.")
			end
		})

		local ServerRow = CardUtils:Row({ Gap = 8 })
		ServerRow:Button({
			Text = "REJOIN",
			Size = UDim2.new(0.5, -4, 0, 34),
			OnClick = function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
			end
		})
		ServerRow:Button({
			Text = "SERVER HOP",
			Size = UDim2.new(0.5, -4, 0, 34),
			OnClick = ServerHop
		})

		local CacheRow = CardUtils:Row({ Gap = 8 })
		CacheRow:Button({
			Text = "RESET DEFAULTS",
			Size = UDim2.new(0.5, -4, 0, 34),
			OnClick = function()
				if delfile and isfile and isfile(ConfigFileName) then pcall(delfile, ConfigFileName) end
				Onyx.Notify({ Title = "Config Reset", Text = "Saved config cleared. Re-execute to apply all defaults.", Type = "Warning", Duration = 3.5 })
				Console:Warn("Config file deleted.")
			end
		})
		CacheRow:Button({
			Text = "FORCE UPDATE UI",
			Size = UDim2.new(0.5, -4, 0, 34),
			OnClick = function()
				if delfile and isfile and isfile(ONYX_CACHE) then pcall(delfile, ONYX_CACHE) end
				if getgenv then getgenv().Onyx = nil end
				Onyx.Notify({ Title = "UI Cache", Text = "Cache cleared. Next launch will pull latest from GitHub.", Type = "Success", Duration = 3.5 })
				Console:Success("Cache cleared.")
			end
		})

		CardUtils:Button({
			Text = "CLEAR CONSOLE",
			OnClick = function() Console:Clear() end
		})

		local CardSystem = TabMisc:Card({ Title = "System", DangerAccent = true })
		CardSystem:Button({
			Text = "UNLOAD 7RQXY UNIVERSAL",
			OnClick = UnloadScript
		})
	end

	task.spawn(function()
		local frames, lastFpsT, lastInspT = 0, tick(), tick()
		while not Unloaded and RootGui and RootGui.Parent do
			frames += 1
			local now = tick()

			if now - lastFpsT >= 1 then
				local statusStr = string.format("%s • %d FPS • %d Players", CONFIG.Enabled and "ACTIVE" or "PAUSED", frames, #Players:GetPlayers())
				Telemetry:SetStatus(statusStr, CONFIG.Enabled)
				frames = 0
				lastFpsT = now
			end

			if now - lastInspT >= 0.2 then
				lastInspT = now
				if SpectateTarget and SpectateTarget.Character then
					local hum = SpectateTarget.Character:FindFirstChildOfClass("Humanoid")
					local root = SpectateTarget.Character:FindFirstChild("HumanoidRootPart")
					local tool = SpectateTarget.Character:FindFirstChildOfClass("Tool")
					StatHP:SetValue(hum and string.format("%d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth)) or "Dead")
					StatDist:SetValue((root and Camera) and (math.floor((Camera.CFrame.Position - root.Position).Magnitude) .. "m") or "N/A")
					StatTool:SetValue(tool and tool.Name or "None")
					StatTeam:SetValue(IsTeammate(SpectateTarget, charCache[SpectateTarget]) and "Teammate" or "Enemy")
					StatWL:SetValue(CONFIG.Whitelist[SpectateTarget.Name] and "Yes" or "No")
				else
					StatHP:SetValue("N/A")
					StatDist:SetValue("N/A")
					StatTool:SetValue("None")
					StatTeam:SetValue("N/A")
					StatWL:SetValue("No")
				end
			end

			RunService.RenderStepped:Wait()
		end
	end)

	Onyx.Notify({ Title = "7rqxy Universal", Text = "Suite Loaded.", Type = "Success", Duration = 3 })
end

-- Key System Gate
Loader:Set(0.88, "Verifying session")
local SavedKey = ""
pcall(function()
	if readfile and isfile and isfile(KeyFileName) then
		SavedKey = readfile(KeyFileName)
	end
end)

local keyOk = false
if SavedKey ~= "" then
	keyOk = VerifyKey(SavedKey)
end

if keyOk then
	Loader:Set(1, "Ready")
	task.wait(0.2)
	Loader:Close()
	LoadESP()
else
	Loader:Set(1, "Authentication required")
	task.wait(0.2)
	Loader:Close()

	local AuthWin = Onyx.Window({
		Title = "7RQXY AUTHENTICATION",
		Subtitle = "KEY SYSTEM GATE",
		Size = UDim2.fromOffset(380, 315),
		ToggleKey = "Disabled"
	})
	InjectTitleLogo(AuthWin)

	local AuthCard = AuthWin:Card({ Title = "Verify Access" })
	AuthCard:Banner({
		Text = "Get your key from the link below and paste it to unlock 7rqxy Universal. Key is stored locally after first use.",
		Color = Onyx.Theme.AccentGlow
	})

	local KeyBox = AuthCard:TextInput({
		Placeholder = "Enter access key...",
		Default = ""
	})

	AuthCard:Button({
		Text = "SUBMIT KEY",
		Accent = true,
		OnClick = function()
			local entered = KeyBox:GetValue()
			local ok, msg = VerifyKey(entered)
			if ok then
				pcall(function() if writefile then writefile(KeyFileName, entered) end end)
				Onyx.Notify({ Title = "Authenticated", Text = "Key verified! Loading suite...", Type = "Success", Duration = 2.5 })
				AuthWin:Destroy()
				LoadESP()
			else
				Onyx.Notify({ Title = "Access Denied", Text = msg or "Invalid key entered.", Type = "Danger", Duration = 3 })
			end
		end
	})

	AuthCard:Button({
		Text = "COPY KEY LINK",
		OnClick = function()
			if CopyToClipboard(KeyLink) then
				Onyx.Notify({ Title = "Clipboard", Text = "Key link copied to clipboard!", Type = "Success", Duration = 2.5 })
			else
				Onyx.Notify({ Title = "Clipboard", Text = KeyLink, Type = "Warning", Duration = 5 })
			end
		end
	})
end
