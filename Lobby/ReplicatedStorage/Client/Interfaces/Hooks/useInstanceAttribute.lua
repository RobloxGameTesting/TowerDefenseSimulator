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

local function useInstanceAttribute(instance, attributeName: string, p)
	local state, setState = useState(p)

	useEffect(function()
		local connection

		if instance then
			connection = instance:GetAttributeChangedSignal(attributeName):Connect(function()
				updateState(setState, p, instance:GetAttribute(attributeName)) -- inferred equivalent call
			end)

			updateState(setState, p, instance:GetAttribute(attributeName)) -- inferred equivalent call
		else
			connection = nil
		end

		return function()
			if connection then
				connection:Disconnect()
				connection = nil
			end
		end
	end, { instance, attributeName })

	return state
end

return useInstanceAttribute