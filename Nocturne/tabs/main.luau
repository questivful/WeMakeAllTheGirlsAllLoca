tab = Window:AddTab("Main")
sec = tab:AddSection("hitbox expander", "left")

hitboxGroup = sec:AddGroup("hitbox")
hitboxGroup:AddToggle({
	Name = "enable hitbox",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		on = v
		step()
	end,
})

hitboxGroup:AddSlider({
	Name = "hitbox size",
	Min = 2,
	Max = 50,
	Step = 1,
	Default = 11,
	Callback = function(v)
		sz = v
		step()
	end,
})

hitboxGroup:AddToggle({
	Name = "show hitbox",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		vis = v
		step()
	end,
})

hitboxGroup:AddToggle({
	Name = "redirect hitbox particles",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		redirectParticles = v
		updateParticleRedirect()
	end,
})

combatGroup = sec:AddGroup("combat & camera")
combatGroup:AddToggle({
	Name = "dynamic hitbox",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		dynamicHitbox = v
		step()
	end,
})

combatGroup:AddToggle({
	Name = "trigger bot",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		triggerBot = v
	end,
})

combatGroup:AddToggle({
	Name = "ignore k.o / dead",
	Default = true,
	Callback = function(v)
		ignoreKO = v
		step()
	end,
})

combatGroup:AddToggle({
	Name = "anti fling",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		antiFling = v
	end,
})

do
	local antiStomp = false
	trackConn(RunService.Heartbeat:Connect(function()
		if not antiStomp then
			return
		end
		local char = lp.Character
		if not char then
			return
		end
		local be = char:FindFirstChild("BodyEffects")
		local ko = be and be:FindFirstChild("K.O")
		if ko and ko:IsA("BoolValue") and ko.Value == true then
			pcall(function()
				workspace.FallenPartsDestroyHeight = 0 / 0
			end)
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = CFrame.new(hrp.Position.X, -500, hrp.Position.Z)
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				pcall(function() hum.Health = 0 end)
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Dead) end)
				pcall(function() char:BreakJoints() end)
			end
		end
	end))
	combatGroup:AddToggle({
		Name = "anti stomp",
		Default = false,
		Keybind = "NONE",
		Callback = function(v)
			antiStomp = v
			if v then
				pcall(function()
					workspace.FallenPartsDestroyHeight = 0 / 0
				end)
			end
		end,
	})
end

combatGroup:AddLabel({
	Text = "Dynamic shrinks near cam | Trigger auto-fires | K.O skips down",
})

targetSec = tab:AddSection("targets & truth", "left")
targetSec:AddLabel({
	Text = "Hover + Alt+E = target | Hover + Alt+Q = whitelist",
})
targetListCtrl = nil
whitelistCtrl = nil

function buildPlayerEntries(map)
	local entries = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			table.insert(entries, {
				Name = p.Name,
				Selected = map[string.lower(p.Name)] == true,
			})
		end
	end
	return entries
end

refreshPlayerLists = function()
	if targetListCtrl then
		targetListCtrl.Refresh(buildPlayerEntries(targets))
	end
	if whitelistCtrl then
		whitelistCtrl.Refresh(buildPlayerEntries(whitelist))
	end
end

targetListCtrl = targetSec:AddTargetList({
	Name = "target list (empty = all)",
	NoSave = true,
	InitialTargets = buildPlayerEntries(targets),
	Callback = function(selectedMap)
		table.clear(targets)
		for name, sel in pairs(selectedMap) do
			if sel then
				targets[string.lower(name)] = true
			end
		end
		step()
	end,
})

targetSec:AddButton({
	Name = "target all (clear targets)",
	Callback = function()
		table.clear(targets)
		step()
		refreshPlayerLists()
		Library:Notify({ Title = "target", Content = "targeting all players", Duration = 2 })
	end,
})

whitelistCtrl = targetSec:AddTargetList({
	Name = "truth / whitelist (ignored)",
	NoSave = true,
	InitialTargets = buildPlayerEntries(whitelist),
	Callback = function(selectedMap)
		for k in pairs(whitelist) do
			if not selectedMap[k] then
				manualUnwhitelist[k] = true
			end
		end
		table.clear(whitelist)
		for name, sel in pairs(selectedMap) do
			local k = string.lower(name)
			if sel then
				whitelist[k] = true
				manualUnwhitelist[k] = nil
			else
				manualUnwhitelist[k] = true
			end
		end
		step()
	end,
})

targetSec:AddButton({
	Name = "clear whitelist",
	Callback = function()
		for k in pairs(whitelist) do
			manualUnwhitelist[k] = true
		end
		table.clear(whitelist)
		step()
		refreshPlayerLists()
		Library:Notify({ Title = "whitelist", Content = "cleared whitelist", Duration = 2 })
	end,
})

autoWhitelistFriends = false
autoWhitelistCrew = false
userGroupsCache = {}
friendIdsCache = {}

function getFriendIdSet(userId)
	if not userId then
		return nil
	end
	if friendIdsCache[userId] then
		return friendIdsCache[userId]
	end
	local set = {}
	local ok, pages = pcall(function()
		return Players:GetFriendsAsync(userId)
	end)
	if ok and pages then
		while true do
			local okPage, items = pcall(function()
				return pages:GetCurrentPage()
			end)
			if okPage and type(items) == "table" then
				for _, entry in ipairs(items) do
					if entry.Id then
						set[entry.Id] = true
					end
				end
			end
			if pages.IsFinished then
				break
			end
			local okNext = pcall(function()
				pages:AdvanceToNextPageAsync()
			end)
			if not okNext then
				break
			end
		end
		friendIdsCache[userId] = set
		return set
	end
	return nil
end

function isFriendOfFriend(targetPlayer)
	if not targetPlayer or targetPlayer == lp then
		return false
	end
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= lp and other ~= targetPlayer then
			local okA, isMyFriend = pcall(function()
				return lp:IsFriendsWith(other.UserId)
			end)
			if okA and isMyFriend then
				local okB, isMutual = pcall(function()
					return other:IsFriendsWith(targetPlayer.UserId)
				end)
				if okB and isMutual then
					return true
				end
			end
		end
	end
	local myFriends = getFriendIdSet(lp.UserId)
	if myFriends then
		local targetFriends = getFriendIdSet(targetPlayer.UserId)
		if targetFriends then
			for fid in pairs(targetFriends) do
				if myFriends[fid] then
					return true
				end
			end
		end
	end
	return false
end

function getLocalCrewId()
	local df = lp:FindFirstChild("DataFolder")
	local info = df and df:FindFirstChild("Information")
	local crew = info and info:FindFirstChild("Crew")
	if crew and crew.Value ~= nil then
		local str = tostring(crew.Value)
		if str ~= "" and str ~= "0" then
			return str, tonumber(str)
		end
	end
	return nil, nil
end

function isUserInGroupHttp(userId, targetGroupId)
	if not userId or not targetGroupId then
		return false
	end
	local cached = userGroupsCache[userId]
	if cached then
		return cached[targetGroupId] == true
	end
	local ok, body = pcall(function()
		return game:HttpGet("https://groups.roblox.com/v2/users/" .. tostring(userId) .. "/groups/roles")
	end)
	if not ok or type(body) ~= "string" then
		return false
	end
	local okDec, decoded = pcall(function()
		return HttpService:JSONDecode(body)
	end)
	if not okDec or type(decoded) ~= "table" or type(decoded.data) ~= "table" then
		return false
	end
	local map = {}
	for _, entry in ipairs(decoded.data) do
		local grp = entry.group
		if type(grp) == "table" and grp.id then
			map[tonumber(grp.id)] = true
		end
	end
	userGroupsCache[userId] = map
	return map[targetGroupId] == true
end

function isPlayerInSameCrew(p, myCrewStr, myCrewNum)
	local pDf = p:FindFirstChild("DataFolder")
	local pInfo = pDf and pDf:FindFirstChild("Information")
	local pCrew = pInfo and pInfo:FindFirstChild("Crew")
	if pCrew and pCrew.Value ~= nil and tostring(pCrew.Value) == myCrewStr then
		return true
	end
	if myCrewNum then
		local okGrp, inGrp = pcall(function()
			return p:IsInGroup(myCrewNum)
		end)
		if okGrp and inGrp then
			return true
		end
		if isUserInGroupHttp(p.UserId, myCrewNum) then
			return true
		end
	end
	return false
end

