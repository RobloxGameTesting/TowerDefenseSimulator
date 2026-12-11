local v = {
	PlaceTower = "PlaceTower",
	SellTower = "SellTower",
	UpgradeTower = "UpgradeTower",
	UseAbility = "UseAbility",
	UseConsumable = "UseConsumable"
}

local CommunicationConfig = {
	Type = v,
	TypeOrder = { v.PlaceTower, v.SellTower, v.UpgradeTower, v.UseAbility, v.UseConsumable },
	TypeLabels = {
		[v.PlaceTower] = "Place Tower",
		[v.SellTower] = "Sell Tower",
		[v.UpgradeTower] = "Upgrade Tower",
		[v.UseAbility] = "Use Ability",
		[v.UseConsumable] = "Use Consumable"
	},
	TypeIcons = {
		[v.PlaceTower] = 5577929792,
		[v.SellTower] = 5547581690,
		[v.UpgradeTower] = 5577896365,
		[v.UseAbility] = 96094123815590,
		[v.UseConsumable] = 17409006603
	},
	TypeSounds = {
		[v.PlaceTower] = 124006477814057,
		[v.SellTower] = 113167219763411,
		[v.UpgradeTower] = 132659294376569,
		[v.UseAbility] = 88222090100447,
		[v.UseConsumable] = 138349382928106
	},
	MarkerTypes = 0,
	SuggestionTTL = 120,
	TypeCooldown = 10,
	BurstWindow = 30,
	BurstLimit = 12,
	Palette = 0,
	LoadoutFields = 0,
	CompletionRadius = 0,
	SoundGroup = "Communication",
	CameraFocus = 0,
	Wheel = 0,
	Ping = 0
}

local set = { [v.PlaceTower] = true, [v.SellTower] = true, [v.UpgradeTower] = true }
CommunicationConfig.MarkerTypes = set

CommunicationConfig.Palette = {
	Color3.fromRGB(61, 178, 255),
	Color3.fromRGB(255, 199, 44),
	Color3.fromRGB(255, 105, 128),
	Color3.fromRGB(105, 235, 144),
	Color3.fromRGB(188, 132, 255),
	Color3.fromRGB(255, 145, 78)
}

CommunicationConfig.LoadoutFields = {
	Default = { Towers = "EquippedTowers", Consumables = "EquippedConsumables" },
	PVP = { Towers = "EquippedPVPTowers", Consumables = "EquippedPVPConsumables" }
}

CommunicationConfig.CompletionRadius = { PlaceTower = 6 }

CommunicationConfig.CameraFocus = {
	BindName = "CommunicationSuggestionFocus",
	TweenTime = 0.35,
	HoldTime = 2.5
}

CommunicationConfig.Wheel = { ItemsPerPage = 6, StudioTestPlayerId = 16983447 }

CommunicationConfig.Ping = {
	FallbackImage = 11914981726,
	FallbackRadius = 3.75,
	FallbackColor = Color3.new(1, 1, 1),
	Height = 2
}

return CommunicationConfig