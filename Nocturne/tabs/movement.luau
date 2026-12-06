moveTab = Window:AddTab("movement")
cframeSec = moveTab:AddSection("cframe movement", "left")

walkGroup = cframeSec:AddGroup("cframe walk")
walkGroup:AddToggle({
	Name = "cframe walk",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		cframeWalkEnabled = v
	end,
})

walkGroup:AddSlider({
	Name = "walk speed",
	Min = 1,
	Max = 200,
	Step = 1,
	Default = 50,
	Callback = function(v)
		cframeWalkSpeed = v
	end,
})

jumpGroup = cframeSec:AddGroup("cframe jump")
jumpGroup:AddToggle({
	Name = "cframe jump",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		cframeJumpEnabled = v
	end,
})

jumpGroup:AddSlider({
	Name = "jump power",
	Min = 10,
	Max = 200,
	Step = 5,
	Default = 60,
	Callback = function(v)
		cframeJumpPower = v
	end,
})

do
	local spinbotEnabled = false
	local spinSpeed = 15
	local spinGroup = cframeSec:AddGroup("spinbot")

	spinGroup:AddToggle({
		Name = "spinbot",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			spinbotEnabled = v
			if not v then
				local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.AutoRotate = true
				end
			end
		end,
	})

	spinGroup:AddSlider({
		Name = "spin speed",
		Min = 1,
		Max = 50,
		Step = 1,
		Default = 15,
		Callback = function(v)
			spinSpeed = v
		end,
	})

	trackConn(RunService.RenderStepped:Connect(function(dt)
		if not spinbotEnabled then
			return
		end
		local char = lp.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hrp and hum and hum.Health > 0 and not hum.Sit then
			hum.AutoRotate = false
			hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinSpeed * 45 * dt), 0)
		end
	end))
end

protSec = moveTab:AddSection("protection", "right")
spawnProtGroup = protSec:AddGroup("anti spawn-kill")

spawnProtGroup:AddToggle({
	Name = "anti spawn-kill",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		antiSpawnKillEnabled = v
	end,
})

spawnProtGroup:AddLabel({
	Text = "Holds in safe void on spawn until tools load",
})

do
legitMacroEnabled = false
legitMacroKey = Enum.KeyCode.X
legitMacroSpeed = 9.62
legitMacroUseTools = true
legitMacroUseAnim = true

macroHolding = false
macroSequencing = false
macroSeqId = 0
macroPart = nil
macroWeld = nil
macroMassConn = nil
macroUpdating = false
macroAnimTrack = nil
macroAnimObj = nil

function setMacroHeld(held)
	if not macroPart or not macroPart.Parent then
		return
	end
	local desired = not held
	if macroPart.Massless == desired then
		return
	end
	macroUpdating = true
	pcall(function()
		macroPart.Massless = desired
	end)
	macroUpdating = false
end

function destroyLegitMacroPart()
	if macroMassConn then
		macroMassConn:Disconnect()
		macroMassConn = nil
	end
	if macroPart then
		macroPart:Destroy()
		macroPart = nil
	end
	if macroWeld then
		macroWeld:Destroy()
		macroWeld = nil
	end
end

function stopLegitMacroAnim()
	if macroAnimTrack then
		pcall(function() macroAnimTrack.Looped = false end)
		pcall(function() macroAnimTrack:Stop(0.1) end)
		pcall(function() macroAnimTrack:Destroy() end)
		macroAnimTrack = nil
	end
	if macroAnimObj then
		pcall(function() macroAnimObj:Destroy() end)
		macroAnimObj = nil
	end
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum)
	if animator then
		pcall(function()
			for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
				local anim = t.Animation
				if anim and string.find(anim.AnimationId, "15609995579", 1, true) then
					t.Looped = false
					t:Stop(0.1)
				end
			end
		end)
	end
end

function createLegitMacroPart(char)
	destroyLegitMacroPart()
	if not legitMacroEnabled or not char then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local part = Instance.new("Part")
	part.Name = "VoxMacroPart"
	part.Size = Vector3.new(1.196, 1.203, 1.2)
	part.Transparency = 1
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.Anchored = true
	local dir = Vector3.new(0, 1.5, -9.5).Unit
	part.CFrame = hrp.CFrame * CFrame.new(dir * math.max(0.1, legitMacroSpeed))
	part.Parent = char

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp
	weld.Part1 = part
	weld.Parent = part
	part.Anchored = false

	macroPart = part
	macroWeld = weld
	macroMassConn = part:GetPropertyChangedSignal("Massless"):Connect(function()
		if macroUpdating then
			return
		end
		local desired = not macroHolding
		if part.Massless ~= desired then
			macroUpdating = true
			pcall(function() part.Massless = desired end)
			macroUpdating = false
		end
	end)
	setMacroHeld(macroHolding)
end

