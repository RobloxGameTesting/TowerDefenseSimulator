local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect

local v = {}

local function now() -- 1 equivalent call inferred from this helper
	return workspace:GetServerTimeNow()
end

task.spawn(function()
	while task.wait(0.1) do
		local v2 = now() -- inferred equivalent call

		for k in pairs(v) do
			k(v2)
		end
	end
end)

return function()
	local v2, v3 = useReactBinding(now())

	useEffect(function()
		v[v3] = true

		return function()
			v[v3] = nil
		end
	end, {})

	return v2
end