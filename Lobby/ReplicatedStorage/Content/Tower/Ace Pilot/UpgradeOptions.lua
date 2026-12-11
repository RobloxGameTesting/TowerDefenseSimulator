local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	{
		Name = "Flight Path",
		Icon = 17832618044,
		Default = Enum2.AcePilotMode.Normal,
		Values = {
			{ Name = "Default", Icon = 17832548233, Level = 0, Value = Enum2.AcePilotMode.Normal },
			{ Name = "Figure8", Icon = 17858292405, Level = 2, Value = Enum2.AcePilotMode.Figure8 }
		}
	}
}