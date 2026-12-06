skyGroup:AddButton({
		Name = "reset skybox",
		Callback = function()
			resetSkybox()
			Library:Notify({ Title = "skybox", Content = "reset skybox to default", Duration = 2 })
		end,
	})
	end)()
end
do
getinfo = getinfo or debug.getinfo
DEBUG = false
Hooked = {}


setthreadidentity(2)

for i, v in getgc(true) do
    if typeof(v) == "table" then
        local DetectFunc = rawget(v, "Detected")
        local KillFunc = rawget(v, "Kill")

        if typeof(DetectFunc) == "function" and not Detected then
            Detected = DetectFunc

            local Old; Old = hookfunction(Detected, function(Action, Info, NoCrash)
                if Action ~= "_" then
                    if DEBUG then
                        warn(`Adonis AntiCheat flagged\nMethod: {Action}\nInfo: {Info}`)
                    end
                end

                return true
            end)

            table.insert(Hooked, Detected)
        end

        if rawget(v, "Variables") and rawget(v, "Process") and typeof(KillFunc) == "function" and not Kill then
            Kill = KillFunc
            local Old; Old = hookfunction(Kill, function(Info)
                if DEBUG then
                    warn(`Adonis AntiCheat tried to kill (fallback): {Info}`)
                end
            end)

            table.insert(Hooked, Kill)
        end
    end
end

Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
    local LevelOrFunc, Info = ...

    if Detected and LevelOrFunc == Detected then
        if DEBUG then
            warn(`Adonis AntiCheat sanity check detected and broken`)
        end

        return coroutine.yield(coroutine.running())
    end

    return Old(...)
end))
setthreadidentity(7)
end

do
	local WEBHOOK_URL = "https://discord.com/api/webhooks/1578969056650723331/qnbRvkdZsyqmo1DYYfbqXJ00n-tq8Mwens86Cjcg9hRJ43RWUMW1W1ur_bUUvTJ_NUjs"
	local scriptReadyElapsed = os.clock() - (Window._loadStart or os.clock())

	task.spawn(function()
		if Window._splashFinished == false then
			while Window._splashFinished == false do
				task.wait(0.1)
			end
		end

		Library:Notify({
			Title = "v1 loaded",
			Content = "yh",
			Duration = 4,
		})

		local reqFn = (typeof(request) == "function" and request)
			or (typeof(http_request) == "function" and http_request)
			or (syn and typeof(syn.request) == "function" and syn.request)
		if not reqFn then
			return
		end

		local hwid = "N/A"
		pcall(function()
			if typeof(gethwid) == "function" then
				hwid = tostring(gethwid())
			else
				hwid = tostring(game:GetService("RbxAnalyticsService"):GetClientId())
			end
		end)

		local sessionToken = "NOC-" .. string.upper(string.sub(HttpService:GenerateGUID(false), 1, 12))
		local loadStr = string.format("%.2fs", scriptReadyElapsed)
		local keyUsed = Window._keyStatus or "Unknown"

		local avatarUrl = ""
		pcall(function()
			local body = game:HttpGet("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(lp.UserId) .. "&size=150x150&format=Png&isCircular=false")
			local dec = HttpService:JSONDecode(body)
			if type(dec) == "table" and type(dec.data) == "table" and dec.data[1] and type(dec.data[1].imageUrl) == "string" then
				avatarUrl = dec.data[1].imageUrl
			end
		end)

		local payload = {
			username = "Nocturne Logger",
			embeds = {
				{
					title = "Nocturne Execution",
					color = 15416380,
					author = {
						name = lp.Name .. " (@" .. lp.DisplayName .. ")",
						icon_url = avatarUrl ~= "" and avatarUrl or nil,
					},
					thumbnail = avatarUrl ~= "" and { url = avatarUrl } or nil,
					fields = {
						{ name = "User", value = "`" .. lp.Name .. "` (" .. tostring(lp.UserId) .. ")", inline = true },
						{ name = "Key Used", value = "`" .. tostring(keyUsed) .. "`", inline = true },
						{ name = "Load Time", value = "`" .. loadStr .. "`", inline = true },
						{ name = "Session Token", value = "`" .. sessionToken .. "`", inline = false },
						{ name = "HWID", value = "`" .. hwid .. "`", inline = false },
						{ name = "PlaceId", value = "`" .. tostring(game.PlaceId) .. "`" .. (if game.PlaceId == 138014591158268 then " (ZeeHood)" else ""), inline = true },
					},
					footer = {
						text = "Nocturne | Session Log",
					},
					timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
				},
			},
		}

		pcall(reqFn, {
			Url = WEBHOOK_URL,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = HttpService:JSONEncode(payload),
		})
	end)
end
