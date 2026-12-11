local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local v = {}

task.spawn(function()
	while task.wait(1) do
		local now = tick()

		for k in pairs(v) do
			k(now)
		end
	end
end)

return function(flag: boolean?)
	local state, setState

	if flag then
		state, setState = useReactBinding(tick())
	else
		state, setState = useState(tick())
	end

	useEffect(function()
		v[setState] = true

		return function()
			v[setState] = nil
		end
	end, {})

	return state
end