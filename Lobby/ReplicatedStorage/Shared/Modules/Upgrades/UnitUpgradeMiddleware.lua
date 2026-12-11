local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local v = LegacyMiddleware.new()
local boundedness = v.Boundedness

return v