function checkAutoWhitelistPlayer(p)
	if not p or p == lp then
		return
	end
	local key = string.lower(p.Name)
	if whitelist[key] or manualUnwhitelist[key] then
		return
	end

	if autoWhitelistFriends then
		local okFr, isFr = pcall(function()
			return lp:IsFriendsWith(p.UserId)
		end)
		if okFr and isFr then
			whitelist[key] = true
			step()
			if refreshPlayerLists then
				refreshPlayerLists()
			end
			Library:Notify({ Title = "auto whitelist", Content = "friend: " .. p.Name, Duration = 3 })
			showLeftPlayerToast(p, p.Name, "auto-whitelisted (friend)", function()
				whitelist[key] = nil
				step()
				if refreshPlayerLists then
					refreshPlayerLists()
				end
			end)
			return
		end
		if isFriendOfFriend(p) then
			whitelist[key] = true
			step()
			if refreshPlayerLists then
				refreshPlayerLists()
			end
			Library:Notify({ Title = "auto whitelist", Content = "mutual friend: " .. p.Name, Duration = 3 })
			showLeftPlayerToast(p, p.Name, "auto-whitelisted (mutual friend)", function()
				whitelist[key] = nil
				step()
				if refreshPlayerLists then
					refreshPlayerLists()
				end
			end)
			return
		end
	end

	if autoWhitelistCrew then
		local myCrewStr, myCrewNum = getLocalCrewId()
		if myCrewStr and isPlayerInSameCrew(p, myCrewStr, myCrewNum) then
			whitelist[key] = true
			step()
			if refreshPlayerLists then
				refreshPlayerLists()
			end
			Library:Notify({ Title = "auto whitelist", Content = "crew: " .. p.Name, Duration = 3 })
			showLeftPlayerToast(p, p.Name, "auto-whitelisted (crew)", function()
				whitelist[key] = nil
				step()
				if refreshPlayerLists then
					refreshPlayerLists()
				end
			end)
		end
	end
end

function scanAutoWhitelist()
	if not autoWhitelistFriends and not autoWhitelistCrew then
		return
	end
	task.spawn(function()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp then
				checkAutoWhitelistPlayer(p)
			end
		end
	end)
end

autoWlGroup = targetSec:AddGroup("auto whitelist")

autoWlGroup:AddToggle({
	Name = "auto whitelist friends",
	Default = false,
	Callback = function(v)
		autoWhitelistFriends = v
		if v then
			scanAutoWhitelist()
		end
	end,
})

autoWlGroup:AddToggle({
	Name = "auto whitelist crew",
	Default = false,
	Callback = function(v)
		autoWhitelistCrew = v
		if v then
			scanAutoWhitelist()
		end
	end,
})

autoWlGroup:AddLabel({
	Text = "Auto-whitelists Roblox friends & same Crew ID/group",
})

task.spawn(function()
	local df = lp:WaitForChild("DataFolder", 10)
	local info = df and df:WaitForChild("Information", 10)
	local crew = info and info:WaitForChild("Crew", 10)
	if crew and crew:IsA("ValueBase") then
		trackConn(crew.Changed:Connect(function()
			if autoWhitelistCrew then
				scanAutoWhitelist()
			end
		end))
	end
end)

trackConn(Players.PlayerAdded:Connect(function(p)
	task.defer(refreshPlayerLists)
	task.spawn(function()
		task.wait(1)
		if p.Parent then
			checkAutoWhitelistPlayer(p)
		end
	end)
end))

trackConn(Players.PlayerRemoving:Connect(function()
	task.defer(refreshPlayerLists)
end))

hoverRayParams = RaycastParams.new()
hoverRayParams.FilterType = Enum.RaycastFilterType.Exclude
hoverRayParams.IgnoreWater = true

function getHoveredPlayer()
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	local mouseLoc = UserInputService:GetMouseLocation()
	local ray = cam:ViewportPointToRay(mouseLoc.X, mouseLoc.Y)
	hoverRayParams.FilterDescendantsInstances = if lp.Character then { lp.Character } else {}
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, hoverRayParams)
	if not hit or not hit.Instance then
		return nil
	end
	local cur = hit.Instance
	while cur and cur ~= workspace do
		local p = Players:GetPlayerFromCharacter(cur)
		if p and p ~= lp then
			return p
		end
		cur = cur.Parent
	end
	return nil
end

trackConn(UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	local altHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
	if not altHeld then
		return
	end
	if input.KeyCode == Enum.KeyCode.E then
		local p = getHoveredPlayer()
		if p then
			local key = string.lower(p.Name)
			if targets[key] then
				targets[key] = nil
				Library:Notify({ Title = "target", Content = "removed target: " .. p.Name, Duration = 2 })
			else
				targets[key] = true
				Library:Notify({ Title = "target", Content = "targeted: " .. p.Name, Duration = 2 })
				showLeftPlayerToast(p, p.Name, "added to target list", function()
					targets[key] = nil
					step()
					if refreshPlayerLists then
						refreshPlayerLists()
					end
				end)
			end
			step()
			if refreshPlayerLists then
				refreshPlayerLists()
			end
		end
	elseif input.KeyCode == Enum.KeyCode.Q then
		local p = getHoveredPlayer()
		if p then
			local key = string.lower(p.Name)
			if whitelist[key] then
				whitelist[key] = nil
				manualUnwhitelist[key] = true
				Library:Notify({ Title = "whitelist", Content = "unwhitelisted: " .. p.Name, Duration = 2 })
			else
				whitelist[key] = true
				manualUnwhitelist[key] = nil
				Library:Notify({ Title = "whitelist", Content = "whitelisted: " .. p.Name, Duration = 2 })
				showLeftPlayerToast(p, p.Name, "added to whitelist", function()
					whitelist[key] = nil
					manualUnwhitelist[key] = true
					step()
					if refreshPlayerLists then
						refreshPlayerLists()
					end
				end)
			end
			step()
			if refreshPlayerLists then
				refreshPlayerLists()
			end
		end
	end
end))

do
autoMask = false
autoEquipMask = false
stopMaskAcquire = nil
usedMaskTools = setmetatable({}, { __mode = "k" })
maskEquipBusy = false

function equipAndUseMask(char, specificTool)
	if not autoEquipMask or not char or not char.Parent or maskEquipBusy then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	local bp = lp:FindFirstChild("Backpack") or lp:WaitForChild("Backpack", 5)
	if not hum or not bp or not autoEquipMask or lp.Character ~= char then
		return
	end

	local maskTool = specificTool
		or (bp:FindFirstChild("[Mask]"))
		or (char:FindFirstChild("[Mask]"))
	if not maskTool or not maskTool:IsA("Tool") or maskTool.Name ~= "[Mask]" then
		return
	end
	if usedMaskTools[maskTool] then
		return
	end

	usedMaskTools[maskTool] = true
	maskEquipBusy = true

	local ancConn
	ancConn = maskTool.AncestryChanged:Connect(function()
		if maskTool.Parent ~= bp and maskTool.Parent ~= char then
			usedMaskTools[maskTool] = nil
			if ancConn and ancConn.Connected then
				ancConn:Disconnect()
			end
		end
	end)

	pcall(function()
		if maskTool.Parent ~= char then
			hum:EquipTool(maskTool)
			local t0 = os.clock()
			while maskTool.Parent ~= char and os.clock() - t0 < 0.5 and autoEquipMask and lp.Character == char do
				RunService.Heartbeat:Wait()
			end
		end
		if autoEquipMask and lp.Character == char and hum.Health > 0 and maskTool.Parent == char then
			maskTool:Activate()
			RunService.Heartbeat:Wait()
		end
		if lp.Character == char and hum.Parent then
			hum:UnequipTools()
		end
	end)

	maskEquipBusy = false
end

function watchMaskContainer(container, char)
	if not container then
		return
	end
	trackConn(container.ChildAdded:Connect(function(child)
		if autoEquipMask and child:IsA("Tool") and child.Name == "[Mask]" and not usedMaskTools[child] then
			task.spawn(equipAndUseMask, char, child)
		end
	end))
end

function acquireMask(char, onAcquired)
	if not autoMask or not char or not char.Parent then
		return
	end

	if stopMaskAcquire then
		stopMaskAcquire()
	end

	local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 10)
	local bp = lp:FindFirstChild("Backpack") or lp:WaitForChild("Backpack", 10)
	if not hrp or not bp or not autoMask or lp.Character ~= char then
		return
	end

	if bp:FindFirstChild("[Mask]") or char:FindFirstChild("[Mask]") then
		if onAcquired then
			onAcquired(char)
		end
		return
	end

	local shop = workspace:FindFirstChild("Ignored") and workspace.Ignored:FindFirstChild("Shop")
	local t = shop and shop:GetChildren()[54]
	local cd = t and t:FindFirstChildOfClass("ClickDetector")
	local head = t and t:FindFirstChild("Head")
	if not t or not cd or not head then
		return
	end

	local origCf = hrp.CFrame
	local origVel = hrp.AssemblyLinearVelocity
	local startedAt = os.clock()
	local active = true
	local hbConn, bpConn, chConn, remConn

	local function stop(acquired)
		if not active then
			return
		end
		active = false
		pcall(function()
			RunService:UnbindFromRenderStep("MaskDesync")
		end)
		if hbConn then
			hbConn:Disconnect()
		end
		if bpConn then
			bpConn:Disconnect()
		end
		if chConn then
			chConn:Disconnect()
		end
		if remConn then
			remConn:Disconnect()
		end
		if stopMaskAcquire == stop then
			stopMaskAcquire = nil
		end
		if hrp and hrp.Parent then
			hrp.CFrame = origCf
			hrp.AssemblyLinearVelocity = origVel
		end
		if acquired and onAcquired then
			task.spawn(onAcquired, char)
		end
	end

	stopMaskAcquire = stop

	local function check(child)
		if child.Name == "[Mask]" then
			stop(true)
		end
	end

	bpConn = bp.ChildAdded:Connect(check)
	chConn = char.ChildAdded:Connect(check)
	remConn = char.AncestryChanged:Connect(function(_, parent)
		if not parent then
			stop(false)
		end
	end)

	fireclickdetector(cd)

	RunService:BindToRenderStep("MaskDesync", Enum.RenderPriority.Camera.Value - 1, function()
		if not active or not autoMask then
			stop(false)
			return
		end
		fireclickdetector(cd)
		if hrp and hrp.Parent then
			hrp.CFrame = origCf
			hrp.AssemblyLinearVelocity = origVel
		end
	end)

	hbConn = RunService.Heartbeat:Connect(function()
		if not active or not autoMask or not hrp or not hrp.Parent then
			stop(false)
			return
		end
		if bp:FindFirstChild("[Mask]") or char:FindFirstChild("[Mask]") then
			stop(true)
			return
		end
		if os.clock() - startedAt > 4 then
			stop(false)
			return
		end
		if (hrp.Position - head.Position).Magnitude > 15 then
			origCf = hrp.CFrame
			origVel = hrp.AssemblyLinearVelocity
		end
		local t = os.clock() * 60
		local j = 0.5 + math.sin(t) * 0.35
		hrp.CFrame = head.CFrame * CFrame.new(0, j, 0)
		hrp.AssemblyLinearVelocity = Vector3.new(math.sin(t) * 2.5, 2, math.cos(t) * 2.5)
		fireclickdetector(cd)
		fireclickdetector(cd)
	end)
