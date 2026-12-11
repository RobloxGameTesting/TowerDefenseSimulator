local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
Network.Channel("Monetization")

return true