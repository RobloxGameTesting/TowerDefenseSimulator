local GameType = {}

local Type = workspace:WaitForChild("Type")
local value = Type.Value

Type.Changed:Connect(function()
	value = Type.Value
end)

function GameType:Get()
	return value or Type.Changed:Wait()
end

function GameType:IsA(p): boolean
	return self:Get() == p
end

return GameType