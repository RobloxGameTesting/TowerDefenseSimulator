local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local ABController = {}

local v = RunService:IsStudio() and false
local channel = Network.Channel("AB")
local v2 = {}
local v3 = Signal.new()

local function setState(list) -- 1 equivalent call inferred from this helper
	local set = {}

	for _, item in list do
		set[item] = true
	end

	v2 = set
	v3:Fire()
end

channel:On("update", function(list)
	setState(list) -- inferred equivalent call

	if v then
		print("experiments updated:", table.concat(list, ", "))
	end
end)

channel:FireServer("init")

function ABController.get(p: string)
	return v2[p] or false
end

function ABController.subscribe(p: string, callback)
	local v4 = ABController.get(p)

	local connection = v3:Connect(function()
		local v5 = ABController.get(p)

		if v5 ~= v4 then
			task.spawn(callback, v5)
			v4 = v5
		end
	end)

	return function()
		connection:Disconnect()
	end
end

function ABController.binding(p: string)
	local v4, v5 = React.useBinding(ABController.get(p))
	return v4, (ABController.subscribe(p, v5))
end

return ABController