function runLegitMacroSequence(seqId)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or hum.Health <= 0 or seqId ~= macroSeqId then
		return
	end

	if legitMacroUseTools then
		if char:FindFirstChildOfClass("Tool") then
			pcall(function() hum:UnequipTools() end)
			local t0 = tick()
			while char:FindFirstChildOfClass("Tool") and tick() - t0 < 0.3 do
				RunService.Heartbeat:Wait()
			end
			if seqId ~= macroSeqId then
				return
			end
			createLegitMacroPart(char)
		end
	end

	if hum.MoveDirection.Magnitude > 0.01 or hum:GetState() == Enum.HumanoidStateType.Jumping then
		setMacroHeld(true)
		return
	end

	if legitMacroUseAnim then
		stopLegitMacroAnim()
		local animator = hum:FindFirstChildOfClass("Animator") or hum
		local anim = Instance.new("Animation")
		anim.AnimationId = "rbxassetid://15609995579"
		local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
		if ok and track then
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = false
			pcall(function() track:Play(0) end)
			macroAnimTrack = track
			macroAnimObj = anim
		else
			anim:Destroy()
		end
	end

	if legitMacroUseTools then
		task.wait(0.15)
		if seqId ~= macroSeqId or not legitMacroEnabled then
			return
		end
		local bp = lp:FindFirstChildOfClass("Backpack")
		local tool = (bp and bp:FindFirstChild("[Revolver]")) or char:FindFirstChild("[Revolver]")
		if tool and tool:IsA("Tool") then
			pcall(function() hum:EquipTool(tool) end)
			task.wait(0.25)
			if seqId ~= macroSeqId then
				return
			end
			pcall(function() hum:UnequipTools() end)
			local t0 = tick()
			while char:FindFirstChildOfClass("Tool") and tick() - t0 < 0.3 do
				RunService.Heartbeat:Wait()
			end
			createLegitMacroPart(char)
		end
	end

	if macroHolding and seqId == macroSeqId then
		setMacroHeld(true)
	end
end

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if gp or not legitMacroEnabled or UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == legitMacroKey and not macroHolding then
		macroHolding = true
		macroSequencing = true
		macroSeqId += 1
		local id = macroSeqId
		task.spawn(function()
			pcall(runLegitMacroSequence, id)
			if id == macroSeqId then
				macroSequencing = false
			end
		end)
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == legitMacroKey then
		macroHolding = false
		setMacroHeld(false)
	end
end))

trackConn(RunService.Heartbeat:Connect(function()
	if not legitMacroEnabled then
		if macroAnimTrack then
			stopLegitMacroAnim()
		end
		return
	end
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local isMoving = not hum
		or hum.Health <= 0
		or hum.MoveDirection.Magnitude > 0.01
		or hum.Jump
		or hum:GetState() == Enum.HumanoidStateType.Jumping
		or hum:GetState() == Enum.HumanoidStateType.Freefall
		or (hrp and Vector2.new(hrp.AssemblyLinearVelocity.X, hrp.AssemblyLinearVelocity.Z).Magnitude > 1.5)
	if macroAnimTrack and (not macroAnimTrack.IsPlaying or isMoving) then
		stopLegitMacroAnim()
	end
	if char and not macroPart then
		createLegitMacroPart(char)
	end
end))

trackConn(lp.CharacterAdded:Connect(function(char)
	stopLegitMacroAnim()
	macroSeqId += 1
	macroHolding = false
	macroSequencing = false
	if legitMacroEnabled then
		char:WaitForChild("HumanoidRootPart", 5)
		createLegitMacroPart(char)
	end
end))

macroSec = moveTab:AddSection("legit macro", "right")
macroGroup = macroSec:AddGroup("macro")

macroGroup:AddToggle({
	Name = "legit macro",
	Default = false,
	Callback = function(v)
		legitMacroEnabled = v
		if v then
			if lp.Character then
				createLegitMacroPart(lp.Character)
			end
		else
			macroHolding = false
			macroSeqId += 1
			stopLegitMacroAnim()
			destroyLegitMacroPart()
		end
	end,
})

macroGroup:AddKeybind({
	Name = "macro key",
	Default = Enum.KeyCode.X,
	ChangedCallback = function(newKey)
		legitMacroKey = newKey
	end,
})

macroGroup:AddSlider({
	Name = "macro speed",
	Min = 1,
	Max = 20,
	Step = 0.1,
	Default = 9.6,
	Callback = function(v)
		legitMacroSpeed = v
		if legitMacroEnabled and lp.Character then
			createLegitMacroPart(lp.Character)
		end
	end,
})

macroGroup:AddToggle({
	Name = "use tools",
	Default = true,
	Callback = function(v)
		legitMacroUseTools = v
	end,
})

macroGroup:AddToggle({
	Name = "use animation",
	Default = true,
	Callback = function(v)
		legitMacroUseAnim = v
	end,
})

macroGroup:AddLabel({
	Text = "Hold macro key to speed-glitch (optional tool/anim)",
})
end

do
	local Lighting = game:GetService("Lighting")
	local TeleportService = game:GetService("TeleportService")
	local VirtualUser = game:GetService("VirtualUser")
