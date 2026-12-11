local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

return function(instance)
	local state, setState = useState({})

	useEffect(function()
		local v = typeof(instance) == "Instance" and instance or instance.current
		local attributeChangedConnection

		if v then
			attributeChangedConnection = v.AttributeChanged:Connect(function()
				setState(v:GetAttributes())
			end)

			setState(v:GetAttributes())
		else
			attributeChangedConnection = nil
		end

		return function()
			if attributeChangedConnection then
				attributeChangedConnection:disconnect()
				attributeChangedConnection = nil
			end
		end
	end, { instance, name })

	return state
end