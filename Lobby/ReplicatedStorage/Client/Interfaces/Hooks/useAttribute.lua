local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local function updateState(setState, p, attribute) -- 2 equivalent calls inferred from this helper
	if attribute == nil then
		setState(p)
	else
		setState(attribute)
	end
end

return function(instance, attributeName: string, p)
	local state, setState = useState(p)

	useEffect(function()
		local v = typeof(instance) == "Instance" and instance or instance.current
		local connection

		if v then
			connection = v:GetAttributeChangedSignal(attributeName):connect(function()
				updateState(setState, p, v:GetAttribute(attributeName)) -- inferred equivalent call
			end)

			updateState(setState, p, v:GetAttribute(attributeName)) -- inferred equivalent call
		else
			connection = nil
		end

		return function()
			if connection then
				connection:disconnect()
				connection = nil
			end
		end
	end, { instance, attributeName })

	return state
end