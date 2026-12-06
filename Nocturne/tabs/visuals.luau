visualsTab = Window:AddTab("visuals")
espSec = visualsTab:AddSection("esp", "left")

espBoxGroup = espSec:AddGroup("2d overlay")
espBoxGroup:AddToggle({
	Name = "enable esp",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		espEnabled = v
	end,
})

espBoxGroup:AddToggle({
	Name = "2d box",
	Default = false,
	Color = espBoxColor,
	Callback = function(v)
		espBox = v
	end,
	ColorCallback = function(c)
		espBoxColor = c
	end,
})

espBoxGroup:AddToggle({
	Name = "box fill",
	Default = false,
	Callback = function(v)
		espBoxFill = v
	end,
})

espBoxGroup:AddToggle({
	Name = "health bar",
	Default = false,
	Callback = function(v)
		espHealth = v
	end,
})

espBoxGroup:AddToggle({
	Name = "name tag",
	Default = false,
	Callback = function(v)
		espNames = v
	end,
})

espBoxGroup:AddToggle({
	Name = "skeletons",
	Default = false,
	Color = espSkeletonColor,
	Callback = function(v)
		espSkeleton = v
	end,
	ColorCallback = function(c)
		espSkeletonColor = c
	end,
})

tracerGroup = espSec:AddGroup("tracers")
tracerGroup:AddToggle({
	Name = "tracers",
	Default = false,
	Color = espTracerColor,
	Callback = function(v)
		espTracers = v
	end,
	ColorCallback = function(c)
		espTracerColor = c
	end,
})

tracerGroup:AddDropdown({
	Name = "tracer origin",
	Options = { "Bottom", "Center", "Mouse" },
	Default = "Bottom",
	Callback = function(choice)
		espTracerOrigin = choice
	end,
})

chamsSec = visualsTab:AddSection("chams", "right")
chamsGroup = chamsSec:AddGroup("highlight")

chamsGroup:AddToggle({
	Name = "enable chams",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		chamsEnabled = v
	end,
})

chamsGroup:AddToggle({
	Name = "chams fill",
	Default = true,
	Color = chamsFillColor,
	Callback = function(v)
		chamsFill = v
	end,
	ColorCallback = function(c)
		chamsFillColor = c
	end,
})

chamsGroup:AddColorBox({
	Name = "outline color",
	Default = chamsOutlineColor,
	Callback = function(c)
		chamsOutlineColor = c
	end,
})

chamsGroup:AddSlider({
	Name = "fill transparency",
	Min = 0,
	Max = 100,
	Step = 1,
	Default = 55,
	Callback = function(v)
		chamsFillTrans = v
	end,
})

chamsGroup:AddSlider({
	Name = "outline transparency",
	Min = 0,
	Max = 100,
	Step = 1,
	Default = 0,
	Callback = function(v)
		chamsOutlineTrans = v
	end,
})

espFilterGroup = chamsSec:AddGroup("filters")
espFilterGroup:AddToggle({
	Name = "team check",
	Default = false,
	Callback = function(v)
		espTeamCheck = v
	end,
})

espFilterGroup:AddToggle({
	Name = "ignore whitelisted",
	Default = false,
	Callback = function(v)
		espIgnoreWhitelist = v
	end,
})

espFilterGroup:AddToggle({
	Name = "head status tags",
	Default = false,
	Callback = function(v)
		headTagsEnabled = v
	end,
})

