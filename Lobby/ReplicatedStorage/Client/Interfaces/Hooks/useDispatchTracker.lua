local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)

local isStudio = RunService:IsStudio()

local useEffect = React.useEffect
local v = {}

local function cleanStackTrace(p: string?)
	local traceback = debug.traceback()
	local result = {}
	local v2 = false

	for _, v3 in string.split(traceback, "\n") do
		if
			string.match(v3, "^ReplicatedStorage%.Packages%.React")
			or string.match(v3, "^ReplicatedStorage%.Client%.Interfaces%.Hooks%.useDispatchTracker")
		then
			continue
		end

		v2 = p and string.match(v3, p) and true or v2

		table.insert(result, v3)
	end

	return result, v2
end

local function globalHook()
	local v2, _ = cleanStackTrace()

	if #v2 == 0 then
		return
	end

	warn(`[dispatch-tracker] global re-render triggered:\n{table.concat(v2, "\n")}`)
end

local function localHook(p: string)
	return function()
		local v2, v3 = cleanStackTrace(p)

		if not v3 or #v2 == 0 then
			return
		end

		warn(`[dispatch-tracker] local re-render triggered:\n{table.concat(v2, "\n")}`)
	end
end

local function setupDispatchHook(flag: boolean?)
	if not _G.__ON_DISPATCH_ then
		function _G.__ON_DISPATCH_()
			for k in v do
				k()
			end
		end
	end

	local v2 = debug.info(3, "s")

	useEffect(function()
		local v3

		if flag then
			v3 = globalHook
		else
			local v4 = v2

			v3 = function()
				local v5, v6 = cleanStackTrace(v4)

				if not v6 or #v5 == 0 then
					return
				end

				warn(`[dispatch-tracker] local re-render triggered:\n{table.concat(v5, "\n")}`)
			end
		end

		v[v3] = true

		return function()
			v[v3] = nil
		end
	end, {})
end

local function useDispatchTracker(flag: boolean?): boolean
	if not isStudio then
		return false
	end

	setupDispatchHook(flag)
	return true
end

return useDispatchTracker