end

function handleSpawnMask(char)
	if not char then
		return
	end
	watchMaskContainer(char, char)
	task.spawn(function()
		local bp = lp:FindFirstChild("Backpack") or lp:WaitForChild("Backpack", 5)
		if bp and lp.Character == char then
			watchMaskContainer(bp, char)
		end
	end)
	if autoMask then
		acquireMask(char, function(c)
			if autoEquipMask then
				equipAndUseMask(c)
			end
		end)
	elseif autoEquipMask then
		equipAndUseMask(char)
	end
end

if lp.Character then
	watchMaskContainer(lp.Character, lp.Character)
	watchMaskContainer(lp:FindFirstChild("Backpack"), lp.Character)
end

trackConn(lp.CharacterAdded:Connect(function(char)
	task.spawn(handleSpawnMask, char)
end))

maskSec = tab:AddSection("auto mask", "right")
maskGroup = maskSec:AddGroup("spawn mask")

maskGroup:AddToggle({
	Name = "auto mask",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		autoMask = v
		if v then
			if lp.Character then
				task.spawn(handleSpawnMask, lp.Character)
			end
		elseif stopMaskAcquire then
			stopMaskAcquire()
		end
	end,
})

maskGroup:AddToggle({
	Name = "equip mask",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		autoEquipMask = v
		if v and lp.Character and not stopMaskAcquire then
			task.spawn(equipAndUseMask, lp.Character)
		end
	end,
})

maskGroup:AddLabel({
	Text = "Auto-buys [Mask] & equips/activates new [Mask]",
})
end

charSec = tab:AddSection("character", "right")
charBox = charSec:AddGroup()

charViewport = Instance.new("ViewportFrame")
charViewport.Name = "CharacterPreview"
charViewport.Size = UDim2.new(1, 0, 0, 200)
charViewport.BackgroundColor3 = Window.CurrentTheme.Background
charViewport.BackgroundTransparency = 0
charViewport.BorderSizePixel = 0
charViewport.Ambient = Color3.fromRGB(205, 205, 205)
charViewport.LightColor = Color3.fromRGB(255, 255, 255)
charViewport.LightDirection = Vector3.new(-1, -1, -1)
charViewport.Parent = charBox.Frame
Window:BindTheme(charViewport, "BackgroundColor3", "Background")

vpWorld = Instance.new("WorldModel")
vpWorld.Parent = charViewport

vpCam = Instance.new("Camera")
vpCam.FieldOfView = 40
vpCam.Parent = charViewport
charViewport.CurrentCamera = vpCam

vpSrcChar = nil
vpSrcHrp = nil
vpDstOrigin = CFrame.new(0, 0, 0)
vpPartPairs = {}

function updateCharacterPreview(char)
	if not char or not char.Parent then
		return
	end
	vpSrcChar = nil
	vpSrcHrp = nil
	table.clear(vpPartPairs)

	for _, child in ipairs(vpWorld:GetChildren()) do
		child:Destroy()
	end

	local prevArchivable = char.Archivable
	char.Archivable = true
	local ok, clone = pcall(function()
		return char:Clone()
	end)
	char.Archivable = prevArchivable
	if not ok or not clone then
		return
	end

	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("LuaSourceContainer") or desc:IsA("Sound") or desc:IsA("ForceField") or desc:IsA("BillboardGui") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
		elseif desc:IsA("Humanoid") then
			desc.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			desc.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end
	end

	clone.Parent = vpWorld
	clone:PivotTo(CFrame.new(0, 0, 0))

	local cf, size = clone:GetBoundingBox()
	local center = cf.Position
	local dstHrp = clone:FindFirstChild("HumanoidRootPart")
	local srcHrp = char:FindFirstChild("HumanoidRootPart")
	local forward = if dstHrp then dstHrp.CFrame.LookVector else cf.LookVector
	local dist = math.max(size.Y, size.X) * 1.45
	vpCam.CFrame = CFrame.lookAt(center + forward * dist + Vector3.new(0, size.Y * 0.03, 0), center)

	if dstHrp and srcHrp then
		vpDstOrigin = dstHrp.CFrame
		vpSrcChar = char
		vpSrcHrp = srcHrp
		for _, dstPart in ipairs(clone:GetDescendants()) do
			if dstPart:IsA("BasePart") and dstPart ~= dstHrp then
				local srcPart = char:FindFirstChild(dstPart.Name, true)
				if srcPart and srcPart:IsA("BasePart") then
					table.insert(vpPartPairs, { src = srcPart, dst = dstPart })
				end
			end
		end
	end
end

trackConn(RunService.RenderStepped:Connect(function()
	if not Window.IsVisible or Window.ActiveTab ~= tab then
		return
	end
	if not vpSrcChar or not vpSrcChar.Parent or not vpSrcHrp or not vpSrcHrp.Parent then
		return
	end
	local baseInv = vpSrcHrp.CFrame:Inverse()
	for _, pair in ipairs(vpPartPairs) do
		if pair.src.Parent and pair.dst.Parent then
			pair.dst.CFrame = vpDstOrigin * (baseInv * pair.src.CFrame)
		end
	end
end))

trackConn(lp.CharacterAdded:Connect(function(char)
	task.spawn(function()
		char:WaitForChild("HumanoidRootPart", 10)
		task.wait(0.8)
		if lp.Character == char then
			updateCharacterPreview(char)
		end
	end)
end))

if lp.Character then
	task.spawn(updateCharacterPreview, lp.Character)
end

deflectiveBullet = false
deflectHideAnims = true
deflectHideTools = true
bulletDamageMultiplier = 0

env = (typeof(getgenv) == "function" and getgenv()) or _G
for _, key in ipairs({ "_mainCleanup", "_animBlacklistCleanup" }) do
	if type(env[key]) == "function" then
		pcall(env[key])
		env[key] = nil
	end
end

if _G.ShootCleanup then
	pcall(_G.ShootCleanup)
end