do
	local tagCache = {}
	local isFriendCache = {}

	local function getFriendStatus(p)
		if isFriendCache[p.UserId] ~= nil then
			return isFriendCache[p.UserId]
		end
		local ok, res = pcall(function()
			return lp:IsFriendsWith(p.UserId)
		end)
		if ok then
			isFriendCache[p.UserId] = (res == true)
			return res == true
		end
		return false
	end

	local function getOrCreateTag(p)
		local rec = tagCache[p]
		if rec and rec.gui and rec.gui.Parent then
			return rec
		end
		local bb = Instance.new("BillboardGui")
		bb.Name = "NocturneHeadTag"
		bb.Size = UDim2.fromOffset(110, 20)
		bb.StudsOffset = Vector3.new(0, 2.35, 0)
		bb.AlwaysOnTop = true
		bb.ResetOnSpawn = false
		bb.Enabled = false
		bb.Parent = espGui

		local holder = Instance.new("Frame")
		holder.Size = UDim2.fromScale(1, 1)
		holder.BackgroundTransparency = 1
		holder.Parent = bb

		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.Padding = UDim.new(0, 4)
		layout.Parent = holder

		local icon = Instance.new("ImageLabel")
		icon.Size = UDim2.fromOffset(16, 16)
		icon.BackgroundTransparency = 1
		icon.BorderSizePixel = 0
		icon.Image = "rbxassetid://10152135063"
		icon.Parent = holder

		local lbl = Instance.new("TextLabel")
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.Size = UDim2.fromOffset(0, 16)
		lbl.BackgroundTransparency = 1
		lbl.BorderSizePixel = 0
		lbl.FontFace = Library.Font
		lbl.TextSize = 11
		lbl.TextStrokeTransparency = 0.25
		lbl.Text = ""
		lbl.Parent = holder

		rec = { gui = bb, lbl = lbl, icon = icon }
		tagCache[p] = rec
		return rec
	end

	trackConn(Players.PlayerRemoving:Connect(function(p)
		local rec = tagCache[p]
		if rec and rec.gui then
			rec.gui:Destroy()
		end
		tagCache[p] = nil
	end))

	local lastTagTick = 0
	trackConn(RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - lastTagTick < 0.25 then
			return
		end
		lastTagTick = now
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp then
				local chr = p.Character
				local head = chr and chr:FindFirstChild("Head")
				local isFriend = getFriendStatus(p)
				local pKey = string.lower(p.Name)
				local isWl = isWhitelisted(p)
				local isVictim = (targets[pKey] == true or loopKillList[pKey] == true)
				local showTag = head and head.Parent and (isFriend or headTagsEnabled)
				if showTag then
					local rec = getOrCreateTag(p)
					if rec.gui.Adornee ~= head then
						rec.gui.Adornee = head
					end
					rec.icon.Image = if isWl then "rbxassetid://131732617072026" else "rbxassetid://10152135063"
					if isFriend then
						rec.lbl.Text = "[F]"
						rec.lbl.TextColor3 = Color3.fromRGB(90, 235, 180)
					elseif isWl then
						rec.lbl.Text = "[W]"
						rec.lbl.TextColor3 = Color3.fromRGB(80, 200, 255)
					elseif isVictim then
						rec.lbl.Text = "[VICTIM]"
						rec.lbl.TextColor3 = Color3.fromRGB(255, 65, 65)
					else
						rec.lbl.Text = "[N]"
						rec.lbl.TextColor3 = Color3.fromRGB(210, 210, 220)
					end
					rec.gui.Enabled = true
				elseif tagCache[p] and tagCache[p].gui then
					tagCache[p].gui.Enabled = false
				end
			end
		end
	end))
end

espFilterGroup:AddSlider({
	Name = "max distance",
	Min = 100,
	Max = 5000,
	Step = 50,
	Default = 1500,
	Callback = function(v)
		espMaxDist = v
	end,
})

camLockEnabled = false
stickyAim = true
camAimPart = "HumanoidRootPart"
camSmoothness = 100
camPrediction = 0.12
lockedTarget = nil

silentAimEnabled = false
silentAimPart = "HumanoidRootPart"
silentAimPrediction = 0.12
silentAimFov = 130
silentWallCheck = false
fovCircleEnabled = false
fovCircleColor = Color3.fromRGB(220, 35, 45)
fovThickness = 1.5
fovTransparency = 100
fovFilled = false
fovSides = 64

orbitEnabled = false
orbitSpeed = 10
orbitDistance = 8
orbitHeight = 2
orbitFaceTarget = true
orbitTarget = nil
orbitAngle = 0

