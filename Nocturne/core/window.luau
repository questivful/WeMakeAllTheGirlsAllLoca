function trackConn(conn)
	if conn then
		table.insert(scriptConns, conn)
	end
	return conn
end

resetAllHitboxes = nil
cleanupParticleRedirect = nil

_G.NocZeeCleanup = function()
	if resetAllHitboxes then
		pcall(resetAllHitboxes)
	end
	if cleanupParticleRedirect then
		pcall(cleanupParticleRedirect)
	end
	for _, c in ipairs(scriptConns) do
		pcall(function()
			if c.Connected then
				c:Disconnect()
			end
		end)
	end
	table.clear(scriptConns)
	_G.NocZeeCleanup = nil
end

Window = Library:CreateWindow({
	Width = 620,
	Height = 750,
})

leftToastHost = Instance.new("Frame")
leftToastHost.Name = "NocturneLeftToasts"
leftToastHost.Size = UDim2.fromOffset(270, 320)
leftToastHost.Position = UDim2.new(0, 14, 1, -14)
leftToastHost.AnchorPoint = Vector2.new(0, 1)
leftToastHost.BackgroundTransparency = 1
leftToastHost.BorderSizePixel = 0
leftToastHost.ZIndex = 50
leftToastHost.Parent = Window.ScreenGui

leftToastLayout = Instance.new("UIListLayout")
leftToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
leftToastLayout.Padding = UDim.new(0, 6)
leftToastLayout.SortOrder = Enum.SortOrder.LayoutOrder
leftToastLayout.Parent = leftToastHost

