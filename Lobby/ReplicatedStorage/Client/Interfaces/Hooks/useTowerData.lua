local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)

local useMemo = React.useMemo

local function useTowerData(p: string?)
	return useMemo(function()
		if p then
			return Troops(p)
		end

		return nil
	end, { p })
end

return useTowerData