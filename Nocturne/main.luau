local BASE_URL = "https://raw.githubusercontent.com/questivful/WeMakeAllTheGirlsAllLoca/main/Nocturne/"

local MODULES = {
	"core/library.luau",
	"core/window.luau",
	"tabs/main.luau",
	"tabs/visuals.luau",
	"tabs/combat.luau",
	"tabs/movement.luau",
	"tabs/misc.luau",
	"core/postload.luau",
}

local baseEnv = (typeof(getgenv) == "function" and getgenv()) or _G
local sharedEnv = setmetatable({}, { __index = baseEnv })

for _, relPath in ipairs(MODULES) do
	local url = BASE_URL .. relPath
	local okFetch, src = pcall(function()
		return game:HttpGet(url)
	end)
	if not okFetch or type(src) ~= "string" or src == "" then
		error("[Nocturne] Failed to fetch module: " .. relPath .. " (" .. tostring(src) .. ")")
	end

	local fn, compileErr = loadstring(src, "@" .. relPath)
	if not fn then
		error("[Nocturne] Compile error in " .. relPath .. ": " .. tostring(compileErr))
	end

	if typeof(setfenv) == "function" then
		setfenv(fn, sharedEnv)
	end

	local okRun, runErr = pcall(fn)
	if not okRun then
		error("[Nocturne] Runtime error in " .. relPath .. ": " .. tostring(runErr))
	end
end

local getinfo = getinfo or debug.getinfo
local DEBUG = false
local Hooked = {}

local Detected, Kill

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

local Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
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