function showLeftPlayerToast(playerObj, targetName, message, onRemove)
	local theme = Window.CurrentTheme
	local card = Instance.new("CanvasGroup")
	card.Size = UDim2.new(1, 0, 0, 42)
	card.BackgroundColor3 = theme.Secondary
	card.BorderSizePixel = 0
	card.GroupTransparency = 1
	card.ZIndex = 51
	card.Parent = leftToastHost
	createStroke(card, 1, theme.Stroke, 0)

	local topLine = Instance.new("Frame")
	topLine.Size = UDim2.new(1, 0, 0, 1)
	topLine.BackgroundColor3 = theme.Accent
	topLine.BorderSizePixel = 0
	topLine.ZIndex = 52
	topLine.Parent = card

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.fromOffset(26, 26)
	avatar.Position = UDim2.new(0, 8, 0.5, -13)
	avatar.BackgroundColor3 = theme.Tertiary
	avatar.BorderSizePixel = 0
	avatar.Image = ""
	avatar.ZIndex = 52
	avatar.Parent = card
	createStroke(avatar, 1, theme.Stroke, 0)

	if playerObj and playerObj.UserId then
		task.spawn(function()
			local ok, url = pcall(function()
				return Players:GetUserThumbnailAsync(playerObj.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and type(url) == "string" and url ~= "" and avatar.Parent then
				avatar.Image = url
			end
		end)
	end

	local msgLbl = Instance.new("TextLabel")
	msgLbl.Size = UDim2.new(1, if onRemove then -98 else -46, 1, 0)
	msgLbl.Position = UDim2.fromOffset(42, 0)
	msgLbl.BackgroundTransparency = 1
	msgLbl.BorderSizePixel = 0
	msgLbl.FontFace = Library.Font
	msgLbl.Text = targetName .. " " .. message
	msgLbl.TextColor3 = theme.Text
	msgLbl.TextSize = 11
	msgLbl.TextXAlignment = Enum.TextXAlignment.Left
	msgLbl.TextTruncate = Enum.TextTruncate.AtEnd
	msgLbl.ZIndex = 52
	msgLbl.Parent = card

	local dismissed = false
	local function dismiss()
		if dismissed then
			return
		end
		dismissed = true
		if card.Parent then
			local outTw = TweenService:Create(card, FAST_TWEEN, { GroupTransparency = 1 })
			outTw:Play()
			outTw.Completed:Wait()
			if card.Parent then
				card:Destroy()
			end
		end
	end

	if onRemove then
		local remBtn = Instance.new("TextButton")
		remBtn.Size = UDim2.fromOffset(48, 20)
		remBtn.Position = UDim2.new(1, -56, 0.5, -10)
		remBtn.BackgroundColor3 = theme.Tertiary
		remBtn.BorderSizePixel = 0
		remBtn.FontFace = Library.Font
		remBtn.Text = "remove"
		remBtn.TextColor3 = theme.Accent
		remBtn.TextSize = 10
		remBtn.AutoButtonColor = false
		remBtn.ZIndex = 53
		remBtn.Parent = card
		createStroke(remBtn, 1, theme.Stroke, 0)
		remBtn.MouseButton1Click:Connect(function()
			pcall(onRemove)
			task.spawn(dismiss)
		end)
	end

	TweenService:Create(card, FAST_TWEEN, { GroupTransparency = 0 }):Play()
	task.delay(5, dismiss)
end

lp = Players.LocalPlayer

on = false
sz = 11
vis = false
redirectParticles = false
dynamicHitbox = false
triggerBot = false
ignoreKO = true
antiFling = false
whitelist = {}
manualUnwhitelist = {}
targets = {}
loopKillList = {}
refreshPlayerLists = nil
red = Color3.fromRGB(255, 0, 0)
orig = setmetatable({}, { __mode = "k" })

function isKnockedOrDead(chr)
	if not chr then
		return true
	end
	local hum = chr:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return true
	end
	local be = chr:FindFirstChild("BodyEffects")
	local ko = be and be:FindFirstChild("K.O")
	if ko and ko:IsA("BoolValue") and ko.Value == true then
		return true
	end
	return false
end

function isWhitelisted(player)
	if not player then
		return false
	end
	return whitelist[string.lower(player.Name)] == true
end

function isValidTarget(player)
	if not player or player == lp then
		return false
	end
	if isWhitelisted(player) then
		return false
	end
	if ignoreKO and isKnockedOrDead(player.Character) then
		return false
	end
	if next(targets) ~= nil then
		return targets[string.lower(player.Name)] == true
	end
	return true
end

function findPlayerByQuery(query)
	if not query or query == "" then
		return nil
	end
	local q = string.lower(query)
	for _, p in ipairs(Players:GetPlayers()) do
		if string.lower(p.Name) == q or string.lower(p.DisplayName) == q then
			return p
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if string.sub(string.lower(p.Name), 1, #q) == q or string.sub(string.lower(p.DisplayName), 1, #q) == q then
			return p
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true) then
			return p
		end
	end
	return nil
end

function save(hrp)
	if not orig[hrp] then
		local isAlreadyHitboxVis = (hrp.Color == red and math.abs(hrp.Transparency - 0.7) < 0.05)
		orig[hrp] = {
			s = hrp.Size,
			t = if isAlreadyHitboxVis then 1 else hrp.Transparency,
			c = if isAlreadyHitboxVis then Color3.fromRGB(163, 162, 165) else hrp.Color,
			m = if isAlreadyHitboxVis then Enum.Material.Plastic else hrp.Material,
			col = hrp.CanCollide,
		}
	end
	return orig[hrp]
end

function reset(hrp)
	local d = orig[hrp]
	if not d then
		return
	end
	if hrp.Size ~= d.s then
		hrp.Size = d.s
	end
	if hrp.Transparency ~= d.t then
		hrp.Transparency = d.t
	end
	if hrp.Color ~= d.c then
		hrp.Color = d.c
	end
	if hrp.Material ~= d.m then
		hrp.Material = d.m
	end
	if hrp.CanCollide ~= d.col then
		hrp.CanCollide = d.col
	end
	orig[hrp] = nil
end

function apply(hrp)
	if not on and not vis then
		reset(hrp)
		return
	end
	local d = save(hrp)
	if on then
		local effSz = sz
		if dynamicHitbox then
			local cam = workspace.CurrentCamera
			if cam then
				local dist = (cam.CFrame.Position - hrp.Position).Magnitude
				if dist < sz then
					effSz = math.clamp(dist * 1.15, 2, sz)
				end
			end
		end
		local ns = Vector3.new(effSz, effSz, effSz)
		if hrp.Size ~= ns then
			hrp.Size = ns
		end
		if hrp.CanCollide then
			hrp.CanCollide = false
		end
	else
		if hrp.Size ~= d.s then
			hrp.Size = d.s
		end
		if hrp.CanCollide ~= d.col then
			hrp.CanCollide = d.col
		end
	end
	if vis then
		if hrp.Color ~= red then
			hrp.Color = red
		end
		if hrp.Transparency ~= 0.7 then
			hrp.Transparency = 0.7
		end
		if hrp.Material ~= Enum.Material.SmoothPlastic then
			hrp.Material = Enum.Material.SmoothPlastic
		end
	else
		if hrp.Transparency ~= d.t then
			hrp.Transparency = d.t
		end
		if hrp.Color ~= d.c then
			hrp.Color = d.c
		end
		if hrp.Material ~= d.m then
			hrp.Material = d.m
		end
	end
end

function step()
	if not on and not vis and next(orig) == nil then
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			local chr = p.Character
			local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:IsA("BasePart") then
				if not isValidTarget(p) then
					reset(hrp)
				else
					apply(hrp)
				end
			end
		end
	end
end

resetAllHitboxes = function()
	for hrp in pairs(orig) do
		if hrp and hrp.Parent then
			pcall(reset, hrp)
		else
			orig[hrp] = nil
		end
	end
end

do
	local redirectConns = {}
	local redirectedOrig = setmetatable({}, { __mode = "k" })

	local function isHitboxEffectObj(inst)
		return inst:IsA("BillboardGui")
			or inst:IsA("ParticleEmitter")
			or inst:IsA("Fire")
			or inst:IsA("Smoke")
			or inst:IsA("Sparkles")
			or inst:IsA("PointLight")
			or inst:IsA("SpotLight")
			or inst:IsA("SurfaceLight")
			or inst:IsA("Trail")
			or inst:IsA("Beam")
	end

	local function getTorsoTarget(char)
		return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
	end

	local function redirectHrpChild(inst, hrp, torso)
		if not redirectParticles or not inst or not inst.Parent or not torso or not torso.Parent then
			return
		end
		if isHitboxEffectObj(inst) then
			if not redirectedOrig[inst] then
				redirectedOrig[inst] = inst.Parent
			end
			if inst:IsA("BillboardGui") and (inst.Adornee == hrp or inst.Adornee == nil) then
				inst.Adornee = torso
			end
			pcall(function()
				inst.Parent = torso
			end)
		elseif inst:IsA("Attachment") then
			if not string.find(inst.Name, "RigAttachment", 1, true) and inst.Name ~= "RootAttachment" then
				if not redirectedOrig[inst] then
					redirectedOrig[inst] = inst.Parent
				end
				pcall(function()
					inst.Parent = torso
				end)
			else
				for _, sub in ipairs(inst:GetChildren()) do
					if isHitboxEffectObj(sub) then
						if not redirectedOrig[sub] then
							redirectedOrig[sub] = inst
						end
						if sub:IsA("BillboardGui") and (sub.Adornee == hrp or sub.Adornee == nil) then
							sub.Adornee = torso
						end
						pcall(function()
							sub.Parent = torso
						end)
					end
				end
				table.insert(redirectConns, inst.ChildAdded:Connect(function(sub)
					if redirectParticles and isHitboxEffectObj(sub) and torso.Parent then
						if not redirectedOrig[sub] then
							redirectedOrig[sub] = inst
						end
						if sub:IsA("BillboardGui") and (sub.Adornee == hrp or sub.Adornee == nil) then
							sub.Adornee = torso
						end
						pcall(function()
							sub.Parent = torso
						end)
					end
				end))
			end
		end
	end

	local function watchRedirectChar(char)
		if not redirectParticles or not char or char == lp.Character then
			return
		end
		local hooked = false
		local function tryHook()
			if hooked or not redirectParticles or not char.Parent then
				return
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local torso = getTorsoTarget(char)
			if hrp and torso then
				hooked = true
				for _, child in ipairs(hrp:GetChildren()) do
					redirectHrpChild(child, hrp, torso)
				end
				table.insert(redirectConns, hrp.ChildAdded:Connect(function(child)
					task.defer(redirectHrpChild, child, hrp, torso)
				end))
			end
		end
		tryHook()
		if not hooked then
			local waitConn
			waitConn = char.ChildAdded:Connect(function()
				tryHook()
				if hooked and waitConn and waitConn.Connected then
					waitConn:Disconnect()
				end
			end)
			table.insert(redirectConns, waitConn)
		end
	end

	cleanupParticleRedirect = function()
		for _, c in ipairs(redirectConns) do
			pcall(function()
				if c.Connected then
					c:Disconnect()
				end
			end)
		end
		table.clear(redirectConns)
		for inst, origParent in pairs(redirectedOrig) do
			if inst and inst.Parent and origParent and origParent.Parent then
				if inst:IsA("BillboardGui") and inst.Adornee == inst.Parent then
					inst.Adornee = origParent
				end
				pcall(function()
					inst.Parent = origParent
				end)
			end
			redirectedOrig[inst] = nil
		end
	end

	updateParticleRedirect = function()
		cleanupParticleRedirect()
		if not redirectParticles then
			return
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp then
				if p.Character then
					watchRedirectChar(p.Character)
				end
				table.insert(redirectConns, p.CharacterAdded:Connect(watchRedirectChar))
			end
		end
		table.insert(redirectConns, Players.PlayerAdded:Connect(function(p)
			if p ~= lp then
				table.insert(redirectConns, p.CharacterAdded:Connect(watchRedirectChar))
			end
		end))
	end
end

trackConn(RunService.RenderStepped:Connect(step))

trackConn(RunService.Stepped:Connect(function()
	if not antiFling then
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp and p.Character then
			for _, part in ipairs(p.Character:GetChildren()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end
	local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if myHrp and myHrp.AssemblyAngularVelocity.Magnitude > 50 then
		myHrp.AssemblyAngularVelocity = Vector3.zero
	end
end))

trigRayParams = RaycastParams.new()
trigRayParams.FilterType = Enum.RaycastFilterType.Exclude
trigRayParams.IgnoreWater = true
lastTrigFire = 0

trigWarn = (function()
	local theme = Window.CurrentTheme
	local tag = Instance.new("Frame")
	tag.Name = "TriggerWhitelistWarn"
	tag.AnchorPoint = Vector2.new(0.5, 0)
	tag.AutomaticSize = Enum.AutomaticSize.XY
	tag.BackgroundColor3 = theme.Secondary
	tag.BackgroundTransparency = 0.05
	tag.BorderSizePixel = 0
	tag.Visible = false
	tag.ZIndex = 90
	tag.Parent = Window.ScreenGui
	Window:BindTheme(tag, "BackgroundColor3", "Secondary")

	local stroke = Instance.new("UIStroke")
	stroke.Color = theme.Stroke
	stroke.Thickness = 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = tag
	Window:BindTheme(stroke, "Color", "Stroke")

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(1, 0, 0, 1)
	accentBar.Position = UDim2.fromOffset(0, 0)
	accentBar.BackgroundColor3 = theme.Accent
	accentBar.BorderSizePixel = 0
	accentBar.ZIndex = 92
	accentBar.Parent = tag
	Window:BindTheme(accentBar, "BackgroundColor3", "Accent")

	local lbl = Instance.new("TextLabel")
	lbl.AutomaticSize = Enum.AutomaticSize.XY
	lbl.BackgroundTransparency = 1
	lbl.FontFace = Library.Font
	lbl.TextSize = 11
	lbl.TextColor3 = theme.Text
	lbl.Text = ""
	lbl.ZIndex = 91
	lbl.Parent = tag
	Window:BindTheme(lbl, "TextColor3", "Text")

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 5)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = lbl

	return {
		hide = function(self)
			if self.shown then
				self.shown = false
				tag.Visible = false
			end
		end,
		show = function(self, player, x, y)
			local nameText = if player.DisplayName ~= player.Name
				then string.format("%s (@%s)", player.DisplayName, player.Name)
				else ("@" .. player.Name)
			local msg = nameText .. " — This user is whitelisted (triggerbot will not work)"
			if lbl.Text ~= msg then
				lbl.Text = msg
			end
			tag.Position = UDim2.fromOffset(x, y + 22)
			if not self.shown then
				self.shown = true
				tag.Visible = true
			end
		end,
		shown = false,
	}
end)()

preSimEvent = RunService.RenderStepped or RunService.Heartbeat
trackConn(preSimEvent:Connect(function()
	if not triggerBot then
		trigWarn:hide()
		return
	end
	local char = lp.Character
	if not char then
		trigWarn:hide()
		return
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool or tool.Name == "[Knife]" then
		trigWarn:hide()
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		trigWarn:hide()
		return
	end
	local aimPos
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		local vp = cam.ViewportSize
		aimPos = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	else
		aimPos = UserInputService:GetMouseLocation()
	end
	local ray = cam:ViewportPointToRay(aimPos.X, aimPos.Y)
	local filter = { char }
	local ign = workspace:FindFirstChild("Ignored")
	if ign then
		table.insert(filter, ign)
	end
	trigRayParams.FilterDescendantsInstances = filter
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, trigRayParams)
	if not hit or not hit.Instance then
		trigWarn:hide()
		return
	end
	local cur = hit.Instance
	local model, targetPlayer = nil, nil
	while cur and cur ~= workspace do
		if cur:IsA("Model") then
			local p = Players:GetPlayerFromCharacter(cur)
			if p then
				model = cur
				targetPlayer = p
				break
			end
		end
		cur = cur.Parent
	end
	if not targetPlayer or targetPlayer == lp then
		trigWarn:hide()
		return
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		trigWarn:hide()
		return
	end
	if isWhitelisted(targetPlayer) then
		trigWarn:show(targetPlayer, aimPos.X, aimPos.Y)
		return
	end
	trigWarn:hide()
	if not isValidTarget(targetPlayer) then
		return
	end
	local now = os.clock()
	if now - lastTrigFire >= 0.03 then
		lastTrigFire = now
		pcall(function()
			tool:Activate()
		end)
		task.defer(function()
			if tool and tool.Parent == char then
				pcall(function()
					tool:Deactivate()
				end)
			end
		end)
	end
end))

Window:RegisterCommand("whitelist", "ignore a player in hitbox & trigger bot", "whitelist PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "whitelist", Content = "usage: whitelist <username>", Duration = 3 })
		return
	end
	local found = findPlayerByQuery(query)
	local targetName = if found then found.Name else query
	whitelist[string.lower(targetName)] = true
	manualUnwhitelist[string.lower(targetName)] = nil
	step()
	if refreshPlayerLists then
		refreshPlayerLists()
	end
	Library:Notify({ Title = "whitelist", Content = "whitelisted " .. targetName, Duration = 3 })
	showLeftPlayerToast(found, targetName, "added to whitelist", function()
		whitelist[string.lower(targetName)] = nil
		manualUnwhitelist[string.lower(targetName)] = true
		step()
		if refreshPlayerLists then
			refreshPlayerLists()
		end
		Library:Notify({ Title = "whitelist", Content = "unwhitelisted " .. targetName, Duration = 2 })
	end)
end)

Window:RegisterCommand("unwhitelist", "remove a player from whitelist", "unwhitelist PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "unwhitelist", Content = "usage: unwhitelist <username>", Duration = 3 })
		return
	end
	local found = findPlayerByQuery(query)
	local targetName = if found then found.Name else query
	whitelist[string.lower(targetName)] = nil
	manualUnwhitelist[string.lower(targetName)] = true
	step()
	if refreshPlayerLists then
		refreshPlayerLists()
	end
	Library:Notify({ Title = "unwhitelist", Content = "unwhitelisted " .. targetName, Duration = 3 })
end)

Window:RegisterCommand("target", "only affect target player (or 'target all')", "target PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "target", Content = "usage: target <username | all>", Duration = 3 })
		return
	end
	if string.lower(query) == "all" then
		table.clear(targets)
		step()
		if refreshPlayerLists then
			refreshPlayerLists()
		end
		Library:Notify({ Title = "target", Content = "targeting all players", Duration = 3 })
		return
	end
	local found = findPlayerByQuery(query)
	local targetName = if found then found.Name else query
	targets[string.lower(targetName)] = true
	step()
	if refreshPlayerLists then
		refreshPlayerLists()
	end
	Library:Notify({ Title = "target", Content = "added target: " .. targetName, Duration = 3 })
	showLeftPlayerToast(found, targetName, "added to target list", function()
		targets[string.lower(targetName)] = nil
		step()
		if refreshPlayerLists then
			refreshPlayerLists()
		end
		Library:Notify({ Title = "target", Content = "removed target: " .. targetName, Duration = 2 })
	end)
end)

Window:RegisterCommand("untarget", "remove a player from targets", "untarget PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "untarget", Content = "usage: untarget <username>", Duration = 3 })
		return
	end
	local found = findPlayerByQuery(query)
	local targetName = if found then found.Name else query
	targets[string.lower(targetName)] = nil
	step()
	if refreshPlayerLists then
		refreshPlayerLists()
	end
	Library:Notify({ Title = "untarget", Content = "removed target: " .. targetName, Duration = 3 })
end)

Window:RegisterCommand("whitelisted", "list whitelisted players", "whitelisted", function()
	local names = {}
	for k in pairs(whitelist) do
		table.insert(names, k)
	end
	Library:Notify({
		Title = "whitelisted",
		Content = if #names > 0 then table.concat(names, ", ") else "none",
		Duration = 4,
	})
end)

killTargetWithBullet = nil

Window:RegisterCommand("goto", "teleport to a player (short name/displayname)", "goto PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "goto", Content = "usage: goto <username>", Duration = 3 })
		return
	end
	local target = findPlayerByQuery(query)
	if not target then
		Library:Notify({ Title = "goto", Content = "player not found: " .. query, Duration = 3 })
		return
	end
	local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	local targetHrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not myHrp or not targetHrp then
		Library:Notify({ Title = "goto", Content = "character not spawned", Duration = 3 })
		return
	end
	myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 3)
	Library:Notify({ Title = "goto", Content = "teleported to " .. target.Name, Duration = 3 })
end)

