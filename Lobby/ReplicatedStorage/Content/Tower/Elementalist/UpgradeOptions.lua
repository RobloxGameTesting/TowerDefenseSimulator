local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	{
		Name = "Element",
		Icon = 90574233330483,
		Default = Enum2.Element.Frost,
		CoolDown = 5,
		Values = {
			{ Name = "Frost", Icon = 90574233330483, Level = 0, Value = Enum2.Element.Frost },
			{ Name = "Fire", Icon = 102536701896068, Level = 0, Value = Enum2.Element.Fire }
		}
	}
}