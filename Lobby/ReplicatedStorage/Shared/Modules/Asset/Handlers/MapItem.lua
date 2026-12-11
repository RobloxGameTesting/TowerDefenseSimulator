local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("MapItems")

local isClient = RunService:IsClient()

return function(childName)
	if workspace.Type.Value == "Lobby" then
		warn("MapItem is not available in lobby")
		return
	end

	local child = content:FindFirstChild(childName)

	if not child then
		warn("MapItem folder not found: " .. childName)
	elseif isClient then
		return { animator = require(child.Animator), stats = require(child.Stats) }
	else
		return { controller = require(child.Controller), stats = require(child.Stats) }
	end
end