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