task.spawn(function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local mainRemotes = ReplicatedStorage:WaitForChild("MainRemotes", 15)
	local mainRemoteEvent = mainRemotes and mainRemotes:WaitForChild("MainRemoteEvent", 15)
	if not mainRemoteEvent then
		return
	end

	local fireServer = mainRemoteEvent.FireServer
	local newcclosureFn = if typeof(newcclosure) == "function" then newcclosure else function(f) return f end
	local hookmetamethodFn = if typeof(hookmetamethod) == "function" then hookmetamethod else nil
	local getnamecallmethodFn = if typeof(getnamecallmethod) == "function" then getnamecallmethod else nil
	local checkcallerFn = if typeof(checkcaller) == "function" then checkcaller else function() return false end
	if not getnamecallmethodFn then
		return
	end

	local multGuns = { "[Revolver]" }

	local function isMultGunHandle(handleArg)
		local char = lp.Character
		local tool = char and char:FindFirstChildWhichIsA("Tool")
		local handle = tool and tool:FindFirstChild("Handle")
		if not tool or not table.find(multGuns, tool.Name) then
			return false
		end
		return handle ~= nil and handleArg == handle
	end

	local function getValidMultPart(char)
		if not char or char:FindFirstChild("ForceField") then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not part then
			return nil
		end
		local fx = char:FindFirstChild("BodyEffects")
		local ko = fx and fx:FindFirstChild("K.O")
		local dead = fx and fx:FindFirstChild("Dead")
		if (ko and ko.Value == true) or (dead and dead.Value == true) then
			return nil
		end
		return part
	end

	local function getMultTargetFromPart(part)
		if not part or typeof(part) ~= "Instance" then
			return nil
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if isValidTarget(p) and p.Character and part:IsDescendantOf(p.Character) then
				return getValidMultPart(p.Character)
			end
		end
		return nil
	end

	local function getClosestMultTarget()
		local cam = workspace.CurrentCamera
		if not cam then
			return nil
		end
		local bestPart = nil
		local bestDist = math.huge
		local mousePos = UserInputService:GetMouseLocation()
		for _, p in ipairs(Players:GetPlayers()) do
			if isValidTarget(p) and p.Character then
				local part = getValidMultPart(p.Character)
				if part then
					local vp, onScreen = cam:WorldToViewportPoint(part.Position)
					if onScreen and vp.Z > 0 then
						local dist = (mousePos - Vector2.new(vp.X, vp.Y)).Magnitude
						if dist < bestDist then
							bestDist = dist
							bestPart = part
						end
					end
				end
			end
		end
		return bestPart
	end

	_G.__shootActive = bulletDamageMultiplier > 0
	_G.__deflectActive = deflectiveBullet
	_G.__deflectDepth = 0

	local function hasRangeArg(v, seen)
		if type(v) == "string" then
			local l = string.lower(v)
			return string.find(v, "Range", 1, true) ~= nil
				or string.find(l, "^range") ~= nil
				or string.find(l, "[^%a]range") ~= nil
		end
		if type(v) == "table" then
			seen = seen or {}
			if seen[v] then
				return false
			end
			seen[v] = true
			for k, val in pairs(v) do
				if hasRangeArg(k, seen) or hasRangeArg(val, seen) then
					return true
				end
			end
		end
		return false
	end

	_G.__deflectBlocked = function(...)
		for i = 1, select("#", ...) do
			if hasRangeArg(select(i, ...)) then
				return true
			end
		end
		return false
	end

	_G.__shootHandler = function(selfRef, ...)
		if bulletDamageMultiplier <= 0 then
			return fireServer(selfRef, ...)
		end
		local action, handle, _, _, _, hitPart, _, range, damage, _, aimLockPart = ...
		if action ~= "ShootGun" or not handle or not isMultGunHandle(handle) then
			return fireServer(selfRef, ...)
		end

		local target = getMultTargetFromPart(aimLockPart) or getMultTargetFromPart(hitPart) or getClosestMultTarget()
		if not target then
			return fireServer(selfRef, ...)
		end

		local tool = handle.Parent
		local rangeObj = tool and tool:FindFirstChild("Range")
		local damageObj = tool and tool:FindFirstChild("Damage")
		local r = range or (rangeObj and rangeObj.Value)
		local d = damage or (damageObj and damageObj.Value)

		local pos = target.Position
		local hit = {
			AimPosition = pos,
			RawAimPosition = pos,
			Result1 = pos,
			Result2 = target,
			Result3 = Vector3.new(0, 1, 0),
			AimLockPart = target,
		}

		local count = math.clamp(math.round(bulletDamageMultiplier), 1, 8)
		local all = {}
		for i = 1, count do
			all[i] = hit
		end
		setmetatable(all, {
			__len = function()
				return count
			end,
		})

		if bulletDamageMultiplier >= 10 then
			fireServer(selfRef, "ShootGun", handle, handle.Position, all, nil, nil, nil, r, d)
		end
		return fireServer(selfRef, "ShootGun", handle, handle.Position, all, nil, nil, nil, r, d)
	end

	if not _G.__shootHooked then
		_G.__shootHooked = true
		local oldNamecall
		local hook = newcclosureFn(function(selfRef, ...)
			local method = getnamecallmethodFn()
			if _G.__deflectActive and (_G.__deflectDepth or 0) == 0 and _G.__deflectBlocked and method == "FireServer" and not checkcallerFn() then
				local ok, blk = pcall(_G.__deflectBlocked, ...)
				if typeof(setnamecallmethod) == "function" then
					setnamecallmethod("FireServer")
				end
				if ok and blk then
					return nil
				end
			end
			if _G.__shootActive and _G.__shootHandler and selfRef == mainRemoteEvent and not checkcallerFn() and method == "FireServer" then
				return _G.__shootHandler(selfRef, ...)
			end
			return oldNamecall(selfRef, ...)
		end)

		if hookmetamethodFn then
			oldNamecall = hookmetamethodFn(game, "__namecall", hook)
		elseif typeof(getrawmetatable) == "function" and typeof(setreadonly) == "function" then
			local mt = getrawmetatable(game)
			oldNamecall = mt.__namecall
			setreadonly(mt, false)
			mt.__namecall = hook
			setreadonly(mt, true)
		end
	end

	_G.ShootCleanup = function()
		_G.__shootActive = false
		_G.__shootHandler = nil
		_G.__deflectActive = false
		_G.__deflectBlocked = nil
		_G.ShootCleanup = nil
	end

	local animBlacklist = {
		["118053438037780"] = true,
		["75038088848593"] = true,
		["122596405294275"] = true,
		["76057573689324"] = true,
		["140465472279326"] = true,
	}

	local rootConns = {}
	local curAnimCleanup = nil
	local setupGen = 0
	local blacklistActive = false
	local blacklistWinGen = 0
	local activeStopBlacklisted = nil

	local function triggerBlacklistWindow(duration)
		blacklistWinGen += 1
		local gen = blacklistWinGen
		blacklistActive = true
		if activeStopBlacklisted then
			pcall(activeStopBlacklisted)
		end
		task.delay(duration or 0.35, function()
			if blacklistWinGen == gen then
				blacklistActive = false
			end
		end)
	end

	local function isBlacklistedId(animId)
		if not animId or animId == "" then
			return false
		end
		local id = string.match(tostring(animId), "%d+")
		return id ~= nil and animBlacklist[id] == true
	end

	local function killTrack(track)
		local ok, anim = pcall(function() return track.Animation end)
		if not ok or not anim then
			return false
		end
		local okId, animId = pcall(function() return anim.AnimationId end)
		if not okId or not isBlacklistedId(animId) then
			return false
		end
		pcall(function() track:AdjustWeight(0, 0) end)
		pcall(function() track:Stop(0) end)
		pcall(function() track:Destroy() end)
		return true
	end

	local function setupBlacklist(char, gen)
		local humanoid = char:WaitForChild("Humanoid", 10)
		if not humanoid or gen ~= setupGen or not char.Parent then
			return function() end
		end
		local animator = humanoid:WaitForChild("Animator", 10)
		if not animator or gen ~= setupGen or not char.Parent then
			return function() end
		end

		local stopped = false
		local conns = {}

		local function stopBlacklisted()
			if stopped or not blacklistActive then
				return
			end
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				killTrack(track)
			end
		end

		activeStopBlacklisted = stopBlacklisted

		table.insert(conns, animator.AnimationPlayed:Connect(function(track)
			if not stopped and blacklistActive then
				killTrack(track)
			end
		end))
		table.insert(conns, char.ChildAdded:Connect(function(child)
			if not stopped and blacklistActive and child:IsA("Tool") then
				stopBlacklisted()
			end
		end))
		table.insert(conns, RunService.RenderStepped:Connect(stopBlacklisted))
		table.insert(conns, RunService.Stepped:Connect(stopBlacklisted))
		table.insert(conns, RunService.Heartbeat:Connect(stopBlacklisted))

		return function()
			stopped = true
			if activeStopBlacklisted == stopBlacklisted then
				activeStopBlacklisted = nil
			end
			for _, c in ipairs(conns) do
				pcall(function() c:Disconnect() end)
			end
			conns = {}
		end
	end

	table.insert(rootConns, lp.CharacterRemoving:Connect(function()
		setupGen += 1
		if curAnimCleanup then
			pcall(curAnimCleanup)
			curAnimCleanup = nil
		end
	end))

	table.insert(rootConns, lp.CharacterAdded:Connect(function(char)
		setupGen += 1
		local gen = setupGen
		if curAnimCleanup then
			pcall(curAnimCleanup)
			curAnimCleanup = nil
		end
		local cleanup = setupBlacklist(char, gen)
		if gen == setupGen then
			curAnimCleanup = cleanup
		else
			pcall(cleanup)
		end
	end))

	if lp.Character then
		setupGen += 1
		local gen = setupGen
		local cleanup = setupBlacklist(lp.Character, gen)
		if gen == setupGen then
			curAnimCleanup = cleanup
		else
			pcall(cleanup)
		end
	end

	local GunHandler = nil
	pcall(function()
		local modules = ReplicatedStorage:FindFirstChild("Modules")
		local ghModule = modules and modules:FindFirstChild("GunHandler")
		if ghModule then
			GunHandler = require(ghModule)
		end
	end)

	local function isValidShooter(shooterChar, ignoreWhitelist)
		if typeof(shooterChar) ~= "Instance" or not shooterChar.Parent then
			return false
		end
		if shooterChar == lp.Character then
			return false
		end
		local plr = Players:GetPlayerFromCharacter(shooterChar)
		if not ignoreWhitelist and plr and isWhitelisted(plr) then
			return false
		end
		local hum = shooterChar:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health <= 0 then
			return false
		end
		local be = shooterChar:FindFirstChild("BodyEffects")
		if be then
			local ko = be:FindFirstChild("K.O")
			local dead = be:FindFirstChild("Dead")
			if (ko and ko.Value == true) or (dead and dead.Value == true) then
				return false
			end
		end
		return true
	end

	local deflectRayParams = RaycastParams.new()
	deflectRayParams.FilterType = Enum.RaycastFilterType.Exclude
	deflectRayParams.IgnoreWater = true

	local function resolveUnderground(targetPart, range)
		local ch = lp.Character
		local filter = { ch, targetPart.Parent }
		local ign = workspace:FindFirstChild("Ignored")
		if ign then
			table.insert(filter, ign)
		end
		local plrsFolder = workspace:FindFirstChild("Players")
		if plrsFolder then
			table.insert(filter, plrsFolder)
		end
		deflectRayParams.FilterDescendantsInstances = filter

		local pos = targetPart.Position
		local maxReach = math.max(range - 5, 1)

		local cam = workspace.CurrentCamera
		local myRoot = ch and ch:FindFirstChild("HumanoidRootPart")
		local directOrigins = {}
		if cam then
			table.insert(directOrigins, cam.CFrame.Position)
		end
		if myRoot then
			table.insert(directOrigins, myRoot.Position)
		end
		for _, directOrigin in ipairs(directOrigins) do
			local d = pos - directOrigin
			if d.Magnitude <= maxReach and d.Magnitude > 0.05 then
				if not workspace:Raycast(directOrigin, d, deflectRayParams) then
					return directOrigin, pos
				end
			end
		end

		local offsets = {
			Vector3.new(0, 12, 0),
			Vector3.new(0, -12, 0),
			Vector3.new(12, 2, 0),
			Vector3.new(-12, 2, 0),
			Vector3.new(0, 2, 12),
			Vector3.new(0, 2, -12),
			Vector3.new(8, 8, 0),
			Vector3.new(-8, 8, 0),
			Vector3.new(0, 8, 8),
			Vector3.new(0, 8, -8),
			Vector3.new(0, -15, 0),
		}
		for _, off in ipairs(offsets) do
			local cand = pos + off
			local d = pos - cand
			if d.Magnitude <= maxReach and not workspace:Raycast(cand, d, deflectRayParams) then
				return cand, pos
			end
		end

		local origin = pos - Vector3.new(0, 15, 0)
		local dir = pos - origin
		local res = workspace:Raycast(origin, dir, deflectRayParams)
		local clearmax = res and math.max((res.Position - origin).Magnitude - 0.5, 0.5) or dir.Magnitude
		local hitdist = math.min(dir.Magnitude, maxReach, clearmax)
		local hit = origin + dir.Unit * hitdist
		return origin, hit
	end

	local function expandTarget(targetPart, hit)
		local need = (targetPart.Position - hit).Magnitude
		local saved = targetPart.Size
		local s = math.max(need * 2 + 10, 12)
		targetPart.Size = Vector3.new(s, s, s)
		return saved
	end

	local function restoreTarget(targetPart, saved)
		if saved and targetPart and targetPart.Parent then
			targetPart.Size = saved
		end
	end

	local activeBursts = setmetatable({}, { __mode = "k" })
	local recentGunHandlerShots = setmetatable({}, { __mode = "k" })
	local activeShotAlerts = {}

	local function notifyShotBy(shooterChar)
		if not shooterChar or shooterChar == lp.Character then
			return
		end
		local plr = Players:GetPlayerFromCharacter(shooterChar)
		local sName = if plr then plr.Name else shooterChar.Name
		local existing = activeShotAlerts[sName]
		if existing and existing.card and existing.card.Parent then
			existing.count += 1
			existing.token += 1
			local tok = existing.token
			existing.lbl.Text = sName .. " shot you (x" .. tostring(existing.count) .. ")"
			task.delay(3, function()
				if existing.token == tok and existing.card and existing.card.Parent then
					activeShotAlerts[sName] = nil
					local outTw = TweenService:Create(existing.card, FAST_TWEEN, { GroupTransparency = 1 })
					outTw:Play()
					outTw.Completed:Connect(function()
						if existing.card and existing.card.Parent then
							existing.card:Destroy()
						end
					end)
				end
			end)
			return
		end

		local theme = Window.CurrentTheme
		local card = Instance.new("CanvasGroup")
		card.Size = UDim2.new(1, 0, 0, 38)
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
		avatar.Size = UDim2.fromOffset(24, 24)
		avatar.Position = UDim2.new(0, 8, 0.5, -12)
		avatar.BackgroundColor3 = theme.Tertiary
		avatar.BorderSizePixel = 0
		avatar.Image = ""
		avatar.ZIndex = 52
		avatar.Parent = card
		createStroke(avatar, 1, theme.Stroke, 0)

		if plr and plr.UserId then
			task.spawn(function()
				local ok, url = pcall(function()
					return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and type(url) == "string" and url ~= "" and avatar.Parent then
					avatar.Image = url
				end
			end)
		end

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -46, 1, 0)
		lbl.Position = UDim2.fromOffset(40, 0)
		lbl.BackgroundTransparency = 1
		lbl.BorderSizePixel = 0
		lbl.FontFace = Library.Font
		lbl.Text = sName .. " shot you"
		lbl.TextColor3 = theme.Text
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.ZIndex = 52
		lbl.Parent = card

		local rec = { card = card, lbl = lbl, count = 1, token = 1 }
		activeShotAlerts[sName] = rec
		TweenService:Create(card, FAST_TWEEN, { GroupTransparency = 0 }):Play()
		task.delay(3, function()
			if rec.token == 1 and card.Parent then
				activeShotAlerts[sName] = nil
				local outTw = TweenService:Create(card, FAST_TWEEN, { GroupTransparency = 1 })
				outTw:Play()
				outTw.Completed:Connect(function()
					if card.Parent then
						card:Destroy()
					end
				end)
			end
		end)
	end

	local function shootBackAt(shooterChar, ignoreToggle)
		if (not ignoreToggle and not deflectiveBullet) or not mainRemoteEvent or activeBursts[shooterChar] or not isValidShooter(shooterChar, ignoreToggle) then
			return
		end
		local myChar = lp.Character
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		if not myHum or myHum.Health <= 0 then
			return
		end

		local prevTool = myChar:FindFirstChildWhichIsA("Tool")
		local backpack = lp:FindFirstChild("Backpack")
		local tool = nil
		for _, toolName in ipairs({ "[Revolver]", "[Double-Barrel SG]", "[TacticalShotgun]" }) do
			local candidate = myChar:FindFirstChild(toolName) or (backpack and backpack:FindFirstChild(toolName))
			if candidate then
				local cAmmo = candidate:FindFirstChild("Ammo")
				if not cAmmo or cAmmo.Value > 0 then
					tool = candidate
					break
				end
			end
		end
		if not tool then
			return
		end
		local handle = tool:FindFirstChild("Handle")
		if not handle then
			return
		end

		local function pickTargetPart()
			local rangeObj = tool:FindFirstChild("Range")
			local rangeVal = rangeObj and rangeObj.Value or 200
			local targetPart = shooterChar:FindFirstChild("HumanoidRootPart") or shooterChar:FindFirstChild("Head")
			if not targetPart then
				return nil, rangeVal
			end
			local head = shooterChar:FindFirstChild("Head")
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if head and myRoot and (head.Position - myRoot.Position).Magnitude <= math.max(rangeVal - 5, 1) then
				targetPart = head
			end
			return targetPart, rangeVal
		end

		if not pickTargetPart() then
			return
		end

		local wasEquipped = (tool.Parent == myChar)
		local hiddenParts = {}
		if deflectHideTools and not wasEquipped then
			for _, desc in ipairs(tool:GetDescendants()) do
				if desc:IsA("BasePart") then
					hiddenParts[desc] = desc.LocalTransparencyModifier
					desc.LocalTransparencyModifier = 1
				end
			end
		end

		local function cleanupToolVisuals()
			if not wasEquipped then
				pcall(function()
					if myHum and myHum.Parent then
						myHum:UnequipTools()
						if prevTool and prevTool ~= tool and prevTool.Parent == backpack then
							myHum:EquipTool(prevTool)
						end
					end
				end)
			end
			for part, prev in pairs(hiddenParts) do
				if part and part.Parent then
					part.LocalTransparencyModifier = prev
				end
			end
		end

		local function fireOnce()
			if (not ignoreToggle and not deflectiveBullet) or not isValidShooter(shooterChar, ignoreToggle) then
				return false
			end
			local targetHrp = shooterChar:FindFirstChild("HumanoidRootPart")
			local targetHead = shooterChar:FindFirstChild("Head")
			if not targetHrp and not targetHead then
				return false
			end
			local rangeObj = tool:FindFirstChild("Range")
			local rangeVal = rangeObj and rangeObj.Value
			local damageObj = tool:FindFirstChild("Damage")
			local damageVal = damageObj and damageObj.Value

			local hPos = handle.Position
			local hitEntry = {
				AimPosition = hPos,
				RawAimPosition = hPos,
				Result1 = hPos,
				Result2 = targetHead or targetHrp or shooterChar,
				Result3 = Vector3.new(0, 1, 0),
				AimLockPart = targetHead or targetHrp,
			}
			local hits = table.create(8)
			for i = 1, 8 do
				hits[i] = hitEntry
			end
			setmetatable(hits, {
				__len = function()
					return 8
				end,
			})

			_G.__deflectDepth = (_G.__deflectDepth or 0) + 1
			pcall(function()
				fireServer(mainRemoteEvent, "ShootGun", handle, hPos, hits, nil, nil, nil, rangeVal, damageVal)
				fireServer(mainRemoteEvent, "ShootGun", handle, hPos, hits, nil, nil, nil, rangeVal, damageVal)
			end)
			_G.__deflectDepth = math.max(0, (_G.__deflectDepth or 1) - 1)
			return true
		end

		activeBursts[shooterChar] = true
		task.spawn(function()
			if deflectHideAnims then
				triggerBlacklistWindow(0.35)
			end
			if not wasEquipped then
				myHum:EquipTool(tool)
				if tool.Parent ~= myChar then
					pcall(function() tool.Parent = myChar end)
				end
				task.wait(0.08)
			end

			if tool.Parent == myChar and isValidShooter(shooterChar, ignoreToggle) then
				fireOnce()
				if not wasEquipped then
					task.wait(0.06)
				end
			end
			cleanupToolVisuals()
			task.wait(0.35)
			activeBursts[shooterChar] = nil
		end)
	end

	killTargetWithBullet = function(targetPlayer, silent)
		if not targetPlayer or not targetPlayer.Character then
			if not silent then
				Library:Notify({ Title = "kill", Content = "target character not spawned", Duration = 3 })
			end
			return
		end
		local tChar = targetPlayer.Character
		if isKnockedOrDead(tChar) then
			if not silent then
				Library:Notify({ Title = "kill", Content = targetPlayer.Name .. " is already K.O / dead", Duration = 3 })
			end
			return
		end
		local myChar = lp.Character
		local bp = lp:FindFirstChild("Backpack")
		local tool = nil
		for _, toolName in ipairs({ "[Revolver]", "[Double-Barrel SG]", "[TacticalShotgun]" }) do
			local candidate = (myChar and myChar:FindFirstChild(toolName)) or (bp and bp:FindFirstChild(toolName))
			if candidate then
				local cAmmo = candidate:FindFirstChild("Ammo")
				if not cAmmo or cAmmo.Value > 0 then
					tool = candidate
					break
				end
			end
		end
		if not tool then
			if not silent then
				Library:Notify({ Title = "kill", Content = "need a gun ([Revolver]/[DB]/[Tac]) with ammo", Duration = 3 })
			end
			return
		end
		if not silent then
			Library:Notify({ Title = "kill", Content = "killing " .. targetPlayer.Name, Duration = 2 })
		end
		task.spawn(function()
			shootBackAt(tChar, true)
		end)
	end

	local preCheckParams = RaycastParams.new()
	preCheckParams.FilterType = Enum.RaycastFilterType.Include
	preCheckParams.IgnoreWater = true

	local function isArgShootingMe(arg, myChar)
		if (typeof(arg.HitInstance) == "Instance" and arg.HitInstance:IsDescendantOf(myChar))
			or (typeof(arg.AimLockPart) == "Instance" and arg.AimLockPart:IsDescendantOf(myChar))
			or (typeof(arg.Hit) == "Instance" and arg.Hit:IsDescendantOf(myChar))
		then
			return true
		end
		local aimPos = arg.AimPosition
		if typeof(aimPos) == "Vector3" then
			local origin = arg.ForcedOrigin
			if typeof(origin) ~= "Vector3" and typeof(arg.Handle) == "Instance" then
				local muz = arg.Handle:FindFirstChild("Muzzle")
				if muz and muz:IsA("Attachment") then
					origin = muz.WorldPosition
				elseif arg.Handle:IsA("BasePart") then
					origin = arg.Handle.Position
				end
			end
			if typeof(origin) == "Vector3" then
				local dir = aimPos - origin
				if dir.Magnitude > 0.01 then
					local range = (type(arg.Range) == "number" and arg.Range > 0) and arg.Range or 200
					preCheckParams.FilterDescendantsInstances = { myChar }
					if workspace:Raycast(origin, dir.Unit * math.max(range, 5000), preCheckParams) then
						return true
					end
				end
			end
		end
		return false
	end

	local originalShoot = nil
	if GunHandler and type(GunHandler.Shoot) == "function" then
		originalShoot = GunHandler.Shoot
		GunHandler.Shoot = function(arg, ...)
			local preTriggered = false
			local myChar = lp.Character
			local shooterChar = (myChar and type(arg) == "table") and arg.Shooter or nil
			if myChar and shooterChar and shooterChar ~= myChar and isArgShootingMe(arg, myChar) then
				preTriggered = true
				recentGunHandlerShots[shooterChar] = os.clock()
				pcall(notifyShotBy, shooterChar)
				if deflectiveBullet then
					pcall(shootBackAt, shooterChar)
				end
			end

			local hitPos, hitInst, hitNormal = originalShoot(arg, ...)
			if not preTriggered and myChar and shooterChar and shooterChar ~= myChar then
				if typeof(hitInst) == "Instance" and hitInst:IsDescendantOf(myChar) then
					recentGunHandlerShots[shooterChar] = os.clock()
					pcall(notifyShotBy, shooterChar)
					if deflectiveBullet then
						pcall(shootBackAt, shooterChar)
					end
				end
			end
			return hitPos, hitInst, hitNormal
		end
	end

	local function resolveShooterCharacter(ownerName)
		if type(ownerName) ~= "string" or ownerName == "" or ownerName == lp.Name then
			return nil
		end
		local plr = Players:FindFirstChild(ownerName)
		if plr and plr.Character then
			return plr.Character
		end
		local playersFolder = workspace:FindFirstChild("Players")
		return playersFolder and playersFolder:FindFirstChild(ownerName) or nil
	end

	local function didRayHitMe(rayPart)
		local myChar = lp.Character
		if not myChar then
			return false
		end
		local endPos = nil
		for _, child in ipairs(rayPart:GetChildren()) do
			if child:IsA("Attachment") and child.Position.Z < -0.01 then
				endPos = child.WorldPosition
				break
			end
		end
		local origin = rayPart.Position
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { myChar }

		if endPos then
			local dir = endPos - origin
			if dir.Magnitude > 0.01 and workspace:Raycast(origin, dir, params) then
				return true
			end
			for _, part in ipairs(myChar:GetChildren()) do
				if part:IsA("BasePart") and (part.Position - endPos).Magnitude <= (part.Size.Magnitude * 0.5 + 1.5) then
					return true
				end
			end
		elseif workspace:Raycast(origin, rayPart.CFrame.LookVector * 5000, params) then
			return true
		end
		return false
	end

	local shootbackConns = {}
	local watchedContainers = setmetatable({}, { __mode = "k" })
	local function watchEffectsFolder(folder)
		if not folder or watchedContainers[folder] then
			return
		end
		watchedContainers[folder] = true
		table.insert(shootbackConns, folder.ChildAdded:Connect(function(child)
			if child.Name ~= "BULLET_RAYS" then
				return
			end
			local ownerName = child:GetAttribute("OwnerCharacter")
			local shooterChar = resolveShooterCharacter(ownerName)
			if not shooterChar then
				return
			end
			task.defer(function()
				if not child.Parent then
					return
				end
				local lastGh = recentGunHandlerShots[shooterChar]
				if lastGh and os.clock() - lastGh < 0.05 then
					return
				end
				if didRayHitMe(child) then
					pcall(notifyShotBy, shooterChar)
					if deflectiveBullet then
						shootBackAt(shooterChar)
					end
				end
			end)
		end))
	end

	local ignored = workspace:FindFirstChild("Ignored")
	if ignored then
		watchEffectsFolder(ignored:FindFirstChild("BulletEffects"))
		local siren = ignored:FindFirstChild("Siren")
		if siren then
			watchEffectsFolder(siren:FindFirstChild("Radius"))
		end
		table.insert(shootbackConns, ignored.ChildAdded:Connect(function(child)
			if child.Name == "BulletEffects" then
				watchEffectsFolder(child)
			elseif child.Name == "Siren" then
				watchEffectsFolder(child:FindFirstChild("Radius"))
			end
		end))
	end

	local function fullDeflectCleanup()
		_G.__deflectActive = false
		_G.__deflectBlocked = nil
		blacklistActive = false
		blacklistWinGen += 1
		setupGen += 1
		if GunHandler and originalShoot then
			GunHandler.Shoot = originalShoot
		end
		for _, c in ipairs(shootbackConns) do
			pcall(function() c:Disconnect() end)
		end
		for _, c in ipairs(rootConns) do
			pcall(function() c:Disconnect() end)
		end
		if curAnimCleanup then
			pcall(curAnimCleanup)
			curAnimCleanup = nil
		end
		env._mainCleanup = nil
		env._animBlacklistCleanup = nil
	end

	env._mainCleanup = fullDeflectCleanup
	env._animBlacklistCleanup = fullDeflectCleanup
end)

