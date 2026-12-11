local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientGameMiddleware = require(ReplicatedStorage.Client.Modules.Replicators.ClientGameMiddleware)
local React = require(ReplicatedStorage.Shared.UI.React)

return function()
	local state, setState = React.useState({})

	React.useEffect(function()
		local modifiers = {}

		for k, modifier in ClientGameMiddleware.Modifiers do
			if modifier.ServerIdentifier then
				modifiers[k] = modifier
			end
		end

		setState(modifiers)
	end, { ClientGameMiddleware.Modifiers })

	return state
end