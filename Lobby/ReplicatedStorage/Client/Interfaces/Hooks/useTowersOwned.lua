local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local useCache = require(Hooks.useCache)

local useMemo = React.useMemo

local function useTowersOwned()
	local v = useCache("Inventory.Troops", {})
	return (useMemo(function()
		return Sift.Dictionary.keys(v)
	end, { v }))
end

return useTowersOwned