bulletSec = tab:AddSection("bullet modifications", "right")
bulletGroup = bulletSec:AddGroup("bullet")

bulletGroup:AddToggle({
	Name = "deflective bullet",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		deflectiveBullet = v
		_G.__deflectActive = v
	end,
})

bulletGroup:AddLabel({
	Text = "When any enemy shoots at you it kills them",
})

bulletGroup:AddToggle({
	Name = "hide animations",
	Default = true,
	Callback = function(v)
		deflectHideAnims = v
	end,
})

bulletGroup:AddToggle({
	Name = "hide tools",
	Default = true,
	Callback = function(v)
		deflectHideTools = v
	end,
})

bulletGroup:AddSlider({
	Name = "bullet damage multiplier",
	Min = 0,
	Max = 10,
	Step = 1,
	Default = 0,
	Callback = function(v)
		bulletDamageMultiplier = v
		_G.__shootActive = v > 0
	end,
})

bulletGroup:AddLabel({
	Text = "Multiplies [Revolver] hit packets (0 = normal)",
})

do
autoBuyArmor = false
autoBuyStim = false
autoUseStim = false
autoStimHealth = 60
lastAutoBuyAt = 0
lastAutoStimAt = 0
buyingStimBusy = false
usingStimBusy = false

function findNearestShopItem(nameMatch, hrpPos, maxDist)
	local ignored = workspace:FindFirstChild("Ignored")
	local shop = ignored and ignored:FindFirstChild("Shop")
	if not shop then
		return nil
	end
	local bestCd = nil
	local bestDist = maxDist or 7
	for _, item in ipairs(shop:GetChildren()) do
		if string.find(item.Name, nameMatch, 1, true) then
			local cd = item:FindFirstChildOfClass("ClickDetector")
			local head = item:FindFirstChild("Head") or item:FindFirstChildWhichIsA("BasePart")
			if cd and head then
				local limit = if cd.MaxActivationDistance > 0 then math.min(bestDist, cd.MaxActivationDistance) else bestDist
				local d = (hrpPos - head.Position).Magnitude
				if d <= limit then
					bestDist = d
					bestCd = cd
				end
			end
		end
	end
	return bestCd
