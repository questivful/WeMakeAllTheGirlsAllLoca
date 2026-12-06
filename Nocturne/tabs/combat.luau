combatTab = Window:AddTab("combat")
aimSec = combatTab:AddSection("cam lock", "left")
camGroup = aimSec:AddGroup("lock & sticky aim")

camGroup:AddToggle({
	Name = "cam lock",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		camLockEnabled = v
		if v then
			lockedTarget = pickCombatTarget()
		else
			lockedTarget = nil
		end
	end,
})

camGroup:AddToggle({
	Name = "right click lock",
	Default = false,
	Callback = function(v)
		rmbLockState.enabled = v
		if not v then
			rmbLockState.held = false
			if not camLockEnabled then
				lockedTarget = nil
			end
		end
	end,
})

camGroup:AddToggle({
	Name = "sticky aim",
	Default = true,
	Keybind = "NONE",
	Callback = function(v)
		stickyAim = v
	end,
})

camGroup:AddLabel({
	Text = "Keeps lock on target until unlocked or dead",
})

camGroup:AddDropdown({
	Name = "aim part",
	Options = { "HumanoidRootPart", "Head", "UpperTorso" },
	Default = "HumanoidRootPart",
	Callback = function(choice)
		camAimPart = choice
	end,
})

camGroup:AddSlider({
	Name = "smoothness",
	Min = 5,
	Max = 100,
	Step = 1,
	Default = 100,
	Callback = function(v)
		camSmoothness = v
	end,
})

camGroup:AddSlider({
	Name = "prediction",
	Min = 0,
	Max = 0.3,
	Step = 0.01,
	Default = 0.12,
	Callback = function(v)
		camPrediction = v
	end,
})

silentGroup = aimSec:AddGroup("silent aim & fov")

silentGroup:AddToggle({
	Name = "silent aim",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		silentAimEnabled = v
	end,
})

silentGroup:AddDropdown({
	Name = "silent aim part",
	Options = { "HumanoidRootPart", "Head", "UpperTorso" },
	Default = "HumanoidRootPart",
	Callback = function(choice)
		silentAimPart = choice
	end,
})

silentGroup:AddSlider({
	Name = "silent prediction",
	Min = 0,
	Max = 0.3,
	Step = 0.01,
	Default = 0.12,
	Callback = function(v)
		silentAimPrediction = v
	end,
})

silentGroup:AddToggle({
	Name = "wall check",
	Default = false,
	Callback = function(v)
		silentWallCheck = v
	end,
})

silentGroup:AddToggle({
	Name = "fov circle",
	Default = false,
	Color = fovCircleColor,
	Callback = function(v)
		fovCircleEnabled = v
	end,
	ColorCallback = function(c)
		fovCircleColor = c
	end,
})

silentGroup:AddSlider({
	Name = "fov radius",
	Min = 20,
	Max = 500,
	Step = 5,
	Default = 130,
	Callback = function(v)
		silentAimFov = v
	end,
})

silentGroup:AddSlider({
	Name = "fov thickness",
	Min = 1,
	Max = 6,
	Step = 0.5,
	Default = 1.5,
	Callback = function(v)
		fovThickness = v
	end,
})

silentGroup:AddSlider({
	Name = "fov transparency",
	Min = 10,
	Max = 100,
	Step = 5,
	Default = 100,
	Callback = function(v)
		fovTransparency = v
	end,
})

silentGroup:AddToggle({
	Name = "fov filled",
	Default = false,
	Callback = function(v)
		fovFilled = v
	end,
})

silentGroup:AddSlider({
	Name = "fov sides",
	Min = 12,
	Max = 100,
	Step = 4,
	Default = 64,
	Callback = function(v)
		fovSides = v
	end,
})

orbitSec = combatTab:AddSection("orbit", "right")
orbitGroup = orbitSec:AddGroup("player orbit")

orbitGroup:AddToggle({
	Name = "orbit",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		orbitEnabled = v
		if v then
			orbitTarget = pickCombatTarget()
		else
			orbitTarget = nil
		end
	end,
})

orbitGroup:AddSlider({
	Name = "orbit speed",
	Min = 1,
	Max = 30,
	Step = 0.5,
	Default = 10,
	Callback = function(v)
		orbitSpeed = v
	end,
})

