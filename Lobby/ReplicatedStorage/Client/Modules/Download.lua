local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local channel = Network.Channel("Download")

return function(childName, childName2)
	local child = ReplicatedStorage:FindFirstChild(childName)

	if not child then
		return
	end

	local child2 = child:FindFirstChild(childName2)

	if child2 then
		return child2
	end

	return channel:InvokeServer(childName, childName2)
end