Window:RegisterCommand("kill", "kill a player using instant spoofed bullet", "kill PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "kill", Content = "usage: kill <username>", Duration = 3 })
		return
	end
	local target = findPlayerByQuery(query)
	if not target or target == lp then
		Library:Notify({ Title = "kill", Content = "player not found: " .. query, Duration = 3 })
		return
	end
	if killTargetWithBullet then
		killTargetWithBullet(target)
	end
end)

Window:RegisterCommand("loopkill", "continuously kill a player when they get up", "loopkill PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" then
		Library:Notify({ Title = "loopkill", Content = "usage: loopkill <username>", Duration = 3 })
		return
	end
	local target = findPlayerByQuery(query)
	if not target or target == lp then
		Library:Notify({ Title = "loopkill", Content = "player not found: " .. query, Duration = 3 })
		return
	end
	loopKillList[string.lower(target.Name)] = true
	Library:Notify({ Title = "loopkill", Content = "loopkilling " .. target.Name, Duration = 3 })
	if killTargetWithBullet then
		killTargetWithBullet(target, true)
	end
end)

Window:RegisterCommand("unloopkill", "stop loopkilling a player (or 'all')", "unloopkill PlayerName", function(args)
	local query = table.concat(args, " ")
	if query == "" or string.lower(query) == "all" then
		table.clear(loopKillList)
		Library:Notify({ Title = "unloopkill", Content = "cleared loopkill list", Duration = 3 })
		return
	end
	local target = findPlayerByQuery(query)
	local targetName = if target then target.Name else query
	loopKillList[string.lower(targetName)] = nil
	Library:Notify({ Title = "unloopkill", Content = "stopped loopkill: " .. targetName, Duration = 3 })
end)

