local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local gameSettings = UserSettings().GameSettings

local User = { Updated = Signal.new() }

function User:Get(p)
	local success, result = pcall(function()
		return gameSettings[p]
	end)

	if not success then
		return
	end

	return typeof(result) == "EnumItem" and result.Value or result
end

function User.GetAll(_)
	return {
		SavedQualityLevel = gameSettings.SavedQualityLevel,
		ControlMode = gameSettings.ControlMode,
		MouseSensitivity = gameSettings.MouseSensitivity
	}
end

function User.On(p, p2, callback)
	return p.Updated:Connect(function(p3, p4)
		return p2 == p3 and callback(p4)
	end)
end

gameSettings.Changed:Connect(function(p)
	local v = User:Get(p)

	User.Updated:Fire(p, v)
end)

return User