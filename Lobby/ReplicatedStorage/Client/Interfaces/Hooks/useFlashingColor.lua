local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useBinding = React.useBinding
local useEffect = React.useEffect

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local function useFlashingColor(color: Color3, color2: Color3, p)
	local v, v2, v3 = useTween(color, p, nil, true)
	local v4, v5 = useBinding(false)

	useReactBindings(function(p2)
		if p2 then
			v2(color2, true)
		else
			v3()
		end
	end, { v4 })

	return v, v5
end

return useFlashingColor