do
	local spectatingPlayer = nil
	local spectateConns = {}

	local function stopSpectate(silent)
		for _, c in ipairs(spectateConns) do
			pcall(function()
				if c.Connected then
					c:Disconnect()
				end
			end)
		end
		table.clear(spectateConns)
		spectatingPlayer = nil
		local cam = workspace.CurrentCamera
		local myHum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if cam and myHum then
			cam.CameraSubject = myHum
		end
		if not silent then
			Library:Notify({ Title = "view", Content = "stopped spectating", Duration = 2 })
		end
	end

	local function startSpectate(target)
		stopSpectate(true)
		spectatingPlayer = target
		local function attach(char)
			if spectatingPlayer ~= target or not char then
				return
			end
			local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
			local cam = workspace.CurrentCamera
			if spectatingPlayer == target and cam and hum then
				cam.CameraSubject = hum
			end
		end
		if target.Character then
			task.spawn(attach, target.Character)
		end
		table.insert(spectateConns, target.CharacterAdded:Connect(function(c)
			task.spawn(attach, c)
		end))
		table.insert(spectateConns, target.AncestryChanged:Connect(function(_, parent)
			if not parent then
				stopSpectate(true)
			end
		end))
		Library:Notify({ Title = "view", Content = "spectating " .. target.Name, Duration = 3 })
	end

	local function handleViewCmd(args)
		local query = table.concat(args, " ")
		if query == "" then
			stopSpectate(false)
			return
		end
		local target = findPlayerByQuery(query)
		if not target or target == lp then
			Library:Notify({ Title = "view", Content = "player not found: " .. query, Duration = 3 })
			return
		end
		startSpectate(target)
	end

	Window:RegisterCommand("view", "spectate a player (blank to unview)", "view PlayerName", handleViewCmd)
	Window:RegisterCommand("spectate", "spectate a player", "spectate PlayerName", handleViewCmd)
	Window:RegisterCommand("unview", "stop spectating", "unview", function()
		stopSpectate(false)
	end)
	Window:RegisterCommand("unspectate", "stop spectating", "unspectate", function()
		stopSpectate(false)
	end)