skyscraperEnabled = false
skyscraperHeight = 200
skyscraperSpeed = 25
skyscraperSpan = 60
skyscraperSpin = false
skyscraperSpinSpeed = 12
skyscraperTarget = nil
skyPhase = 0
skySpinAngle = 0

rapidFireEnabled = false
gunMacroEnabled = false
gunMacroDelay = 0.02
gunMacroRunning = false

fovDrawing = nil
if typeof(Drawing) == "table" or typeof(Drawing) == "function" then
	local ok, circle = pcall(function()
		local c = Drawing.new("Circle")
		c.Filled = false
		c.Thickness = 1.5
		c.NumSides = 64
		c.Transparency = 1
		c.Color = fovCircleColor
		c.Radius = silentAimFov
		c.Visible = false
		return c
	end)
	if ok and circle then
		fovDrawing = circle
	end
end

function getClosestTargetToMouse(maxRadius, partName)
	local cam = workspace.CurrentCamera
	if not cam then
		return nil, nil
	end
	local mouseLoc = UserInputService:GetMouseLocation()
	local bestPlayer = nil
	local bestPart = nil
	local bestDist = maxRadius or math.huge
	local targetLimb = partName or camAimPart

	for _, p in ipairs(Players:GetPlayers()) do
		if isValidTarget(p) then
			local chr = p.Character
			local part = chr and (chr:FindFirstChild(targetLimb) or chr:FindFirstChild("HumanoidRootPart"))
			if part and part:IsA("BasePart") then
				local v, onScreen = cam:WorldToViewportPoint(part.Position)
				if onScreen and v.Z > 0 then
					local d = (Vector2.new(v.X, v.Y) - mouseLoc).Magnitude
					if d <= bestDist then
						bestDist = d
						bestPlayer = p
						bestPart = part
					end
				end
			end
		end
	end

	return bestPlayer, bestPart
end

function pickCombatTarget()
	if next(targets) ~= nil then
		for _, p in ipairs(Players:GetPlayers()) do
			if isValidTarget(p) then
				return p
			end
		end
	end
	local hovered = getHoveredPlayer()
	if hovered and isValidTarget(hovered) then
		return hovered
	end
	local radius = if fovCircleEnabled then silentAimFov else 220
	local closest = getClosestTargetToMouse(radius, camAimPart)
	return closest
end

function getSkyscraperHeadPart()
	if not skyscraperEnabled or not skyscraperTarget or not skyscraperTarget.Character then
		return nil
	end
	if not isValidTarget(skyscraperTarget) then
		return nil
	end
	local head = skyscraperTarget.Character:FindFirstChild("Head") or skyscraperTarget.Character:FindFirstChild("HumanoidRootPart")
	if head and head:IsA("BasePart") then
		return head
	end
	return nil
end

function getSilentAimTargetPart()
	local skyHead = getSkyscraperHeadPart()
	if skyHead then
		return skyHead
	end
	if not silentAimEnabled then
		return nil
	end
	if next(targets) ~= nil then
		for _, p in ipairs(Players:GetPlayers()) do
			if isValidTarget(p) and p.Character then
				local part = p.Character:FindFirstChild(silentAimPart) or p.Character:FindFirstChild("HumanoidRootPart")
				if part and part:IsA("BasePart") then
					return part
				end
			end
		end
		return nil
	end
	local _, bestPart = getClosestTargetToMouse(silentAimFov, silentAimPart)
	return bestPart
end

