local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Stickers = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Stickers)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

local isRunning = RunService:IsRunning()

return function()
	local v = useChild(isRunning and ReplicatedStorage or ServerStorage, "Content")
	local v2 = useChild(v, "Sticker")
	local v3 = useChildren(v2)

	return React.useMemo(function()
		local result = {}

		for _, v4 in v3 do
			local stickers = Stickers(v4.Name)

			if stickers then
				result[v4.Name] = stickers
			end
		end

		return result
	end, { v, v2, v3 })
end