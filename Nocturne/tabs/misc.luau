miscTab = Window:AddTab("misc")

	local function isPlayerModelDescendant(inst)
		local plrsFolder = workspace:FindFirstChild("Players")
		if plrsFolder and inst:IsDescendantOf(plrsFolder) then
			return true
		end
		local cur = inst
		while cur and cur ~= workspace do
			if cur:IsA("Model") and Players:GetPlayerFromCharacter(cur) then
				return true
			end
			cur = cur.Parent
		end
		return false
	end

	do
	local perfSec = miscTab:AddSection("performance & fps", "left")
	local fpsGroup = perfSec:AddGroup("fps & textures")

	local fpsBoostEnabled = false
	local noTexturesEnabled = false
	local antiLagSpikesEnabled = false
	local savedLighting = nil
	local savedTerrain = nil
	local savedQuality = nil
	local origPartProps = setmetatable({}, { __mode = "k" })
	local origTexProps = setmetatable({}, { __mode = "k" })
	local origFxProps = setmetatable({}, { __mode = "k" })

	local function optimizeInstance(inst)
		if isPlayerModelDescendant(inst) then
			return
		end
		if (fpsBoostEnabled or noTexturesEnabled) and inst:IsA("BasePart") then
			if not origPartProps[inst] then
				origPartProps[inst] = {
					Material = inst.Material,
					CastShadow = inst.CastShadow,
					Reflectance = inst.Reflectance,
				}
			end
			if fpsBoostEnabled then
				inst.CastShadow = false
				inst.Reflectance = 0
			end
			if noTexturesEnabled or fpsBoostEnabled then
				inst.Material = Enum.Material.SmoothPlastic
			end
		elseif (fpsBoostEnabled or noTexturesEnabled) and (inst:IsA("Decal") or inst:IsA("Texture")) then
			if not origTexProps[inst] then
				origTexProps[inst] = inst.Transparency
			end
			inst.Transparency = 1
		elseif (fpsBoostEnabled or antiLagSpikesEnabled) and (inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles")) then
			if not origFxProps[inst] then
				origFxProps[inst] = inst.Enabled
			end
			inst.Enabled = false
		elseif (fpsBoostEnabled or antiLagSpikesEnabled) and inst:IsA("Explosion") then
			inst.Visible = false
		end
	end

	local function restoreMapVisuals()
		if not fpsBoostEnabled and not noTexturesEnabled then
			for part, d in pairs(origPartProps) do
				if part and part.Parent then
					part.Material = d.Material
					part.CastShadow = d.CastShadow
					part.Reflectance = d.Reflectance
				end
				origPartProps[part] = nil
			end
			for tex, tr in pairs(origTexProps) do
				if tex and tex.Parent then
					tex.Transparency = tr
				end
				origTexProps[tex] = nil
			end
		end
		if not fpsBoostEnabled and not antiLagSpikesEnabled then
			for fx, en in pairs(origFxProps) do
				if fx and fx.Parent then
					fx.Enabled = en
				end
				origFxProps[fx] = nil
			end
		end
	end

	local function applyLightingBoost(enable)
		if enable then
			if not savedLighting then
				savedLighting = {
					GlobalShadows = Lighting.GlobalShadows,
					FogEnd = Lighting.FogEnd,
					ShadowSoftness = Lighting.ShadowSoftness,
					Effects = {},
				}
				for _, child in ipairs(Lighting:GetChildren()) do
					if child:IsA("PostEffect") then
						savedLighting.Effects[child] = child.Enabled
						child.Enabled = false
					end
				end
			end
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 100000
			Lighting.ShadowSoftness = 0
			pcall(function()
				local terrain = workspace:FindFirstChildOfClass("Terrain")
				if terrain then
					if not savedTerrain then
						savedTerrain = {
							WaterWaveSize = terrain.WaterWaveSize,
							WaterWaveSpeed = terrain.WaterWaveSpeed,
							WaterReflectance = terrain.WaterReflectance,
							WaterTransparency = terrain.WaterTransparency,
						}
					end
					terrain.WaterWaveSize = 0
					terrain.WaterWaveSpeed = 0
					terrain.WaterReflectance = 0
					terrain.WaterTransparency = 0
				end
			end)
			pcall(function()
				local r = settings().Rendering
				if not savedQuality then
					savedQuality = r.QualityLevel
				end
				r.QualityLevel = Enum.QualityLevel.Level01
			end)
		else
			if savedLighting then
				Lighting.GlobalShadows = savedLighting.GlobalShadows
				Lighting.FogEnd = savedLighting.FogEnd
				Lighting.ShadowSoftness = savedLighting.ShadowSoftness
				for eff, en in pairs(savedLighting.Effects) do
					if eff and eff.Parent then
						eff.Enabled = en
					end
				end
				savedLighting = nil
			end
			if savedTerrain then
				pcall(function()
					local terrain = workspace:FindFirstChildOfClass("Terrain")
					if terrain then
						terrain.WaterWaveSize = savedTerrain.WaterWaveSize
						terrain.WaterWaveSpeed = savedTerrain.WaterWaveSpeed
						terrain.WaterReflectance = savedTerrain.WaterReflectance
						terrain.WaterTransparency = savedTerrain.WaterTransparency
					end
				end)
				savedTerrain = nil
			end
			if savedQuality then
				pcall(function()
					settings().Rendering.QualityLevel = savedQuality
				end)
				savedQuality = nil
			end
		end
	end

	local scanToken = 0
	local function runChunkedWorkspaceOptimize()
		scanToken += 1
		local myToken = scanToken
		task.spawn(function()
			local descs = workspace:GetDescendants()
			for i, inst in ipairs(descs) do
				if myToken ~= scanToken or (not fpsBoostEnabled and not noTexturesEnabled and not antiLagSpikesEnabled) then
					return
				end
				optimizeInstance(inst)
				if i % 400 == 0 then
					RunService.Heartbeat:Wait()
				end
			end
		end)
	end

	trackConn(workspace.DescendantAdded:Connect(function(inst)
		if fpsBoostEnabled or noTexturesEnabled or antiLagSpikesEnabled then
			task.defer(optimizeInstance, inst)
		end
	end))

	fpsGroup:AddToggle({
		Name = "fps booster",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			fpsBoostEnabled = v
			applyLightingBoost(v)
			if v then
				runChunkedWorkspaceOptimize()
			else
				scanToken += 1
				restoreMapVisuals()
			end
		end,
	})

	fpsGroup:AddToggle({
		Name = "potato textures",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			noTexturesEnabled = v
			if v then
				runChunkedWorkspaceOptimize()
			else
				scanToken += 1
				restoreMapVisuals()
			end
		end,
	})

	fpsGroup:AddToggle({
		Name = "anti lag spikes",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			antiLagSpikesEnabled = v
			if v then
				runChunkedWorkspaceOptimize()
				pcall(function()
					local ign = workspace:FindFirstChild("Ignored")
					local be = ign and ign:FindFirstChild("BulletEffects")
					if be then
						for _, c in ipairs(be:GetChildren()) do
							if c:IsA("BasePart") then
								c.CastShadow = false
							end
						end
					end
				end)
			else
				scanToken += 1
				restoreMapVisuals()
			end
		end,
	})

	;(function()
	local antiLeakEnabled = false
	local antiLeakToken = 0
	local antiLeakDisabledScripts = setmetatable({}, { __mode = "k" })
	local antiLeakScriptList = {
		GameplayReplay = true,
		ChristmasClient = true,
		KeyHints = true,
		RankedSpectator = true,
	}
	local antiLeakUnbindSteps = {
		"GameplayReplayRecord",
		"GameplayReplayCamera",
		"WinterSnow",
	}
	local antiLeakUnbindVR = {
		"NexusVRCharacterModelUpdate",
		"EnigmaCustomMovement",
		"NexusVRCharacterModel_MoveCursorWorkaround",
	}

	local function pruneLeakConnections()
		if type(getconnections) ~= "function" then
			return
		end
		for _, signal in ipairs({ RunService.RenderStepped, RunService.Heartbeat, RunService.Stepped }) do
			local ok, list = pcall(getconnections, signal)
			if ok and type(list) == "table" then
				for _, conn in ipairs(list) do
					pcall(function()
						if not conn.Connected then
							return
						end
						local fn = conn.Function
						if type(fn) ~= "function" then
							return
						end
						local env = getfenv(fn)
						local src = env and rawget(env, "script")
						if typeof(src) == "Instance" then
							local isDead = src.Parent == nil
							local isDisabled = (src:IsA("LocalScript") or src:IsA("Script")) and src.Disabled
							local isBlacklisted = antiLeakScriptList[src.Name] == true
							if isDead or isDisabled or isBlacklisted then
								conn:Disconnect()
							end
						end
					end)
				end
			end
		end
	end

	local function disableLeakScript(inst)
		if inst and (inst:IsA("LocalScript") or inst:IsA("Script")) and not inst.Disabled then
			pcall(function()
				inst.Disabled = true
				antiLeakDisabledScripts[inst] = true
			end)
		end
	end

	local function cleanLeakInstance(obj)
		if not antiLeakEnabled then
			return
		end
		if obj:IsA("Attachment") and obj.Name == "WinterBreath" then
			pcall(function()
				obj:Destroy()
			end)
		elseif obj:IsA("Sound") and obj.Name == "Sound" and not obj.Looped then
			if obj.Parent and (obj.Parent:IsA("BasePart") or obj.Parent:IsA("Attachment")) then
				obj.Ended:Once(function()
					pcall(function()
						obj:Destroy()
					end)
				end)
			end
		end
	end

	local ps = lp:FindFirstChild("PlayerScripts")
	if ps then
		trackConn(ps.ChildAdded:Connect(function(child)
			if antiLeakEnabled and antiLeakScriptList[child.Name] then
				task.defer(disableLeakScript, child)
			end
		end))
	end

	trackConn(lp.CharacterAdded:Connect(function()
		if antiLeakEnabled then
			task.delay(1, pruneLeakConnections)
		end
	end))

	trackConn(workspace.DescendantAdded:Connect(function(inst)
		if antiLeakEnabled then
			cleanLeakInstance(inst)
		end
	end))

	fpsGroup:AddToggle({
		Name = "anti memory leak",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			antiLeakEnabled = v
			antiLeakToken += 1
			local myToken = antiLeakToken
			if v then
				local playerScripts = lp:FindFirstChild("PlayerScripts")
				if playerScripts then
					for name in pairs(antiLeakScriptList) do
						local target = playerScripts:FindFirstChild(name)
						if target then
							disableLeakScript(target)
						end
					end
				end
				for _, bindName in ipairs(antiLeakUnbindSteps) do
					pcall(function()
						RunService:UnbindFromRenderStep(bindName)
					end)
				end
				if not UserInputService.VREnabled then
					for _, bindName in ipairs(antiLeakUnbindVR) do
						pcall(function()
							RunService:UnbindFromRenderStep(bindName)
						end)
					end
				end
				pruneLeakConnections()
				task.spawn(function()
					while antiLeakEnabled and antiLeakToken == myToken do
						task.wait(10)
						if not antiLeakEnabled or antiLeakToken ~= myToken then
							break
						end
						pruneLeakConnections()
					end
				end)
			else
				for inst in pairs(antiLeakDisabledScripts) do
					if inst and inst.Parent then
						pcall(function()
							inst.Disabled = false
						end)
					end
					antiLeakDisabledScripts[inst] = nil
				end
			end
		end,
	})
	end)()

	if typeof(setfpscap) == "function" then
		fpsGroup:AddSlider({
			Name = "fps cap (999 = uncap)",
			Min = 30,
			Max = 999,
			Step = 10,
			Default = 240,
			Callback = function(v)
				pcall(setfpscap, v)
			end,
		})
	end

	fpsGroup:AddLabel({
		Text = "Lowers shadows, textures, water & particles without freezing",
	})
	end

	do
	local qolSec = miscTab:AddSection("qol & misc", "right")
	local qolGroup = qolSec:AddGroup("utilities")

	local antiAfkEnabled = true
	trackConn(lp.Idled:Connect(function()
		if antiAfkEnabled then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))

	qolGroup:AddToggle({
		Name = "anti afk",
		Default = true,
		Callback = function(v)
			antiAfkEnabled = v
		end,
	})

	;(function()
	local repeatLastCmdEnabled = false
	trackConn(UserInputService.InputBegan:Connect(function(input, gp)
		if not repeatLastCmdEnabled or gp or UserInputService:GetFocusedTextBox() then
			return
		end
		if input.KeyCode == Enum.KeyCode.RightAlt then
			Window:RepeatLastCommand()
		end
	end))

	qolGroup:AddToggle({
		Name = "repeat last cmd [ralt]",
		Default = false,
		Callback = function(v)
			repeatLastCmdEnabled = v
		end,
	})
	end)()

	;(function()
	local ZHD_GROUP_ID = 637891611
	local antiModEnabled = true
	local activePrompt = nil
	local alertedUserIds = {}

	local function closePrompt()
		if activePrompt and activePrompt.Parent then
			activePrompt:Destroy()
		end
		activePrompt = nil
	end

	local function showStaffPrompt(player, rank, role)
		closePrompt()
		if not Window.ScreenGui or not Window.ScreenGui.Parent then
			return
		end
		local theme = Window.CurrentTheme
		local modal = Instance.new("Frame")
		modal.Name = "StaffAlertPrompt"
		modal.Size = UDim2.fromOffset(340, 132)
		modal.AnchorPoint = Vector2.new(0.5, 0.5)
		modal.Position = UDim2.fromScale(0.5, 0.5)
		modal.BackgroundColor3 = theme.Secondary
		modal.BorderSizePixel = 0
		modal.ZIndex = 120
		modal.Parent = Window.ScreenGui
		Window:BindTheme(modal, "BackgroundColor3", "Secondary")

		local stroke = Instance.new("UIStroke")
		stroke.Color = theme.Stroke
		stroke.Thickness = 1
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = modal
		Window:BindTheme(stroke, "Color", "Stroke")

		local accentBar = Instance.new("Frame")
		accentBar.Size = UDim2.new(1, 0, 0, 2)
		accentBar.BackgroundColor3 = theme.Accent
		accentBar.BorderSizePixel = 0
		accentBar.ZIndex = 122
		accentBar.Parent = modal
		Window:BindTheme(accentBar, "BackgroundColor3", "Accent")

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(1, -20, 0, 22)
		titleLbl.Position = UDim2.fromOffset(10, 8)
		titleLbl.BackgroundTransparency = 1
		titleLbl.FontFace = Library.Font
		titleLbl.TextSize = 13
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextColor3 = theme.Accent
		titleLbl.Text = "mod / staff in training joined"
		titleLbl.ZIndex = 121
		titleLbl.Parent = modal
		Window:BindTheme(titleLbl, "TextColor3", "Accent")

		local roleName = if role and role ~= "" then role else ("Rank " .. tostring(rank))
		local bodyLbl = Instance.new("TextLabel")
		bodyLbl.Size = UDim2.new(1, -20, 0, 52)
		bodyLbl.Position = UDim2.fromOffset(10, 32)
		bodyLbl.BackgroundTransparency = 1
		bodyLbl.FontFace = Library.Font
		bodyLbl.TextSize = 11
		bodyLbl.TextWrapped = true
		bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
		bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
		bodyLbl.TextColor3 = theme.Text
		bodyLbl.Text = string.format(
			"%s (@%s) is in ZHD Entertainment as %s (Rank %d).\nLeave this server now?",
			player.DisplayName,
			player.Name,
			roleName,
			rank
		)
		bodyLbl.ZIndex = 121
		bodyLbl.Parent = modal
		Window:BindTheme(bodyLbl, "TextColor3", "Text")

		local cancelBtn = Instance.new("TextButton")
		cancelBtn.Size = UDim2.new(0.5, -14, 0, 28)
		cancelBtn.Position = UDim2.new(0, 10, 1, -38)
		cancelBtn.BackgroundColor3 = theme.Tertiary
		cancelBtn.BorderSizePixel = 0
		cancelBtn.AutoButtonColor = false
		cancelBtn.FontFace = Library.Font
		cancelBtn.TextSize = 12
		cancelBtn.TextColor3 = theme.Text
		cancelBtn.Text = "Cancel"
		cancelBtn.ZIndex = 121
		cancelBtn.Parent = modal
		Window:BindTheme(cancelBtn, "BackgroundColor3", "Tertiary")
		Window:BindTheme(cancelBtn, "TextColor3", "Text")

		local cancelStroke = Instance.new("UIStroke")
		cancelStroke.Color = theme.Stroke
		cancelStroke.Thickness = 1
		cancelStroke.Parent = cancelBtn
		Window:BindTheme(cancelStroke, "Color", "Stroke")

		local confirmBtn = Instance.new("TextButton")
		confirmBtn.Size = UDim2.new(0.5, -14, 0, 28)
		confirmBtn.Position = UDim2.new(0.5, 4, 1, -38)
		confirmBtn.BackgroundColor3 = theme.Accent
		confirmBtn.BorderSizePixel = 0
		confirmBtn.AutoButtonColor = false
		confirmBtn.FontFace = Library.Font
		confirmBtn.TextSize = 12
		confirmBtn.TextColor3 = theme.Secondary
		confirmBtn.Text = "Confirm Leave"
		confirmBtn.ZIndex = 121
		confirmBtn.Parent = modal
		Window:BindTheme(confirmBtn, "BackgroundColor3", "Accent")
		Window:BindTheme(confirmBtn, "TextColor3", "Secondary")

		cancelBtn.MouseButton1Click:Connect(function()
			closePrompt()
		end)

		confirmBtn.MouseButton1Click:Connect(function()
			closePrompt()
			pcall(function()
				game:Shutdown()
			end)
			pcall(function()
				lp:Kick("Left server: ZHD Entertainment staff detected")
			end)
		end)

		activePrompt = modal
	end

	local function checkPlayerGroupRank(player)
		if not antiModEnabled or not player or player == lp or not player.Parent then
			return
		end
		if alertedUserIds[player.UserId] then
			return
		end
		task.spawn(function()
			local okRank, rank = pcall(function()
				return player:GetRankInGroup(ZHD_GROUP_ID)
			end)
			if not okRank or type(rank) ~= "number" or rank <= 1 or not player.Parent or not antiModEnabled then
				return
			end
			if alertedUserIds[player.UserId] then
				return
			end
			alertedUserIds[player.UserId] = true
			local okRole, role = pcall(function()
				return player:GetRoleInGroup(ZHD_GROUP_ID)
			end)
			local roleStr = if okRole and type(role) == "string" and role ~= "" then role else ("Rank " .. tostring(rank))
			Library:Notify({
				Title = "staff detected",
				Content = string.format("@%s (%s) is a mod / staff in training!", player.Name, roleStr),
				Duration = 6,
			})
			showStaffPrompt(player, rank, roleStr)
		end)
	end

	trackConn(Players.PlayerAdded:Connect(checkPlayerGroupRank))
	trackConn(Players.PlayerRemoving:Connect(function(player)
		alertedUserIds[player.UserId] = nil
	end))

	for _, p in ipairs(Players:GetPlayers()) do
		checkPlayerGroupRank(p)
	end

	qolGroup:AddToggle({
		Name = "anti mod / staff",
		Default = true,
		Callback = function(v)
			antiModEnabled = v
			if v then
				for _, p in ipairs(Players:GetPlayers()) do
					checkPlayerGroupRank(p)
				end
			else
				closePrompt()
			end
		end,
	})
	end)()

	local fullbrightEnabled = false
	local fbSaved = nil
	local function setFullbright(v)
		fullbrightEnabled = v
		if v then
			if not fbSaved then
				fbSaved = {
					Brightness = Lighting.Brightness,
					ClockTime = Lighting.ClockTime,
					GlobalShadows = Lighting.GlobalShadows,
					OutdoorAmbient = Lighting.OutdoorAmbient,
				}
			end
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.GlobalShadows = false
			Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
		elseif fbSaved then
			Lighting.Brightness = fbSaved.Brightness
			Lighting.ClockTime = fbSaved.ClockTime
			Lighting.GlobalShadows = fbSaved.GlobalShadows
			Lighting.OutdoorAmbient = fbSaved.OutdoorAmbient
			fbSaved = nil
		end
	end

	trackConn(Lighting.Changed:Connect(function()
		if fullbrightEnabled then
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.GlobalShadows = false
			Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
		end
	end))

	qolGroup:AddToggle({
		Name = "fullbright",
		Default = false,
		Keybind = "NONE",
		Callback = setFullbright,
	})

	local noFogEnabled = false
	local savedFogEnd = nil
	qolGroup:AddToggle({
		Name = "no fog",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			noFogEnabled = v
			if v then
				if not savedFogEnd then
					savedFogEnd = Lighting.FogEnd
				end
				Lighting.FogEnd = 1000000
				local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
				if atmo then
					atmo.Density = 0
				end
			elseif savedFogEnd then
				Lighting.FogEnd = savedFogEnd
				savedFogEnd = nil
			end
		end,
	})

	local savedMaxZoom = lp.CameraMaxZoomDistance
	qolGroup:AddToggle({
		Name = "unlock max zoom",
		Default = false,
		Callback = function(v)
			if v then
				savedMaxZoom = lp.CameraMaxZoomDistance
				lp.CameraMaxZoomDistance = 500
			else
				lp.CameraMaxZoomDistance = savedMaxZoom or 30
			end
		end,
	})

	local autoCollectCash = false
	local lastCashAt = 0
	trackConn(RunService.Heartbeat:Connect(function()
		if not autoCollectCash then
			return
		end
		local now = os.clock()
		if now - lastCashAt < 0.25 then
			return
		end
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		local ign = workspace:FindFirstChild("Ignored")
		local drop = ign and ign:FindFirstChild("Drop")
		if not hrp or not drop then
			return
		end
		for _, item in ipairs(drop:GetChildren()) do
			if item.Name == "MoneyDrop" and item:IsA("BasePart") and (item.Position - hrp.Position).Magnitude <= 12 then
				local cd = item:FindFirstChildOfClass("ClickDetector")
				if cd then
					lastCashAt = now
					fireclickdetector(cd)
					break
				end
			end
		end
	end))

	qolGroup:AddToggle({
		Name = "auto collect cash",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			autoCollectCash = v
		end,
	})

	local serverGroup = qolSec:AddGroup("server & character")

	serverGroup:AddButton({
		Name = "respawn character",
		Callback = function()
			local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Health = 0
			end
		end,
	})

	serverGroup:AddButton({
		Name = "rejoin server",
		Callback = function()
			Library:Notify({ Title = "rejoin", Content = "rejoining current server...", Duration = 3 })
			pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
			end)
		end,
	})

	serverGroup:AddButton({
		Name = "server hop",
		Callback = function()
			Library:Notify({ Title = "server hop", Content = "finding a new server...", Duration = 3 })
			task.spawn(function()
				local ok, body = pcall(function()
					return game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")
				end)
				if not ok or type(body) ~= "string" then
					Library:Notify({ Title = "server hop", Content = "failed to fetch servers", Duration = 3 })
					return
				end
				local okDec, data = pcall(function()
					return HttpService:JSONDecode(body)
				end)
				if not okDec or type(data) ~= "table" or type(data.data) ~= "table" then
					Library:Notify({ Title = "server hop", Content = "invalid server list", Duration = 3 })
					return
				end
				for _, srv in ipairs(data.data) do
					if type(srv) == "table" and srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 0) then
						pcall(function()
							TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, lp)
						end)
						return
					end
				end
				Library:Notify({ Title = "server hop", Content = "no open servers found", Duration = 3 })
			end)
		end,
	})
	end

	;(function()
	local texSec = miscTab:AddSection("world & skybox", "left")
	local texGroup = texSec:AddGroup("acursive textures (getcustomasset)")

	local ACURSIVE_BASE = "https://raw.githubusercontent.com/questivful/Acursive/main/"
	local GRID_PRESETS = {
		["grid basic 64"] = "grids/general/grid_basic_64.png",
		["grid fine 32"] = "grids/general/grid_fine_32.png",
		["grid graph paper"] = "grids/general/grid_graph_paper.png",
		["grid diamond 64"] = "grids/general/grid_diamond_64.png",
		["grid dots 64"] = "grids/general/grid_dots_64.png",
		["grid crosses 64"] = "grids/general/grid_crosses_64.png",
		["grid large 128"] = "grids/general/grid_large_128.png",
		["grid offset tiles"] = "grids/general/grid_offset_tiles.png",
		["lego baseplate"] = "grids/lego/lego_baseplate.png",
		["lego bricks top"] = "grids/lego/lego_bricks_top.png",
		["lego studs 64"] = "grids/lego/lego_studs_64.png",
		["lego studs 32"] = "grids/lego/lego_studs_32.png",
		["lego wall side"] = "grids/lego/lego_wall_side.png",
		["mc block bevel"] = "grids/minecraft/mc_block_bevel.png",
		["mc bricks"] = "grids/minecraft/mc_bricks.png",
		["mc checker 2tone"] = "grids/minecraft/mc_checker_2tone.png",
		["mc cobble"] = "grids/minecraft/mc_cobble.png",
		["mc grass top"] = "grids/minecraft/mc_grass_top.png",
		["mc planks"] = "grids/minecraft/mc_planks.png",
		["mc stone"] = "grids/minecraft/mc_stone.png",
	}
	local gridNames = {}
	for k in pairs(GRID_PRESETS) do
		table.insert(gridNames, k)
	end
	table.sort(gridNames)

	local SKY_PRESETS = {
		"01_clear_day",
		"02_sunset",
		"03_night_moon",
		"04_space_nebula",
		"05_overcast",
		"06_aurora_night",
	}

	local function ensureAcursiveDir()
		if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
			if not isfolder("Nocturne") then
				pcall(makefolder, "Nocturne")
			end
			if not isfolder("Nocturne/acursive") then
				pcall(makefolder, "Nocturne/acursive")
			end
		end
	end

	local assetUrlCache = {}
	local function getAcursiveAsset(relPath)
		if assetUrlCache[relPath] then
			return assetUrlCache[relPath]
		end
		if typeof(getcustomasset) ~= "function" or typeof(writefile) ~= "function" then
			return nil
		end
		ensureAcursiveDir()
		local fileName = "Nocturne/acursive/" .. string.gsub(relPath, "/", "_")
		local hasFile = typeof(isfile) == "function" and isfile(fileName)
		if not hasFile then
			local ok, data = pcall(function()
				return game:HttpGet(ACURSIVE_BASE .. relPath)
			end)
			if not ok or type(data) ~= "string" or #data < 64 then
				return nil
			end
			pcall(writefile, fileName, data)
		end
		local okAsset, assetId = pcall(getcustomasset, fileName)
		if okAsset and type(assetId) == "string" and assetId ~= "" then
			assetUrlCache[relPath] = assetId
			return assetId
		end
		return nil
	end

	local selectedGrid = gridNames[1]
	local stripOldTex = true
	local customTileSize = 8
	local customTexTrans = 25
	local appliedCustomTex = {}
	local strippedOldTex = {}
	local worldTexToken = 0

	local function resetWorldTextures()
		worldTexToken += 1
		for _, t in ipairs(appliedCustomTex) do
			if t and t.Parent then
				t:Destroy()
			end
		end
		table.clear(appliedCustomTex)
		for inst, oldTr in pairs(strippedOldTex) do
			if inst and inst.Parent then
				inst.Transparency = oldTr
			end
			strippedOldTex[inst] = nil
		end
	end

	local ALL_FACES = {
		Enum.NormalId.Top,
		Enum.NormalId.Bottom,
		Enum.NormalId.Front,
		Enum.NormalId.Back,
		Enum.NormalId.Left,
		Enum.NormalId.Right,
	}

	local function applyWorldTextures()
		local rel = GRID_PRESETS[selectedGrid]
		if not rel then
			return
		end
		resetWorldTextures()
		worldTexToken += 1
		local myTok = worldTexToken
		Library:Notify({ Title = "textures", Content = "loading " .. selectedGrid .. "...", Duration = 2 })

		task.spawn(function()
			local assetId = getAcursiveAsset(rel)
			if myTok ~= worldTexToken then
				return
			end
			if not assetId then
				Library:Notify({ Title = "textures", Content = "getcustomasset / download failed", Duration = 3 })
				return
			end

			local descs = workspace:GetDescendants()
			for i, inst in ipairs(descs) do
				if myTok ~= worldTexToken then
					return
				end
				if not isPlayerModelDescendant(inst) then
					if stripOldTex and (inst:IsA("Decal") or inst:IsA("Texture")) and inst.Name ~= "NocturneCustomTex" then
						if not strippedOldTex[inst] then
							strippedOldTex[inst] = inst.Transparency
						end
						inst.Transparency = 1
					elseif inst:IsA("BasePart") and inst.Transparency < 1 then
						for _, face in ipairs(ALL_FACES) do
							local tex = Instance.new("Texture")
							tex.Name = "NocturneCustomTex"
							tex.Texture = assetId
							tex.Face = face
							tex.StudsPerTileU = customTileSize
							tex.StudsPerTileV = customTileSize
							tex.Transparency = customTexTrans / 100
							tex.Parent = inst
							table.insert(appliedCustomTex, tex)
						end
					end
				end
				if i % 250 == 0 then
					RunService.Heartbeat:Wait()
				end
			end
			Library:Notify({ Title = "textures", Content = "applied " .. selectedGrid, Duration = 2 })
		end)
	end

	texGroup:AddDropdown({
		Name = "world texture",
		Options = gridNames,
		Default = selectedGrid,
		Callback = function(v)
			selectedGrid = v
		end,
	})

	texGroup:AddToggle({
		Name = "remove old textures",
		Default = true,
		Callback = function(v)
			stripOldTex = v
		end,
	})

	texGroup:AddSlider({
		Name = "tile size",
		Min = 2,
		Max = 32,
		Step = 1,
		Default = 8,
		Callback = function(v)
			customTileSize = v
			for _, t in ipairs(appliedCustomTex) do
				if t and t.Parent then
					t.StudsPerTileU = v
					t.StudsPerTileV = v
				end
			end
		end,
	})

	texGroup:AddSlider({
		Name = "texture transparency %",
		Min = 0,
		Max = 90,
		Step = 5,
		Default = 25,
		Callback = function(v)
			customTexTrans = v
			for _, t in ipairs(appliedCustomTex) do
				if t and t.Parent then
					t.Transparency = v / 100
				end
			end
		end,
	})

	texGroup:AddButton({
		Name = "apply world texture",
		Callback = applyWorldTextures,
	})

	texGroup:AddButton({
		Name = "reset world textures",
		Callback = function()
			resetWorldTextures()
			Library:Notify({ Title = "textures", Content = "reset world textures", Duration = 2 })
		end,
	})

	local skyGroup = texSec:AddGroup("acursive skybox")
	local savedOldSkies = {}
	local customSkyObj = nil
	local skyToken = 0

	local function resetSkybox()
		skyToken += 1
		if customSkyObj and customSkyObj.Parent then
			customSkyObj:Destroy()
		end
		customSkyObj = nil
		for _, s in ipairs(savedOldSkies) do
			if s then
				s.Parent = Lighting
			end
		end
		table.clear(savedOldSkies)
	end

	local function applySkybox(skyFolder)
		resetSkybox()
		skyToken += 1
		local myTok = skyToken
		Library:Notify({ Title = "skybox", Content = "loading " .. skyFolder .. "...", Duration = 2 })

		task.spawn(function()
			local faces = { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }
			local urls = {}
			for _, f in ipairs(faces) do
				if myTok ~= skyToken then
					return
				end
				local url = getAcursiveAsset("skyboxes/" .. skyFolder .. "/" .. f .. ".png")
				if not url then
					Library:Notify({ Title = "skybox", Content = "failed loading " .. f .. ".png", Duration = 3 })
					return
				end
				urls[f] = url
			end
			if myTok ~= skyToken then
				return
			end
			for _, c in ipairs(Lighting:GetChildren()) do
				if c:IsA("Sky") and c.Name ~= "NocturneCustomSky" then
					table.insert(savedOldSkies, c)
					c.Parent = nil
				end
			end
			local sky = Instance.new("Sky")
			sky.Name = "NocturneCustomSky"
			sky.SkyboxBk = urls.Bk
			sky.SkyboxDn = urls.Dn
			sky.SkyboxFt = urls.Ft
			sky.SkyboxLf = urls.Lf
			sky.SkyboxRt = urls.Rt
			sky.SkyboxUp = urls.Up
			sky.Parent = Lighting
			customSkyObj = sky
			Library:Notify({ Title = "skybox", Content = "applied " .. skyFolder, Duration = 2 })
		end)
	end

	local selectedSky = SKY_PRESETS[1]
	skyGroup:AddDropdown({
		Name = "skybox preset",
		Options = SKY_PRESETS,
		Default = selectedSky,
		Callback = function(v)
			selectedSky = v
		end,
	})

	skyGroup:AddButton({
		Name = "apply skybox",
		Callback = function()
			applySkybox(selectedSky)
		end,
	})