task.spawn(function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local ok, gunHandler = pcall(function()
		local mods = ReplicatedStorage:FindFirstChild("Modules") or ReplicatedStorage:WaitForChild("Modules", 10)
		local ghMod = mods and (mods:FindFirstChild("GunHandler") or mods:WaitForChild("GunHandler", 10))
		return ghMod and require(ghMod)
	end)
	if not ok or type(gunHandler) ~= "table" then
		return
	end

	if type(gunHandler.GetAim) == "function" and not gunHandler._nocturneHookedAim then
		gunHandler._nocturneHookedAim = true
		local origGetAim = gunHandler.GetAim
		gunHandler.GetAim = function(origin)
			local skyHead = getSkyscraperHeadPart()
			if skyHead and typeof(origin) == "Vector3" then
				local aimPos = skyHead.Position + skyHead.AssemblyLinearVelocity * silentAimPrediction
				local delta = aimPos - origin
				if delta.Magnitude > 0.001 then
					return delta.Unit, delta.Magnitude
				end
			end
			if silentAimEnabled then
				local targetPart = getSilentAimTargetPart()
				if targetPart and typeof(origin) == "Vector3" then
					local aimPos = targetPart.Position + targetPart.AssemblyLinearVelocity * silentAimPrediction
					local delta = aimPos - origin
					if delta.Magnitude > 0.001 then
						return delta.Unit, delta.Magnitude
					end
				end
			end
			return origGetAim(origin)
		end
	end

	if type(gunHandler.Trace) == "function" and not gunHandler._nocturneHookedTrace then
		gunHandler._nocturneHookedTrace = true
		local origTrace = gunHandler.Trace
		gunHandler.Trace = function(params)
			if type(params) == "table" and params.Shooter == lp.Character then
				local skyHead = getSkyscraperHeadPart()
				if skyHead then
					local aimPos = skyHead.Position + skyHead.AssemblyLinearVelocity * silentAimPrediction
					params.AimPosition = aimPos
					params.AimLockPart = skyHead
					params.Hit = skyHead
					params.Normal = Vector3.new(0, 1, 0)
					return origTrace(params)
				end
				if silentAimEnabled then
					local targetPart = getSilentAimTargetPart()
					if targetPart then
						local aimPos = targetPart.Position + targetPart.AssemblyLinearVelocity * silentAimPrediction
						params.AimPosition = aimPos
						if not silentWallCheck then
							params.AimLockPart = targetPart
							params.Hit = targetPart
							params.Normal = Vector3.new(0, 1, 0)
						end
					end
				end
			end
			return origTrace(params)
		end
	end
end)

rmbLockState = { enabled = false, held = false }
orbitOpts = { mode = "Circle", spin = false, pulse = false, spinAngle = 0 }

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if gp or not rmbLockState.enabled or UserInputService:GetFocusedTextBox() then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rmbLockState.held = true
		lockedTarget = pickCombatTarget()
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		rmbLockState.held = false
		if not camLockEnabled then
			lockedTarget = nil
		end
	end
end))

trackConn(RunService.RenderStepped:Connect(function()
	if fovDrawing then
		if fovCircleEnabled then
			local mouseLoc = UserInputService:GetMouseLocation()
			fovDrawing.Position = mouseLoc
			fovDrawing.Radius = silentAimFov
			fovDrawing.Color = fovCircleColor
			fovDrawing.Thickness = fovThickness
			fovDrawing.Transparency = fovTransparency / 100
			fovDrawing.Filled = fovFilled
			fovDrawing.NumSides = fovSides
			fovDrawing.Visible = true
		elseif fovDrawing.Visible then
			fovDrawing.Visible = false
		end
	end

	local lockActive = camLockEnabled or (rmbLockState.enabled and rmbLockState.held)
	if not lockActive then
		lockedTarget = nil
		return
	end
	if not stickyAim and not (rmbLockState.enabled and rmbLockState.held) then
		lockedTarget = pickCombatTarget()
	elseif lockedTarget and not isValidTarget(lockedTarget) then
		lockedTarget = nil
	end
	if not lockedTarget or not lockedTarget.Character then
		return
	end
	local part = lockedTarget.Character:FindFirstChild(camAimPart) or lockedTarget.Character:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	if not part or not part:IsA("BasePart") or not cam then
		return
	end
	local aimPos = part.Position + part.AssemblyLinearVelocity * camPrediction
	local targetCf = CFrame.lookAt(cam.CFrame.Position, aimPos)
	local alpha = math.clamp(camSmoothness / 100, 0.02, 1)
	if alpha >= 1 then
		cam.CFrame = targetCf
	else
		cam.CFrame = cam.CFrame:Lerp(targetCf, alpha)
	end
end))

