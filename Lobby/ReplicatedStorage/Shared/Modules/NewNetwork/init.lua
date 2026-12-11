local RunService = game:GetService("RunService")

require(script.Types)

if RunService:IsServer() then
	local ServerChannel = require(script.ServerChannel)
	return { Channel = ServerChannel.new }
else
	local ClientChannel = require(script.ClientChannel)
	return { Channel = ClientChannel.new }
end