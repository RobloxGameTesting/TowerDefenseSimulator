local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ContentAssets = require(ReplicatedStorage.Shared.Modules.ContentAssets)
local NewEmotes = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewEmotes)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)
local useChildren = require(script.Parent.useChildren)

local contentAssets = ContentAssets("Emotes")

local isRunning = RunService:IsRunning()

return function()
	local v = not isRunning and contentAssets or useChild(ReplicatedStorage, "Content")
	local v2 = useChild(v, "Emote")
	local v3 = useChildren(v2)

	return React.useMemo(function()
		local result = {}

		for _, v4 in v3 do
			local newEmotes = NewEmotes(v4.Name)

			if newEmotes then
				result[v4.Name] = newEmotes
			end
		end

		return result
	end, { v, v2, v3 })
end