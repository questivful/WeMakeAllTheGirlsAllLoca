Players = game:GetService("Players")
TweenService = game:GetService("TweenService")
UserInputService = game:GetService("UserInputService")
RunService = game:GetService("RunService")
CoreGui = game:GetService("CoreGui")
HttpService = game:GetService("HttpService")

Library = {}
Library.__index = Library
Library.CustomElements = {}

Themes = {
	Dark = {
		Background = Color3.fromRGB(16, 16, 16),
		Secondary = Color3.fromRGB(18, 18, 18),
		Tertiary = Color3.fromRGB(24, 24, 24),
		Stroke = Color3.fromRGB(48, 48, 48),
		Accent = Color3.fromRGB(220, 35, 45),
		Text = Color3.fromRGB(220, 220, 220),
		SubText = Color3.fromRGB(140, 140, 140),
		InactiveText = Color3.fromRGB(180, 180, 180),
	},
	Midnight = {
		Background = Color3.fromRGB(10, 12, 20),
		Secondary = Color3.fromRGB(14, 18, 30),
		Tertiary = Color3.fromRGB(20, 26, 45),
		Stroke = Color3.fromRGB(40, 50, 80),
		Accent = Color3.fromRGB(100, 150, 255),
		Text = Color3.fromRGB(200, 220, 255),
		SubText = Color3.fromRGB(120, 140, 180),
		InactiveText = Color3.fromRGB(140, 160, 200),
	},
	Light = {
		Background = Color3.fromRGB(240, 240, 240),
		Secondary = Color3.fromRGB(250, 250, 250),
		Tertiary = Color3.fromRGB(220, 220, 220),
		Stroke = Color3.fromRGB(180, 180, 180),
		Accent = Color3.fromRGB(50, 50, 50),
		Text = Color3.fromRGB(30, 30, 30),
		SubText = Color3.fromRGB(100, 100, 100),
		InactiveText = Color3.fromRGB(80, 80, 80),
	},
	Ocean = {
		Background = Color3.fromRGB(12, 22, 28),
		Secondary = Color3.fromRGB(16, 30, 38),
		Tertiary = Color3.fromRGB(22, 40, 50),
		Stroke = Color3.fromRGB(35, 60, 75),
		Accent = Color3.fromRGB(0, 200, 255),
		Text = Color3.fromRGB(210, 240, 255),
		SubText = Color3.fromRGB(130, 170, 190),
		InactiveText = Color3.fromRGB(150, 190, 210),
	},
	Rose = {
		Background = Color3.fromRGB(24, 12, 16),
		Secondary = Color3.fromRGB(32, 16, 22),
		Tertiary = Color3.fromRGB(45, 22, 30),
		Stroke = Color3.fromRGB(70, 35, 45),
		Accent = Color3.fromRGB(255, 80, 120),
		Text = Color3.fromRGB(255, 220, 230),
		SubText = Color3.fromRGB(180, 140, 150),
		InactiveText = Color3.fromRGB(200, 160, 170),
	},
}

Library.Themes = Themes

function buildGradientSequence(colors)
	local keypoints = {}
	local count = #colors
	for i, c in ipairs(colors) do
		local t = if count <= 1 then 0 else (i - 1) / (count - 1)
		table.insert(keypoints, ColorSequenceKeypoint.new(t, c))
	end
	return ColorSequence.new(keypoints)
end

function evalColorSequence(seq, t)
	t = math.clamp(t, 0, 1)
	local kps = seq.Keypoints
	if #kps == 0 then
		return Color3.new(1, 1, 1)
	elseif #kps == 1 or t <= kps[1].Time then
		return kps[1].Value
	elseif t >= kps[#kps].Time then
		return kps[#kps].Value
	end
	for i = 1, #kps - 1 do
		local a, b = kps[i], kps[i + 1]
		if t >= a.Time and t <= b.Time then
			local span = math.max(0.0001, b.Time - a.Time)
			return a.Value:Lerp(b.Value, (t - a.Time) / span)
		end
	end
	return kps[1].Value
end

GradientPalettes = {
	["Orange & Black"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(255, 115, 0),
			Color3.fromRGB(20, 14, 12),
			Color3.fromRGB(255, 155, 30),
			Color3.fromRGB(255, 115, 0),
		}),
		Glow = Color3.fromRGB(255, 125, 15),
	},
	["Crimson & Black"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(220, 35, 45),
			Color3.fromRGB(18, 12, 14),
			Color3.fromRGB(255, 65, 80),
			Color3.fromRGB(220, 35, 45),
		}),
		Glow = Color3.fromRGB(235, 45, 60),
	},
	["Purple & Black"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(160, 75, 255),
			Color3.fromRGB(16, 12, 22),
			Color3.fromRGB(205, 120, 255),
			Color3.fromRGB(160, 75, 255),
		}),
		Glow = Color3.fromRGB(175, 90, 255),
	},
	["Cyan & Black"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(0, 210, 255),
			Color3.fromRGB(12, 18, 24),
			Color3.fromRGB(90, 245, 255),
			Color3.fromRGB(0, 210, 255),
		}),
		Glow = Color3.fromRGB(30, 225, 255),
	},
	["Emerald & Black"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(40, 225, 120),
			Color3.fromRGB(12, 20, 16),
			Color3.fromRGB(95, 255, 165),
			Color3.fromRGB(40, 225, 120),
		}),
		Glow = Color3.fromRGB(55, 235, 135),
	},
	["Gold & Obsidian"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(255, 195, 40),
			Color3.fromRGB(22, 18, 12),
			Color3.fromRGB(255, 230, 115),
			Color3.fromRGB(255, 195, 40),
		}),
		Glow = Color3.fromRGB(255, 205, 60),
	},
	["Pink & Violet"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(255, 75, 155),
			Color3.fromRGB(125, 60, 255),
			Color3.fromRGB(255, 75, 155),
		}),
		Glow = Color3.fromRGB(215, 70, 205),
	},
	["Oceanic"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(0, 140, 255),
			Color3.fromRGB(0, 235, 200),
			Color3.fromRGB(0, 140, 255),
		}),
		Glow = Color3.fromRGB(0, 195, 235),
	},
	["Sunset"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(255, 95, 45),
			Color3.fromRGB(255, 45, 125),
			Color3.fromRGB(255, 185, 50),
			Color3.fromRGB(255, 95, 45),
		}),
		Glow = Color3.fromRGB(255, 100, 90),
	},
	["Cyberpunk"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(255, 40, 160),
			Color3.fromRGB(0, 235, 255),
			Color3.fromRGB(255, 40, 160),
		}),
		Glow = Color3.fromRGB(185, 110, 230),
	},
	["Monochrome"] = {
		Sequence = buildGradientSequence({
			Color3.fromRGB(235, 235, 235),
			Color3.fromRGB(28, 28, 28),
			Color3.fromRGB(235, 235, 235),
		}),
		Glow = Color3.fromRGB(200, 200, 200),
	},
}

GradientPaletteOrder = {
	"Orange & Black",
	"Crimson & Black",
	"Purple & Black",
	"Cyan & Black",
	"Emerald & Black",
	"Gold & Obsidian",
	"Pink & Violet",
	"Oceanic",
	"Sunset",
	"Cyberpunk",
	"Monochrome",
}

GradientStyleOptions = {
	"Sweep & Rotate",
	"Rotate",
	"Wave Offset",
	"Diagonal Pulse",
}

Library.GradientPalettes = GradientPalettes

FAST_TWEEN = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
SMOOTH_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
WINDOW_TWEEN = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
NOTIF_TWEEN = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
CONFIG_FOLDER = "nocturne_configs"

function cloneTable(tbl)
	local copy = {}
	for k, v in pairs(tbl) do
		copy[k] = v
	end
	return copy
end

function colorToTable(c)
	return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end

function tableToColor(t)
	if type(t) == "table" and t[1] and t[2] and t[3] then
		return Color3.fromRGB(t[1], t[2], t[3])
	end
	return Color3.fromRGB(220, 35, 45)
end

function ensureConfigFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		local ok, exists = pcall(isfolder, CONFIG_FOLDER)
		if ok and not exists then
			pcall(makefolder, CONFIG_FOLDER)
		end
	end
end

Library.directory = CONFIG_FOLDER