end

do
	local lastLoopKillAt = 0
	trackConn(RunService.Heartbeat:Connect(function()
		if next(loopKillList) == nil then
			return
		end
		local now = os.clock()
		if now - lastLoopKillAt < 0.45 then
			return
		end
		lastLoopKillAt = now
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and loopKillList[string.lower(p.Name)] and p.Character and not isKnockedOrDead(p.Character) then
				if killTargetWithBullet then
					killTargetWithBullet(p, true)
				end
				break
			end
		end
	end))
end

do
	local activeHelpGui = nil
	local resetHelpTimer = nil

	Window:RegisterCommand("help", "show available commands", "help", function()
		if activeHelpGui and activeHelpGui.Parent and resetHelpTimer then
			resetHelpTimer()
			return
		end

		local list = {}
		for _, cmd in pairs(Window.Commands) do
			table.insert(list, cmd)
		end
		table.sort(list, function(a, b) return a.Name < b.Name end)

		local theme = Window.CurrentTheme
		local targetH = math.min(270, 38 + #list * 22)

		local panel = Instance.new("CanvasGroup")
		panel.Name = "NocturneHelpPopup"
		panel.AnchorPoint = Vector2.new(1, 1)
		panel.Size = UDim2.fromOffset(310, 0)
		panel.Position = UDim2.new(1, -16, 1, -16)
		panel.BackgroundColor3 = theme.Secondary
		panel.BorderSizePixel = 0
		panel.GroupTransparency = 1
		panel.ClipsDescendants = true
		panel.ZIndex = 60
		panel.Parent = Window.ScreenGui
		createStroke(panel, 1, theme.Stroke, 0)
		activeHelpGui = panel

		local topLine = Instance.new("Frame")
		topLine.Size = UDim2.new(1, 0, 0, 1)
		topLine.BackgroundColor3 = theme.Accent
		topLine.BorderSizePixel = 0
		topLine.ZIndex = 62
		topLine.Parent = panel

		local hdr = Instance.new("Frame")
		hdr.Size = UDim2.new(1, 0, 0, 26)
		hdr.BackgroundColor3 = theme.Background
		hdr.BorderSizePixel = 0
		hdr.ZIndex = 61
		hdr.Parent = panel

		local titleLbl = Instance.new("TextLabel")
		titleLbl.Size = UDim2.new(0.45, 0, 1, 0)
		titleLbl.Position = UDim2.fromOffset(8, 0)
		titleLbl.BackgroundTransparency = 1
		titleLbl.FontFace = Library.Font
		titleLbl.Text = "commands"
		titleLbl.TextColor3 = theme.Text
		titleLbl.TextSize = 12
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.ZIndex = 62
		titleLbl.Parent = hdr

		local pinned = false
		local remaining = 10

		local countLbl = Instance.new("TextLabel")
		countLbl.Size = UDim2.fromOffset(48, 26)
		countLbl.Position = UDim2.new(1, -54, 0, 0)
		countLbl.BackgroundTransparency = 1
		countLbl.FontFace = Library.Font
		countLbl.Text = "10s"
		countLbl.TextColor3 = theme.Accent
		countLbl.TextSize = 11
		countLbl.TextXAlignment = Enum.TextXAlignment.Right
		countLbl.ZIndex = 62
		countLbl.Parent = hdr

		local pinBtn = Instance.new("TextButton")
		pinBtn.Size = UDim2.fromOffset(58, 18)
		pinBtn.Position = UDim2.new(1, -118, 0.5, -9)
		pinBtn.BackgroundColor3 = theme.Tertiary
		pinBtn.BorderSizePixel = 0
		pinBtn.FontFace = Library.Font
		pinBtn.Text = "stay: off"
		pinBtn.TextColor3 = theme.SubText
		pinBtn.TextSize = 10
		pinBtn.AutoButtonColor = false
		pinBtn.ZIndex = 62
		pinBtn.Parent = hdr
		createStroke(pinBtn, 1, theme.Stroke, 0)

		pinBtn.MouseButton1Click:Connect(function()
			pinned = not pinned
			if pinned then
				pinBtn.Text = "stay: on"
				pinBtn.TextColor3 = theme.Accent
				countLbl.Text = "PINNED"
			else
				pinBtn.Text = "stay: off"
				pinBtn.TextColor3 = theme.SubText
				countLbl.Text = tostring(math.max(1, math.ceil(remaining))) .. "s"
			end
		end)

		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.new(1, -12, 1, -32)
		scroll.Position = UDim2.fromOffset(6, 29)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 2
		scroll.ScrollBarImageColor3 = theme.Accent
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.CanvasSize = UDim2.fromOffset(0, 0)
		scroll.ZIndex = 61
		scroll.Parent = panel

		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 2)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = scroll

		for i, cmd in ipairs(list) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -4, 0, 20)
			row.BackgroundColor3 = theme.Tertiary
			row.BorderSizePixel = 0
			row.LayoutOrder = i
			row.ZIndex = 62
			row.Parent = scroll

			local uLbl = Instance.new("TextLabel")
			uLbl.Size = UDim2.new(0.46, -6, 1, 0)
			uLbl.Position = UDim2.fromOffset(6, 0)
			uLbl.BackgroundTransparency = 1
			uLbl.FontFace = Library.Font
			uLbl.Text = cmd.Usage
			uLbl.TextColor3 = theme.Text
			uLbl.TextSize = 10
			uLbl.TextXAlignment = Enum.TextXAlignment.Left
			uLbl.TextTruncate = Enum.TextTruncate.AtEnd
			uLbl.ZIndex = 63
			uLbl.Parent = row

			local dLbl = Instance.new("TextLabel")
			dLbl.Size = UDim2.new(0.54, -6, 1, 0)
			dLbl.Position = UDim2.new(0.46, 0, 0, 0)
			dLbl.BackgroundTransparency = 1
			dLbl.FontFace = Library.Font
			dLbl.Text = cmd.Description
			dLbl.TextColor3 = theme.SubText
			dLbl.TextSize = 10
			dLbl.TextXAlignment = Enum.TextXAlignment.Right
			dLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dLbl.ZIndex = 63
			dLbl.Parent = row
		end

		resetHelpTimer = function()
			remaining = 10
			if not pinned and countLbl.Parent then
				countLbl.Text = "10s"
			end
		end

		TweenService:Create(panel, WINDOW_TWEEN, { Size = UDim2.fromOffset(310, targetH), GroupTransparency = 0 }):Play()

		task.spawn(function()
			while panel.Parent do
				task.wait(0.1)
				if not pinned then
					remaining -= 0.1
					if remaining <= 0 then
						break
					end
					countLbl.Text = tostring(math.ceil(remaining)) .. "s"
				end
			end
			if panel.Parent then
				local outTw = TweenService:Create(panel, WINDOW_TWEEN, { Size = UDim2.fromOffset(310, 0), GroupTransparency = 1 })
				outTw:Play()
				outTw.Completed:Wait()
				if panel.Parent then
					panel:Destroy()
				end
			end
			if activeHelpGui == panel then
				activeHelpGui = nil
				resetHelpTimer = nil
			end
		end)
	end)
