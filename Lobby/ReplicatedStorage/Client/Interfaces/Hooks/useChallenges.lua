local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Challenges = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Challenges)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)
local useChildren = require(ReplicatedStorage.Client.Interfaces.Hooks.useChildren)

return function()
	local v = useChildren((useChild(useChild(ReplicatedStorage, "Content"), "Challenges")))

	return React.useMemo(function()
		local result = {}

		if v == nil then
			return result
		end

		for _, v2 in v do
			local challenges = Challenges(v2.Name)

			if not challenges.trial then
				result[challenges.name] = challenges
			end
		end

		return result
	end, { v })
end