orbitGroup:AddSlider({
	Name = "orbit distance",
	Min = 2,
	Max = 30,
	Step = 0.5,
	Default = 8,
	Callback = function(v)
		orbitDistance = v
	end,
})

orbitGroup:AddSlider({
	Name = "orbit height",
	Min = -5,
	Max = 15,
	Step = 0.5,
	Default = 2,
	Callback = function(v)
		orbitHeight = v
	end,
})

orbitGroup:AddToggle({
	Name = "face target",
	Default = true,
	Callback = function(v)
		orbitFaceTarget = v
	end,
})

orbitGroup:AddDropdown({
	Name = "orbit mode",
	Options = { "Circle", "Figure-8", "Spiral", "Sphere", "Vertical", "Chaos" },
	Default = "Circle",
	Callback = function(choice)
		orbitOpts.mode = choice
	end,
})

orbitGroup:AddToggle({
	Name = "orbit pulse",
	Default = false,
	Callback = function(v)
		orbitOpts.pulse = v
	end,
})

orbitGroup:AddToggle({
	Name = "character spin",
	Default = false,
	Callback = function(v)
		orbitOpts.spin = v
	end,
})

skyGroup = orbitSec:AddGroup("skyscraper")

skyGroup:AddToggle({
	Name = "skyscraper",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		skyscraperEnabled = v
		if v then
			skyscraperTarget = pickCombatTarget()
		else
			skyscraperTarget = nil
		end
	end,
})

skyGroup:AddSlider({
	Name = "sky height",
	Min = 50,
	Max = 500,
	Step = 10,
	Default = 200,
	Callback = function(v)
		skyscraperHeight = v
	end,
})

skyGroup:AddSlider({
	Name = "sky speed",
	Min = 5,
	Max = 60,
	Step = 1,
	Default = 25,
	Callback = function(v)
		skyscraperSpeed = v
	end,
})

skyGroup:AddSlider({
	Name = "sky span",
	Min = 10,
	Max = 150,
	Step = 5,
	Default = 60,
	Callback = function(v)
		skyscraperSpan = v
	end,
})

skyGroup:AddToggle({
	Name = "sky spin",
	Default = false,
	Callback = function(v)
		skyscraperSpin = v
	end,
})

skyGroup:AddSlider({
	Name = "spin speed",
	Min = 1,
	Max = 30,
	Step = 1,
	Default = 12,
	Callback = function(v)
		skyscraperSpinSpeed = v
	end,
})

skyGroup:AddLabel({
	Text = "Flies high above target & strafes back and forth",
})