end

do
	local function desyncBuyShop(nameMatch, isDoneFn, onFinished)
		local char = lp.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			Library:Notify({ Title = "shop", Content = "character not spawned", Duration = 3 })
			return
		end
		local ign = workspace:FindFirstChild("Ignored")
		local shop = ign and ign:FindFirstChild("Shop")
		if not shop then
			Library:Notify({ Title = "shop", Content = "shop not found", Duration = 3 })
			return
		end
		local targetCd, targetHead = nil, nil
		local bestDist = math.huge
		for _, item in ipairs(shop:GetChildren()) do
			if string.find(item.Name, nameMatch, 1, true) then
				local cd = item:FindFirstChildOfClass("ClickDetector")
				local head = item:FindFirstChild("Head") or item:FindFirstChildWhichIsA("BasePart")
				if cd and head then
					local d = (hrp.Position - head.Position).Magnitude
					if d < bestDist then
						bestDist = d
						targetCd = cd
						targetHead = head
					end
				end
			end
		end
		if not targetCd or not targetHead then
			Library:Notify({ Title = "shop", Content = nameMatch .. " not found in shop", Duration = 3 })
			return
		end

		local origCf = hrp.CFrame
		local origVel = hrp.AssemblyLinearVelocity
		local startedAt = os.clock()
		local active = true
		local hbConn

		local function stop(success)
			if not active then
				return
			end
			active = false
			pcall(function() RunService:UnbindFromRenderStep("CmdShopDesync") end)
			if hbConn then
				hbConn:Disconnect()
			end
			if hrp and hrp.Parent then
				hrp.CFrame = origCf
				hrp.AssemblyLinearVelocity = origVel
			end
			if onFinished then
				task.spawn(onFinished, success)
			end
		end

		RunService:BindToRenderStep("CmdShopDesync", Enum.RenderPriority.Camera.Value - 1, function()
			if not active then
				stop(false)
				return
			end
			fireclickdetector(targetCd)
			if hrp and hrp.Parent then
				hrp.CFrame = origCf
				hrp.AssemblyLinearVelocity = origVel
			end
		end)

		hbConn = RunService.Heartbeat:Connect(function()
			if not active or not hrp or not hrp.Parent or lp.Character ~= char then
				stop(false)
				return
			end
			if isDoneFn() then
				stop(true)
				return
			end
			if os.clock() - startedAt > 3.5 then
				stop(false)
				return
			end
			if (hrp.Position - targetHead.Position).Magnitude > 15 then
				origCf = hrp.CFrame
				origVel = hrp.AssemblyLinearVelocity
			end
			local t = os.clock() * 60
			local j = 0.5 + math.sin(t) * 0.35
			hrp.CFrame = targetHead.CFrame * CFrame.new(0, j, 0)
			hrp.AssemblyLinearVelocity = Vector3.new(math.sin(t) * 2.5, 2, math.cos(t) * 2.5)
			fireclickdetector(targetCd)
			fireclickdetector(targetCd)
		end)
	end

	local function buyArmorCmd()
		local char = lp.Character
		local be = char and char:FindFirstChild("BodyEffects")
		local armor = be and be:FindFirstChild("Armor")
		if armor and armor.Value >= 200 then
			Library:Notify({ Title = "armor", Content = "armor is already full (200)", Duration = 2 })
			return
		end
		Library:Notify({ Title = "armor", Content = "buying armor (desync)...", Duration = 2 })
		desyncBuyShop("[Full Armor]", function()
			local a = char and char:FindFirstChild("BodyEffects") and char.BodyEffects:FindFirstChild("Armor")
			return a ~= nil and a.Value >= 200
		end, function(ok)
			Library:Notify({
				Title = "armor",
				Content = if ok then "bought full armor!" else "could not buy armor (check cash)",
				Duration = 3,
			})
		end)
	end

	Window:RegisterCommand("armor", "desync-buy full armor and return", "armor", buyArmorCmd)
	Window:RegisterCommand("givearmor", "desync-buy full armor and return", "givearmor", buyArmorCmd)
	Window:RegisterCommand("give", "give item (ex: give armor / give stim)", "give armor", function(args)
		local sub = string.lower(args[1] or "")
		if sub == "armor" then
			buyArmorCmd()
		elseif sub == "stim" then
			local cmd = Window.Commands["stim"]
			if cmd and cmd.Callback then
				cmd.Callback({})
			end
		else
			Library:Notify({ Title = "give", Content = "usage: give armor | give stim", Duration = 3 })
		end
	end)

	local function countPlayerStims()
		local char = lp.Character
		local bp = lp:FindFirstChild("Backpack")
		local c = 0
		if char then
			for _, x in ipairs(char:GetChildren()) do
				if x:IsA("Tool") and x.Name == "[Stim]" then
					c += 1
				end
			end
		end
		if bp then
			for _, x in ipairs(bp:GetChildren()) do
				if x:IsA("Tool") and x.Name == "[Stim]" then
					c += 1
				end
			end
		end
		return c
	end

	Window:RegisterCommand("stim", "desync-buy stims (up to 2) and return", "stim", function()
		local initial = countPlayerStims()
		if initial >= 2 then
			Library:Notify({ Title = "stim", Content = "already have 2 stims", Duration = 2 })
			return
		end
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local bp = lp:FindFirstChild("Backpack")
		if initial == 1 and hum and bp then
			local existing = bp:FindFirstChild("[Stim]") or char:FindFirstChild("[Stim]")
			if existing and existing.Parent ~= char then
				hum:EquipTool(existing)
				RunService.Heartbeat:Wait()
			end
			if typeof(keypress) == "function" then
				pcall(keypress, 0xA2)
			end
		end
		Library:Notify({ Title = "stim", Content = "buying stim (desync)...", Duration = 2 })
		desyncBuyShop("[Stim]", function()
			return countPlayerStims() > initial
		end, function(ok)
			if typeof(keyrelease) == "function" then
				pcall(keyrelease, 0xA2)
			end
			if hum and hum.Parent then
				hum:UnequipTools()
			end
			Library:Notify({
				Title = "stim",
				Content = if ok then "bought stim!" else "could not buy stim (check cash)",
				Duration = 3,
			})
		end)
	end)
end