end

function countStims(char, bp)
	local count = 0
	if char then
		for _, c in ipairs(char:GetChildren()) do
			if c:IsA("Tool") and c.Name == "[Stim]" then
				count += 1
			end
		end
	end
	if bp then
		for _, c in ipairs(bp:GetChildren()) do
			if c:IsA("Tool") and c.Name == "[Stim]" then
				count += 1
			end
		end
	end
	return count
end

trackConn(RunService.Heartbeat:Connect(function()
	if not autoBuyArmor and not autoBuyStim and not autoUseStim then
		return
	end
	local now = os.clock()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = lp:FindFirstChild("Backpack")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end

	if autoUseStim and not usingStimBusy and (now - lastAutoStimAt >= 0.45) then
		local maxHp = math.max(1, hum.MaxHealth)
		local hpPct = (hum.Health / maxHp) * 100
		if hum.Health < autoStimHealth or (maxHp ~= 100 and hpPct < autoStimHealth) then
			local stim = (bp and bp:FindFirstChild("[Stim]")) or char:FindFirstChild("[Stim]")
			if stim and stim:IsA("Tool") then
				lastAutoStimAt = now
				usingStimBusy = true
				task.spawn(function()
					pcall(function()
						local prevTool = char:FindFirstChildOfClass("Tool")
						if stim.Parent ~= char then
							hum:EquipTool(stim)
							RunService.Heartbeat:Wait()
						end
						if char.Parent and hum.Health > 0 and stim.Parent == char then
							stim:Activate()
							RunService.Heartbeat:Wait()
						end
						if hum and hum.Parent then
							hum:UnequipTools()
							if prevTool and prevTool ~= stim and prevTool.Parent == bp then
								hum:EquipTool(prevTool)
							end
						end
					end)
					usingStimBusy = false
				end)
			end
		end
	end

	if (not autoBuyArmor and not autoBuyStim) or buyingStimBusy then
		return
	end
	if now - lastAutoBuyAt < 0.15 then
		return
	end

	if autoBuyArmor then
		local be = char:FindFirstChild("BodyEffects")
		local armor = be and be:FindFirstChild("Armor")
		if not armor or armor.Value < 200 then
			local cd = findNearestShopItem("[Full Armor]", hrp.Position, 7) or findNearestShopItem("Armor]", hrp.Position, 7)
			if cd then
				lastAutoBuyAt = now
				fireclickdetector(cd)
				return
			end
		end
	end

	if autoBuyStim and bp then
		local stimCount = countStims(char, bp)
		if stimCount < 2 then
			local cd = findNearestShopItem("[Stim]", hrp.Position, 7)
			if cd then
				lastAutoBuyAt = now
				if stimCount == 0 then
					fireclickdetector(cd)
				else
					local stim = bp:FindFirstChild("[Stim]") or char:FindFirstChild("[Stim]")
					if stim and stim:IsA("Tool") then
						buyingStimBusy = true
						task.spawn(function()
							if stim.Parent ~= char then
								hum:EquipTool(stim)
								RunService.Heartbeat:Wait()
							end
							if typeof(keypress) == "function" then
								pcall(keypress, 0xA2)
							end
							fireclickdetector(cd)
							RunService.Heartbeat:Wait()
							if typeof(keyrelease) == "function" then
								pcall(keyrelease, 0xA2)
							end
							if hum and hum.Parent then
								hum:UnequipTools()
							end
							task.wait(0.2)
							buyingStimBusy = false
						end)
					end
				end
			end
		end
	end
end))

