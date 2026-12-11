local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback
local useRef = React.useRef
local useMemo = React.useMemo

local channel = NewNetwork.Channel("Cache", {
	functions = { "updateCache" }
})

return function(p: string, p2, flag: boolean?)
	local v = flag ~= false
	local v2 = useRef(nil)

	local v3 = useMemo(function()
		return Cache(p)
	end, { p })

	local state, setState = useState(function()
		local value = v3:GetValue()
		return if value == nil then p2 else value
	end)

	local v4 = useCallback(function(current, flag2: boolean?)
		task.spawn(function()
			local current2 = v2.current

			v3:Update(current)
			v2.current = current

			if flag2 ~= false then
				return
			end

			local v4, v5 = channel:invokeServer("updateCache", p, current)

			if not v4 then
				v3:Update(current2)
				v2.current = current2

				if v5 then
					warn(`[Cache] Error updating cache "{v5}"`)
				end
			end
		end)
	end, { v3 })

	useEffect(function()
		if not v then
			return
		end

		local v5 = true

		v3:Get():andThen(function(current)
			if not v5 then
				return
			end

			if current then
				v2.current = current
				setState(current)
			end
		end):catch(function(p3)
			if v5 and p3 ~= "Cache was updated during download" then
				warn(`[Cache] Failed to load "{p}": {p3}`)
			end
		end)

		return function()
			v5 = false
		end
	end, { v3, v, p })

	useEvent(v3.Updated, function(current)
		setState(current)
		v2.current = current
	end, { v3, v }, function()
		return v
	end)

	return state, v4
end