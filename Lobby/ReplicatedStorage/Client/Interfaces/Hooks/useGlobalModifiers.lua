local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

return function(flag: boolean?)
	if GameType:Get() == "Lobby" then
		return {}
	end

	local v = useChildren((useChild(useChild(ReplicatedStorage, "Content"), "GlobalModifiers")))

	return (React.useMemo(function()
		local modulesByName = {}

		for _, moduleScript in v do
			local module = require(moduleScript)

			local v2 = not flag and module.sandboxDisabled

			if v2 or not module.displayName or not module.icon then
				continue
			end

			modulesByName[moduleScript.Name] = module
		end

		return modulesByName
	end, { v }))
end