trackConn(RunService.Heartbeat:Connect(function(dt)
	if not orbitEnabled then
		orbitTarget = nil
		return
	end
	if orbitTarget and not isValidTarget(orbitTarget) then
		orbitTarget = nil
	end
	if not orbitTarget then
		return
	end
	local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	local targetHrp = orbitTarget.Character and orbitTarget.Character:FindFirstChild("HumanoidRootPart")
	if not myHrp or not targetHrp then
		return
	end
	orbitAngle = (orbitAngle + dt * orbitSpeed) % (math.pi * 20)
	local targetPos = targetHrp.Position
	local dist = orbitDistance
	if orbitOpts.pulse then
		dist = orbitDistance * (1 + 0.35 * math.sin(orbitAngle * 1.7))
	end
	local mode = orbitOpts.mode
	local offset
	if mode == "Figure-8" then
		offset = Vector3.new(math.sin(orbitAngle) * dist, orbitHeight + math.cos(orbitAngle * 2) * 2, math.sin(orbitAngle * 2) * dist * 0.55)
	elseif mode == "Spiral" then
		local r = dist * (0.55 + 0.45 * math.sin(orbitAngle * 0.6))
		offset = Vector3.new(math.cos(orbitAngle) * r, orbitHeight + math.sin(orbitAngle * 1.2) * (dist * 0.45), math.sin(orbitAngle) * r)
	elseif mode == "Sphere" then
		local elev = math.sin(orbitAngle * 0.7) * (math.pi * 0.42)
		local horiz = math.cos(elev) * dist
		offset = Vector3.new(math.cos(orbitAngle) * horiz, orbitHeight + math.sin(elev) * dist, math.sin(orbitAngle) * horiz)
	elseif mode == "Vertical" then
		offset = Vector3.new(math.cos(orbitAngle * 0.35) * (dist * 0.35), orbitHeight + math.sin(orbitAngle) * dist, math.cos(orbitAngle) * dist)
	elseif mode == "Chaos" then
		offset = Vector3.new(
			math.sin(orbitAngle * 1.3) * dist,
			orbitHeight + math.sin(orbitAngle * 2.7) * (dist * 0.5),
			math.cos(orbitAngle * 1.9) * dist
		)
	else
		offset = Vector3.new(math.cos(orbitAngle) * dist, orbitHeight, math.sin(orbitAngle) * dist)
	end
	local newPos = targetPos + offset
	local cf = if orbitFaceTarget then CFrame.lookAt(newPos, targetPos) else CFrame.new(newPos)
	if orbitOpts.spin then
		orbitOpts.spinAngle = (orbitOpts.spinAngle + dt * 24) % (math.pi * 2)
		cf = cf * CFrame.Angles(0, orbitOpts.spinAngle, 0)
	end
	myHrp.CFrame = cf
	myHrp.AssemblyLinearVelocity = Vector3.zero
end))

trackConn(RunService.Heartbeat:Connect(function(dt)
	if not skyscraperEnabled then
		skyscraperTarget = nil
		return
	end
	if skyscraperTarget and not isValidTarget(skyscraperTarget) then
		skyscraperTarget = nil
	end
	if not skyscraperTarget then
		return
	end
	local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	local targetHrp = skyscraperTarget.Character and skyscraperTarget.Character:FindFirstChild("HumanoidRootPart")
	if not myHrp or not targetHrp then
		return
	end
	skyPhase += dt * skyscraperSpeed
	local targetPos = targetHrp.Position
	local strafeOffset = targetHrp.CFrame.RightVector * (math.sin(skyPhase) * skyscraperSpan)
	local newPos = targetPos + Vector3.new(0, skyscraperHeight, 0) + strafeOffset
	if skyscraperSpin then
		skySpinAngle = (skySpinAngle + dt * skyscraperSpinSpeed) % (math.pi * 2)
		myHrp.CFrame = CFrame.lookAt(newPos, targetPos) * CFrame.Angles(0, skySpinAngle, 0)
	else
		myHrp.CFrame = CFrame.lookAt(newPos, targetPos)
	end
	myHrp.AssemblyLinearVelocity = Vector3.zero
end))
