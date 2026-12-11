local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	{
		Name = "ArrowType",
		Icon = 130381507989498,
		Default = Enum2.ArrowType.Normal,
		CoolDown = 10,
		Values = {
			{ Name = "Flame", Icon = 119109572019138, Level = 3, Value = Enum2.ArrowType.Flame },
			{
				Name = "Explosive",
				Icon = 107936780777670,
				Level = 4,
				Value = Enum2.ArrowType.Explosive
			},
			{ Name = "Shock", Icon = 103509825924427, Level = 5, Value = Enum2.ArrowType.Shock }
		}
	}
}