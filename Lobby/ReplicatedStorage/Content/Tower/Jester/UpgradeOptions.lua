local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local tooltip = {
	Header = "Fire",
	Subject = "Bomb",
	Content = {
		{ Text = "Applies burn to enemies, dealing damage over time." }
	}
}

local tooltip2 = {
	Header = "Freeze",
	Subject = "Bomb",
	Content = {
		{ Text = "Applies slow to enemies, reducing their movement speed." }
	}
}

local tooltip3 = {
	Header = "Poison",
	Subject = "Bomb",
	Content = {
		{ Text = "Creates a pool of poison dealing damage over time." }
	}
}

local tooltip4 = {
	Header = "Confusion",
	Subject = "Bomb",
	Content = {
		{ Text = "Confuses enemies, causing them to walk backwards." }
	}
}

return {
	{
		Name = "Bomb 1",
		Icon = 15332760498,
		Default = Enum2.JesterBomb.Fire,
		Values = {
			{
				Name = "Fire",
				Icon = 15332760498,
				Level = 0,
				Value = "Fire",
				Tooltip = tooltip
			},
			{
				Name = "Ice",
				Icon = 15332760300,
				Level = 2,
				Value = "Ice",
				Tooltip = tooltip2
			},
			{
				Name = "Poison",
				Icon = 15332760148,
				Level = 3,
				Value = "Poison",
				Tooltip = tooltip3
			},
			{
				Name = "Confusion",
				Icon = 15332760639,
				Level = 4,
				Value = "Confusion",
				Tooltip = tooltip4
			}
		}
	},
	{
		Name = "Bomb 2",
		Icon = 15332760498,
		Default = nil,
		Values = {
			{
				Name = "Fire",
				Icon = 15332760498,
				Level = 4,
				Value = "Fire",
				Tooltip = tooltip
			},
			{
				Name = "Ice",
				Icon = 15332760300,
				Level = 4,
				Value = "Ice",
				Tooltip = tooltip2
			},
			{
				Name = "Poison",
				Icon = 15332760148,
				Level = 4,
				Value = "Poison",
				Tooltip = tooltip3
			},
			{
				Name = "Confusion",
				Icon = 15332760639,
				Level = 4,
				Value = "Confusion",
				Tooltip = tooltip4
			}
		}
	}
}