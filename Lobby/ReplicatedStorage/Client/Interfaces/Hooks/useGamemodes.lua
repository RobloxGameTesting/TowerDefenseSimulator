local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)

return function()
	local v = useChild(useChild(ReplicatedStorage, "Content"), "Gamemodes")

	return React.useMemo(function()
		local result = {}

		if v == nil then
			return result
		end

		for _, child in v:GetChildren() do
			local difficulties = child:FindFirstChild("Difficulties")

			if difficulties == nil then
				continue
			end

			for _, child2 in difficulties:GetChildren() do
				local displayInfo = child2:FindFirstChild("DisplayInfo")

				if not displayInfo then
					continue
				end

				local module = require(displayInfo)
				local displayName = module.DisplayName or module.Name or child2.Name
				local category = module.Category or child.Name

				if not (module.GamemodeType ~= Enum2.GamemodeType.Hidden and (module.GamemodeType ~= nil or category ~= "HIDDEN")) then
					continue
				end

				if result[category] == nil then
					result[category] = {}
				end

				table.insert(result[category], {
					displayName = displayName,
					id = child2.Name,
					gamemode = child.Name
				})
			end
		end

		return result
	end, { v })
end