function isGunTool(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end
	if tool.Name == "[Knife]" then
		return false
	end
	local ammo = tool:FindFirstChild("Ammo")
	local cd = tool:FindFirstChild("ShootingCooldown")
	return ammo ~= nil and ammo:IsA("IntValue") and ammo.Value > 0 and cd ~= nil
end

function collectLoadedGuns(char)
	local guns = {}
	local bp = lp:FindFirstChild("Backpack")
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if isGunTool(t) then
				table.insert(guns, t)
			end
		end
	end
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if isGunTool(t) then
				table.insert(guns, t)
			end
		end
	end
	return guns
end

function tryRapidFire()
	if not Window.ScreenGui.Parent then
		return
	end
	if not rapidFireEnabled or gunMacroEnabled then
		return
	end
	if UserInputService:GetFocusedTextBox() then
		return
	end
	if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return
	end
	local char = lp.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool and tool.Name ~= "[Knife]" then
		local ammo = tool:FindFirstChild("Ammo")
		if ammo and ammo:IsA("IntValue") and ammo.Value > 0 then
			tool:Activate()
		end
	end
end

trackConn(RunService.Heartbeat:Connect(tryRapidFire))
if RunService.PreSimulation then
	trackConn(RunService.PreSimulation:Connect(tryRapidFire))
end

gunMacroToken = 0

function startGunMacro()
	gunMacroToken += 1
	local myToken = gunMacroToken
	task.spawn(function()
		local warnedEmpty = false
		while gunMacroEnabled and myToken == gunMacroToken do
			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not char or not hum or hum.Health <= 0 then
				task.wait(0.1)
			else
				local guns = collectLoadedGuns(char)
				if #guns == 0 then
					if not warnedEmpty then
						warnedEmpty = true
						hum:UnequipTools()
						Library:Notify({ Title = "gun macro", Content = "out of ammo", Duration = 3 })
					end
					task.wait(0.15)
				else
					warnedEmpty = false
					for _, gun in ipairs(guns) do
						if not gunMacroEnabled or myToken ~= gunMacroToken or lp.Character ~= char or hum.Health <= 0 then
							break
						end
						local ammo = gun:FindFirstChild("Ammo")
						if ammo and ammo.Value > 0 then
							hum:EquipTool(gun)
							RunService.Heartbeat:Wait()
							if gunMacroEnabled and myToken == gunMacroToken and gun.Parent == char and ammo.Value > 0 then
								gun:Activate()
							end
							if gunMacroDelay > 0 then
								task.wait(gunMacroDelay)
							else
								RunService.Heartbeat:Wait()
							end
						end
					end
				end
			end
			RunService.Heartbeat:Wait()
		end
		if myToken == gunMacroToken then
			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:UnequipTools()
			end
		end
	end)
end

gunModGroup = orbitSec:AddGroup("gun mods")

gunModGroup:AddToggle({
	Name = "rapid fire",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		rapidFireEnabled = v
	end,
})

gunModGroup:AddToggle({
	Name = "gun macro",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		gunMacroEnabled = v
		if v then
			startGunMacro()
		else
			gunMacroToken += 1
		end
	end,
})

gunModGroup:AddSlider({
	Name = "macro delay (ms)",
	Min = 0,
	Max = 100,
	Step = 5,
	Default = 20,
	Callback = function(v)
		gunMacroDelay = v / 1000
	end,
})

gunModGroup:AddLabel({
	Text = "Rapid fire: hold LMB | Macro: cycles loaded guns",
})

cframeWalkEnabled = false
cframeWalkSpeed = 50
cframeJumpEnabled = false
cframeJumpPower = 60
antiSpawnKillEnabled = false

trackConn(RunService.Heartbeat:Connect(function(dt)
	if not cframeWalkEnabled then
		return
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local dir = hum.MoveDirection
	if dir.Magnitude > 0 then
		hrp.CFrame = hrp.CFrame + (dir.Unit * cframeWalkSpeed * dt)
	end
end))

UserInputService.JumpRequest:Connect(function()
	if not cframeJumpEnabled then
		return
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end
	local st = hum:GetState()
	if st ~= Enum.HumanoidStateType.Freefall and st ~= Enum.HumanoidStateType.FallingDown then
		local v = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(v.X, cframeJumpPower, v.Z)
	end
end)

function runAntiSpawnKill(char)
	if not antiSpawnKillEnabled or not char or not char.Parent then
		return
	end
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	local bp = lp:FindFirstChild("Backpack") or lp:WaitForChild("Backpack", 5)
	if not hrp or not bp or not antiSpawnKillEnabled or lp.Character ~= char then
		return
	end

	local spawnOrigin = hrp.CFrame
	local destroyY = workspace.FallenPartsDestroyHeight
	if type(destroyY) ~= "number" or destroyY ~= destroyY then
		destroyY = -500
	end
	local safeVoidY = math.max(destroyY + 120, -350)
	local voidCf = CFrame.new(spawnOrigin.X, safeVoidY, spawnOrigin.Z)

	local holding = true
	local hbConn
	hbConn = RunService.Heartbeat:Connect(function()
		if not holding or not antiSpawnKillEnabled or lp.Character ~= char or not hrp.Parent then
			if hbConn then
				hbConn:Disconnect()
			end
			return
		end
		hrp.CFrame = voidCf
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end)

	local startClock = os.clock()
	while holding and antiSpawnKillEnabled and lp.Character == char and hrp.Parent do
		if bp:FindFirstChildOfClass("Tool") or char:FindFirstChildOfClass("Tool") then
			task.wait(0.15)
			break
		end
		if os.clock() - startClock >= 6 then
			break
		end
		task.wait(0.05)
	end

	holding = false
	if hbConn then
		hbConn:Disconnect()
	end
	if lp.Character == char and hrp.Parent then
		hrp.CFrame = spawnOrigin
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
end

trackConn(lp.CharacterAdded:Connect(function(char)
	task.spawn(runAntiSpawnKill, char)
end))