buySec = tab:AddSection("auto buy", "right")
buyGroup = buySec:AddGroup("proximity shop")

buyGroup:AddToggle({
	Name = "auto buy armor",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		autoBuyArmor = v
	end,
})

buyGroup:AddToggle({
	Name = "auto buy stim",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		autoBuyStim = v
	end,
})

buyGroup:AddToggle({
	Name = "auto use stim",
	Default = false,
	Keybind = "NONE",
	Callback = function(v)
		autoUseStim = v
	end,
})

buyGroup:AddSlider({
	Name = "stim below hp",
	Min = 10,
	Max = 95,
	Step = 5,
	Default = 60,
	Callback = function(v)
		autoStimHealth = v
	end,
})

buyGroup:AddLabel({
	Text = "Buys armor (<200) & 2 stims within 7 studs",
})
end

espGuiParent = if typeof(gethui) == "function" then gethui() else CoreGui
oldEspGui = espGuiParent:FindFirstChild("NocturneEspGui")
if oldEspGui then
	oldEspGui:Destroy()
end

espGui = Instance.new("ScreenGui")
espGui.Name = "NocturneEspGui"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = true
espGui.DisplayOrder = 100
espGui.Parent = espGuiParent

espEnabled = false
espBox = false
espBoxFill = false
espHealth = false
espNames = false
espSkeleton = false
espTracers = false
espTracerOrigin = "Bottom"
espBoxColor = Color3.fromRGB(255, 255, 255)
espSkeletonColor = Color3.fromRGB(255, 255, 255)
espTracerColor = Color3.fromRGB(255, 255, 255)

R15_BONES = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

