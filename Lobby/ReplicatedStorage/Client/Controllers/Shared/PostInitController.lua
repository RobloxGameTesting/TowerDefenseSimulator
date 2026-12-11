local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)

Network.Channel("Ready"):FireServer("Ready")

return true