function loadCustomFont()
	local fallback = Font.fromEnum(Enum.Font.Code)
	if
		typeof(isfile) ~= "function"
		or typeof(writefile) ~= "function"
		or typeof(getcustomasset) ~= "function"
	then
		return fallback
	end

	local ok, customFont = pcall(function()
		ensureConfigFolder()
		local fontsDir = Library.directory .. "/fonts"
		if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder(fontsDir) then
			makefolder(fontsDir)
		end

		local ttfPath = fontsDir .. "/main.ttf"
		if not isfile(ttfPath) then
			writefile(
				ttfPath,
				game:HttpGet("https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/fs-tahoma-8px.ttf")
			)
		end

		local jsonPath = fontsDir .. "/main.json"
		if not isfile(jsonPath) then
			local fontData = HttpService:JSONEncode({
				name = "Tahoma8px",
				faces = {
					{
						name = "Regular",
						weight = 400,
						style = "normal",
						assetId = getcustomasset(ttfPath),
					},
				},
			})
			writefile(jsonPath, fontData)
		end

		return Font.new(getcustomasset(jsonPath), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	end)

	if ok and customFont then
		return customFont
	end
	return fallback
end

Library.Font = loadCustomFont()

function writeConfigFile(name, jsonStr)
	ensureConfigFolder()
	if typeof(writefile) == "function" then
		local ok = pcall(writefile, CONFIG_FOLDER .. "/" .. name .. ".json", jsonStr)
		if ok then
			return true
		end
	end
	local env = if typeof(getgenv) == "function" then getgenv() else _G
	env.NocturneSavedConfigs = env.NocturneSavedConfigs or {}
	env.NocturneSavedConfigs[name] = jsonStr
	return true
end

function readConfigFile(name)
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local path = CONFIG_FOLDER .. "/" .. name .. ".json"
		local okExists, exists = pcall(isfile, path)
		if okExists and exists then
			local okRead, data = pcall(readfile, path)
			if okRead and type(data) == "string" then
				return data
			end
		end
	end
	local env = if typeof(getgenv) == "function" then getgenv() else _G
	if env.NocturneSavedConfigs and env.NocturneSavedConfigs[name] then
		return env.NocturneSavedConfigs[name]
	end
	return nil
end

function deleteConfigFile(name)
	if typeof(delfile) == "function" and typeof(isfile) == "function" then
		local path = CONFIG_FOLDER .. "/" .. name .. ".json"
		local okEx, ex = pcall(isfile, path)
		if okEx and ex then
			pcall(delfile, path)
		end
	end
	local env = if typeof(getgenv) == "function" then getgenv() else _G
	if env.NocturneSavedConfigs then
		env.NocturneSavedConfigs[name] = nil
	end
end

function fetchUrlBytes(url)
	local ok, res = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(res) == "string" and #res > 0 then
		return res
	end
	local reqFn = request or http_request or (syn and syn.request)
	if typeof(reqFn) == "function" then
		local okReq, resp = pcall(reqFn, { Url = url, Method = "GET" })
		if okReq and type(resp) == "table" and type(resp.Body) == "string" and #resp.Body > 0 then
			return resp.Body
		end
	end
	return nil
end

function resolveCustomAsset(sourceStr)
	if type(sourceStr) ~= "string" or sourceStr == "" or sourceStr == "none" then
		return ""
	end
	if string.sub(sourceStr, 1, 13) == "rbxassetid://" then
		return sourceStr
	end
	if tonumber(sourceStr) then
		return "rbxassetid://" .. sourceStr
	end
	local customAssetFn = getcustomasset or getsynasset
	if typeof(customAssetFn) ~= "function" then
		return sourceStr
	end
	ensureConfigFolder()
	if string.sub(sourceStr, 1, 7) == "http://" or string.sub(sourceStr, 1, 8) == "https://" then
		local hash = 0
		for i = 1, #sourceStr do
			hash = (hash * 31 + string.byte(sourceStr, i)) % 99999999
		end
		local filePath = CONFIG_FOLDER .. "/bg_" .. tostring(hash) .. ".png"
		local alreadyExists = false
		if typeof(isfile) == "function" then
			local okEx, ex = pcall(isfile, filePath)
			alreadyExists = okEx and ex
		end
		if not alreadyExists then
			local bytes = fetchUrlBytes(sourceStr)
			if bytes and typeof(writefile) == "function" then
				pcall(writefile, filePath, bytes)
			else
				return ""
			end
		end
		local okAsset, assetId = pcall(customAssetFn, filePath)
		if okAsset and assetId then
			return assetId
		end
		return ""
	end
	if typeof(isfile) == "function" then
		local okEx, ex = pcall(isfile, sourceStr)
		if okEx and ex then
			local okAsset, assetId = pcall(customAssetFn, sourceStr)
			if okAsset and assetId then
				return assetId
			end
		end
		local inFolder = CONFIG_FOLDER .. "/" .. sourceStr
		local okIn, exIn = pcall(isfile, inFolder)
		if okIn and exIn then
			local okAsset, assetId = pcall(customAssetFn, inFolder)
			if okAsset and assetId then
				return assetId
			end
		end
	end
	return ""
end

function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local ok, cg = pcall(function()
		return CoreGui
	end)
	if ok and cg then
		return cg
	end
	local localPlayer = Players.LocalPlayer
	return localPlayer:WaitForChild("PlayerGui")
end

function createStroke(parent, thickness, color, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = thickness
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.BorderOffset = UDim.new(0, 0)
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent
	return stroke
end

function createShadow(parent, config)
	local shadow = Instance.new("UIShadow")
	shadow.BlurRadius = UDim.new(0, config.BlurRadius or 10)
	shadow.Color = config.Color or Color3.fromRGB(255, 255, 255)
	shadow.Enabled = if config.Enabled == nil then true else config.Enabled
	shadow.Inset = config.Inset or false
	shadow.Mode = config.Mode or Enum.ApplyShadowMode.Shape
	shadow.Offset = config.Offset or UDim2.fromOffset(0, 0)
	shadow.ShowBehindParent = if config.ShowBehindParent == nil then true else config.ShowBehindParent
	shadow.Spread = config.Spread or UDim2.fromOffset(0, 0)
	shadow.Transparency = config.Transparency or 0.25
	shadow.ZIndex = config.ZIndex or -1
	shadow.Parent = parent
	return shadow
end

function roundify(parent, radius)
	if not radius or radius <= 0 then
		return nil
	end
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

function Library:RegisterTheme(name, themeData)
	Themes[name] = cloneTable(themeData)
end

function Library:ExtendSection(methodName, builderFn)
	Library.CustomElements[methodName] = builderFn
end

function Library:CreateWindow(options)
	options = options or {}
	local guiParent = getGuiParent()

	local existing = guiParent:FindFirstChild("NocturneLibraryGui")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "NocturneLibraryGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 2147483647
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = guiParent

	local initialTheme = options.Theme or "Dark"
	local activeTheme = cloneTable(Themes[initialTheme] or Themes.Dark)
	local configName = options.ConfigName or "default"

	local loadedData = nil
	if options.AutoLoad ~= false then
		local raw = readConfigFile(configName)
		if raw then
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(raw)
			end)
			if ok and type(decoded) == "table" then
				loadedData = decoded
			end
		end
	end

	if loadedData and loadedData.Window and loadedData.Window.ThemeName and Themes[loadedData.Window.ThemeName] then
		initialTheme = loadedData.Window.ThemeName
		activeTheme = cloneTable(Themes[initialTheme])
		if loadedData.Window.Accent then
			activeTheme.Accent = tableToColor(loadedData.Window.Accent)
		end
	end

	local winState = if loadedData and loadedData.Window then loadedData.Window else {}
	local skipIntro = options.SkipIntro == true

	local function getMaxScreenSize()
		local cam = workspace.CurrentCamera
		local vp = if cam then cam.ViewportSize else Vector2.new(1920, 1080)
		if vp.X <= 0 or vp.Y <= 0 then
			vp = Vector2.new(1920, 1080)
		end
		return math.max(380, math.floor(vp.X * 0.9)), math.max(300, math.floor(vp.Y * 0.88))
	end

	local maxScreenW, maxScreenH = getMaxScreenSize()
	local baseW = if type(winState.Size) == "table" and type(winState.Size[1]) == "number" then winState.Size[1] else (options.Width or 625)
	local baseH = if type(winState.Size) == "table" and type(winState.Size[2]) == "number" then winState.Size[2] else (options.Height or 750)
	local width = math.clamp(math.round(baseW), 380, maxScreenW)
	local height = math.clamp(math.round(baseH), 300, maxScreenH)

	local mainFrame = Instance.new("CanvasGroup")
	mainFrame.Name = "MainWindow"
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.Size = if skipIntro then UDim2.fromOffset(width, height) else UDim2.fromOffset(width, 0)
	mainFrame.GroupTransparency = if skipIntro then 0 else 1
	mainFrame.Visible = skipIntro
	if winState.Position then
		local p = winState.Position
		mainFrame.Position = UDim2.new(p[1] or 0.5, p[2] or 0, p[3] or 0.5, p[4] or 0)
	else
		mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	end
	mainFrame.BackgroundColor3 = activeTheme.Background
	mainFrame.BorderSizePixel = 0
	mainFrame.ClipsDescendants = true
	mainFrame.Parent = screenGui
	roundify(mainFrame, 0)

	createShadow(mainFrame, {
		BlurRadius = 24,
		Color = Color3.fromRGB(0, 0, 0),
		Spread = UDim2.fromOffset(3, 3),
		Offset = UDim2.fromOffset(0, 4),
		Transparency = 0.52,
		Inset = false,
		ShowBehindParent = true,
		Mode = Enum.ApplyShadowMode.Shape,
		ZIndex = -2,
	})

	local bgImageLabel = Instance.new("ImageLabel")
	bgImageLabel.Name = "BackgroundImage"
	bgImageLabel.Size = UDim2.fromScale(1, 1)
	bgImageLabel.BackgroundTransparency = 1
	bgImageLabel.BorderSizePixel = 0
	bgImageLabel.ScaleType = Enum.ScaleType.Crop
	bgImageLabel.Image = ""
	bgImageLabel.ImageTransparency = 0.3
	bgImageLabel.Visible = false
	bgImageLabel.ZIndex = 0
	bgImageLabel.Parent = mainFrame

	local bgContrastOverlay = Instance.new("Frame")
	bgContrastOverlay.Name = "BackgroundContrast"
	bgContrastOverlay.Size = UDim2.fromScale(1, 1)
	bgContrastOverlay.BackgroundColor3 = activeTheme.Background
	bgContrastOverlay.BackgroundTransparency = 0.45
	bgContrastOverlay.BorderSizePixel = 0
	bgContrastOverlay.Visible = false
	bgContrastOverlay.ZIndex = 0
	bgContrastOverlay.Parent = bgImageLabel

	local strokeHost1 = Instance.new("Frame")
	strokeHost1.Name = "BorderLayer1"
	local strokeHost0 = Instance.new("Frame")
	strokeHost0.Name = "BorderLayer0"
	strokeHost0.BackgroundTransparency = 1
	strokeHost0.Size = UDim2.new(1, -2, 1, -2)
	strokeHost0.Position = UDim2.fromOffset(1, 1)
	strokeHost0.BorderSizePixel = 0
	strokeHost0.ZIndex = 2
	strokeHost0.Parent = mainFrame
	local strokeLayer0 = createStroke(strokeHost0, 1, activeTheme.Stroke, 0)

	local strokeHost1 = Instance.new("Frame")
	strokeHost1.Name = "BorderLayer1"
	strokeHost1.BackgroundTransparency = 1
	strokeHost1.Size = UDim2.new(1, -4, 1, -4)
	strokeHost1.Position = UDim2.fromOffset(2, 2)
	strokeHost1.BorderSizePixel = 0
	strokeHost1.ZIndex = 2
	strokeHost1.Parent = mainFrame
	local strokeLayer1 = Instance.new("UIStroke")
	strokeLayer1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeLayer1.BorderOffset = UDim.new(0, 0)
	strokeLayer1.Thickness = 1
	strokeLayer1.Color = activeTheme.Accent
	strokeLayer1.Transparency = 0.68
	strokeLayer1.Parent = strokeHost1

	local strokeHost2 = Instance.new("Frame")
	strokeHost2.Name = "BorderLayer2"
	strokeHost2.BackgroundTransparency = 1
	strokeHost2.Size = UDim2.new(1, -6, 1, -6)
	strokeHost2.Position = UDim2.fromOffset(3, 3)
	strokeHost2.BorderSizePixel = 0
	strokeHost2.ZIndex = 3
	strokeHost2.Parent = mainFrame
	local strokeLayer2 = Instance.new("UIStroke")
	strokeLayer2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeLayer2.BorderOffset = UDim.new(0, 0)
	strokeLayer2.Thickness = 1
	strokeLayer2.Color = activeTheme.Accent
	strokeLayer2.Transparency = 0.84
	strokeLayer2.Parent = strokeHost2

	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 28)
	header.BackgroundColor3 = activeTheme.Secondary
	header.BorderSizePixel = 0
	header.ZIndex = 1
	header.Parent = mainFrame
	roundify(header, 0)

	local headerDivider = Instance.new("Frame")
	headerDivider.Name = "HeaderDivider"
	headerDivider.Size = UDim2.new(1, 0, 0, 1)
	headerDivider.Position = UDim2.new(0, 0, 1, -1)
	headerDivider.BackgroundColor3 = activeTheme.Stroke
	headerDivider.BorderSizePixel = 0
	headerDivider.ZIndex = 2
	headerDivider.Parent = header

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -160, 1, 0)
	titleLabel.Position = UDim2.fromOffset(10, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.FontFace = Library.Font
	titleLabel.Text = options.Title or "nocturne | test "
	titleLabel.TextColor3 = activeTheme.Text
	titleLabel.TextSize = 13
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.BorderSizePixel = 0
	titleLabel.Parent = header

	local tabContainer = Instance.new("Frame")
	tabContainer.Name = "TabBar"
	tabContainer.Size = UDim2.new(1, -16, 0, 24)
	tabContainer.Position = UDim2.fromOffset(8, 30)
	tabContainer.BackgroundTransparency = 1
	tabContainer.BorderSizePixel = 0
	tabContainer.ZIndex = 1
	tabContainer.Parent = mainFrame

	local tabBottomLine = Instance.new("Frame")
	tabBottomLine.Size = UDim2.new(1, 0, 0, 1)
	tabBottomLine.Position = UDim2.new(0, 0, 1, -1)
	tabBottomLine.BackgroundColor3 = activeTheme.Stroke
	tabBottomLine.BorderSizePixel = 0
	tabBottomLine.ZIndex = 1
	tabBottomLine.Parent = tabContainer

	local tabButtonsRow = Instance.new("Frame")
	tabButtonsRow.Size = UDim2.new(1, -148, 1, -1)
	tabButtonsRow.BackgroundTransparency = 1
	tabButtonsRow.BorderSizePixel = 0
	tabButtonsRow.ZIndex = 2
	tabButtonsRow.Parent = tabContainer

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	tabLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	tabLayout.Padding = UDim.new(0, 4)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = tabButtonsRow

	local filterBox = Instance.new("TextBox")
	filterBox.Name = "FilterBox"
	filterBox.Size = UDim2.fromOffset(140, 19)
	filterBox.Position = UDim2.new(1, -140, 0, 2)
	filterBox.BackgroundColor3 = activeTheme.Tertiary
	filterBox.BorderSizePixel = 0
	filterBox.FontFace = Library.Font
	filterBox.Text = ""
	filterBox.PlaceholderText = "filter..."
	filterBox.PlaceholderColor3 = activeTheme.SubText
	filterBox.TextColor3 = activeTheme.Text
	filterBox.TextSize = 11
	filterBox.ClearTextOnFocus = false
	filterBox.TextXAlignment = Enum.TextXAlignment.Left
	filterBox.ZIndex = 4
	filterBox.Visible = options.ShowFilter ~= false
	filterBox.Parent = tabContainer
	local filterStroke = createStroke(filterBox, 1, activeTheme.Stroke, 0)
	local filterPad = Instance.new("UIPadding")
	filterPad.PaddingLeft = UDim.new(0, 6)
	filterPad.PaddingRight = UDim.new(0, 6)
	filterPad.Parent = filterBox

	local activeIndicator = Instance.new("Frame")
	activeIndicator.Name = "ActiveTabGlowBar"
	activeIndicator.Size = UDim2.fromOffset(42, 2)
	activeIndicator.Position = UDim2.new(0, 10, 1, -2)
	activeIndicator.BackgroundColor3 = activeTheme.Accent
	activeIndicator.BorderSizePixel = 0
	activeIndicator.ZIndex = 5
	activeIndicator.Parent = tabContainer

	local tabIndicatorShadow = createShadow(activeIndicator, {
		BlurRadius = 10,
		Color = activeTheme.Accent,
		Enabled = true,
		Spread = UDim2.fromOffset(4, 2),
		Offset = UDim2.fromOffset(0, 0),
		Transparency = 0.18,
		Inset = false,
		ShowBehindParent = true,
		Mode = Enum.ApplyShadowMode.Shape,
		ZIndex = -1,
	})

	local bodyFrame = Instance.new("Frame")
	bodyFrame.Name = "BodyContainer"
	bodyFrame.Size = UDim2.new(1, -16, 1, -94)
	bodyFrame.Position = UDim2.fromOffset(8, 56)
	bodyFrame.BackgroundColor3 = activeTheme.Secondary
	bodyFrame.BorderSizePixel = 0
	bodyFrame.ZIndex = 1
	bodyFrame.Parent = mainFrame
	local bodyStroke = createStroke(bodyFrame, 1, activeTheme.Stroke, 0)

	local bodyInnerBorder = Instance.new("Frame")
	bodyInnerBorder.Name = "BodyInnerBorder"
	bodyInnerBorder.Size = UDim2.new(1, -2, 1, -2)
	bodyInnerBorder.Position = UDim2.fromOffset(1, 1)
	bodyInnerBorder.BackgroundTransparency = 1
	bodyInnerBorder.BorderSizePixel = 0
	bodyInnerBorder.ZIndex = 2
	bodyInnerBorder.Parent = bodyFrame
	local bodyInnerStroke = createStroke(bodyInnerBorder, 1, activeTheme.Accent, 0.86)

	local pageHolder = Instance.new("Frame")
	pageHolder.Name = "Pages"
	pageHolder.Size = UDim2.new(1, -12, 1, -12)
	pageHolder.Position = UDim2.fromOffset(6, 6)
	pageHolder.BackgroundTransparency = 1
	pageHolder.BorderSizePixel = 0
	pageHolder.ClipsDescendants = true
	pageHolder.Parent = bodyFrame

	local cmdFrame = Instance.new("Frame")
	cmdFrame.Name = "CommandBar"
	cmdFrame.Size = UDim2.new(1, -28, 0, 22)
	cmdFrame.Position = UDim2.new(0, 8, 1, -30)
	cmdFrame.BackgroundColor3 = activeTheme.Tertiary
	cmdFrame.BorderSizePixel = 0
	cmdFrame.ZIndex = 4
	cmdFrame.Parent = mainFrame
	local cmdStroke = createStroke(cmdFrame, 1, activeTheme.Stroke, 0)

	local cmdInner = Instance.new("Frame")
	cmdInner.Size = UDim2.new(1, -2, 1, -2)
	cmdInner.Position = UDim2.fromOffset(1, 1)
	cmdInner.BackgroundTransparency = 1
	cmdInner.BorderSizePixel = 0
	cmdInner.ZIndex = 4
	cmdInner.Parent = cmdFrame
	local cmdInnerStroke = createStroke(cmdInner, 1, activeTheme.Accent, 0.88)

	local cmdPrefix = Instance.new("TextLabel")
	cmdPrefix.Size = UDim2.fromOffset(16, 22)
	cmdPrefix.Position = UDim2.fromOffset(4, 0)
	cmdPrefix.BackgroundTransparency = 1
	cmdPrefix.FontFace = Library.Font
	cmdPrefix.Text = ">"
	cmdPrefix.TextColor3 = activeTheme.Accent
	cmdPrefix.TextSize = 12
	cmdPrefix.ZIndex = 5
	cmdPrefix.Parent = cmdFrame

	local cmdHint = Instance.new("TextLabel")
	cmdHint.Name = "CommandHint"
	cmdHint.Size = UDim2.new(0.45, -8, 1, 0)
	cmdHint.Position = UDim2.new(0.55, 0, 0, 0)
	cmdHint.BackgroundTransparency = 1
	cmdHint.FontFace = Library.Font
	cmdHint.Text = "ex: whitelist PlayerName"
	cmdHint.TextColor3 = activeTheme.SubText
	cmdHint.TextTransparency = 0.25
	cmdHint.TextSize = 10
	cmdHint.TextXAlignment = Enum.TextXAlignment.Right
	cmdHint.TextTruncate = Enum.TextTruncate.AtEnd
	cmdHint.ZIndex = 5
	cmdHint.Parent = cmdFrame

	local cmdBox = Instance.new("TextBox")
	cmdBox.Name = "CommandInput"
	cmdBox.Size = UDim2.new(0.55, -24, 1, 0)
	cmdBox.Position = UDim2.fromOffset(20, 0)
	cmdBox.BackgroundTransparency = 1
	cmdBox.BorderSizePixel = 0
	cmdBox.FontFace = Library.Font
	cmdBox.Text = ""
	cmdBox.PlaceholderText = "command (whitelist, unwhitelist, help)..."
	cmdBox.PlaceholderColor3 = activeTheme.SubText
	cmdBox.TextColor3 = activeTheme.Text
	cmdBox.TextSize = 11
	cmdBox.ClearTextOnFocus = false
	cmdBox.TextXAlignment = Enum.TextXAlignment.Left
	cmdBox.ZIndex = 5
	cmdBox.Parent = cmdFrame

	local resizeHandle = Instance.new("TextButton")
	resizeHandle.Name = "ResizeHandle"
	resizeHandle.Size = UDim2.fromOffset(14, 14)
	resizeHandle.Position = UDim2.new(1, -14, 1, -14)
	resizeHandle.BackgroundTransparency = 1
	resizeHandle.BorderSizePixel = 0
	resizeHandle.Text = ""
	resizeHandle.AutoButtonColor = false
	resizeHandle.Selectable = false
	resizeHandle.ZIndex = 20
	resizeHandle.Parent = mainFrame

	local gripLines = {}
	for i = 1, 2 do
		local line = Instance.new("Frame")
		line.Size = UDim2.fromOffset(if i == 1 then 10 else 6, 1)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Position = UDim2.fromOffset(if i == 1 then 8 else 10, if i == 1 then 8 else 10)
		line.Rotation = -45
		line.BackgroundColor3 = activeTheme.SubText
		line.BorderSizePixel = 0
		line.ZIndex = 21
		line.Parent = resizeHandle
		table.insert(gripLines, line)
	end

	local windowObj = {
		ScreenGui = screenGui,
		MainFrame = mainFrame,
		Tabs = {},
		ActiveTab = nil,
		TabIndicator = activeIndicator,
		TabIndicatorShadow = tabIndicatorShadow,
		TabIndicatorGlowEnabled = if winState.TabIndicatorGlowEnabled ~= nil then winState.TabIndicatorGlowEnabled else true,
		ToggleGlowEnabled = if winState.ToggleGlowEnabled ~= nil then winState.ToggleGlowEnabled else true,
		GroupAccentGlow = if winState.GroupAccentGlow ~= nil then winState.GroupAccentGlow else true,
		CurrentTheme = activeTheme,
		ThemeName = initialTheme,
		BorderStyle = winState.BorderStyle or "Triple Offset",
		TabPosition = winState.TabPosition or options.TabPosition or "Top",
		AllowDetach = if winState.AllowDetach ~= nil then winState.AllowDetach else (if options.AllowDetach == nil then true else options.AllowDetach),
		SettingsIconColor = if winState.SettingsIconColor then tableToColor(winState.SettingsIconColor) else activeTheme.Text,
		ThemeObjects = {},
		ThemeListeners = {},
		RGBEnabled = winState.RGBEnabled == true,
		RGBHue = 0,
		GradientEnabled = winState.GradientEnabled == true,
		GradientPalette = if winState.GradientPalette and GradientPalettes[winState.GradientPalette] then winState.GradientPalette else "Orange & Black",
		GradientStyle = winState.GradientStyle or "Sweep & Rotate",
		GradientSpeed = if type(winState.GradientSpeed) == "number" then math.clamp(winState.GradientSpeed, 0.2, 3) else 1,
		GradientPhase = 0,
		GradientObjects = {},
		GradientGlowListeners = {},
		IsVisible = true,
		ToggleKey = if winState.ToggleKey and Enum.KeyCode[winState.ToggleKey] then Enum.KeyCode[winState.ToggleKey] else (options.ToggleKey or Enum.KeyCode.RightShift),
		NotificationPosition = winState.NotificationPosition or options.NotificationPosition or "TopRight",
		DragEffect = winState.DragEffect or options.DragEffect or "Normal",
		SectionIcon = winState.SectionIcon or options.SectionIcon or "rbxassetid://134271374549103",
		ShowTargetAvatars = if options.ShowTargetAvatars == nil then true else options.ShowTargetAvatars,
		BackgroundImage = winState.BackgroundImage or options.BackgroundImage or "",
		BackgroundOpacity = winState.BackgroundOpacity or options.BackgroundOpacity or 70,
		BackgroundContrast = winState.BackgroundContrast or options.BackgroundContrast or 45,
		GlassEnabled = winState.GlassEnabled == true,
		GlassTransparency = if type(winState.GlassTransparency) == "number" then math.clamp(winState.GlassTransparency, 10, 85) else 42,
		GlassElements = {},
		SpinningCursors = {},
		SectionShadows = {},
		ToggleShadows = {},
		SectionIcons = {},
		SectionRegistry = {},
		ConfigRegistry = {},
		DetachedWindows = {},
		ConfigName = configName,
		AutoSave = if options.AutoSave == nil then true else options.AutoSave,
		LoadedConfigData = loadedData,
		IsLoadingConfig = false,
		SaveScheduled = false,
		FilterQuery = "",
		SettingsTabIcon = nil,
	}

	local function applyGlassEntry(entry, hasBg)
		if not entry.obj or not entry.obj.Parent then
			return false
		end
		if windowObj.GlassEnabled then
			local baseT = math.clamp(windowObj.GlassTransparency / 100, 0.1, 0.85)
			entry.obj.BackgroundTransparency = math.clamp(baseT + entry.offsetDelta, 0.08, 0.92)
			if entry.stroke and entry.stroke.Parent then
				entry.stroke.Transparency = 0.35
			end
			if entry.sheen and entry.sheen.Parent then
				entry.sheen.Enabled = true
			end
		else
			if entry.isBgOverlayTarget then
				entry.obj.BackgroundTransparency = if hasBg then 0.25 else 0
			else
				entry.obj.BackgroundTransparency = 0
			end
			if entry.stroke and entry.stroke.Parent then
				entry.stroke.Transparency = 0
			end
			if entry.sheen and entry.sheen.Parent then
				entry.sheen.Enabled = false
			end
		end
		return true
	end

	function windowObj:BindGlass(obj, offsetDelta, strokeObj, withSheen, isBgOverlayTarget)
		local sheenGrad = nil
		if withSheen then
			sheenGrad = Instance.new("UIGradient")
			sheenGrad.Rotation = 135
			sheenGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 205, 225))
			sheenGrad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.55, 0.08),
				NumberSequenceKeypoint.new(1, 0.18),
			})
			sheenGrad.Enabled = false
			sheenGrad.Parent = obj
		end
		local entry = {
			obj = obj,
			offsetDelta = offsetDelta or 0,
			stroke = strokeObj,
			sheen = sheenGrad,
			isBgOverlayTarget = isBgOverlayTarget == true,
		}
		table.insert(self.GlassElements, entry)
		applyGlassEntry(entry, self.BackgroundImage ~= "")
		return entry
	end

	function windowObj:ApplyBackgroundVisuals()
		local hasBg = self.BackgroundImage ~= ""
		bgImageLabel.Visible = hasBg
		bgContrastOverlay.Visible = hasBg
		if hasBg then
			bgImageLabel.ImageTransparency = math.clamp(1 - (self.BackgroundOpacity / 100), 0, 1)
			bgContrastOverlay.BackgroundTransparency = math.clamp(1 - (self.BackgroundContrast / 100), 0, 1)
			bgContrastOverlay.BackgroundColor3 = self.CurrentTheme.Background
		end
		for i = #self.GlassElements, 1, -1 do
			if not applyGlassEntry(self.GlassElements[i], hasBg) then
				table.remove(self.GlassElements, i)
			end
		end
	end

	function windowObj:SetGlassEnabled(enabled)
		self.GlassEnabled = enabled == true
		self:ApplyBackgroundVisuals()
		if not self.IsLoadingConfig then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetGlassTransparency(pct)
		self.GlassTransparency = math.clamp(tonumber(pct) or 42, 10, 85)
		self:ApplyBackgroundVisuals()
		if not self.IsLoadingConfig then
			self:ScheduleAutoSave()
		end
	end

	windowObj:BindGlass(mainFrame, -0.08, strokeLayer0, true, false)
	windowObj:BindGlass(header, 0.06, nil, false, true)
	windowObj:BindGlass(bodyFrame, 0.10, bodyStroke, false, true)

	function windowObj:SetBackgroundImage(sourceStr)
		self.BackgroundImage = sourceStr or ""
		if self.BackgroundImage == "" or self.BackgroundImage == "none" then
			self.BackgroundImage = ""
			bgImageLabel.Image = ""
			self:ApplyBackgroundVisuals()
			self:ScheduleAutoSave()
			return true
		end
		task.spawn(function()
			local resolved = resolveCustomAsset(self.BackgroundImage)
			if resolved ~= "" then
				bgImageLabel.Image = resolved
				self:ApplyBackgroundVisuals()
			else
				self.BackgroundImage = ""
				bgImageLabel.Image = ""
				self:ApplyBackgroundVisuals()
			end
			self:ScheduleAutoSave()
		end)
		return true
	end

	function windowObj:SetBackgroundOpacity(pct)
		self.BackgroundOpacity = math.clamp(pct, 0, 100)
		self:ApplyBackgroundVisuals()
	end

	function windowObj:SetBackgroundContrast(pct)
		self.BackgroundContrast = math.clamp(pct, 0, 100)
		self:ApplyBackgroundVisuals()
	end

	if windowObj.BackgroundImage ~= "" then
		windowObj:SetBackgroundImage(windowObj.BackgroundImage)
	end

	function windowObj:ApplyTabPosition(posName)
		self.TabPosition = posName
		if posName == "Top" then
			tabContainer.Position = UDim2.fromOffset(8, 30)
			tabContainer.Size = UDim2.new(1, -16, 0, 24)
			tabBottomLine.Size = UDim2.new(1, 0, 0, 1)
			tabBottomLine.Position = UDim2.new(0, 0, 1, -1)
			tabButtonsRow.Size = UDim2.new(1, -148, 1, -1)
			tabButtonsRow.Position = UDim2.fromOffset(0, 0)
			tabLayout.FillDirection = Enum.FillDirection.Horizontal
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
			filterBox.Parent = tabContainer
			filterBox.Size = UDim2.fromOffset(140, 19)
			filterBox.Position = UDim2.new(1, -140, 0, 2)
			bodyFrame.Position = UDim2.fromOffset(8, 56)
			bodyFrame.Size = UDim2.new(1, -16, 1, -94)
			for _, item in ipairs(self.Tabs) do
				item.Button.Size = UDim2.fromOffset(88, 22)
				item.Label.Rotation = 0
				item.Label.AnchorPoint = Vector2.new(0, 0)
				item.Label.Size = UDim2.new(1, item.HasIcon and -20 or 0, 1, 0)
				item.Label.Position = UDim2.fromOffset(item.HasIcon and 16 or 0, 0)
				if item.Icon then
					item.Icon.Position = UDim2.new(0, 6, 0.5, -6)
					item.Icon.Rotation = 0
				end
			end
		elseif posName == "Left" then
			tabContainer.Position = UDim2.fromOffset(8, 34)
			tabContainer.Size = UDim2.new(0, 96, 1, -70)
			tabBottomLine.Size = UDim2.new(0, 1, 1, 0)
			tabBottomLine.Position = UDim2.new(1, -1, 0, 0)
			tabButtonsRow.Size = UDim2.new(1, -1, 1, 0)
			tabButtonsRow.Position = UDim2.fromOffset(0, 0)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			filterBox.Parent = header
			filterBox.Size = UDim2.fromOffset(140, 18)
			filterBox.Position = UDim2.new(1, -148, 0.5, -9)
			bodyFrame.Position = UDim2.fromOffset(108, 34)
			bodyFrame.Size = UDim2.new(1, -116, 1, -70)
			for _, item in ipairs(self.Tabs) do
				item.Button.Size = UDim2.new(1, -4, 0, 26)
				item.Label.Rotation = 0
				item.Label.AnchorPoint = Vector2.new(0, 0)
				item.Label.Size = UDim2.new(1, item.HasIcon and -22 or -8, 1, 0)
				item.Label.Position = UDim2.fromOffset(item.HasIcon and 20 or 6, 0)
				if item.Icon then
					item.Icon.Position = UDim2.new(0, 5, 0.5, -6)
					item.Icon.Rotation = 0
				end
			end
		elseif posName == "Left Rotated" then
			tabContainer.Position = UDim2.fromOffset(8, 34)
			tabContainer.Size = UDim2.new(0, 28, 1, -70)
			tabBottomLine.Size = UDim2.new(0, 1, 1, 0)
			tabBottomLine.Position = UDim2.new(1, -1, 0, 0)
			tabButtonsRow.Size = UDim2.new(1, -1, 1, 0)
			tabButtonsRow.Position = UDim2.fromOffset(0, 0)
			tabLayout.FillDirection = Enum.FillDirection.Vertical
			tabLayout.VerticalAlignment = Enum.VerticalAlignment.Top
			filterBox.Parent = header
			filterBox.Size = UDim2.fromOffset(140, 18)
			filterBox.Position = UDim2.new(1, -148, 0.5, -9)
			bodyFrame.Position = UDim2.fromOffset(40, 34)
			bodyFrame.Size = UDim2.new(1, -48, 1, -70)
			for _, item in ipairs(self.Tabs) do
				item.Button.Size = UDim2.new(1, -2, 0, 80)
				item.Label.Rotation = -90
				item.Label.Size = UDim2.fromOffset(64, 20)
				item.Label.AnchorPoint = Vector2.new(0.5, 0.5)
				item.Label.Position = UDim2.new(0.5, 0, 0.5, item.HasIcon and 6 or 0)
				if item.Icon then
					item.Icon.Position = UDim2.new(0.5, -6, 0, 6)
					item.Icon.Rotation = -90
				end
			end
		end
		if self.ActiveTab then
			task.defer(function()
				if self.ActiveTab then
					self:SelectTab(self.ActiveTab)
				end
			end)
		end
	end

	function windowObj:SetTabPosition(posName)
		self:ApplyTabPosition(posName)
		self:ScheduleAutoSave()
	end

	function windowObj:ScheduleAutoSave()
		if not self.AutoSave or self.IsLoadingConfig then
			return
		end
		if self.SaveScheduled then
			return
		end
		self.SaveScheduled = true
		task.delay(0.45, function()
			self.SaveScheduled = false
			if self.ScreenGui and self.ScreenGui.Parent then
				self:SaveConfig(self.ConfigName)
			end
		end)
	end

	function windowObj:SaveConfig(name)
		name = name or self.ConfigName or "default"
		local payload = {
			Window = {
				ThemeName = self.ThemeName,
				Accent = colorToTable(self.CurrentTheme.Accent),
				RGBEnabled = self.RGBEnabled,
				GradientEnabled = self.GradientEnabled,
				GradientPalette = self.GradientPalette,
				GradientStyle = self.GradientStyle,
				GradientSpeed = self.GradientSpeed,
				DragEffect = self.DragEffect,
				NotificationPosition = self.NotificationPosition,
				BorderStyle = self.BorderStyle,
				TabPosition = self.TabPosition,
				AllowDetach = self.AllowDetach,
				SettingsIconColor = colorToTable(self.SettingsIconColor),
				TabIndicatorGlowEnabled = self.TabIndicatorGlowEnabled,
				ToggleGlowEnabled = self.ToggleGlowEnabled,
				GroupAccentGlow = self.GroupAccentGlow,
				ToggleKey = self.ToggleKey.Name,
				ToggleButton = self.ToggleButtonVisible == true,
				SectionIcon = self.SectionIcon,
				BackgroundImage = self.BackgroundImage,
				BackgroundOpacity = self.BackgroundOpacity,
				BackgroundContrast = self.BackgroundContrast,
				GlassEnabled = self.GlassEnabled,
				GlassTransparency = self.GlassTransparency,
				Size = { width, height },
				Position = {
					mainFrame.Position.X.Scale,
					mainFrame.Position.X.Offset,
					mainFrame.Position.Y.Scale,
					mainFrame.Position.Y.Offset,
				},
			},
			Controls = {},
			Sections = {},
		}
		for flag, entry in pairs(self.ConfigRegistry) do
			local ok, val = pcall(entry.get)
			if ok then
				if typeof(val) == "Color3" then
					payload.Controls[flag] = { __type = "Color3", value = colorToTable(val) }
				elseif typeof(val) == "EnumItem" then
					payload.Controls[flag] = { __type = "KeyCode", value = val.Name }
				else
					payload.Controls[flag] = val
				end
			end
		end
		for secKey, secEntry in pairs(self.SectionRegistry) do
			payload.Sections[secKey] = secEntry.getState()
		end
		local ok, encoded = pcall(function()
			return HttpService:JSONEncode(payload)
		end)
		if ok and encoded then
			writeConfigFile(name, encoded)
		end
	end

	function windowObj:LoadConfig(name)
		name = name or self.ConfigName or "default"
		local raw = readConfigFile(name)
		if not raw then
			return false
		end
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not ok or type(decoded) ~= "table" then
			return false
		end
		self.IsLoadingConfig = true
		self.LoadedConfigData = decoded
		if decoded.Window then
			local w = decoded.Window
			if w.ThemeName and Themes[w.ThemeName] then
				self:SetTheme(w.ThemeName)
			end
			if w.Accent then
				self:SetAccent(tableToColor(w.Accent))
			end
			if w.RGBEnabled ~= nil then
				self.RGBEnabled = w.RGBEnabled
			end
			if w.GradientPalette and GradientPalettes[w.GradientPalette] then
				self.GradientPalette = w.GradientPalette
			end
			if w.GradientStyle then
				self.GradientStyle = w.GradientStyle
			end
			if type(w.GradientSpeed) == "number" then
				self.GradientSpeed = math.clamp(w.GradientSpeed, 0.2, 3)
			end
			if w.GradientEnabled ~= nil then
				self:SetGradientEnabled(w.GradientEnabled)
			end
			if w.DragEffect then
				self:SetDragEffect(w.DragEffect)
			end
			if w.NotificationPosition then
				self:SetNotificationPosition(w.NotificationPosition)
			end
			if w.BorderStyle then
				self:SetBorderStyle(w.BorderStyle)
			end
			if w.TabPosition then
				self:ApplyTabPosition(w.TabPosition)
			end
			if w.AllowDetach ~= nil then
				self.AllowDetach = w.AllowDetach
			end
			if w.SettingsIconColor and self.SettingsTabIcon then
				self.SettingsIconColor = tableToColor(w.SettingsIconColor)
				self.SettingsTabIcon.ImageColor3 = self.SettingsIconColor
			end
			if w.SectionIcon then
				self:SetSectionIcon(w.SectionIcon)
			end
			if w.BackgroundOpacity then
				self.BackgroundOpacity = w.BackgroundOpacity
			end
			if w.BackgroundContrast then
				self.BackgroundContrast = w.BackgroundContrast
			end
			if w.BackgroundImage ~= nil then
				self:SetBackgroundImage(w.BackgroundImage)
			end
			if type(w.GlassTransparency) == "number" then
				self.GlassTransparency = math.clamp(w.GlassTransparency, 10, 85)
			end
			if w.GlassEnabled ~= nil then
				self:SetGlassEnabled(w.GlassEnabled)
			end
			if w.ToggleKey and Enum.KeyCode[w.ToggleKey] then
				self.ToggleKey = Enum.KeyCode[w.ToggleKey]
			end
			if w.ToggleButton ~= nil then
				self:SetToggleButtonVisible(w.ToggleButton)
			end
			if type(w.Size) == "table" and type(w.Size[1]) == "number" and type(w.Size[2]) == "number" then
				self:SetSize(w.Size[1], w.Size[2])
			end
			if w.Position then
				mainFrame.Position = UDim2.new(w.Position[1] or 0.5, w.Position[2] or 0, w.Position[3] or 0.5, w.Position[4] or 0)
			end
		end
		if decoded.Sections then
			for secKey, secData in pairs(decoded.Sections) do
				if self.SectionRegistry[secKey] then
					pcall(self.SectionRegistry[secKey].applyState, secData)
				end
			end
		end
		if decoded.Controls then
			for flag, val in pairs(decoded.Controls) do
				if self.ConfigRegistry[flag] then
					if type(val) == "table" and val.__type == "Color3" then
						pcall(self.ConfigRegistry[flag].set, tableToColor(val.value))
					elseif type(val) == "table" and val.__type == "KeyCode" then
						if Enum.KeyCode[val.value] then
							pcall(self.ConfigRegistry[flag].set, Enum.KeyCode[val.value])
						end
					else
						pcall(self.ConfigRegistry[flag].set, val)
					end
				end
			end
		end
		self.IsLoadingConfig = false
		return true
	end

	function windowObj:ResetConfig()
		self.IsLoadingConfig = true
		self.LoadedConfigData = nil
		deleteConfigFile(self.ConfigName)
		self.RGBEnabled = false
		self.GradientEnabled = false
		self.GradientPalette = "Orange & Black"
		self.GradientStyle = "Sweep & Rotate"
		self.GradientSpeed = 1
		self.GlassEnabled = false
		self.GlassTransparency = 42
		self:SetTheme("Dark")
		self:SetAccent(Themes.Dark.Accent)
		self:SetDragEffect("Normal")
		self:SetNotificationPosition("TopRight")
		self:SetBorderStyle("Triple Offset")
		self:ApplyTabPosition("Top")
		self.AllowDetach = true
		self.SettingsIconColor = Themes.Dark.Text
		if self.SettingsTabIcon then
			self.SettingsTabIcon.ImageColor3 = self.SettingsIconColor
		end
		self:SetBackgroundImage("")
		self.BackgroundOpacity = 70
		self.BackgroundContrast = 45
		self:ApplyBackgroundVisuals()
		mainFrame.Position = UDim2.fromScale(0.5, 0.5)
		for _, secEntry in pairs(self.SectionRegistry) do
			pcall(secEntry.reset)
		end
		for _, entry in pairs(self.ConfigRegistry) do
			if entry.reset then
				pcall(entry.reset)
			end
		end
		self.IsLoadingConfig = false
		self:SaveConfig(self.ConfigName)
		self:Notify({
			Title = "config",
			Description = "reset all settings to default",
			Duration = 2.5,
		})
	end

	local dragging = false
	local dragStartMouse = Vector2.zero
	local dragStartPos = UDim2.new()

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and mainFrame.Visible then
			dragging = true
			dragStartMouse = Vector2.new(input.Position.X, input.Position.Y)
			dragStartPos = mainFrame.Position

			if windowObj.DragEffect == "Collapse" then
				TweenService:Create(mainFrame, WINDOW_TWEEN, {
					Size = UDim2.fromOffset(width, 0),
					GroupTransparency = 1,
				}):Play()
			elseif windowObj.DragEffect == "Fade" then
				TweenService:Create(mainFrame, FAST_TWEEN, {
					GroupTransparency = 0.55,
				}):Play()
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStartMouse
			mainFrame.Position = UDim2.new(
				dragStartPos.X.Scale,
				dragStartPos.X.Offset + delta.X,
				dragStartPos.Y.Scale,
				dragStartPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
			dragging = false
			if windowObj.DragEffect == "Collapse" then
				TweenService:Create(mainFrame, WINDOW_TWEEN, {
					Size = UDim2.fromOffset(width, height),
					GroupTransparency = 0,
				}):Play()
			elseif windowObj.DragEffect == "Fade" then
				TweenService:Create(mainFrame, FAST_TWEEN, {
					GroupTransparency = 0,
				}):Play()
			end
			windowObj:ScheduleAutoSave()
		end
	end)

	local notifHolder = Instance.new("Frame")
	notifHolder.Name = "NotificationHolder"
	notifHolder.BackgroundTransparency = 1
	notifHolder.BorderSizePixel = 0
	notifHolder.ZIndex = 50
	notifHolder.Parent = screenGui

	local notifLayout = Instance.new("UIListLayout")
	notifLayout.Padding = UDim.new(0, 8)
	notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifLayout.Parent = notifHolder

	local function applyNotifPosition(posName)
		windowObj.NotificationPosition = posName
		if posName == "TopRight" then
			notifHolder.AnchorPoint = Vector2.new(1, 0)
			notifHolder.Position = UDim2.new(1, -18, 0, 18)
			notifHolder.Size = UDim2.new(0, 270, 1, -36)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
		elseif posName == "TopLeft" then
			notifHolder.AnchorPoint = Vector2.new(0, 0)
			notifHolder.Position = UDim2.new(0, 18, 0, 18)
			notifHolder.Size = UDim2.new(0, 270, 1, -36)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Top
		elseif posName == "BottomRight" then
			notifHolder.AnchorPoint = Vector2.new(1, 1)
			notifHolder.Position = UDim2.new(1, -18, 1, -24)
			notifHolder.Size = UDim2.new(0, 270, 1, -48)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		elseif posName == "BottomLeft" then
			notifHolder.AnchorPoint = Vector2.new(0, 1)
			notifHolder.Position = UDim2.new(0, 18, 1, -24)
			notifHolder.Size = UDim2.new(0, 270, 1, -48)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		elseif posName == "BottomCenter" then
			notifHolder.AnchorPoint = Vector2.new(0.5, 1)
			notifHolder.Position = UDim2.new(0.5, 0, 1, -28)
			notifHolder.Size = UDim2.new(0, 290, 1, -56)
			notifLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		end
	end

	applyNotifPosition(windowObj.NotificationPosition)

	local initialToggleBtn = if winState.ToggleButton ~= nil then winState.ToggleButton else (options.ToggleButton == true)
	windowObj.ToggleButtonVisible = initialToggleBtn

	local togglePill = Instance.new("TextButton")
	togglePill.Name = "UIToggleButton"
	togglePill.Size = UDim2.fromOffset(92, 24)
	togglePill.Position = UDim2.fromOffset(14, 14)
	togglePill.BackgroundColor3 = activeTheme.Secondary
	togglePill.BorderSizePixel = 0
	togglePill.Selectable = false
	togglePill.FontFace = Library.Font
	togglePill.Text = "nocturne [ui]"
	togglePill.TextColor3 = activeTheme.Text
	togglePill.TextSize = 11
	togglePill.AutoButtonColor = false
	togglePill.Visible = initialToggleBtn
	togglePill.ZIndex = 60
	togglePill.Parent = screenGui
	local pillStroke = createStroke(togglePill, 1, activeTheme.Stroke, 0)
	local pillAccent = Instance.new("Frame")
	pillAccent.Size = UDim2.new(1, 0, 0, 1)
	pillAccent.BackgroundColor3 = activeTheme.Accent
	pillAccent.BorderSizePixel = 0
	pillAccent.Parent = togglePill

	local pillDragging = false
	local pillMoved = false
	local pillDragStart = Vector2.zero
	local pillStartPos = UDim2.new()

	togglePill.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			pillDragging = true
			pillMoved = false
			pillDragStart = Vector2.new(input.Position.X, input.Position.Y)
			pillStartPos = togglePill.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if pillDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - pillDragStart
			if delta.Magnitude > 4 then
				pillMoved = true
			end
			togglePill.Position = UDim2.new(pillStartPos.X.Scale, pillStartPos.X.Offset + delta.X, pillStartPos.Y.Scale, pillStartPos.Y.Offset + delta.Y)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and pillDragging then
			pillDragging = false
			if not pillMoved then
				windowObj:Toggle()
			end
		end
	end)

	function windowObj:GetGradientPaletteData()
		return GradientPalettes[self.GradientPalette] or GradientPalettes["Orange & Black"]
	end

	function windowObj:GetGradientAccentColor()
		local palette = self:GetGradientPaletteData()
		local t = math.sin(self.GradientPhase * 1.6) * 0.5 + 0.5
		return evalColorSequence(palette.Sequence, t)
	end

	function windowObj:BindGradient(obj, prop, isActiveFn)
		local grad = Instance.new("UIGradient")
		grad.Color = self:GetGradientPaletteData().Sequence
		grad.Enabled = false
		grad.Parent = obj
		local entry = {
			grad = grad,
			obj = obj,
			prop = prop,
			isActive = isActiveFn,
		}
		table.insert(self.GradientObjects, entry)
		return entry
	end

	local function applyThemeItem(item, theme)
		if windowObj.GradientEnabled and item.key == "Accent" then
			if item.gradEntry then
				item.gradEntry.grad.Color = windowObj:GetGradientPaletteData().Sequence
				item.gradEntry.grad.Enabled = true
				item.obj[item.prop] = Color3.new(1, 1, 1)
			else
				item.obj[item.prop] = windowObj:GetGradientAccentColor()
			end
		else
			if item.gradEntry then
				item.gradEntry.grad.Enabled = false
			end
			item.obj[item.prop] = theme[item.key]
		end
	end

	function windowObj:BindTheme(obj, prop, key)
		local gradEntry = nil
		if key == "Accent" and (obj:IsA("GuiObject") or obj:IsA("UIStroke")) and prop ~= "ScrollBarImageColor3" then
			gradEntry = self:BindGradient(obj, prop)
		end
		local item = { obj = obj, prop = prop, key = key, gradEntry = gradEntry }
		table.insert(self.ThemeObjects, item)
		applyThemeItem(item, self.CurrentTheme)
	end

	function windowObj:OnThemeChanged(fn)
		table.insert(self.ThemeListeners, fn)
		fn(self.CurrentTheme)
	end

	local function refreshAllTheme()
		for _, item in ipairs(windowObj.ThemeObjects) do
			if item.obj and item.obj.Parent then
				pcall(applyThemeItem, item, windowObj.CurrentTheme)
			end
		end
		for _, fn in ipairs(windowObj.ThemeListeners) do
			pcall(fn, windowObj.CurrentTheme)
		end
		windowObj:ApplyBackgroundVisuals()
	end

	function windowObj:SetTheme(themeName)
		if not Themes[themeName] then
			return
		end
		self.CurrentTheme = cloneTable(Themes[themeName])
		self.ThemeName = themeName
		refreshAllTheme()
		self:ScheduleAutoSave()
	end

	function windowObj:SetAccent(color)
		self.CurrentTheme.Accent = color
		for _, item in ipairs(self.ThemeObjects) do
			if item.key == "Accent" and item.obj and item.obj.Parent then
				pcall(applyThemeItem, item, self.CurrentTheme)
			end
		end
		for _, fn in ipairs(self.ThemeListeners) do
			pcall(fn, self.CurrentTheme)
		end
		if not self.RGBEnabled then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetGradientEnabled(enabled)
		self.GradientEnabled = enabled == true
		if not self.GradientEnabled then
			for _, entry in ipairs(self.GradientObjects) do
				if entry.grad and entry.grad.Parent then
					entry.grad.Enabled = false
				end
			end
		end
		refreshAllTheme()
		if not self.IsLoadingConfig then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetGradientPalette(paletteName)
		if not GradientPalettes[paletteName] then
			return
		end
		self.GradientPalette = paletteName
		local seq = self:GetGradientPaletteData().Sequence
		for _, entry in ipairs(self.GradientObjects) do
			if entry.grad and entry.grad.Parent then
				entry.grad.Color = seq
			end
		end
		refreshAllTheme()
		if not self.IsLoadingConfig then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetGradientStyle(styleName)
		self.GradientStyle = styleName
		if not self.IsLoadingConfig then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetGradientSpeed(speed)
		self.GradientSpeed = math.clamp(tonumber(speed) or 1, 0.2, 3)
		if not self.IsLoadingConfig then
			self:ScheduleAutoSave()
		end
	end

	function windowObj:SetBorderStyle(style)
		self.BorderStyle = style
		if style == "Triple Offset" then
			strokeLayer0.Transparency = 0
			strokeLayer1.Transparency = 0.68
			strokeLayer2.Transparency = 0.84
			bodyStroke.Transparency = 0
			bodyInnerStroke.Transparency = 0.86
		elseif style == "Double Crisp" then
			strokeLayer0.Transparency = 0
			strokeLayer1.Transparency = 0.58
			strokeLayer2.Transparency = 1
			bodyStroke.Transparency = 0
			bodyInnerStroke.Transparency = 0.9
		elseif style == "Minimal Hairline" then
			strokeLayer0.Transparency = 0.4
			strokeLayer1.Transparency = 0.88
			strokeLayer2.Transparency = 1
			bodyStroke.Transparency = 0.4
			bodyInnerStroke.Transparency = 1
		end
		self:ScheduleAutoSave()
	end

	windowObj:SetBorderStyle(windowObj.BorderStyle)

	function windowObj:SetDragEffect(effect)
		self.DragEffect = effect
		self:ScheduleAutoSave()
	end

	function windowObj:SetSectionIcon(assetId)
		self.SectionIcon = assetId
		for _, iconImg in ipairs(self.SectionIcons) do
			if iconImg and iconImg.Parent then
				iconImg.Image = assetId
			end
		end
		self:ScheduleAutoSave()
	end

	function windowObj:SetVisible(state)
		self.IsVisible = state
		if state then
			mainFrame.Visible = true
			TweenService:Create(mainFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(width, height),
				GroupTransparency = 0,
			}):Play()
			for _, dw in ipairs(self.DetachedWindows) do
				if dw.frame and dw.frame.Parent then
					dw.frame.Visible = true
					TweenService:Create(dw.frame, WINDOW_TWEEN, {
						Size = UDim2.fromOffset(dw.w, dw.h),
						GroupTransparency = 0,
					}):Play()
				end
			end
		else
			local tw = TweenService:Create(mainFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(width, 0),
				GroupTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				if not self.IsVisible then
					mainFrame.Visible = false
				end
			end)
			for _, dw in ipairs(self.DetachedWindows) do
				if dw.frame and dw.frame.Parent then
					local dtw = TweenService:Create(dw.frame, WINDOW_TWEEN, {
						Size = UDim2.fromOffset(dw.w, 0),
						GroupTransparency = 1,
					})
					dtw:Play()
					dtw.Completed:Connect(function()
						if not self.IsVisible and dw.frame and dw.frame.Parent then
							dw.frame.Visible = false
						end
					end)
				end
			end
		end
	end

	function windowObj:Toggle()
		self:SetVisible(not self.IsVisible)
	end

	function windowObj:SetTitle(text)
		titleLabel.Text = text
	end

	function windowObj:SetSize(newW, newH)
		local maxW, maxH = getMaxScreenSize()
		width = math.clamp(math.round(newW), 380, maxW)
		height = math.clamp(math.round(newH), 300, maxH)
		if self.IsVisible then
			mainFrame.Size = UDim2.fromOffset(width, height)
		end
		if self.ActiveTab then
			task.defer(function()
				if self.ActiveTab then
					self:SelectTab(self.ActiveTab)
				end
			end)
		end
	end

	do
		local resizing = false
		local resizeStartMouse = nil
		local resizeStartW = width
		local resizeStartH = height
		local resizeStartPos = nil

		local function setGripColor(c)
			for _, line in ipairs(gripLines) do
				line.BackgroundColor3 = c
			end
		end

		resizeHandle.MouseEnter:Connect(function()
			setGripColor(windowObj.CurrentTheme.Accent)
		end)

		resizeHandle.MouseLeave:Connect(function()
			if not resizing then
				setGripColor(windowObj.CurrentTheme.SubText)
			end
		end)

		resizeHandle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				resizeStartMouse = input.Position
				resizeStartW = width
				resizeStartH = height
				resizeStartPos = mainFrame.Position
				setGripColor(windowObj.CurrentTheme.Accent)
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if not resizing then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local maxW, maxH = getMaxScreenSize()
				local dx = input.Position.X - resizeStartMouse.X
				local dy = input.Position.Y - resizeStartMouse.Y
				local newW = math.clamp(math.round(resizeStartW + dx), 380, maxW)
				local newH = math.clamp(math.round(resizeStartH + dy), 300, maxH)
				width = newW
				height = newH
				mainFrame.Size = UDim2.fromOffset(newW, newH)
				mainFrame.Position = UDim2.new(
					resizeStartPos.X.Scale,
					resizeStartPos.X.Offset + (newW - resizeStartW) / 2,
					resizeStartPos.Y.Scale,
					resizeStartPos.Y.Offset + (newH - resizeStartH) / 2
				)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				resizing = false
				setGripColor(windowObj.CurrentTheme.SubText)
				if windowObj.ActiveTab then
					windowObj:SelectTab(windowObj.ActiveTab)
				end
				windowObj:ScheduleAutoSave()
			end
		end)
	end

	function windowObj:SetToggleButtonVisible(state)
		self.ToggleButtonVisible = state
		togglePill.Visible = state
		self:ScheduleAutoSave()
	end

	function windowObj:SetNotificationPosition(posName)
		applyNotifPosition(posName)
		self:ScheduleAutoSave()
	end

	function windowObj:Filter(query)
		self.FilterQuery = string.lower(query or "")
		local activeMatched = false
		local firstMatchTab = nil
		for _, tab in ipairs(self.Tabs) do
			if tab.FilterSections then
				local hasMatch = tab:FilterSections(self.FilterQuery)
				if hasMatch then
					if not firstMatchTab then
						firstMatchTab = tab
					end
					if tab == self.ActiveTab then
						activeMatched = true
					end
				end
			end
		end
		if self.FilterQuery ~= "" and not activeMatched and firstMatchTab then
			self:SelectTab(firstMatchTab)
		end
	end

	filterBox:GetPropertyChangedSignal("Text"):Connect(function()
		windowObj:Filter(filterBox.Text)
	end)

	filterBox.Focused:Connect(function()
		TweenService:Create(filterStroke, FAST_TWEEN, { Color = windowObj.CurrentTheme.Accent }):Play()
	end)

	filterBox.FocusLost:Connect(function()
		TweenService:Create(filterStroke, FAST_TWEEN, { Color = windowObj.CurrentTheme.Stroke }):Play()
	end)

	function windowObj:Notify(cfg)
		cfg = cfg or {}
		local title = cfg.Title or "nocturne"
		local text = cfg.Description or cfg.Text or cfg.Content or ""
		local duration = cfg.Duration or 3.5
		local accentColor = cfg.Color or self.CurrentTheme.Accent

		local card = Instance.new("CanvasGroup")
		card.Size = UDim2.new(1, 0, 0, 0)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = self.CurrentTheme.Secondary
		card.BorderSizePixel = 0
		card.GroupTransparency = 1
		card.ClipsDescendants = true
		card.Parent = notifHolder
		local cardStroke = createStroke(card, 1, self.CurrentTheme.Stroke, 0)
		self:BindTheme(card, "BackgroundColor3", "Secondary")
		self:BindTheme(cardStroke, "Color", "Stroke")

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 7)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = card

		local innerLayout = Instance.new("UIListLayout")
		innerLayout.Padding = UDim.new(0, 4)
		innerLayout.SortOrder = Enum.SortOrder.LayoutOrder
		innerLayout.Parent = card

		local nTitle = Instance.new("TextLabel")
		nTitle.Size = UDim2.new(1, 0, 0, 14)
		nTitle.BackgroundTransparency = 1
		nTitle.FontFace = Library.Font
		nTitle.Text = title
		nTitle.TextColor3 = self.CurrentTheme.Text
		nTitle.TextSize = 12
		nTitle.TextXAlignment = Enum.TextXAlignment.Left
		nTitle.LayoutOrder = 1
		nTitle.Parent = card
		self:BindTheme(nTitle, "TextColor3", "Text")

		if text ~= "" then
			local nBody = Instance.new("TextLabel")
			nBody.Size = UDim2.new(1, 0, 0, 0)
			nBody.AutomaticSize = Enum.AutomaticSize.Y
			nBody.BackgroundTransparency = 1
			nBody.FontFace = Library.Font
			nBody.Text = text
			nBody.TextColor3 = self.CurrentTheme.SubText
			nBody.TextSize = 11
			nBody.TextWrapped = true
			nBody.TextXAlignment = Enum.TextXAlignment.Left
			nBody.LayoutOrder = 2
			nBody.Parent = card
			self:BindTheme(nBody, "TextColor3", "SubText")
		end

		local progressBg = Instance.new("Frame")
		progressBg.Size = UDim2.new(1, 0, 0, 2)
		progressBg.BackgroundColor3 = self.CurrentTheme.Tertiary
		progressBg.BorderSizePixel = 0
		progressBg.LayoutOrder = 3
		progressBg.Parent = card
		self:BindTheme(progressBg, "BackgroundColor3", "Tertiary")

		local progressFill = Instance.new("Frame")
		progressFill.Size = UDim2.fromScale(1, 1)
		progressFill.BackgroundColor3 = accentColor
		progressFill.BorderSizePixel = 0
		progressFill.Parent = progressBg

		TweenService:Create(card, NOTIF_TWEEN, { GroupTransparency = 0 }):Play()
		TweenService:Create(progressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()

		task.delay(duration, function()
			if card and card.Parent then
				local outTween = TweenService:Create(card, NOTIF_TWEEN, { GroupTransparency = 1 })
				outTween:Play()
				outTween.Completed:Connect(function()
					if card and card.Parent then
						card:Destroy()
					end
				end)
			end
		end)
	end

	function windowObj:Destroy()
		screenGui:Destroy()
	end

	windowObj:BindTheme(mainFrame, "BackgroundColor3", "Background")
	windowObj:BindTheme(strokeLayer0, "Color", "Stroke")
	windowObj:BindTheme(strokeLayer1, "Color", "Accent")
	windowObj:BindTheme(strokeLayer2, "Color", "Accent")
	windowObj:BindTheme(headerDivider, "BackgroundColor3", "Stroke")
	windowObj:BindTheme(bodyInnerStroke, "Color", "Accent")
	windowObj:BindTheme(cmdFrame, "BackgroundColor3", "Tertiary")
	windowObj:BindTheme(cmdStroke, "Color", "Stroke")
	windowObj:BindTheme(cmdInnerStroke, "Color", "Accent")
	windowObj:BindTheme(cmdPrefix, "TextColor3", "Accent")
	windowObj:BindTheme(cmdHint, "TextColor3", "SubText")
	windowObj:BindTheme(cmdBox, "TextColor3", "Text")
	windowObj:BindTheme(cmdBox, "PlaceholderColor3", "SubText")

	windowObj.Commands = {}

	function windowObj:RegisterCommand(name, description, usage, callback)
		local key = string.lower(tostring(name))
		self.Commands[key] = {
			Name = key,
			Description = description or "",
			Usage = usage or key,
			Callback = callback,
		}
	end

	local function updateCmdHint()
		local raw = string.gsub(cmdBox.Text, "^%s+", "")
		if raw == "" then
			cmdHint.Text = "ex: whitelist PlayerName"
			return
		end
		local typed = string.lower(string.match(raw, "^(%S+)") or "")
		local exact = windowObj.Commands[typed]
		if exact then
			cmdHint.Text = "ex: " .. exact.Usage
			return
		end
		for k, cmd in pairs(windowObj.Commands) do
			if string.sub(k, 1, #typed) == typed then
				cmdHint.Text = "ex: " .. cmd.Usage
				return
			end
		end
		cmdHint.Text = "unknown (try: help)"
	end

	cmdBox:GetPropertyChangedSignal("Text"):Connect(updateCmdHint)

	local suggestFrame = Instance.new("Frame")
	suggestFrame.Name = "CommandSuggestions"
	suggestFrame.AnchorPoint = Vector2.new(0, 1)
	suggestFrame.Size = UDim2.new(1, 0, 0, 0)
	suggestFrame.Position = UDim2.new(0, 0, 0, -4)
	suggestFrame.BackgroundColor3 = activeTheme.Secondary
	suggestFrame.BorderSizePixel = 0
	suggestFrame.ClipsDescendants = true
	suggestFrame.Visible = false
	suggestFrame.ZIndex = 40
	suggestFrame.Parent = cmdFrame
	local suggestStroke = createStroke(suggestFrame, 1, activeTheme.Stroke, 0)
	windowObj:BindTheme(suggestFrame, "BackgroundColor3", "Secondary")
	windowObj:BindTheme(suggestStroke, "Color", "Stroke")

	local suggestPad = Instance.new("UIPadding")
	suggestPad.PaddingTop = UDim.new(0, 4)
	suggestPad.PaddingBottom = UDim.new(0, 4)
	suggestPad.PaddingLeft = UDim.new(0, 4)
	suggestPad.PaddingRight = UDim.new(0, 4)
	suggestPad.Parent = suggestFrame

	local suggestLayout = Instance.new("UIListLayout")
	suggestLayout.Padding = UDim.new(0, 2)
	suggestLayout.SortOrder = Enum.SortOrder.LayoutOrder
	suggestLayout.Parent = suggestFrame

	local playerArgCmds = {
		whitelist = true,
		unwhitelist = true,
		target = true,
		untarget = true,
		goto = true,
		kill = true,
		loopkill = true,
		unloopkill = true,
		view = true,
		spectate = true,
	}

	local function hideSuggestions()
		local tw = TweenService:Create(suggestFrame, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, 0) })
		tw:Play()
		tw.Completed:Connect(function()
			if suggestFrame.Size.Y.Offset <= 1 then
				suggestFrame.Visible = false
			end
		end)
	end

	local suggestThumbCache = {}

	local function rebuildSuggestions()
		for _, ch in ipairs(suggestFrame:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end
		if not cmdBox:IsFocused() then
			hideSuggestions()
			return
		end

		local raw = string.gsub(cmdBox.Text, "^%s+", "")
		local cmdPart, argPart = string.match(raw, "^(%S+)%s+(.*)$")
		local items = {}

		if cmdPart and playerArgCmds[string.lower(cmdPart)] then
			local aq = string.lower(argPart or "")
			local lpLocal = Players.LocalPlayer
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= lpLocal then
					local nl = string.lower(p.Name)
					local dl = string.lower(p.DisplayName)
					if aq == "" or string.find(nl, aq, 1, true) or string.find(dl, aq, 1, true) then
						table.insert(items, {
							title = p.Name,
							desc = if p.DisplayName ~= p.Name then ("@" .. p.DisplayName) else "player",
							fill = string.lower(cmdPart) .. " " .. p.Name,
							userId = p.UserId,
						})
					end
				end
			end
			table.sort(items, function(a, b) return a.title < b.title end)
		else
			local q = string.lower(raw)
			local list = {}
			for _, cmd in pairs(windowObj.Commands) do
				if q == "" or string.find(cmd.Name, q, 1, true) then
					table.insert(list, cmd)
				end
			end
			table.sort(list, function(a, b) return a.Name < b.Name end)
			for _, cmd in ipairs(list) do
				local hasArg = string.find(cmd.Usage, " ", 1, true) ~= nil
				table.insert(items, {
					title = cmd.Usage,
					desc = cmd.Description,
					fill = if hasArg then (cmd.Name .. " ") else cmd.Name,
				})
			end
		end

		local maxShow = math.min(#items, 6)
		if maxShow == 0 then
			hideSuggestions()
			return
		end

		for i = 1, maxShow do
			local it = items[i]
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, 20)
			row.BackgroundColor3 = activeTheme.Tertiary
			row.BorderSizePixel = 0
			row.Text = ""
			row.AutoButtonColor = false
			row.LayoutOrder = i
			row.ZIndex = 41
			row.Parent = suggestFrame
			windowObj:BindTheme(row, "BackgroundColor3", "Tertiary")

			local textOffset = 6
			if it.userId then
				textOffset = 26
				local icon = Instance.new("ImageLabel")
				icon.Size = UDim2.fromOffset(16, 16)
				icon.Position = UDim2.new(0, 5, 0.5, -8)
				icon.BackgroundColor3 = activeTheme.Secondary
				icon.BorderSizePixel = 0
				icon.Image = suggestThumbCache[it.userId] or ""
				icon.ZIndex = 42
				icon.Parent = row
				createStroke(icon, 1, activeTheme.Stroke, 0)
				if not suggestThumbCache[it.userId] then
					local uid = it.userId
					task.spawn(function()
						local ok, url = pcall(function()
							return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
						end)
						if ok and type(url) == "string" and url ~= "" then
							suggestThumbCache[uid] = url
							if icon.Parent then
								icon.Image = url
							end
						end
					end)
				end
			end

			local leftLbl = Instance.new("TextLabel")
			leftLbl.Size = UDim2.new(0.48, -textOffset, 1, 0)
			leftLbl.Position = UDim2.fromOffset(textOffset, 0)
			leftLbl.BackgroundTransparency = 1
			leftLbl.FontFace = Library.Font
			leftLbl.Text = it.title
			leftLbl.TextColor3 = activeTheme.Text
			leftLbl.TextSize = 11
			leftLbl.TextXAlignment = Enum.TextXAlignment.Left
			leftLbl.TextTruncate = Enum.TextTruncate.AtEnd
			leftLbl.ZIndex = 42
			leftLbl.Parent = row
			windowObj:BindTheme(leftLbl, "TextColor3", "Text")

			local rightLbl = Instance.new("TextLabel")
			rightLbl.Size = UDim2.new(0.52, -8, 1, 0)
			rightLbl.Position = UDim2.new(0.48, 2, 0, 0)
			rightLbl.BackgroundTransparency = 1
			rightLbl.FontFace = Library.Font
			rightLbl.Text = it.desc
			rightLbl.TextColor3 = activeTheme.SubText
			rightLbl.TextSize = 10
			rightLbl.TextXAlignment = Enum.TextXAlignment.Right
			rightLbl.TextTruncate = Enum.TextTruncate.AtEnd
			rightLbl.ZIndex = 42
			rightLbl.Parent = row
			windowObj:BindTheme(rightLbl, "TextColor3", "SubText")

			row.MouseEnter:Connect(function()
				row.BackgroundColor3 = activeTheme.Hover
			end)
			row.MouseLeave:Connect(function()
				row.BackgroundColor3 = activeTheme.Tertiary
			end)
			row.MouseButton1Click:Connect(function()
				cmdBox.Text = it.fill
				cmdBox:CaptureFocus()
				cmdBox.CursorPosition = #cmdBox.Text + 1
			end)
		end

		local targetH = maxShow * 20 + (maxShow - 1) * 2 + 8
		suggestFrame.Visible = true
		TweenService:Create(suggestFrame, FAST_TWEEN, { Size = UDim2.new(1, 0, 0, targetH) }):Play()
	end

	cmdBox.Focused:Connect(rebuildSuggestions)
	cmdBox:GetPropertyChangedSignal("Text"):Connect(function()
		if cmdBox:IsFocused() then
			rebuildSuggestions()
		end
	end)
	cmdBox.FocusLost:Connect(function()
		task.delay(0.12, function()
			if not cmdBox:IsFocused() then
				hideSuggestions()
			end
		end)
	end)

	windowObj.LastCommand = nil

	function windowObj:RunCommand(raw)
		raw = string.match(tostring(raw or ""), "^%s*(.-)%s*$") or ""
		if raw == "" then
			return
		end
		local parts = {}
		for word in string.gmatch(raw, "%S+") do
			table.insert(parts, word)
		end
		local cmdName = string.lower(parts[1] or "")
		table.remove(parts, 1)
		local cmd = windowObj.Commands[cmdName]
		if cmd and cmd.Callback then
			windowObj.LastCommand = raw
			local ok, err = pcall(cmd.Callback, parts, raw)
			if not ok then
				Library:Notify({ Title = "command error", Content = tostring(err), Duration = 3 })
			end
		else
			Library:Notify({ Title = "command", Content = "unknown command: " .. cmdName .. " (type help)", Duration = 3 })
		end
	end

	function windowObj:RepeatLastCommand()
		if windowObj.LastCommand and windowObj.LastCommand ~= "" then
			windowObj:RunCommand(windowObj.LastCommand)
		else
			Library:Notify({ Title = "command", Content = "no previous command to repeat", Duration = 2 })
		end
	end

	cmdBox.FocusLost:Connect(function(enterPressed)
		if not enterPressed then
			return
		end
		local raw = cmdBox.Text
		cmdBox.Text = ""
		windowObj:RunCommand(raw)
	end)

	local suppressSemicolonUntil = 0
	cmdBox:GetPropertyChangedSignal("Text"):Connect(function()
		if os.clock() <= suppressSemicolonUntil then
			local cleaned = string.gsub(cmdBox.Text, "^[;%s]+", "")
			if cleaned ~= cmdBox.Text then
				cmdBox.Text = cleaned
				cmdBox.CursorPosition = #cleaned + 1
			end
		end
	end)

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp or UserInputService:GetFocusedTextBox() then
			return
		end
		if input.KeyCode == Enum.KeyCode.Semicolon then
			if not mainFrame.Visible then
				mainFrame.Visible = true
				windowObj.IsVisible = true
			end
			suppressSemicolonUntil = os.clock() + 0.08
			task.spawn(function()
				RunService.RenderStepped:Wait()
				if cmdBox and cmdBox.Parent then
					cmdBox:CaptureFocus()
					local cleaned = string.gsub(cmdBox.Text, "^[;%s]+", "")
					if cleaned ~= cmdBox.Text then
						cmdBox.Text = cleaned
					end
					cmdBox.CursorPosition = #cmdBox.Text + 1
				end
			end)
		end
	end)
	windowObj:BindTheme(header, "BackgroundColor3", "Secondary")
	windowObj:BindTheme(titleLabel, "TextColor3", "Text")
	windowObj:BindTheme(tabBottomLine, "BackgroundColor3", "Stroke")
	windowObj:BindTheme(filterBox, "BackgroundColor3", "Tertiary")
	windowObj:BindTheme(filterBox, "TextColor3", "Text")
	windowObj:BindTheme(filterBox, "PlaceholderColor3", "SubText")
	windowObj:BindTheme(filterStroke, "Color", "Stroke")
	windowObj:BindTheme(activeIndicator, "BackgroundColor3", "Accent")
	windowObj:BindTheme(tabIndicatorShadow, "Color", "Accent")
	windowObj:BindTheme(bodyFrame, "BackgroundColor3", "Secondary")
	windowObj:BindTheme(bodyStroke, "Color", "Stroke")
	windowObj:BindTheme(togglePill, "BackgroundColor3", "Secondary")
	windowObj:BindTheme(togglePill, "TextColor3", "Text")
	windowObj:BindTheme(pillStroke, "Color", "Stroke")
	windowObj:BindTheme(pillAccent, "BackgroundColor3", "Accent")

	UserInputService.InputBegan:Connect(function(input, gp)
		if gp then
			return
		end
		if input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode == windowObj.ToggleKey then
			windowObj:Toggle()
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		if windowObj.GradientEnabled then
			windowObj.GradientPhase = windowObj.GradientPhase + dt * windowObj.GradientSpeed
			local phase = windowObj.GradientPhase
			local style = windowObj.GradientStyle
			local rotation = 0
			local offset = Vector2.zero

			if style == "Sweep & Rotate" then
				rotation = (phase * 45) % 360
				offset = Vector2.new(math.sin(phase * 1.6) * 0.45, math.cos(phase * 1.1) * 0.15)
			elseif style == "Rotate" then
				rotation = (phase * 90) % 360
			elseif style == "Wave Offset" then
				offset = Vector2.new(math.sin(phase * 2.0) * 0.6, 0)
			elseif style == "Diagonal Pulse" then
				rotation = 45 + math.sin(phase * 1.2) * 25
				offset = Vector2.new(math.sin(phase * 1.8) * 0.5, math.sin(phase * 1.8) * 0.25)
			end

			local palette = windowObj:GetGradientPaletteData()
			local glowColor = evalColorSequence(palette.Sequence, math.sin(phase * 1.6) * 0.5 + 0.5)

			for i = #windowObj.GradientObjects, 1, -1 do
				local entry = windowObj.GradientObjects[i]
				if entry.grad and entry.grad.Parent and entry.obj and entry.obj.Parent then
					local active = (entry.isActive == nil) or entry.isActive()
					entry.grad.Enabled = active
					if active then
						entry.grad.Color = palette.Sequence
						entry.grad.Rotation = rotation
						entry.grad.Offset = offset
						entry.obj[entry.prop] = Color3.new(1, 1, 1)
					end
				else
					table.remove(windowObj.GradientObjects, i)
				end
			end

			for _, item in ipairs(windowObj.ThemeObjects) do
				if item.key == "Accent" and not item.gradEntry and item.obj and item.obj.Parent then
					pcall(function()
						item.obj[item.prop] = glowColor
					end)
				end
			end
			for _, fn in ipairs(windowObj.GradientGlowListeners or {}) do
				pcall(fn, glowColor)
			end
		elseif windowObj.RGBEnabled then
			windowObj.RGBHue = (windowObj.RGBHue + dt * 0.2) % 1
			windowObj:SetAccent(Color3.fromHSV(windowObj.RGBHue, 1, 1))
		end
		for i = #windowObj.SpinningCursors, 1, -1 do
			local cursor = windowObj.SpinningCursors[i]
			if cursor and cursor.Parent then
				cursor.Rotation = (cursor.Rotation + dt * 180) % 360
			else
				table.remove(windowObj.SpinningCursors, i)
			end
		end
	end)

	function windowObj:SelectTab(tabRef)
		for _, item in ipairs(self.Tabs) do
			local isTarget = (item == tabRef)
			item.Page.Visible = isTarget
			item.Stroke.Color = if isTarget then self.CurrentTheme.Stroke else self.CurrentTheme.Background
			TweenService:Create(item.Button, FAST_TWEEN, {
				BackgroundColor3 = if isTarget then self.CurrentTheme.Tertiary else self.CurrentTheme.Background,
			}):Play()
			TweenService:Create(item.Label, FAST_TWEEN, {
				TextColor3 = if isTarget then self.CurrentTheme.Text else self.CurrentTheme.SubText,
			}):Play()
		end
		self.ActiveTab = tabRef
		if self.TabPosition == "Top" then
			local btnAbsPos = tabRef.Button.AbsolutePosition.X - tabContainer.AbsolutePosition.X
			local barWidth = math.max(32, tabRef.Button.AbsoluteSize.X * 0.55)
			local targetX = btnAbsPos + (tabRef.Button.AbsoluteSize.X - barWidth) / 2
			TweenService:Create(activeIndicator, FAST_TWEEN, {
				Position = UDim2.new(0, targetX, 1, -2),
				Size = UDim2.fromOffset(barWidth, 2),
			}):Play()
		else
			local btnAbsY = tabRef.Button.AbsolutePosition.Y - tabContainer.AbsolutePosition.Y
			local barHeight = math.max(14, tabRef.Button.AbsoluteSize.Y * 0.55)
			local targetY = btnAbsY + (tabRef.Button.AbsoluteSize.Y - barHeight) / 2
			TweenService:Create(activeIndicator, FAST_TWEEN, {
				Position = UDim2.new(1, -2, 0, targetY),
				Size = UDim2.fromOffset(2, barHeight),
			}):Play()
		end
	end

	windowObj:OnThemeChanged(function(theme)
		for _, item in ipairs(windowObj.Tabs) do
			local isTarget = (item == windowObj.ActiveTab)
			item.Stroke.Color = if isTarget then theme.Stroke else theme.Background
			item.Label.TextColor3 = if isTarget then theme.Text else theme.SubText
			item.Button.BackgroundColor3 = if isTarget then theme.Tertiary else theme.Background
		end
	end)

	function windowObj:AddTab(name, iconAssetId)
		local tabCount = #self.Tabs + 1
		local hasIcon = iconAssetId ~= nil and iconAssetId ~= ""

		local tabButton = Instance.new("TextButton")
		tabButton.Name = name .. "Tab"
		tabButton.LayoutOrder = tabCount
		tabButton.Size = UDim2.fromOffset(88, 22)
		tabButton.BackgroundColor3 = self.CurrentTheme.Background
		tabButton.BorderSizePixel = 0
		tabButton.Selectable = false
		tabButton.Text = ""
		tabButton.AutoButtonColor = false
		tabButton.Parent = tabButtonsRow
		local tabStroke = createStroke(tabButton, 1, self.CurrentTheme.Background, 0)

		local tabIcon = nil
		if hasIcon then
			tabIcon = Instance.new("ImageLabel")
			tabIcon.Size = UDim2.fromOffset(12, 12)
			tabIcon.Position = UDim2.new(0, 6, 0.5, -6)
			tabIcon.BackgroundTransparency = 1
			tabIcon.BorderSizePixel = 0
			tabIcon.Image = iconAssetId
			tabIcon.ImageColor3 = self.CurrentTheme.Text
			tabIcon.Parent = tabButton
		end

		local tabLabel = Instance.new("TextLabel")
		tabLabel.Size = UDim2.new(1, hasIcon and -20 or 0, 1, 0)
		tabLabel.Position = UDim2.fromOffset(hasIcon and 16 or 0, 0)
		tabLabel.BackgroundTransparency = 1
		tabLabel.BorderSizePixel = 0
		tabLabel.FontFace = Library.Font
		tabLabel.Text = name
		tabLabel.TextColor3 = self.CurrentTheme.SubText
		tabLabel.TextSize = 12
		tabLabel.Parent = tabButton

		local scrollPage = Instance.new("ScrollingFrame")
		scrollPage.Name = name .. "Page"
		scrollPage.Size = UDim2.fromScale(1, 1)
		scrollPage.BackgroundTransparency = 1
		scrollPage.BorderSizePixel = 0
		scrollPage.ScrollBarThickness = 2
		scrollPage.ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90)
		scrollPage.CanvasSize = UDim2.fromOffset(0, 0)
		scrollPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scrollPage.Visible = false
		scrollPage.Parent = pageHolder

		local columnsHolder = Instance.new("Frame")
		columnsHolder.Size = UDim2.new(1, -8, 0, 0)
		columnsHolder.Position = UDim2.fromOffset(3, 3)
		columnsHolder.AutomaticSize = Enum.AutomaticSize.Y
		columnsHolder.BackgroundTransparency = 1
		columnsHolder.BorderSizePixel = 0
		columnsHolder.Parent = scrollPage

		local leftCol = Instance.new("Frame")
		leftCol.Name = "LeftColumn"
		leftCol.Size = UDim2.new(0.5, -4, 0, 0)
		leftCol.AutomaticSize = Enum.AutomaticSize.Y
		leftCol.Position = UDim2.fromOffset(0, 0)
		leftCol.BackgroundTransparency = 1
		leftCol.BorderSizePixel = 0
		leftCol.Parent = columnsHolder

		local leftLayout = Instance.new("UIListLayout")
		leftLayout.Padding = UDim.new(0, 8)
		leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
		leftLayout.Parent = leftCol

		local rightCol = Instance.new("Frame")
		rightCol.Name = "RightColumn"
		rightCol.Size = UDim2.new(0.5, -4, 0, 0)
		rightCol.AutomaticSize = Enum.AutomaticSize.Y
		rightCol.Position = UDim2.new(0.5, 4, 0, 0)
		rightCol.BackgroundTransparency = 1
		rightCol.BorderSizePixel = 0
		rightCol.Parent = columnsHolder

		local rightLayout = Instance.new("UIListLayout")
		rightLayout.Padding = UDim.new(0, 8)
		rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rightLayout.Parent = rightCol

		local tabObj = {
			Name = name,
			Button = tabButton,
			Label = tabLabel,
			Icon = tabIcon,
			HasIcon = hasIcon,
			Stroke = tabStroke,
			Page = scrollPage,
			ColumnsHolder = columnsHolder,
			LeftColumn = leftCol,
			RightColumn = rightCol,
			Sections = {},
			Window = self,
			Order = tabCount,
		}

		function tabObj:SetIcon(assetId)
			if tabIcon then
				tabIcon.Image = assetId
			end
		end

		function tabObj:SetIconColor(color)
			if tabIcon then
				tabIcon.ImageColor3 = color
			end
		end

		function tabObj:FilterSections(query)
			local q = string.lower(query or "")
			local anyMatched = false
			for _, sec in ipairs(self.Sections) do
				if q == "" then
					sec.Card.Visible = true
					anyMatched = true
				else
					local matched = string.find(string.lower(sec.Title), q, 1, true) ~= nil
					if not matched then
						for _, desc in ipairs(sec.Body:GetDescendants()) do
							if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Text ~= "" then
								if string.find(string.lower(desc.Text), q, 1, true) then
									matched = true
									break
								end
							end
						end
					end
					sec.Card.Visible = matched
					if matched then
						anyMatched = true
					end
				end
			end
			return anyMatched
		end

		table.insert(self.Tabs, tabObj)

		tabButton.MouseButton1Click:Connect(function()
			self:SelectTab(tabObj)
		end)

		if name ~= "Settings" and not self._firstUserTabSelected then
			self._firstUserTabSelected = true
			task.defer(function()
				self:SelectTab(tabObj)
			end)
		elseif tabCount == 1 then
			task.defer(function()
				if not self._firstUserTabSelected and self.ActiveTab == nil then
					self:SelectTab(tabObj)
				end
			end)
		end

		function tabObj:AddSection(title, columnSide, defaultExpanded, customIcon)
			local win = self.Window
			local secKey = name .. "/" .. title
			local defaultSide = if columnSide == "right" then "right" else "left"
			local defaultExp = if defaultExpanded == nil then true else defaultExpanded
			local savedSec = if win.LoadedConfigData and win.LoadedConfigData.Sections then win.LoadedConfigData.Sections[secKey] else nil
			local currentSide = if savedSec and savedSec.Column then savedSec.Column else defaultSide
			local expanded = if savedSec and savedSec.Expanded ~= nil then savedSec.Expanded else defaultExp
			local targetParent = if currentSide == "right" then rightCol else leftCol
			local initialOrder = #targetParent:GetChildren() * 10
			local flagCounts = {}

			local function makeFlag(cfgFlag, elemName)
				if cfgFlag then
					return cfgFlag
				end
				local base = secKey .. "/" .. (elemName or "item")
				flagCounts[base] = (flagCounts[base] or 0) + 1
				if flagCounts[base] == 1 then
					return base
				end
				return base .. "#" .. tostring(flagCounts[base])
			end

			local function registerControl(flag, getFn, setFn, defaultVal)
				win.ConfigRegistry[flag] = {
					get = getFn,
					set = setFn,
					reset = function()
						pcall(setFn, defaultVal)
					end,
				}
				if win.LoadedConfigData and win.LoadedConfigData.Controls and win.LoadedConfigData.Controls[flag] ~= nil then
					local savedVal = win.LoadedConfigData.Controls[flag]
					win.IsLoadingConfig = true
					if type(savedVal) == "table" and savedVal.__type == "Color3" then
						pcall(setFn, tableToColor(savedVal.value))
					elseif type(savedVal) == "table" and savedVal.__type == "KeyCode" then
						if Enum.KeyCode[savedVal.value] then
							pcall(setFn, Enum.KeyCode[savedVal.value])
						end
					else
						pcall(setFn, savedVal)
					end
					win.IsLoadingConfig = false
				end
			end

			local sectionCard = Instance.new("Frame")
			sectionCard.Name = title .. "Section"
			sectionCard.Size = UDim2.new(1, 0, 0, 26)
			sectionCard.AutomaticSize = Enum.AutomaticSize.Y
			sectionCard.BackgroundColor3 = win.CurrentTheme.Secondary
			sectionCard.BorderSizePixel = 0
			sectionCard.LayoutOrder = if savedSec and savedSec.Order then savedSec.Order else initialOrder
			sectionCard.Parent = targetParent
			roundify(sectionCard, 0)
			local sectionStroke = createStroke(sectionCard, 1, win.CurrentTheme.Stroke, 0)
			win:BindTheme(sectionCard, "BackgroundColor3", "Secondary")
			win:BindTheme(sectionStroke, "Color", "Stroke")
			win:BindGlass(sectionCard, 0.02, sectionStroke, true, false)

			local topAccent = Instance.new("Frame")
			topAccent.Name = "TopAccentLine"
			topAccent.Size = UDim2.new(1, 0, 0, 1)
			topAccent.Position = UDim2.fromOffset(0, 0)
			topAccent.BackgroundColor3 = win.CurrentTheme.Accent
			topAccent.BorderSizePixel = 0
			topAccent.ZIndex = 4
			topAccent.Parent = sectionCard
			win:BindTheme(topAccent, "BackgroundColor3", "Accent")

			local topAccentShadow = createShadow(topAccent, {
				BlurRadius = 6,
				Color = win.CurrentTheme.Accent,
				Enabled = win.GroupAccentGlow,
				Spread = UDim2.fromOffset(0, 1),
				Transparency = 0.35,
				ShowBehindParent = true,
				ZIndex = -1,
			})
			win:BindTheme(topAccentShadow, "Color", "Accent")
			table.insert(win.SectionShadows, topAccentShadow)

			local sectionLayout = Instance.new("UIListLayout")
			sectionLayout.SortOrder = Enum.SortOrder.LayoutOrder
			sectionLayout.Padding = UDim.new(0, 0)
			sectionLayout.Parent = sectionCard

			local headerBtn = Instance.new("TextButton")
			headerBtn.Size = UDim2.new(1, 0, 0, 24)
			headerBtn.BackgroundTransparency = 1
			headerBtn.BorderSizePixel = 0
			headerBtn.Selectable = false
			headerBtn.Text = ""
			headerBtn.AutoButtonColor = false
			headerBtn.LayoutOrder = 1
			headerBtn.Parent = sectionCard

			local headerBottomLine = Instance.new("Frame")
			headerBottomLine.Size = UDim2.new(1, -12, 0, 1)
			headerBottomLine.Position = UDim2.new(0, 6, 1, -1)
			headerBottomLine.BackgroundColor3 = win.CurrentTheme.Stroke
			headerBottomLine.BackgroundTransparency = 0.45
			headerBottomLine.BorderSizePixel = 0
			headerBottomLine.ZIndex = 2
			headerBottomLine.Parent = headerBtn
			win:BindTheme(headerBottomLine, "BackgroundColor3", "Stroke")

			local sectionTitle = Instance.new("TextLabel")
			sectionTitle.Size = UDim2.new(1, -28, 1, 0)
			sectionTitle.Position = UDim2.fromOffset(8, 2)
			sectionTitle.BackgroundTransparency = 1
			sectionTitle.BorderSizePixel = 0
			sectionTitle.FontFace = Library.Font
			sectionTitle.Text = title
			sectionTitle.TextColor3 = win.CurrentTheme.Text
			sectionTitle.TextSize = 12
			sectionTitle.TextXAlignment = Enum.TextXAlignment.Left
			sectionTitle.Parent = headerBtn
			win:BindTheme(sectionTitle, "TextColor3", "Text")

			local toggleIcon = Instance.new("ImageLabel")
			toggleIcon.Size = UDim2.fromOffset(12, 12)
			toggleIcon.Position = UDim2.new(1, -18, 0.5, -6)
			toggleIcon.BackgroundTransparency = 1
			toggleIcon.BorderSizePixel = 0
			toggleIcon.Image = customIcon or win.SectionIcon
			toggleIcon.ImageColor3 = win.CurrentTheme.SubText
			toggleIcon.Rotation = if expanded then 180 else 0
			toggleIcon.Parent = headerBtn
			win:BindTheme(toggleIcon, "ImageColor3", "SubText")
			if not customIcon then
				table.insert(win.SectionIcons, toggleIcon)
			end

			local sectionBody = Instance.new("Frame")
			sectionBody.Size = UDim2.new(1, 0, 0, 0)
			sectionBody.AutomaticSize = Enum.AutomaticSize.Y
			sectionBody.BackgroundTransparency = 1
			sectionBody.BorderSizePixel = 0
			sectionBody.Visible = expanded
			sectionBody.LayoutOrder = 2
			sectionBody.Parent = sectionCard

			local bodyPad = Instance.new("UIPadding")
			bodyPad.PaddingLeft = UDim.new(0, 8)
			bodyPad.PaddingRight = UDim.new(0, 8)
			bodyPad.PaddingBottom = UDim.new(0, 8)
			bodyPad.PaddingTop = UDim.new(0, 2)
			bodyPad.Parent = sectionBody

			local bodyLayout = Instance.new("UIListLayout")
			bodyLayout.Padding = UDim.new(0, 6)
			bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
			bodyLayout.Parent = sectionBody

			local activeContainer = sectionBody

			local function setExpanded(state)
				expanded = state
				sectionBody.Visible = expanded
				TweenService:Create(toggleIcon, FAST_TWEEN, {
					Rotation = if expanded then 180 else 0,
				}):Play()
			end

			local detachedHost = nil
			local detachedRecord = nil
			local isDetached = false

			local function attachSection(colFrame, orderVal)
				isDetached = false
				if detachedRecord then
					for i, item in ipairs(win.DetachedWindows) do
						if item == detachedRecord then
							table.remove(win.DetachedWindows, i)
							break
						end
					end
					detachedRecord = nil
				end
				if detachedHost then
					local oldHost = detachedHost
					detachedHost = nil
					sectionCard.Parent = colFrame
					oldHost:Destroy()
				else
					sectionCard.Parent = colFrame
				end
				sectionCard.ZIndex = 1
				sectionCard.Position = UDim2.fromOffset(0, 0)
				sectionCard.Size = UDim2.new(1, 0, 0, 26)
				sectionCard.AutomaticSize = Enum.AutomaticSize.Y
				sectionCard.LayoutOrder = orderVal or 10
				currentSide = if colFrame == rightCol then "right" else "left"
			end

			win.SectionRegistry[secKey] = {
				getState = function()
					return {
						Column = currentSide,
						Order = sectionCard.LayoutOrder,
						Expanded = expanded,
					}
				end,
				applyState = function(st)
					if isDetached then
						attachSection(if st.Column == "right" then rightCol else leftCol, st.Order or 10)
					end
					if st.Column then
						currentSide = st.Column
						sectionCard.Parent = if currentSide == "right" then rightCol else leftCol
					end
					if st.Order then
						sectionCard.LayoutOrder = st.Order
					end
					if st.Expanded ~= nil then
						setExpanded(st.Expanded)
					end
				end,
				reset = function()
					attachSection(if defaultSide == "right" then rightCol else leftCol, initialOrder)
					setExpanded(defaultExp)
				end,
			}

			local secPressing = false
			local secDragging = false
			local secPressPos = Vector2.zero
			local secStartScreenPos = Vector2.zero
			local secStartLocalPos = Vector2.zero
			local placeholder = nil
			local targetColFrame = targetParent

			local function normalizeColumnOrders(colFrame)
				local items = {}
				for _, child in ipairs(colFrame:GetChildren()) do
					if child:IsA("Frame") and child ~= placeholder then
						table.insert(items, child)
					end
				end
				table.sort(items, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)
				for idx, item in ipairs(items) do
					item.LayoutOrder = idx * 10
				end
			end

			local function isInsideMainWindow(mouseX, mouseY)
				local mp = mainFrame.AbsolutePosition
				local ms = mainFrame.AbsoluteSize
				return mouseX >= mp.X and mouseX <= (mp.X + ms.X) and mouseY >= mp.Y and mouseY <= (mp.Y + ms.Y)
			end

			local function updatePlaceholderPlacement(mouseX, mouseY)
				local midX = columnsHolder.AbsolutePosition.X + columnsHolder.AbsoluteSize.X * 0.5
				targetColFrame = if mouseX < midX then leftCol else rightCol
				currentSide = if targetColFrame == rightCol then "right" else "left"
				if placeholder.Parent ~= targetColFrame then
					placeholder.Parent = targetColFrame
				end

				local siblings = {}
				for _, child in ipairs(targetColFrame:GetChildren()) do
					if child:IsA("Frame") and child ~= placeholder and child ~= sectionCard then
						table.insert(siblings, child)
					end
				end
				table.sort(siblings, function(a, b)
					return a.LayoutOrder < b.LayoutOrder
				end)

				local insertOrder = (#siblings + 1) * 10
				for idx, sib in ipairs(siblings) do
					local sibMidY = sib.AbsolutePosition.Y + sib.AbsoluteSize.Y * 0.5
					if mouseY < sibMidY then
						insertOrder = (idx * 10) - 5
						break
					end
				end
				placeholder.LayoutOrder = insertOrder
			end

			headerBtn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 then
					secPressing = true
					secDragging = false
					secPressPos = Vector2.new(input.Position.X, input.Position.Y)
					if isDetached and detachedHost then
						secStartScreenPos = Vector2.new(detachedHost.Position.X.Offset, detachedHost.Position.Y.Offset)
					else
						secStartLocalPos = sectionCard.AbsolutePosition - columnsHolder.AbsolutePosition
						secStartScreenPos = sectionCard.AbsolutePosition
					end
				end
			end)

			UserInputService.InputChanged:Connect(function(input)
				if not secPressing or input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
				local mousePos = Vector2.new(input.Position.X, input.Position.Y)
				local delta = mousePos - secPressPos
				if not secDragging and delta.Magnitude > 6 then
					secDragging = true
					if not isDetached then
						local curSize = sectionCard.AbsoluteSize
						placeholder = Instance.new("Frame")
						placeholder.Size = UDim2.new(1, 0, 0, curSize.Y)
						placeholder.BackgroundColor3 = win.CurrentTheme.Tertiary
						placeholder.BackgroundTransparency = 0.5
						placeholder.BorderSizePixel = 0
						placeholder.LayoutOrder = sectionCard.LayoutOrder
						createStroke(placeholder, 1, win.CurrentTheme.Accent, 0.4)
						placeholder.Parent = sectionCard.Parent

						sectionCard.AutomaticSize = Enum.AutomaticSize.None
						sectionCard.Size = UDim2.fromOffset(curSize.X, curSize.Y)
						sectionCard.ZIndex = 20
						sectionStroke.Color = win.CurrentTheme.Accent
						sectionCard.Parent = columnsHolder
					else
						sectionStroke.Color = win.CurrentTheme.Accent
					end
				end
				if secDragging then
					if isDetached and detachedHost then
						detachedHost.Position = UDim2.fromOffset(secStartScreenPos.X + delta.X, secStartScreenPos.Y + delta.Y)
						if win.AllowDetach and isInsideMainWindow(mousePos.X, mousePos.Y) then
							if not placeholder then
								placeholder = Instance.new("Frame")
								placeholder.Size = UDim2.new(1, 0, 0, sectionCard.AbsoluteSize.Y)
								placeholder.BackgroundColor3 = win.CurrentTheme.Tertiary
								placeholder.BackgroundTransparency = 0.5
								placeholder.BorderSizePixel = 0
								createStroke(placeholder, 1, win.CurrentTheme.Accent, 0.4)
							end
							updatePlaceholderPlacement(mousePos.X, mousePos.Y)
						elseif placeholder then
							placeholder:Destroy()
							placeholder = nil
						end
					else
						sectionCard.Position = UDim2.fromOffset(secStartLocalPos.X + delta.X, secStartLocalPos.Y + delta.Y)
						if win.AllowDetach and not isInsideMainWindow(mousePos.X, mousePos.Y) then
							if placeholder then
								placeholder.Visible = false
							end
						else
							if placeholder then
								placeholder.Visible = true
							end
							updatePlaceholderPlacement(mousePos.X, mousePos.Y)
						end
					end
				end
			end)

			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and secPressing then
					secPressing = false
					if secDragging then
						secDragging = false
						local mousePos = Vector2.new(input.Position.X, input.Position.Y)
						sectionStroke.Color = win.CurrentTheme.Stroke
						if isDetached then
							if placeholder and isInsideMainWindow(mousePos.X, mousePos.Y) then
								local finalOrder = placeholder.LayoutOrder
								placeholder:Destroy()
								placeholder = nil
								attachSection(targetColFrame, finalOrder)
								normalizeColumnOrders(leftCol)
								normalizeColumnOrders(rightCol)
								win:ScheduleAutoSave()
							elseif placeholder then
								placeholder:Destroy()
								placeholder = nil
							end
						else
							if win.AllowDetach and not isInsideMainWindow(mousePos.X, mousePos.Y) then
								if placeholder then
									placeholder:Destroy()
									placeholder = nil
								end
								isDetached = true
								local cardW = sectionCard.AbsoluteSize.X + 12
								local cardH = sectionCard.AbsoluteSize.Y + 12
								detachedHost = Instance.new("CanvasGroup")
								detachedHost.Name = title .. "Detached"
								detachedHost.Size = UDim2.fromOffset(cardW, cardH)
								detachedHost.Position = UDim2.fromOffset(secStartScreenPos.X + (mousePos.X - secPressPos.X) - 6, secStartScreenPos.Y + (mousePos.Y - secPressPos.Y) - 6)
								detachedHost.BackgroundColor3 = win.CurrentTheme.Background
								detachedHost.BorderSizePixel = 0
								detachedHost.ClipsDescendants = true
								detachedHost.ZIndex = 30
								detachedHost.Parent = screenGui
								local dhStroke = createStroke(detachedHost, 1, win.CurrentTheme.Stroke, 0)
								win:BindTheme(detachedHost, "BackgroundColor3", "Background")
								win:BindTheme(dhStroke, "Color", "Stroke")
								win:BindGlass(detachedHost, -0.05, dhStroke, true, false)
								createShadow(detachedHost, {
									BlurRadius = 18,
									Color = Color3.fromRGB(0, 0, 0),
									Spread = UDim2.fromOffset(2, 2),
									Offset = UDim2.fromOffset(0, 3),
									Transparency = 0.5,
									ShowBehindParent = true,
									ZIndex = -1,
								})
								local dhPad = Instance.new("UIPadding")
								dhPad.PaddingTop = UDim.new(0, 6)
								dhPad.PaddingBottom = UDim.new(0, 6)
								dhPad.PaddingLeft = UDim.new(0, 6)
								dhPad.PaddingRight = UDim.new(0, 6)
								dhPad.Parent = detachedHost

								sectionCard.Position = UDim2.fromOffset(0, 0)
								sectionCard.Size = UDim2.new(1, 0, 0, 26)
								sectionCard.AutomaticSize = Enum.AutomaticSize.Y
								sectionCard.ZIndex = 1
								sectionCard.Parent = detachedHost

								detachedRecord = { frame = detachedHost, w = cardW, h = cardH }
								table.insert(win.DetachedWindows, detachedRecord)

								sectionCard:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
									if isDetached and detachedHost and detachedHost.Parent then
										local newH = sectionCard.AbsoluteSize.Y + 12
										detachedRecord.h = newH
										if win.IsVisible then
											detachedHost.Size = UDim2.fromOffset(cardW, newH)
										end
									end
								end)

								normalizeColumnOrders(leftCol)
								normalizeColumnOrders(rightCol)
							else
								local finalOrder = if placeholder then placeholder.LayoutOrder else 10
								if placeholder then
									placeholder:Destroy()
									placeholder = nil
								end
								sectionCard.ZIndex = 1
								sectionCard.Position = UDim2.fromOffset(0, 0)
								sectionCard.Size = UDim2.new(1, 0, 0, 26)
								sectionCard.AutomaticSize = Enum.AutomaticSize.Y
								sectionCard.LayoutOrder = finalOrder
								sectionCard.Parent = targetColFrame
								normalizeColumnOrders(leftCol)
								normalizeColumnOrders(rightCol)
								win:ScheduleAutoSave()
							end
						end
					else
						setExpanded(not expanded)
						win:ScheduleAutoSave()
					end
				end
			end)

			local sectionObj = {
				Title = title,
				Card = sectionCard,
				Body = sectionBody,
				Window = win,
			}

			table.insert(tabObj.Sections, sectionObj)

			function sectionObj:SetIcon(assetId)
				toggleIcon.Image = assetId
			end

			function sectionObj:SetVisible(vis)
				sectionCard.Visible = vis
			end

			local function createColorPicker(parent, currentColor, callback)
				local h, s, v = Color3.toHSV(currentColor)

				local pickerDrawer = Instance.new("Frame")
				pickerDrawer.Size = UDim2.new(1, 0, 0, 0)
				pickerDrawer.AutomaticSize = Enum.AutomaticSize.Y
				pickerDrawer.BackgroundColor3 = win.CurrentTheme.Background
				pickerDrawer.BorderSizePixel = 0
				pickerDrawer.Visible = false
				pickerDrawer.Parent = parent
				local drawerStroke = createStroke(pickerDrawer, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(pickerDrawer, "BackgroundColor3", "Background")
				win:BindTheme(drawerStroke, "Color", "Stroke")

				local pickerPad = Instance.new("UIPadding")
				pickerPad.PaddingTop = UDim.new(0, 6)
				pickerPad.PaddingBottom = UDim.new(0, 6)
				pickerPad.PaddingLeft = UDim.new(0, 6)
				pickerPad.PaddingRight = UDim.new(0, 6)
				pickerPad.Parent = pickerDrawer

				local pickerLayout = Instance.new("UIListLayout")
				pickerLayout.Padding = UDim.new(0, 6)
				pickerLayout.SortOrder = Enum.SortOrder.LayoutOrder
				pickerLayout.Parent = pickerDrawer

				local svSquare = Instance.new("TextButton")
				svSquare.Size = UDim2.new(1, 0, 0, 90)
				svSquare.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svSquare.Text = ""
				svSquare.AutoButtonColor = false
				svSquare.BorderSizePixel = 0
				svSquare.Selectable = false
				svSquare.LayoutOrder = 1
				svSquare.ClipsDescendants = true
				svSquare.Parent = pickerDrawer
				local svStroke = createStroke(svSquare, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(svStroke, "Color", "Stroke")

				local svWhite = Instance.new("Frame")
				svWhite.Size = UDim2.fromScale(1, 1)
				svWhite.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				svWhite.BorderSizePixel = 0
				svWhite.Active = false
				svWhite.ZIndex = 2
				svWhite.Parent = svSquare

				local whiteGradient = Instance.new("UIGradient")
				whiteGradient.Rotation = 0
				whiteGradient.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
				whiteGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				})
				whiteGradient.Parent = svWhite

				local svBlack = Instance.new("Frame")
				svBlack.Size = UDim2.fromScale(1, 1)
				svBlack.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
				svBlack.BorderSizePixel = 0
				svBlack.Active = false
				svBlack.ZIndex = 3
				svBlack.Parent = svSquare

				local blackGradient = Instance.new("UIGradient")
				blackGradient.Rotation = 90
				blackGradient.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0))
				blackGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(1, 0),
				})
				blackGradient.Parent = svBlack

				local svCursor = Instance.new("ImageLabel")
				svCursor.Size = UDim2.fromOffset(14, 14)
				svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
				svCursor.BackgroundTransparency = 1
				svCursor.BorderSizePixel = 0
				svCursor.Image = "rbxassetid://93992148478224"
				svCursor.ImageColor3 = Color3.fromRGB(255, 255, 255)
				svCursor.ZIndex = 6
				svCursor.Parent = svSquare
				table.insert(win.SpinningCursors, svCursor)

				local hueBar = Instance.new("TextButton")
				hueBar.Size = UDim2.new(1, 0, 0, 12)
				hueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				hueBar.Text = ""
				hueBar.AutoButtonColor = false
				hueBar.BorderSizePixel = 0
				hueBar.Selectable = false
				hueBar.LayoutOrder = 2
				hueBar.ClipsDescendants = true
				hueBar.Parent = pickerDrawer
				local hueStroke = createStroke(hueBar, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(hueStroke, "Color", "Stroke")

				local hueGradient = Instance.new("UIGradient")
				hueGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
					ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
					ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
					ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
					ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
					ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
					ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
				})
				hueGradient.Parent = hueBar

				local hueCursor = Instance.new("Frame")
				hueCursor.Size = UDim2.new(0, 4, 1, 0)
				hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
				hueCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				hueCursor.BorderSizePixel = 0
				hueCursor.ZIndex = 5
				hueCursor.Parent = hueBar
				createStroke(hueCursor, 1, Color3.fromRGB(0, 0, 0), 0)

				local function applyVisuals(skipCallback)
					local c = Color3.fromHSV(h, s, v)
					currentColor = c
					svSquare.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
					svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
					hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
					if not skipCallback and callback then
						callback(c)
					end
				end

				applyVisuals(true)

				local draggingSV = false
				local function updateSV(x, y)
					s = math.clamp((x - svSquare.AbsolutePosition.X) / math.max(1, svSquare.AbsoluteSize.X), 0, 1)
					v = math.clamp(1 - (y - svSquare.AbsolutePosition.Y) / math.max(1, svSquare.AbsoluteSize.Y), 0, 1)
					applyVisuals(false)
				end

				svSquare.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingSV = true
						updateSV(input.Position.X, input.Position.Y)
					end
				end)

				local draggingHue = false
				local function updateHue(x)
					h = math.clamp((x - hueBar.AbsolutePosition.X) / math.max(1, hueBar.AbsoluteSize.X), 0, 1)
					applyVisuals(false)
				end

				hueBar.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingHue = true
						updateHue(input.Position.X)
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						if draggingSV then
							updateSV(input.Position.X, input.Position.Y)
						elseif draggingHue then
							updateHue(input.Position.X)
						end
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						if draggingSV or draggingHue then
							draggingSV = false
							draggingHue = false
							win:ScheduleAutoSave()
						end
					end
				end)

				local function setColor(newColor)
					h, s, v = Color3.toHSV(newColor)
					applyVisuals(false)
				end

				return pickerDrawer, setColor, function() return currentColor end
			end

			function sectionObj:AddToggle(cfg)
				local defaultVal = cfg.Default or false
				local state = defaultVal
				local open = false
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 18)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = activeContainer

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.Padding = UDim.new(0, 4)
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Parent = wrapper

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 18)
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.LayoutOrder = 1
				row.Parent = wrapper

				local checkBtn = Instance.new("TextButton")
				checkBtn.Size = UDim2.fromOffset(12, 12)
				checkBtn.Position = UDim2.new(0, 0, 0.5, -6)
				checkBtn.BackgroundColor3 = if state then win.CurrentTheme.Accent else win.CurrentTheme.Tertiary
				checkBtn.BorderSizePixel = 0
				checkBtn.Selectable = false
				checkBtn.Text = ""
				checkBtn.AutoButtonColor = false
				checkBtn.Parent = row
				local boxStroke = createStroke(checkBtn, 1, if state then win.CurrentTheme.Accent else win.CurrentTheme.Stroke, 0)

				local checkGlow = createShadow(checkBtn, {
					BlurRadius = 9,
					Color = win.CurrentTheme.Accent,
					Enabled = state and win.ToggleGlowEnabled,
					Spread = UDim2.fromOffset(2, 2),
					Transparency = 0.3,
					ShowBehindParent = true,
					ZIndex = -1,
				})
				table.insert(win.ToggleShadows, { shadow = checkGlow, getState = function() return state end })

				local checkGrad = win:BindGradient(checkBtn, "BackgroundColor3", function() return state end)
				local strokeGrad = win:BindGradient(boxStroke, "Color", function() return state end)
				table.insert(win.GradientGlowListeners, function(glowColor)
					if state and checkGlow and checkGlow.Parent then
						checkGlow.Color = glowColor
					end
				end)

				local labelBtn = Instance.new("TextButton")
				labelBtn.Size = UDim2.new(1, -68, 1, 0)
				labelBtn.Position = UDim2.fromOffset(18, 0)
				labelBtn.BackgroundTransparency = 1
				labelBtn.BorderSizePixel = 0
				labelBtn.Selectable = false
				labelBtn.FontFace = Library.Font
				labelBtn.Text = cfg.Name
				labelBtn.TextColor3 = if state then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
				labelBtn.TextSize = 12
				labelBtn.TextXAlignment = Enum.TextXAlignment.Left
				labelBtn.AutoButtonColor = false
				labelBtn.Parent = row

				local function refreshToggleVisuals()
					local theme = win.CurrentTheme
					local useGrad = state and win.GradientEnabled
					checkGrad.grad.Enabled = useGrad
					strokeGrad.grad.Enabled = useGrad
					checkGlow.Enabled = state and win.ToggleGlowEnabled
					checkGlow.Color = if useGrad then win:GetGradientAccentColor() else theme.Accent
					checkBtn.BackgroundColor3 = if useGrad then Color3.new(1, 1, 1) elseif state then theme.Accent else theme.Tertiary
					boxStroke.Color = if useGrad then Color3.new(1, 1, 1) elseif state then theme.Accent else theme.Stroke
					labelBtn.TextColor3 = if state then theme.Text else theme.InactiveText
				end

				win:OnThemeChanged(refreshToggleVisuals)

				local function applyState(newState)
					state = newState
					refreshToggleVisuals()
					if cfg.Callback then
						cfg.Callback(state)
					end
					win:ScheduleAutoSave()
				end

				if not cfg.NoSave then
					registerControl(flag, function() return state end, applyState, defaultVal)
				end

				checkBtn.MouseButton1Click:Connect(function()
					applyState(not state)
				end)

				labelBtn.MouseButton1Click:Connect(function()
					applyState(not state)
				end)

				if cfg.Keybind then
					local boundKey = tostring(cfg.Keybind)
					local waiting = false

					local bindBtn = Instance.new("TextButton")
					bindBtn.Size = UDim2.fromOffset(0, 14)
					bindBtn.AutomaticSize = Enum.AutomaticSize.X
					bindBtn.AnchorPoint = Vector2.new(1, 0.5)
					bindBtn.Position = UDim2.new(1, 0, 0.5, 0)
					bindBtn.BackgroundColor3 = win.CurrentTheme.Background
					bindBtn.BorderSizePixel = 0
					bindBtn.Selectable = false
					bindBtn.FontFace = Library.Font
					bindBtn.Text = "[" .. boundKey .. "]"
					bindBtn.TextColor3 = if boundKey == "NONE" then win.CurrentTheme.SubText else win.CurrentTheme.Text
					bindBtn.TextSize = 10
					bindBtn.AutoButtonColor = false
					bindBtn.Parent = row
					local bindPad = Instance.new("UIPadding")
					bindPad.PaddingLeft = UDim.new(0, 5)
					bindPad.PaddingRight = UDim.new(0, 5)
					bindPad.Parent = bindBtn
					local bindStroke = createStroke(bindBtn, 1, win.CurrentTheme.Stroke, 0)

					local function refreshBindVisual()
						local theme = win.CurrentTheme
						bindBtn.BackgroundColor3 = theme.Background
						if waiting then
							bindBtn.Text = "[...]"
							bindBtn.TextColor3 = theme.Accent
							bindStroke.Color = theme.Accent
						else
							bindBtn.Text = "[" .. boundKey .. "]"
							bindBtn.TextColor3 = if boundKey == "NONE" then theme.SubText else theme.Text
							bindStroke.Color = theme.Stroke
						end
					end

					win:OnThemeChanged(refreshBindVisual)

					bindBtn.MouseButton1Click:Connect(function()
						waiting = true
						refreshBindVisual()
					end)

					bindBtn.MouseButton2Click:Connect(function()
						waiting = false
						boundKey = "NONE"
						refreshBindVisual()
						win:ScheduleAutoSave()
					end)

					UserInputService.InputBegan:Connect(function(input, gp)
						if waiting then
							if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Escape or input.UserInputType == Enum.UserInputType.MouseButton2 then
								waiting = false
								boundKey = "NONE"
								refreshBindVisual()
								win:ScheduleAutoSave()
							elseif input.KeyCode ~= Enum.KeyCode.Unknown then
								waiting = false
								boundKey = input.KeyCode.Name
								refreshBindVisual()
								if cfg.KeybindCallback then
									cfg.KeybindCallback(input.KeyCode)
								end
								win:ScheduleAutoSave()
							end
							return
						end

						if gp or boundKey == "NONE" then
							return
						end
						if (input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode.Name == boundKey)
							or (boundKey == "M2" and input.UserInputType == Enum.UserInputType.MouseButton2)
						then
							applyState(not state)
						end
					end)

					if not cfg.NoSave then
						registerControl(flag .. "/keybind", function() return boundKey end, function(val)
							boundKey = tostring(val or "NONE")
							refreshBindVisual()
						end, tostring(cfg.Keybind))
					end
				end

				if cfg.Color then
					local swatchBtn = Instance.new("TextButton")
					swatchBtn.Size = UDim2.fromOffset(22, 11)
					swatchBtn.Position = UDim2.new(1, -22, 0.5, -5)
					swatchBtn.BackgroundColor3 = cfg.Color
					swatchBtn.BorderSizePixel = 0
					swatchBtn.Selectable = false
					swatchBtn.Text = ""
					swatchBtn.AutoButtonColor = false
					swatchBtn.Parent = row
					local swatchStroke = createStroke(swatchBtn, 1, win.CurrentTheme.Stroke, 0)
					win:BindTheme(swatchStroke, "Color", "Stroke")
					local swGlow = createShadow(swatchBtn, {
						BlurRadius = 7,
						Color = cfg.Color,
						Enabled = win.ToggleGlowEnabled,
						Spread = UDim2.fromOffset(1, 1),
						Transparency = 0.45,
						ShowBehindParent = true,
						ZIndex = -1,
					})
					table.insert(win.ToggleShadows, { shadow = swGlow, getState = function() return true end })

					local pickerDrawer, setPickerColor, getPickerColor = createColorPicker(wrapper, cfg.Color, function(c)
						swatchBtn.BackgroundColor3 = c
						swGlow.Color = c
						if cfg.ColorCallback then
							cfg.ColorCallback(c)
						end
					end)
					pickerDrawer.LayoutOrder = 2

					if not cfg.NoSave then
						registerControl(flag .. "/color", getPickerColor, setPickerColor, cfg.Color)
					end

					swatchBtn.MouseButton1Click:Connect(function()
						open = not open
						pickerDrawer.Visible = open
					end)
				end

				return {
					Set = applyState,
					Get = function()
						return state
					end,
				}
			end

			function sectionObj:AddDropdown(cfg)
				local optionsList = cfg.Options or {}
				local defaultVal = cfg.Default or optionsList[1] or ""
				local selected = defaultVal
				local open = false
				local optionButtons = {}
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 36)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = activeContainer

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 3)
				wrapLayout.Parent = wrapper

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, 0, 0, 14)
				nameLabel.BackgroundTransparency = 1
				nameLabel.BorderSizePixel = 0
				nameLabel.FontFace = Library.Font
				nameLabel.Text = cfg.Name
				nameLabel.TextColor3 = win.CurrentTheme.SubText
				nameLabel.TextSize = 11
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.LayoutOrder = 1
				nameLabel.Parent = wrapper
				win:BindTheme(nameLabel, "TextColor3", "SubText")

				local trigger = Instance.new("TextButton")
				trigger.Size = UDim2.new(1, 0, 0, 20)
				trigger.BackgroundColor3 = win.CurrentTheme.Tertiary
				trigger.BorderSizePixel = 0
				trigger.Selectable = false
				trigger.Text = ""
				trigger.AutoButtonColor = false
				trigger.LayoutOrder = 2
				trigger.Parent = wrapper
				local triggerStroke = createStroke(trigger, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(trigger, "BackgroundColor3", "Tertiary")
				win:BindTheme(triggerStroke, "Color", "Stroke")

				local valueLabel = Instance.new("TextLabel")
				valueLabel.Size = UDim2.new(1, -24, 1, 0)
				valueLabel.Position = UDim2.fromOffset(6, 0)
				valueLabel.BackgroundTransparency = 1
				valueLabel.BorderSizePixel = 0
				valueLabel.FontFace = Library.Font
				valueLabel.Text = selected
				valueLabel.TextColor3 = win.CurrentTheme.Text
				valueLabel.TextSize = 11
				valueLabel.TextXAlignment = Enum.TextXAlignment.Left
				valueLabel.Parent = trigger
				win:BindTheme(valueLabel, "TextColor3", "Text")

				local plusLabel = Instance.new("TextLabel")
				plusLabel.Size = UDim2.fromOffset(16, 20)
				plusLabel.Position = UDim2.new(1, -18, 0, 0)
				plusLabel.BackgroundTransparency = 1
				plusLabel.BorderSizePixel = 0
				plusLabel.FontFace = Library.Font
				plusLabel.Text = "+"
				plusLabel.TextColor3 = win.CurrentTheme.SubText
				plusLabel.TextSize = 11
				plusLabel.Parent = trigger
				win:BindTheme(plusLabel, "TextColor3", "SubText")

				local listFrame = Instance.new("Frame")
				listFrame.Size = UDim2.new(1, 0, 0, 0)
				listFrame.BackgroundColor3 = win.CurrentTheme.Background
				listFrame.BorderSizePixel = 0
				listFrame.ClipsDescendants = true
				listFrame.Visible = false
				listFrame.LayoutOrder = 3
				listFrame.Parent = wrapper
				local listStroke = createStroke(listFrame, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(listFrame, "BackgroundColor3", "Background")
				win:BindTheme(listStroke, "Color", "Stroke")

				local listPad = Instance.new("UIPadding")
				listPad.PaddingTop = UDim.new(0, 2)
				listPad.PaddingBottom = UDim.new(0, 2)
				listPad.PaddingLeft = UDim.new(0, 2)
				listPad.PaddingRight = UDim.new(0, 2)
				listPad.Parent = listFrame

				local listLayout = Instance.new("UIListLayout")
				listLayout.Padding = UDim.new(0, 2)
				listLayout.Parent = listFrame

				local function getTargetHeight()
					return (#optionButtons * 20) + math.max(0, #optionButtons - 1) * 2 + 4
				end

				local function setDropdownOpen(shouldOpen)
					open = shouldOpen
					plusLabel.Text = if open then "-" else "+"
					if open then
						listFrame.Visible = true
						TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, getTargetHeight()),
						}):Play()
					else
						local closeTw = TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, 0),
						})
						closeTw:Play()
						closeTw.Completed:Connect(function()
							if not open then
								listFrame.Visible = false
							end
						end)
					end
				end

				local function refreshOptionColors()
					local theme = win.CurrentTheme
					for _, item in ipairs(optionButtons) do
						local active = (item.value == selected)
						item.btn.BackgroundColor3 = if active then theme.Tertiary else theme.Background
						item.btn.TextColor3 = if active then theme.Text else theme.InactiveText
					end
				end

				local function setSelected(val)
					selected = val
					valueLabel.Text = selected
					refreshOptionColors()
					if cfg.Callback then
						cfg.Callback(selected)
					end
					win:ScheduleAutoSave()
				end

				local function buildOptions(newList)
					for _, item in ipairs(optionButtons) do
						item.btn:Destroy()
					end
					table.clear(optionButtons)
					optionsList = newList or {}
					for _, opt in ipairs(optionsList) do
						local optBtn = Instance.new("TextButton")
						optBtn.Size = UDim2.new(1, 0, 0, 20)
						optBtn.BackgroundColor3 = if opt == selected then win.CurrentTheme.Tertiary else win.CurrentTheme.Background
						optBtn.BorderSizePixel = 0
						optBtn.Selectable = false
						optBtn.FontFace = Library.Font
						optBtn.Text = " " .. opt
						optBtn.TextColor3 = if opt == selected then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
						optBtn.TextSize = 11
						optBtn.TextXAlignment = Enum.TextXAlignment.Left
						optBtn.AutoButtonColor = false
						optBtn.Parent = listFrame

						table.insert(optionButtons, { btn = optBtn, value = opt })

						optBtn.MouseEnter:Connect(function()
							if opt ~= selected then
								TweenService:Create(optBtn, FAST_TWEEN, {
									BackgroundColor3 = win.CurrentTheme.Tertiary,
								}):Play()
							end
						end)

						optBtn.MouseLeave:Connect(function()
							if opt ~= selected then
								TweenService:Create(optBtn, FAST_TWEEN, {
									BackgroundColor3 = win.CurrentTheme.Background,
								}):Play()
							end
						end)

						optBtn.MouseButton1Click:Connect(function()
							setDropdownOpen(false)
							setSelected(opt)
						end)
					end
				end

				buildOptions(optionsList)
				win:OnThemeChanged(refreshOptionColors)

				if not cfg.NoSave then
					registerControl(flag, function() return selected end, setSelected, defaultVal)
				end

				trigger.MouseButton1Click:Connect(function()
					setDropdownOpen(not open)
				end)

				return {
					Set = setSelected,
					Get = function()
						return selected
					end,
					Refresh = buildOptions,
				}
			end

			function sectionObj:AddMultiDropdown(cfg)
				local optionsList = cfg.Options or {}
				local defaultSet = {}
				if cfg.Default then
					for _, v in ipairs(cfg.Default) do
						defaultSet[v] = true
					end
				end
				local selectedSet = cloneTable(defaultSet)
				local open = false
				local optionButtons = {}
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 36)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = activeContainer

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 3)
				wrapLayout.Parent = wrapper

				local nameLabel = Instance.new("TextLabel")
				nameLabel.Size = UDim2.new(1, 0, 0, 14)
				nameLabel.BackgroundTransparency = 1
				nameLabel.BorderSizePixel = 0
				nameLabel.FontFace = Library.Font
				nameLabel.Text = cfg.Name
				nameLabel.TextColor3 = win.CurrentTheme.SubText
				nameLabel.TextSize = 11
				nameLabel.TextXAlignment = Enum.TextXAlignment.Left
				nameLabel.LayoutOrder = 1
				nameLabel.Parent = wrapper
				win:BindTheme(nameLabel, "TextColor3", "SubText")

				local trigger = Instance.new("TextButton")
				trigger.Size = UDim2.new(1, 0, 0, 20)
				trigger.BackgroundColor3 = win.CurrentTheme.Tertiary
				trigger.BorderSizePixel = 0
				trigger.Selectable = false
				trigger.Text = ""
				trigger.AutoButtonColor = false
				trigger.LayoutOrder = 2
				trigger.Parent = wrapper
				local triggerStroke = createStroke(trigger, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(trigger, "BackgroundColor3", "Tertiary")
				win:BindTheme(triggerStroke, "Color", "Stroke")

				local function formatSelected()
					local list = {}
					for _, opt in ipairs(optionsList) do
						if selectedSet[opt] then
							table.insert(list, opt)
						end
					end
					if #list == 0 then
						return "None"
					end
					return table.concat(list, ", ")
				end

				local valueLabel = Instance.new("TextLabel")
				valueLabel.Size = UDim2.new(1, -24, 1, 0)
				valueLabel.Position = UDim2.fromOffset(6, 0)
				valueLabel.BackgroundTransparency = 1
				valueLabel.BorderSizePixel = 0
				valueLabel.FontFace = Library.Font
				valueLabel.Text = formatSelected()
				valueLabel.TextTruncate = Enum.TextTruncate.AtEnd
				valueLabel.TextColor3 = win.CurrentTheme.Text
				valueLabel.TextSize = 11
				valueLabel.TextXAlignment = Enum.TextXAlignment.Left
				valueLabel.Parent = trigger
				win:BindTheme(valueLabel, "TextColor3", "Text")

				local plusLabel = Instance.new("TextLabel")
				plusLabel.Size = UDim2.fromOffset(16, 20)
				plusLabel.Position = UDim2.new(1, -18, 0, 0)
				plusLabel.BackgroundTransparency = 1
				plusLabel.BorderSizePixel = 0
				plusLabel.FontFace = Library.Font
				plusLabel.Text = "+"
				plusLabel.TextColor3 = win.CurrentTheme.SubText
				plusLabel.TextSize = 11
				plusLabel.Parent = trigger
				win:BindTheme(plusLabel, "TextColor3", "SubText")

				local listFrame = Instance.new("Frame")
				listFrame.Size = UDim2.new(1, 0, 0, 0)
				listFrame.BackgroundColor3 = win.CurrentTheme.Background
				listFrame.BorderSizePixel = 0
				listFrame.ClipsDescendants = true
				listFrame.Visible = false
				listFrame.LayoutOrder = 3
				listFrame.Parent = wrapper
				local listStroke = createStroke(listFrame, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(listFrame, "BackgroundColor3", "Background")
				win:BindTheme(listStroke, "Color", "Stroke")

				local listPad = Instance.new("UIPadding")
				listPad.PaddingTop = UDim.new(0, 2)
				listPad.PaddingBottom = UDim.new(0, 2)
				listPad.PaddingLeft = UDim.new(0, 2)
				listPad.PaddingRight = UDim.new(0, 2)
				listPad.Parent = listFrame

				local listLayout = Instance.new("UIListLayout")
				listLayout.Padding = UDim.new(0, 2)
				listLayout.Parent = listFrame

				local function getTargetHeight()
					return (#optionButtons * 20) + math.max(0, #optionButtons - 1) * 2 + 4
				end

				local function setDropdownOpen(shouldOpen)
					open = shouldOpen
					plusLabel.Text = if open then "-" else "+"
					if open then
						listFrame.Visible = true
						TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, getTargetHeight()),
						}):Play()
					else
						local closeTw = TweenService:Create(listFrame, SMOOTH_TWEEN, {
							Size = UDim2.new(1, 0, 0, 0),
						})
						closeTw:Play()
						closeTw.Completed:Connect(function()
							if not open then
								listFrame.Visible = false
							end
						end)
					end
				end

				local function refreshColors()
					local theme = win.CurrentTheme
					for _, item in ipairs(optionButtons) do
						local active = selectedSet[item.value] == true
						item.btn.BackgroundColor3 = if active then theme.Tertiary else theme.Background
						item.btn.TextColor3 = if active then theme.Text else theme.InactiveText
					end
				end

				for _, opt in ipairs(optionsList) do
					local optBtn = Instance.new("TextButton")
					optBtn.Size = UDim2.new(1, 0, 0, 20)
					optBtn.BackgroundColor3 = if selectedSet[opt] then win.CurrentTheme.Tertiary else win.CurrentTheme.Background
					optBtn.BorderSizePixel = 0
					optBtn.Selectable = false
					optBtn.FontFace = Library.Font
					optBtn.Text = " " .. opt
					optBtn.TextColor3 = if selectedSet[opt] then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
					optBtn.TextSize = 11
					optBtn.TextXAlignment = Enum.TextXAlignment.Left
					optBtn.AutoButtonColor = false
					optBtn.Parent = listFrame

					table.insert(optionButtons, { btn = optBtn, value = opt })

					optBtn.MouseButton1Click:Connect(function()
						selectedSet[opt] = not selectedSet[opt]
						valueLabel.Text = formatSelected()
						refreshColors()
						if cfg.Callback then
							cfg.Callback(selectedSet)
						end
						win:ScheduleAutoSave()
					end)
				end

				win:OnThemeChanged(refreshColors)

				if not cfg.NoSave then
					registerControl(flag, function() return selectedSet end, function(savedSet)
						if type(savedSet) == "table" then
							selectedSet = cloneTable(savedSet)
							valueLabel.Text = formatSelected()
							refreshColors()
							if cfg.Callback then
								cfg.Callback(selectedSet)
							end
						end
					end, defaultSet)
				end

				trigger.MouseButton1Click:Connect(function()
					setDropdownOpen(not open)
				end)

				return {
					Get = function()
						return selectedSet
					end,
				}
			end

			function sectionObj:AddSlider(cfg)
				local minVal = cfg.Min or 0
				local maxVal = cfg.Max or 100
				local stepVal = cfg.Step or 1
				local defaultVal = cfg.Default or minVal
				local val = defaultVal
				local unit = cfg.Unit or ""
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local container = Instance.new("Frame")
				container.Size = UDim2.new(1, 0, 0, 32)
				container.BackgroundTransparency = 1
				container.BorderSizePixel = 0
				container.Parent = activeContainer

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, 0, 0, 14)
				label.Position = UDim2.fromOffset(0, 0)
				label.BackgroundTransparency = 1
				label.BorderSizePixel = 0
				label.FontFace = Library.Font
				label.Text = cfg.Name
				label.TextColor3 = win.CurrentTheme.SubText
				label.TextSize = 11
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = container
				win:BindTheme(label, "TextColor3", "SubText")

				local track = Instance.new("TextButton")
				track.Size = UDim2.new(1, 0, 0, 15)
				track.Position = UDim2.fromOffset(0, 16)
				track.BackgroundColor3 = win.CurrentTheme.Tertiary
				track.BorderSizePixel = 0
				track.Selectable = false
				track.Text = ""
				track.AutoButtonColor = false
				track.Parent = container
				local trackStroke = createStroke(track, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(track, "BackgroundColor3", "Tertiary")
				win:BindTheme(trackStroke, "Color", "Stroke")

				local ratio = (val - minVal) / math.max(1, maxVal - minVal)
				local fill = Instance.new("Frame")
				fill.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
				fill.BackgroundColor3 = win.CurrentTheme.Accent
				fill.BorderSizePixel = 0
				fill.ZIndex = 2
				fill.Parent = track
				win:BindTheme(fill, "BackgroundColor3", "Accent")

				local fillShadow = createShadow(fill, {
					BlurRadius = 8,
					Color = win.CurrentTheme.Accent,
					Enabled = win.ToggleGlowEnabled,
					Spread = UDim2.fromOffset(1, 1),
					Transparency = 0.35,
					ShowBehindParent = true,
					ZIndex = -1,
				})
				win:BindTheme(fillShadow, "Color", "Accent")
				table.insert(win.ToggleShadows, { shadow = fillShadow, getState = function() return true end })

				local valText = Instance.new("TextLabel")
				valText.Size = UDim2.fromScale(1, 1)
				valText.BackgroundTransparency = 1
				valText.BorderSizePixel = 0
				valText.FontFace = Library.Font
				valText.Text = tostring(val) .. unit .. "/" .. tostring(maxVal) .. unit
				valText.TextColor3 = Color3.fromRGB(255, 255, 255)
				valText.TextStrokeTransparency = 0
				valText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
				valText.TextSize = 11
				valText.ZIndex = 4
				valText.Parent = track

				local sliding = false
				local function setValue(newVal)
					val = math.clamp(newVal, minVal, maxVal)
					local newRatio = (val - minVal) / math.max(1, maxVal - minVal)
					fill.Size = UDim2.fromScale(newRatio, 1)
					valText.Text = tostring(val) .. unit .. "/" .. tostring(maxVal) .. unit
					if cfg.Callback then
						cfg.Callback(val)
					end
				end

				local function updateFromInput(xPos)
					local rel = math.clamp((xPos - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
					local raw = minVal + rel * (maxVal - minVal)
					local stepped = math.round(raw / stepVal) * stepVal
					setValue(stepped)
				end

				track.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						sliding = true
						updateFromInput(input.Position.X)
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
						updateFromInput(input.Position.X)
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 and sliding then
						sliding = false
						win:ScheduleAutoSave()
					end
				end)

				if not cfg.NoSave then
					registerControl(flag, function() return val end, setValue, defaultVal)
				end

				return {
					Set = setValue,
					Get = function()
						return val
					end,
				}
			end

			function sectionObj:AddColorBox(cfg)
				local defaultColor = cfg.Default or Color3.fromRGB(255, 255, 255)
				local currentColor = defaultColor
				local open = false
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local wrapper = Instance.new("Frame")
				wrapper.Size = UDim2.new(1, 0, 0, 20)
				wrapper.AutomaticSize = Enum.AutomaticSize.Y
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Parent = activeContainer

				local wrapLayout = Instance.new("UIListLayout")
				wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
				wrapLayout.Padding = UDim.new(0, 4)
				wrapLayout.Parent = wrapper

				local headerRow = Instance.new("TextButton")
				headerRow.Size = UDim2.new(1, 0, 0, 20)
				headerRow.BackgroundTransparency = 1
				headerRow.BorderSizePixel = 0
				headerRow.Selectable = false
				headerRow.Text = ""
				headerRow.AutoButtonColor = false
				headerRow.LayoutOrder = 1
				headerRow.Parent = wrapper

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, -34, 1, 0)
				label.Position = UDim2.fromOffset(0, 0)
				label.BackgroundTransparency = 1
				label.BorderSizePixel = 0
				label.FontFace = Library.Font
				label.Text = cfg.Name
				label.TextColor3 = win.CurrentTheme.SubText
				label.TextSize = 11
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = headerRow
				win:BindTheme(label, "TextColor3", "SubText")

				local colorBox = Instance.new("Frame")
				colorBox.Size = UDim2.fromOffset(22, 11)
				colorBox.Position = UDim2.new(1, -22, 0.5, -5)
				colorBox.BackgroundColor3 = currentColor
				colorBox.BorderSizePixel = 0
				colorBox.Parent = headerRow
				local cbStroke = createStroke(colorBox, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(cbStroke, "Color", "Stroke")

				local boxShadow = createShadow(colorBox, {
					BlurRadius = 8,
					Color = currentColor,
					Enabled = win.ToggleGlowEnabled,
					Spread = UDim2.fromOffset(1, 1),
					Transparency = 0.4,
					ShowBehindParent = true,
					ZIndex = -1,
				})
				table.insert(win.ToggleShadows, { shadow = boxShadow, getState = function() return true end })

				local pickerDrawer, setPickerColor, getPickerColor = createColorPicker(wrapper, currentColor, function(c)
					colorBox.BackgroundColor3 = c
					boxShadow.Color = c
					if cfg.Callback then
						cfg.Callback(c)
					end
				end)
				pickerDrawer.LayoutOrder = 2

				if not cfg.NoSave then
					registerControl(flag, getPickerColor, setPickerColor, defaultColor)
				end

				headerRow.MouseButton1Click:Connect(function()
					open = not open
					pickerDrawer.Visible = open
				end)
			end

			function sectionObj:AddButton(cfg)
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(1, 0, 0, 22)
				btn.BackgroundColor3 = win.CurrentTheme.Tertiary
				btn.BorderSizePixel = 0
				btn.Selectable = false
				btn.FontFace = Library.Font
				btn.Text = cfg.Name or "Button"
				btn.TextColor3 = win.CurrentTheme.Text
				btn.TextSize = 11
				btn.AutoButtonColor = false
				btn.Parent = activeContainer
				local btnStroke = createStroke(btn, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(btn, "BackgroundColor3", "Tertiary")
				win:BindTheme(btn, "TextColor3", "Text")
				win:BindTheme(btnStroke, "Color", "Stroke")

				btn.MouseEnter:Connect(function()
					TweenService:Create(btnStroke, FAST_TWEEN, { Color = win.CurrentTheme.Accent }):Play()
				end)

				btn.MouseLeave:Connect(function()
					TweenService:Create(btnStroke, FAST_TWEEN, { Color = win.CurrentTheme.Stroke }):Play()
				end)

				btn.MouseButton1Click:Connect(function()
					TweenService:Create(btn, FAST_TWEEN, { BackgroundColor3 = win.CurrentTheme.Background }):Play()
					task.delay(0.1, function()
						if btn and btn.Parent then
							TweenService:Create(btn, FAST_TWEEN, { BackgroundColor3 = win.CurrentTheme.Tertiary }):Play()
						end
					end)
					if cfg.Callback then
						cfg.Callback()
					end
				end)

				return btn
			end

			function sectionObj:AddTextbox(cfg)
				local defaultTxt = cfg.Default or ""
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local container = Instance.new("Frame")
				container.Size = UDim2.new(1, 0, 0, 36)
				container.BackgroundTransparency = 1
				container.BorderSizePixel = 0
				container.Parent = activeContainer

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, 0, 0, 14)
				label.BackgroundTransparency = 1
				label.BorderSizePixel = 0
				label.FontFace = Library.Font
				label.Text = cfg.Name or "Input"
				label.TextColor3 = win.CurrentTheme.SubText
				label.TextSize = 11
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = container
				win:BindTheme(label, "TextColor3", "SubText")

				local box = Instance.new("TextBox")
				box.Size = UDim2.new(1, 0, 0, 20)
				box.Position = UDim2.fromOffset(0, 16)
				box.BackgroundColor3 = win.CurrentTheme.Tertiary
				box.BorderSizePixel = 0
				box.FontFace = Library.Font
				box.Text = defaultTxt
				box.PlaceholderText = cfg.Placeholder or "enter text..."
				box.PlaceholderColor3 = win.CurrentTheme.SubText
				box.TextColor3 = win.CurrentTheme.Text
				box.TextSize = 11
				box.ClearTextOnFocus = cfg.ClearOnFocus or false
				box.TextXAlignment = Enum.TextXAlignment.Left
				box.Parent = container
				local boxStroke = createStroke(box, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(box, "BackgroundColor3", "Tertiary")
				win:BindTheme(box, "TextColor3", "Text")
				win:BindTheme(box, "PlaceholderColor3", "SubText")
				win:BindTheme(boxStroke, "Color", "Stroke")

				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 6)
				pad.PaddingRight = UDim.new(0, 6)
				pad.Parent = box

				box.Focused:Connect(function()
					TweenService:Create(boxStroke, FAST_TWEEN, { Color = win.CurrentTheme.Accent }):Play()
				end)

				box.FocusLost:Connect(function(enterPressed)
					TweenService:Create(boxStroke, FAST_TWEEN, { Color = win.CurrentTheme.Stroke }):Play()
					if cfg.Callback then
						cfg.Callback(box.Text, enterPressed)
					end
					win:ScheduleAutoSave()
				end)

				if not cfg.NoSave then
					registerControl(flag, function() return box.Text end, function(txt)
						box.Text = tostring(txt)
					end, defaultTxt)
				end

				return {
					Set = function(txt)
						box.Text = txt
					end,
					Get = function()
						return box.Text
					end,
				}
			end

			function sectionObj:AddKeybind(cfg)
				local defaultKey = cfg.Default or Enum.KeyCode.RightShift
				local currentKey = defaultKey
				local waiting = false
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 20)
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.Parent = activeContainer

				local label = Instance.new("TextLabel")
				label.Size = UDim2.new(1, -66, 1, 0)
				label.BackgroundTransparency = 1
				label.BorderSizePixel = 0
				label.FontFace = Library.Font
				label.Text = cfg.Name or "Keybind"
				label.TextColor3 = win.CurrentTheme.SubText
				label.TextSize = 11
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.Parent = row
				win:BindTheme(label, "TextColor3", "SubText")

				local bindBtn = Instance.new("TextButton")
				bindBtn.Size = UDim2.fromOffset(60, 16)
				bindBtn.Position = UDim2.new(1, -60, 0.5, -8)
				bindBtn.BackgroundColor3 = win.CurrentTheme.Tertiary
				bindBtn.BorderSizePixel = 0
				bindBtn.Selectable = false
				bindBtn.FontFace = Library.Font
				bindBtn.Text = if typeof(currentKey) == "EnumItem" then currentKey.Name else tostring(currentKey)
				bindBtn.TextColor3 = win.CurrentTheme.Text
				bindBtn.TextSize = 10
				bindBtn.AutoButtonColor = false
				bindBtn.Parent = row
				local bindStroke = createStroke(bindBtn, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(bindBtn, "BackgroundColor3", "Tertiary")
				win:BindTheme(bindBtn, "TextColor3", "Text")
				win:BindTheme(bindStroke, "Color", "Stroke")

				local function setKey(keyCode)
					currentKey = keyCode
					bindBtn.Text = keyCode.Name
					if cfg.ChangedCallback then
						cfg.ChangedCallback(currentKey)
					end
					win:ScheduleAutoSave()
				end

				bindBtn.MouseButton1Click:Connect(function()
					waiting = true
					bindBtn.Text = "..."
				end)

				UserInputService.InputBegan:Connect(function(input, gp)
					if gp then
						return
					end
					if waiting then
						if input.KeyCode ~= Enum.KeyCode.Unknown then
							waiting = false
							setKey(input.KeyCode)
						end
					elseif typeof(currentKey) == "EnumItem" and input.KeyCode == currentKey then
						if cfg.Callback then
							cfg.Callback()
						end
					end
				end)

				if not cfg.NoSave then
					registerControl(flag, function() return currentKey end, setKey, defaultKey)
				end

				return {
					Set = setKey,
					Get = function()
						return currentKey
					end,
				}
			end

			function sectionObj:AddLabel(cfg)
				local txt = if type(cfg) == "string" then cfg else (cfg.Text or "")
				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, 0, 0, 16)
				lbl.BackgroundTransparency = 1
				lbl.BorderSizePixel = 0
				lbl.FontFace = Library.Font
				lbl.Text = txt
				lbl.TextColor3 = win.CurrentTheme.SubText
				lbl.TextSize = 11
				lbl.TextXAlignment = if type(cfg) == "table" and cfg.Alignment then cfg.Alignment else Enum.TextXAlignment.Left
				lbl.Parent = activeContainer
				win:BindTheme(lbl, "TextColor3", "SubText")

				return {
					Set = function(newText)
						lbl.Text = newText
					end,
				}
			end

			function sectionObj:AddDivider()
				local line = Instance.new("Frame")
				line.Size = UDim2.new(1, 0, 0, 1)
				line.BackgroundColor3 = win.CurrentTheme.Stroke
				line.BorderSizePixel = 0
				line.Parent = activeContainer
				win:BindTheme(line, "BackgroundColor3", "Stroke")
				return line
			end

			function sectionObj:AddCustom(cfg)
				local host = Instance.new("Frame")
				host.Size = UDim2.new(1, 0, 0, cfg.Height or 0)
				if not cfg.Height then
					host.AutomaticSize = Enum.AutomaticSize.Y
				end
				host.BackgroundTransparency = 1
				host.BorderSizePixel = 0
				host.Parent = activeContainer
				if cfg.Builder then
					return cfg.Builder(host, win, win.CurrentTheme)
				end
				return host
			end

			function sectionObj:AddTargetList(cfg)
				local selectedMap = {}
				local defaultMap = {}
				for _, entry in ipairs(cfg.InitialTargets or {}) do
					defaultMap[entry.Name] = entry.Selected or false
				end
				local showAvatars = if cfg.ShowAvatars == nil then win.ShowTargetAvatars else cfg.ShowAvatars
				local rowEntries = {}
				local flag = makeFlag(cfg.Flag, cfg.Name)

				local listHost = Instance.new("Frame")
				listHost.Size = UDim2.new(1, 0, 0, 0)
				listHost.AutomaticSize = Enum.AutomaticSize.Y
				listHost.BackgroundColor3 = win.CurrentTheme.Background
				listHost.BorderSizePixel = 0
				listHost.Parent = activeContainer
				local listHostStroke = createStroke(listHost, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(listHost, "BackgroundColor3", "Background")
				win:BindTheme(listHostStroke, "Color", "Stroke")

				local listPad = Instance.new("UIPadding")
				listPad.PaddingTop = UDim.new(0, 6)
				listPad.PaddingBottom = UDim.new(0, 6)
				listPad.PaddingLeft = UDim.new(0, 6)
				listPad.PaddingRight = UDim.new(0, 6)
				listPad.Parent = listHost

				local listLayout = Instance.new("UIListLayout")
				listLayout.Padding = UDim.new(0, 4)
				listLayout.SortOrder = Enum.SortOrder.LayoutOrder
				listLayout.Parent = listHost

				local listTitle = Instance.new("TextLabel")
				listTitle.Size = UDim2.new(1, 0, 0, 16)
				listTitle.BackgroundTransparency = 1
				listTitle.BorderSizePixel = 0
				listTitle.FontFace = Library.Font
				listTitle.Text = cfg.Name
				listTitle.TextColor3 = win.CurrentTheme.SubText
				listTitle.TextSize = 11
				listTitle.TextXAlignment = Enum.TextXAlignment.Left
				listTitle.LayoutOrder = 0
				listTitle.Parent = listHost
				win:BindTheme(listTitle, "TextColor3", "SubText")

				local listScroll = Instance.new("ScrollingFrame")
				listScroll.Size = UDim2.new(1, 0, 0, cfg.MaxHeight or 116)
				listScroll.BackgroundTransparency = 1
				listScroll.BorderSizePixel = 0
				listScroll.ScrollBarThickness = 2
				listScroll.ScrollBarImageColor3 = win.CurrentTheme.Accent
				listScroll.CanvasSize = UDim2.fromOffset(0, 0)
				listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				listScroll.LayoutOrder = 1
				listScroll.Parent = listHost
				win:BindTheme(listScroll, "ScrollBarImageColor3", "Accent")

				local scrollLayout = Instance.new("UIListLayout")
				scrollLayout.Padding = UDim.new(0, 4)
				scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
				scrollLayout.Parent = listScroll

				local function refreshTargetRows()
					local theme = win.CurrentTheme
					for _, rowInfo in ipairs(rowEntries) do
						local isSelected = selectedMap[rowInfo.name] == true
						rowInfo.btn.BackgroundColor3 = if isSelected then theme.Tertiary else theme.Background
						rowInfo.bottomLine.BackgroundColor3 = if isSelected then theme.Accent else theme.Stroke
						rowInfo.bottomLine.BackgroundTransparency = if isSelected then 0 else 0.35
						rowInfo.bottomGlow.Enabled = isSelected and win.ToggleGlowEnabled
						rowInfo.bottomGlow.Color = theme.Accent
						rowInfo.nameTxt.TextColor3 = if isSelected then theme.Text else theme.InactiveText
					end
				end

				local function populateTargets(names)
					for _, rowInfo in ipairs(rowEntries) do
						rowInfo.btn:Destroy()
					end
					table.clear(rowEntries)
					table.clear(selectedMap)

					for i, entry in ipairs(names or {}) do
						local tName = entry.Name
						local isSelected = entry.Selected or false
						selectedMap[tName] = isSelected

						local itemBtn = Instance.new("TextButton")
						itemBtn.Size = UDim2.new(1, -6, 0, 24)
						itemBtn.BackgroundColor3 = if isSelected then win.CurrentTheme.Tertiary else win.CurrentTheme.Background
						itemBtn.Text = ""
						itemBtn.AutoButtonColor = false
						itemBtn.BorderSizePixel = 0
						itemBtn.Selectable = false
						itemBtn.LayoutOrder = i
						itemBtn.Parent = listScroll

						local bottomLine = Instance.new("Frame")
						bottomLine.Size = UDim2.new(1, 0, 0, 1)
						bottomLine.Position = UDim2.new(0, 0, 1, -1)
						bottomLine.BackgroundColor3 = if isSelected then win.CurrentTheme.Accent else win.CurrentTheme.Stroke
						bottomLine.BackgroundTransparency = if isSelected then 0 else 0.35
						bottomLine.BorderSizePixel = 0
						bottomLine.ZIndex = 3
						bottomLine.Parent = itemBtn

						local bottomGlow = createShadow(bottomLine, {
							BlurRadius = 6,
							Color = win.CurrentTheme.Accent,
							Enabled = isSelected and win.ToggleGlowEnabled,
							Spread = UDim2.fromOffset(0, 1),
							Transparency = 0.4,
							ShowBehindParent = true,
							ZIndex = -1,
						})

						local textOffsetX = 6
						if showAvatars then
							local avatarImg = Instance.new("ImageLabel")
							avatarImg.Size = UDim2.fromOffset(16, 16)
							avatarImg.Position = UDim2.new(0, 6, 0.5, -8)
							avatarImg.BackgroundColor3 = win.CurrentTheme.Tertiary
							avatarImg.BorderSizePixel = 0
							avatarImg.Image = entry.Avatar or ""
							avatarImg.ZIndex = 2
							avatarImg.Parent = itemBtn
							win:BindTheme(avatarImg, "BackgroundColor3", "Tertiary")

							if not entry.Avatar then
								task.spawn(function()
									local uid = entry.UserId
									if not uid then
										local plr = Players:FindFirstChild(tName)
										if plr then
											uid = plr.UserId
										else
											local ok, fetchedId = pcall(function()
												return Players:GetUserIdFromNameAsync(tName)
											end)
											if ok and fetchedId then
												uid = fetchedId
											end
										end
									end
									if uid and avatarImg and avatarImg.Parent then
										local ok, content = pcall(function()
											return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
										end)
										if ok and type(content) == "string" and content ~= "" and avatarImg and avatarImg.Parent then
											avatarImg.Image = content
										end
									end
								end)
							end
							textOffsetX = 28
						end

						local nameTxt = Instance.new("TextLabel")
						nameTxt.Size = UDim2.new(1, -(textOffsetX + 6), 1, 0)
						nameTxt.Position = UDim2.fromOffset(textOffsetX, 0)
						nameTxt.BackgroundTransparency = 1
						nameTxt.BorderSizePixel = 0
						nameTxt.FontFace = Library.Font
						nameTxt.Text = tName
						nameTxt.TextColor3 = if isSelected then win.CurrentTheme.Text else win.CurrentTheme.InactiveText
						nameTxt.TextSize = 11
						nameTxt.TextXAlignment = Enum.TextXAlignment.Left
						nameTxt.Parent = itemBtn

						table.insert(rowEntries, {
							name = tName,
							btn = itemBtn,
							bottomLine = bottomLine,
							bottomGlow = bottomGlow,
							nameTxt = nameTxt,
						})

						itemBtn.MouseButton1Click:Connect(function()
							selectedMap[tName] = not selectedMap[tName]
							refreshTargetRows()
							if cfg.Callback then
								cfg.Callback(selectedMap)
							end
							win:ScheduleAutoSave()
						end)
					end
				end

				populateTargets(cfg.InitialTargets)
				win:OnThemeChanged(refreshTargetRows)

				if not cfg.NoSave then
					registerControl(flag, function() return selectedMap end, function(savedMap)
						if type(savedMap) == "table" then
							for k, v in pairs(savedMap) do
								if selectedMap[k] ~= nil then
									selectedMap[k] = v
								end
							end
							refreshTargetRows()
							if cfg.Callback then
								cfg.Callback(selectedMap)
							end
						end
					end, defaultMap)
				end

				return {
					Refresh = populateTargets,
					GetSelected = function()
						return selectedMap
					end,
				}
			end

			function sectionObj:AddGroup(groupTitle)
				local groupFrame = Instance.new("Frame")
				groupFrame.Name = (groupTitle or "Group") .. "Group"
				groupFrame.Size = UDim2.new(1, 0, 0, 0)
				groupFrame.AutomaticSize = Enum.AutomaticSize.Y
				groupFrame.BackgroundColor3 = win.CurrentTheme.Background
				groupFrame.BorderSizePixel = 0
				groupFrame.Parent = sectionBody
				local groupStroke = createStroke(groupFrame, 1, win.CurrentTheme.Stroke, 0)
				win:BindTheme(groupFrame, "BackgroundColor3", "Background")
				win:BindTheme(groupStroke, "Color", "Stroke")
				win:BindGlass(groupFrame, 0.08, groupStroke, true, false)

				local groupPad = Instance.new("UIPadding")
				groupPad.PaddingLeft = UDim.new(0, 7)
				groupPad.PaddingRight = UDim.new(0, 7)
				groupPad.PaddingTop = UDim.new(0, 6)
				groupPad.PaddingBottom = UDim.new(0, 7)
				groupPad.Parent = groupFrame

				local groupLayout = Instance.new("UIListLayout")
				groupLayout.Padding = UDim.new(0, 6)
				groupLayout.SortOrder = Enum.SortOrder.LayoutOrder
				groupLayout.Parent = groupFrame

				if groupTitle and groupTitle ~= "" then
					local titleRow = Instance.new("Frame")
					titleRow.Size = UDim2.new(1, 0, 0, 15)
					titleRow.BackgroundTransparency = 1
					titleRow.BorderSizePixel = 0
					titleRow.LayoutOrder = 0
					titleRow.Parent = groupFrame

					local gTitle = Instance.new("TextLabel")
					gTitle.Size = UDim2.new(1, 0, 1, -2)
					gTitle.BackgroundTransparency = 1
					gTitle.BorderSizePixel = 0
					gTitle.FontFace = Library.Font
					gTitle.Text = groupTitle
					gTitle.TextColor3 = win.CurrentTheme.SubText
					gTitle.TextSize = 11
					gTitle.TextXAlignment = Enum.TextXAlignment.Left
					gTitle.Parent = titleRow
					win:BindTheme(gTitle, "TextColor3", "SubText")

					local gDiv = Instance.new("Frame")
					gDiv.Size = UDim2.new(1, 0, 0, 1)
					gDiv.Position = UDim2.new(0, 0, 1, -1)
					gDiv.BackgroundColor3 = win.CurrentTheme.Stroke
					gDiv.BackgroundTransparency = 0.45
					gDiv.BorderSizePixel = 0
					gDiv.Parent = titleRow
					win:BindTheme(gDiv, "BackgroundColor3", "Stroke")
				end

				local groupObj = { Frame = groupFrame }
				for methodName, fn in pairs(sectionObj) do
					if type(fn) == "function" and string.sub(methodName, 1, 3) == "Add" and methodName ~= "AddGroup" then
						groupObj[methodName] = function(_, cfg)
							local prev = activeContainer
							activeContainer = groupFrame
							local ok, res = pcall(fn, sectionObj, cfg)
							activeContainer = prev
							if not ok then
								error(res)
							end
							return res
						end
					end
				end

				return groupObj
			end

			for methodName, builderFn in pairs(Library.CustomElements) do
				sectionObj[methodName] = function(selfRef, cfg)
					return builderFn(selfRef, cfg, win)
				end
			end

			return sectionObj
		end

		return tabObj
	end

	local SettingsTab = windowObj:AddTab("Settings", "rbxassetid://11932591062")
	SettingsTab.Button.LayoutOrder = 99999
	windowObj.SettingsTabIcon = SettingsTab.Icon
	if SettingsTab.Icon then
		SettingsTab.Icon.ImageColor3 = windowObj.SettingsIconColor
	end

	local themeSec = SettingsTab:AddSection("appearance", "left", true)
	themeSec:AddDropdown({
		Name = "preset theme",
		Options = { "Dark", "Midnight", "Light", "Ocean", "Rose" },
		Default = initialTheme,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetTheme(choice)
		end,
	})
	themeSec:AddColorBox({
		Name = "custom accent",
		Default = activeTheme.Accent,
		NoSave = true,
		Callback = function(color)
			windowObj:SetAccent(color)
		end,
	})
	local rgbToggle
	local gradientToggle
	rgbToggle = themeSec:AddToggle({
		Name = "rgb accent",
		Default = windowObj.RGBEnabled,
		NoSave = true,
		Callback = function(state)
			windowObj.RGBEnabled = state
			if state and windowObj.GradientEnabled and gradientToggle then
				gradientToggle.Set(false)
			end
			windowObj:ScheduleAutoSave()
		end,
	})
	gradientToggle = themeSec:AddToggle({
		Name = "gradient accent",
		Default = windowObj.GradientEnabled,
		NoSave = true,
		Callback = function(state)
			if state and windowObj.RGBEnabled and rgbToggle then
				rgbToggle.Set(false)
			end
			windowObj:SetGradientEnabled(state)
		end,
	})
	themeSec:AddDropdown({
		Name = "gradient palette",
		Options = GradientPaletteOrder,
		Default = windowObj.GradientPalette,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetGradientPalette(choice)
			if not windowObj.IsLoadingConfig and not windowObj.GradientEnabled and gradientToggle then
				gradientToggle.Set(true)
			end
		end,
	})
	themeSec:AddDropdown({
		Name = "gradient style",
		Options = GradientStyleOptions,
		Default = windowObj.GradientStyle,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetGradientStyle(choice)
		end,
	})
	themeSec:AddSlider({
		Name = "gradient speed",
		Min = 0.2,
		Max = 3,
		Step = 0.1,
		Default = windowObj.GradientSpeed,
		Unit = "x",
		NoSave = true,
		Callback = function(val)
			windowObj:SetGradientSpeed(val)
		end,
	})
	themeSec:AddDropdown({
		Name = "notification position",
		Options = { "TopRight", "TopLeft", "BottomRight", "BottomLeft", "BottomCenter" },
		Default = windowObj.NotificationPosition,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetNotificationPosition(choice)
		end,
	})
	themeSec:AddButton({
		Name = "test notification",
		Callback = function()
			windowObj:Notify({
				Title = "nocturne",
				Description = "notification positioned at " .. windowObj.NotificationPosition,
				Duration = 3,
			})
		end,
	})
	themeSec:AddDivider()
	local bgUrlBox = themeSec:AddTextbox({
		Name = "background url / file",
		Default = windowObj.BackgroundImage,
		Placeholder = "put in link",
		NoSave = true,
	})
	themeSec:AddButton({
		Name = "apply background",
		Callback = function()
			windowObj:SetBackgroundImage(bgUrlBox.Get())
		end,
	})
	themeSec:AddButton({
		Name = "clear background",
		Callback = function()
			bgUrlBox.Set("")
			windowObj:SetBackgroundImage("")
		end,
	})
	themeSec:AddSlider({
		Name = "bg image opacity",
		Min = 0,
		Max = 100,
		Step = 5,
		Default = windowObj.BackgroundOpacity,
		Unit = "%",
		NoSave = true,
		Callback = function(val)
			windowObj:SetBackgroundOpacity(val)
			windowObj:ScheduleAutoSave()
		end,
	})
	themeSec:AddSlider({
		Name = "bg contrast",
		Min = 0,
		Max = 100,
		Step = 5,
		Default = windowObj.BackgroundContrast,
		Unit = "%",
		NoSave = true,
		Callback = function(val)
			windowObj:SetBackgroundContrast(val)
			windowObj:ScheduleAutoSave()
		end,
	})
	themeSec:AddToggle({
		Name = "glassy acrylic",
		Default = windowObj.GlassEnabled,
		NoSave = true,
		Callback = function(state)
			windowObj:SetGlassEnabled(state)
		end,
	})
	themeSec:AddSlider({
		Name = "glass transparency",
		Min = 10,
		Max = 85,
		Step = 5,
		Default = windowObj.GlassTransparency,
		Unit = "%",
		NoSave = true,
		Callback = function(val)
			windowObj:SetGlassTransparency(val)
		end,
	})

	local cfgSec = SettingsTab:AddSection("configs", "left", true)
	local cfgNameBox = cfgSec:AddTextbox({
		Name = "config name",
		Default = windowObj.ConfigName,
		Placeholder = "default",
		NoSave = true,
		Callback = function(txt)
			if txt ~= "" then
				windowObj.ConfigName = txt
			end
		end,
	})
	cfgSec:AddButton({
		Name = "save config",
		Callback = function()
			local targetName = cfgNameBox.Get()
			if targetName == "" then
				targetName = "default"
			end
			windowObj:SaveConfig(targetName)
			windowObj:Notify({
				Title = "config",
				Description = "saved " .. targetName,
				Duration = 2.5,
			})
		end,
	})
	cfgSec:AddButton({
		Name = "load config",
		Callback = function()
			local targetName = cfgNameBox.Get()
			if targetName == "" then
				targetName = "default"
			end
			local ok = windowObj:LoadConfig(targetName)
			windowObj:Notify({
				Title = "config",
				Description = if ok then ("loaded " .. targetName) else ("not found: " .. targetName),
				Duration = 2.5,
			})
		end,
	})
	cfgSec:AddButton({
		Name = "reset to default",
		Callback = function()
			windowObj:ResetConfig()
		end,
	})
	cfgSec:AddToggle({
		Name = "auto save",
		Default = windowObj.AutoSave,
		NoSave = true,
		Callback = function(state)
			windowObj.AutoSave = state
			if state then
				windowObj:ScheduleAutoSave()
			end
		end,
	})

	local uiSec = SettingsTab:AddSection("interface and glow", "right", true)
	uiSec:AddToggle({
		Name = "tab indicator glow",
		Default = windowObj.TabIndicatorGlowEnabled,
		Color = activeTheme.Accent,
		NoSave = true,
		Callback = function(state)
			windowObj.TabIndicatorGlowEnabled = state
			tabIndicatorShadow.Enabled = state
			windowObj:ScheduleAutoSave()
		end,
		ColorCallback = function(c)
			tabIndicatorShadow.Color = c
		end,
	})
	uiSec:AddToggle({
		Name = "checkbox glow",
		Default = windowObj.ToggleGlowEnabled,
		NoSave = true,
		Callback = function(state)
			windowObj.ToggleGlowEnabled = state
			for _, item in ipairs(windowObj.ToggleShadows) do
				if item.shadow and item.shadow.Parent then
					item.shadow.Enabled = state and item.getState()
				end
			end
			windowObj:ScheduleAutoSave()
		end,
	})
	uiSec:AddToggle({
		Name = "groupbox top glow",
		Default = windowObj.GroupAccentGlow,
		NoSave = true,
		Callback = function(state)
			windowObj.GroupAccentGlow = state
			for _, sh in ipairs(windowObj.SectionShadows) do
				if sh and sh.Parent then
					sh.Enabled = state
				end
			end
			windowObj:ScheduleAutoSave()
		end,
	})
	uiSec:AddColorBox({
		Name = "settings icon color",
		Default = windowObj.SettingsIconColor,
		NoSave = true,
		Callback = function(c)
			windowObj.SettingsIconColor = c
			if windowObj.SettingsTabIcon then
				windowObj.SettingsTabIcon.ImageColor3 = c
			end
			windowObj:ScheduleAutoSave()
		end,
	})
	uiSec:AddDropdown({
		Name = "tab bar position",
		Options = { "Top", "Left", "Left Rotated" },
		Default = windowObj.TabPosition,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetTabPosition(choice)
		end,
	})
	uiSec:AddToggle({
		Name = "allow detach sections",
		Default = windowObj.AllowDetach,
		NoSave = true,
		Callback = function(state)
			windowObj.AllowDetach = state
			windowObj:ScheduleAutoSave()
		end,
	})
	uiSec:AddDropdown({
		Name = "border offset style",
		Options = { "Triple Offset", "Double Crisp", "Minimal Hairline" },
		Default = windowObj.BorderStyle,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetBorderStyle(choice)
		end,
	})
	uiSec:AddDropdown({
		Name = "drag effect",
		Options = { "Normal", "Collapse", "Fade" },
		Default = windowObj.DragEffect,
		NoSave = true,
		Callback = function(choice)
			windowObj:SetDragEffect(choice)
		end,
	})
	uiSec:AddKeybind({
		Name = "ui toggle key",
		Default = windowObj.ToggleKey,
		NoSave = true,
		ChangedCallback = function(newKey)
			windowObj.ToggleKey = newKey
			windowObj:ScheduleAutoSave()
		end,
	})
	uiSec:AddToggle({
		Name = "ui toggle button",
		Default = windowObj.ToggleButtonVisible,
		NoSave = true,
		Callback = function(state)
			windowObj:SetToggleButtonVisible(state)
		end,
	})

	if windowObj.TabPosition ~= "Top" then
		windowObj:ApplyTabPosition(windowObj.TabPosition)
	end

	if not skipIntro then
		windowObj._loadStart = os.clock()
		windowObj._keyStatus = "Pending"
		windowObj._splashFinished = false
		task.spawn(function()
			local useKeySystem = options.SkipKeySystem ~= true
			local splashW = if useKeySystem then 252 else 180
			local splashH = if useKeySystem then 258 else 172

			local splashFrame = Instance.new("CanvasGroup")
			splashFrame.Name = "NocturneSplash"
			splashFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			splashFrame.Size = UDim2.fromOffset(splashW, 0)
			splashFrame.Position = UDim2.fromScale(0.5, 0.5)
			splashFrame.BackgroundColor3 = activeTheme.Background
			splashFrame.BorderSizePixel = 0
			splashFrame.GroupTransparency = 1
			splashFrame.ZIndex = 100
			splashFrame.Parent = screenGui

			createStroke(splashFrame, 1, activeTheme.Stroke, 0)
			createShadow(splashFrame, {
				BlurRadius = 22,
				Color = Color3.fromRGB(0, 0, 0),
				Spread = UDim2.fromOffset(3, 3),
				Offset = UDim2.fromOffset(0, 4),
				Transparency = 0.5,
				ShowBehindParent = true,
				ZIndex = -1,
			})

			local splashTop = Instance.new("Frame")
			splashTop.Size = UDim2.new(1, 0, 0, 1)
			splashTop.BackgroundColor3 = activeTheme.Accent
			splashTop.BorderSizePixel = 0
			splashTop.ZIndex = 102
			splashTop.Parent = splashFrame

			local starImg = Instance.new("ImageLabel")
			starImg.AnchorPoint = Vector2.new(0.5, 0.5)
			starImg.Size = UDim2.fromOffset(64, 64)
			starImg.Position = UDim2.new(0.5, 0, 0, 50)
			starImg.BackgroundTransparency = 1
			starImg.Image = "rbxassetid://109353895321543"
			starImg.ImageColor3 = activeTheme.Accent
			starImg.ZIndex = 102
			starImg.Parent = splashFrame

			local splashTitle = Instance.new("TextLabel")
			splashTitle.Size = UDim2.new(1, -16, 0, 20)
			splashTitle.Position = UDim2.new(0, 8, 0, 96)
			splashTitle.BackgroundTransparency = 1
			splashTitle.FontFace = Library.Font
			splashTitle.Text = "Nocturne"
			splashTitle.TextColor3 = activeTheme.Text
			splashTitle.TextSize = 16
			splashTitle.ZIndex = 102
			splashTitle.Parent = splashFrame

			local splashSub = Instance.new("TextLabel")
			splashSub.Size = UDim2.new(1, -16, 0, 14)
			splashSub.Position = UDim2.new(0, 8, 0, 118)
			splashSub.BackgroundTransparency = 1
			splashSub.FontFace = Library.Font
			splashSub.Text = "By Wornout"
			splashSub.TextColor3 = activeTheme.SubText
			splashSub.TextSize = 11
			splashSub.ZIndex = 102
			splashSub.Parent = splashFrame

			local keyBox = nil
			local submitBtn = nil
			local getScriptBtn = nil
			if useKeySystem then
				local isZhd = (game.PlaceId == 138014591158268)

				local warnLbl = Instance.new("TextLabel")
				warnLbl.Size = UDim2.new(1, -24, 0, 26)
				warnLbl.Position = UDim2.new(0, 12, 0, 136)
				warnLbl.BackgroundTransparency = 1
				warnLbl.FontFace = Library.Font
				warnLbl.Text = "This was made for ZHD and might break outside of ZeeHood."
				warnLbl.TextColor3 = activeTheme.SubText
				warnLbl.TextSize = 10
				warnLbl.TextWrapped = true
				warnLbl.ZIndex = 102
				warnLbl.Parent = splashFrame

				local statusLbl = Instance.new("TextLabel")
				statusLbl.Size = UDim2.new(1, -24, 0, 16)
				statusLbl.Position = UDim2.new(0, 12, 0, 166)
				statusLbl.BackgroundTransparency = 1
				statusLbl.FontFace = Library.Font
				statusLbl.Text = if isZhd
					then "ZeeHood detected: Successful"
					else ("Not in ZHD (PlaceId: " .. tostring(game.PlaceId) .. ")")
				statusLbl.TextColor3 = if isZhd
					then Color3.fromRGB(235, 60, 60)
					else Color3.fromRGB(255, 100, 90)
				statusLbl.TextSize = 10
				statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
				statusLbl.ZIndex = 102
				statusLbl.Parent = splashFrame

				keyBox = Instance.new("TextBox")
				keyBox.Size = UDim2.new(1, -24, 0, 22)
				keyBox.Position = UDim2.new(0, 12, 1, -64)
				keyBox.BackgroundColor3 = activeTheme.Tertiary
				keyBox.BorderSizePixel = 0
				keyBox.FontFace = Library.Font
				keyBox.Text = ""
				keyBox.PlaceholderText = "enter any key..."
				keyBox.PlaceholderColor3 = activeTheme.SubText
				keyBox.TextColor3 = activeTheme.Text
				keyBox.TextSize = 11
				keyBox.ClearTextOnFocus = false
				keyBox.ZIndex = 102
				keyBox.Parent = splashFrame
				createStroke(keyBox, 1, activeTheme.Stroke, 0)

				getScriptBtn = Instance.new("TextButton")
				getScriptBtn.Size = UDim2.new(0.5, -15, 0, 22)
				getScriptBtn.Position = UDim2.new(0, 12, 1, -34)
				getScriptBtn.BackgroundColor3 = activeTheme.Tertiary
				getScriptBtn.BorderSizePixel = 0
				getScriptBtn.FontFace = Library.Font
				getScriptBtn.Text = "GET SCRIPT"
				getScriptBtn.TextColor3 = activeTheme.SubText
				getScriptBtn.TextSize = 10
				getScriptBtn.AutoButtonColor = false
				getScriptBtn.ZIndex = 102
				getScriptBtn.Parent = splashFrame
				createStroke(getScriptBtn, 1, activeTheme.Stroke, 0)

				submitBtn = Instance.new("TextButton")
				submitBtn.Size = UDim2.new(0.5, -15, 0, 22)
				submitBtn.Position = UDim2.new(0.5, 3, 1, -34)
				submitBtn.BackgroundColor3 = activeTheme.Tertiary
				submitBtn.BorderSizePixel = 0
				submitBtn.FontFace = Library.Font
				submitBtn.Text = "CONTINUE"
				submitBtn.TextColor3 = Color3.fromRGB(235, 60, 60)
				submitBtn.TextSize = 10
				submitBtn.AutoButtonColor = false
				submitBtn.ZIndex = 102
				submitBtn.Parent = splashFrame
				createStroke(submitBtn, 1, activeTheme.Stroke, 0)
			end

			TweenService:Create(splashFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(splashW, splashH),
				GroupTransparency = 0,
			}):Play()

			if useKeySystem and keyBox then
				local unlocked = false
				local conn
				local function tryUnlock()
					if unlocked then
						return
					end
					if options.KeyValidator then
						local ok = options.KeyValidator(keyBox.Text)
						if ok then
							windowObj._keyStatus = if keyBox.Text ~= "" then ("Yes (" .. keyBox.Text .. ")") else "Yes"
							unlocked = true
							if conn then
								conn:Disconnect()
							end
						else
							keyBox.Text = ""
							keyBox.PlaceholderText = "invalid key..."
						end
					else
						windowObj._keyStatus = if keyBox.Text ~= "" then ("Yes (" .. keyBox.Text .. ")") else "No (Empty)"
						unlocked = true
						if conn then
							conn:Disconnect()
						end
					end
				end
				conn = keyBox.FocusLost:Connect(function(enterPressed)
					if enterPressed then
						tryUnlock()
					end
				end)
				if submitBtn then
					submitBtn.MouseButton1Click:Connect(tryUnlock)
				end
				if getScriptBtn then
					getScriptBtn.MouseButton1Click:Connect(function()
						keyBox.Text = "ZHD-FREE"
						keyBox.PlaceholderText = "any key works for now"
					end)
				end
				repeat
					task.wait(0.05)
				until unlocked
			else
				windowObj._keyStatus = "Skipped"
				task.wait(1.35)
			end
			windowObj._splashFinished = true

			local outSplash = TweenService:Create(splashFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(splashW, 0),
				GroupTransparency = 1,
			})
			outSplash:Play()
			outSplash.Completed:Wait()
			splashFrame:Destroy()

			mainFrame.Visible = true
			mainFrame.Size = UDim2.fromOffset(width, 0)
			mainFrame.GroupTransparency = 1
			TweenService:Create(mainFrame, WINDOW_TWEEN, {
				Size = UDim2.fromOffset(width, height),
				GroupTransparency = 0,
			}):Play()
		end)
	end

	Library._activeWindow = windowObj
	return windowObj
end

function Library:Notify(cfg)
	if self._activeWindow and self._activeWindow.Notify then
		self._activeWindow:Notify(cfg)
	end
end

if type(_G.NocZeeCleanup) == "function" then
	pcall(_G.NocZeeCleanup)
end

scriptConns = {}