R6_BONES = {
	{ "Head", "Torso" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

chamsEnabled = false
chamsFill = true
chamsFillColor = Color3.fromRGB(220, 35, 45)
chamsOutlineColor = Color3.fromRGB(255, 255, 255)
chamsFillTrans = 55
chamsOutlineTrans = 0

espTeamCheck = false
espIgnoreWhitelist = false
headTagsEnabled = false
espMaxDist = 1500

espCache = {}

function getOrCreateEspEntry(player)
	local entry = espCache[player]
	if entry then
		return entry
	end

	local box = Instance.new("Frame")
	box.BackgroundColor3 = espBoxColor
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Visible = false
	box.Parent = espGui
	local boxStroke = createStroke(box, 1, espBoxColor, 0)

	local healthBg = Instance.new("Frame")
	healthBg.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	healthBg.BorderSizePixel = 0
	healthBg.Visible = false
	healthBg.Parent = espGui
	createStroke(healthBg, 1, Color3.fromRGB(0, 0, 0), 0.3)

	local healthFill = Instance.new("Frame")
	healthFill.BorderSizePixel = 0
	healthFill.Size = UDim2.fromScale(1, 1)
	healthFill.Parent = healthBg

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.fromOffset(160, 14)
	nameLbl.BackgroundTransparency = 1
	nameLbl.BorderSizePixel = 0
	nameLbl.FontFace = Library.Font
	nameLbl.TextSize = 11
	nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLbl.TextStrokeTransparency = 0.25
	nameLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	nameLbl.Text = player.Name
	nameLbl.Visible = false
	nameLbl.Parent = espGui

	local tracer = Instance.new("Frame")
	tracer.AnchorPoint = Vector2.new(0.5, 0.5)
	tracer.BorderSizePixel = 0
	tracer.Visible = false
	tracer.Parent = espGui

	local hl = Instance.new("Highlight")
	hl.Name = "NocturneChams"
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Enabled = false
	hl.Parent = espGui

	local skelLines = {}
	for i = 1, #R15_BONES do
		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BorderSizePixel = 0
		line.Visible = false
		line.Parent = espGui
		skelLines[i] = line
	end

	entry = {
		box = box,
		boxStroke = boxStroke,
		healthBg = healthBg,
		healthFill = healthFill,
		nameLbl = nameLbl,
		tracer = tracer,
		highlight = hl,
		skeletonLines = skelLines,
		hidden = true,
		char = nil,
		hrp = nil,
		head = nil,
		hum = nil,
		bones = nil,
	}
	espCache[player] = entry
	return entry
end

function hideEspEntry(entry)
	if entry.hidden then
		return
	end
	entry.hidden = true
	entry.box.Visible = false
	entry.healthBg.Visible = false
	entry.nameLbl.Visible = false
	entry.tracer.Visible = false
	entry.highlight.Enabled = false
	entry.highlight.Adornee = nil
	for _, line in ipairs(entry.skeletonLines) do
		line.Visible = false
	end
end

function resolveEntryParts(entry, chr)
	entry.char = chr
	entry.hrp = chr:FindFirstChild("HumanoidRootPart")
	entry.head = chr:FindFirstChild("Head")
	entry.hum = chr:FindFirstChildOfClass("Humanoid")
	local boneList = if chr:FindFirstChild("UpperTorso") then R15_BONES else R6_BONES
	local resolved = {}
	for i, pair in ipairs(boneList) do
		local pA = chr:FindFirstChild(pair[1])
		local pB = chr:FindFirstChild(pair[2])
		if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
			resolved[i] = { pA, pB }
		end
	end
	entry.bones = resolved
end

trackConn(Players.PlayerRemoving:Connect(function(player)
	local entry = espCache[player]
	if entry then
		entry.box:Destroy()
		entry.healthBg:Destroy()
		entry.nameLbl:Destroy()
		entry.tracer:Destroy()
		entry.highlight:Destroy()
		for _, line in ipairs(entry.skeletonLines) do
			line:Destroy()
		end
		espCache[player] = nil
	end
end))

espWasActive = false
trackConn(RunService.RenderStepped:Connect(function()
	local anyEsp = espEnabled and (espBox or espHealth or espNames or espSkeleton or espTracers)
	if not anyEsp and not chamsEnabled then
		if espWasActive then
			espWasActive = false
			for _, entry in pairs(espCache) do
				hideEspEntry(entry)
			end
		end
		return
	end
	espWasActive = true

	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local camPos = cam.CFrame.Position
	local mouseLoc = if espTracers and espTracerOrigin == "Mouse" then UserInputService:GetMouseLocation() else nil

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			local entry = getOrCreateEspEntry(p)
			local chr = p.Character
			if not chr then
				entry.char = nil
				hideEspEntry(entry)
			else
				if entry.char ~= chr or not entry.hrp or not entry.hrp.Parent then
					resolveEntryParts(entry, chr)
				end

				local hrp = entry.hrp
				local hum = entry.hum
				local skip = false
				if not hrp or not hum or hum.Health <= 0 or isKnockedOrDead(chr) then
					skip = true
				elseif espIgnoreWhitelist and isWhitelisted(p) then
					skip = true
				elseif espTeamCheck and lp.Team ~= nil and p.Team == lp.Team then
					skip = true
				elseif (camPos - hrp.Position).Magnitude > espMaxDist then
					skip = true
				end

				if skip then
					hideEspEntry(entry)
				else
					entry.hidden = false
					local pKey = string.lower(p.Name)
					local specialColor = nil
					if isWhitelisted(p) then
						specialColor = Color3.fromRGB(80, 200, 255)
					elseif targets[pKey] or loopKillList[pKey] then
						specialColor = Color3.fromRGB(255, 65, 65)
					end

					if chamsEnabled then
						if entry.highlight.Adornee ~= chr then
							entry.highlight.Adornee = chr
						end
						entry.highlight.FillColor = specialColor or chamsFillColor
						entry.highlight.OutlineColor = specialColor or chamsOutlineColor
						entry.highlight.FillTransparency = if chamsFill then (chamsFillTrans / 100) else 1
						entry.highlight.OutlineTransparency = chamsOutlineTrans / 100
						if not entry.highlight.Enabled then
							entry.highlight.Enabled = true
						end
					elseif entry.highlight.Enabled then
						entry.highlight.Enabled = false
						entry.highlight.Adornee = nil
					end

					if anyEsp then
						local head = entry.head
						local topPos = if head then (head.Position + Vector3.new(0, 1.0, 0)) else (hrp.Position + Vector3.new(0, 2.6, 0))
						local botPos = hrp.Position - Vector3.new(0, 3.0, 0)
						local topV, topVis = cam:WorldToViewportPoint(topPos)
						local botV, botVis = cam:WorldToViewportPoint(botPos)

						if (topVis or botVis) and topV.Z > 0 and botV.Z > 0 then
							local h = math.max(12, math.abs(botV.Y - topV.Y))
							local w = h * 0.58
							local cx = (topV.X + botV.X) * 0.5
							local x = cx - w * 0.5
							local y = math.min(topV.Y, botV.Y)

							if espBox then
								local bc = specialColor or espBoxColor
								entry.box.Position = UDim2.fromOffset(x, y)
								entry.box.Size = UDim2.fromOffset(w, h)
								entry.box.BackgroundColor3 = bc
								entry.box.BackgroundTransparency = if espBoxFill then 0.78 else 1
								entry.boxStroke.Color = bc
								entry.box.Visible = true
							elseif entry.box.Visible then
								entry.box.Visible = false
							end

							if espHealth then
								local ratio = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
								entry.healthBg.Position = UDim2.fromOffset(x - 5, y)
								entry.healthBg.Size = UDim2.fromOffset(2, h)
								entry.healthFill.Size = UDim2.new(1, 0, ratio, 0)
								entry.healthFill.Position = UDim2.new(0, 0, 1 - ratio, 0)
								entry.healthFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(80, 255, 100), ratio)
								entry.healthBg.Visible = true
							elseif entry.healthBg.Visible then
								entry.healthBg.Visible = false
							end

							if espNames then
								entry.nameLbl.Position = UDim2.fromOffset(cx - 80, y - 15)
								entry.nameLbl.TextColor3 = specialColor or Color3.fromRGB(255, 255, 255)
								if entry.nameLbl.Text ~= p.Name then
									entry.nameLbl.Text = p.Name
								end
								entry.nameLbl.Visible = true
							elseif entry.nameLbl.Visible then
								entry.nameLbl.Visible = false
							end

							if espTracers then
								local origin
								if espTracerOrigin == "Center" then
									origin = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
								elseif espTracerOrigin == "Mouse" then
									origin = mouseLoc
								else
									origin = Vector2.new(vp.X * 0.5, vp.Y)
								end
								local targetPt = Vector2.new(cx, y + h)
								local delta = targetPt - origin
								local len = delta.Magnitude
								local mid = (origin + targetPt) * 0.5
								entry.tracer.Position = UDim2.fromOffset(mid.X, mid.Y)
								entry.tracer.Size = UDim2.fromOffset(len, 1)
								entry.tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
								entry.tracer.BackgroundColor3 = specialColor or espTracerColor
								entry.tracer.Visible = true
							elseif entry.tracer.Visible then
								entry.tracer.Visible = false
							end

							if espSkeleton and entry.bones then
								local sc = specialColor or espSkeletonColor
								for i, line in ipairs(entry.skeletonLines) do
									local pair = entry.bones[i]
									if pair and pair[1].Parent and pair[2].Parent then
										local aV = cam:WorldToViewportPoint(pair[1].Position)
										local bV = cam:WorldToViewportPoint(pair[2].Position)
										if aV.Z > 0 and bV.Z > 0 then
											local dx = bV.X - aV.X
											local dy = bV.Y - aV.Y
											line.Position = UDim2.fromOffset((aV.X + bV.X) * 0.5, (aV.Y + bV.Y) * 0.5)
											line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1)
											line.Rotation = math.deg(math.atan2(dy, dx))
											line.BackgroundColor3 = sc
											line.Visible = true
										else
											line.Visible = false
										end
									else
										line.Visible = false
									end
								end
							else
								for _, line in ipairs(entry.skeletonLines) do
									if line.Visible then
										line.Visible = false
									end
								end
							end
						else
							entry.box.Visible = false
							entry.healthBg.Visible = false
							entry.nameLbl.Visible = false
							entry.tracer.Visible = false
							for _, line in ipairs(entry.skeletonLines) do
								if line.Visible then
									line.Visible = false
								end
							end
						end
					elseif entry.box.Visible or entry.healthBg.Visible or entry.nameLbl.Visible or entry.tracer.Visible then
						entry.box.Visible = false
						entry.healthBg.Visible = false
						entry.nameLbl.Visible = false
						entry.tracer.Visible = false
						for _, line in ipairs(entry.skeletonLines) do
							line.Visible = false
						end
					end
				end
			end
		end
	end
end))
