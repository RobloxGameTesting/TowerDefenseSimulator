local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 1 equivalent call inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
end

local function statLine(p, p2)
	return `<b>{p}:</b> {p2}`
end

local function towerChange(name, displayName, changes)
	return {
		Type = "ItemChange",
		Props = {
			Item = { Type = "tower", Name = name, DisplayName = displayName },
			Changes = changes
		}
	}
end

return {
	UpdateName = "Pulse Trooper",
	ImageId = 101648627965318,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Pulse Trooper",
						HeaderSubject = "Introducing Pulse Trooper!",
						Points = {
							"Pulse Trooper is a short-medium range intermediate tower perfect for cutting through dense crowds of enemies. He fires pulses in a circle, and at higher levels, unlocks the ability to fire a beam in a sweeping motion.",
							"Our goal for Pulse Trooper is to give players a more specialized tower that excels against large, dense crowds.",
							imageLabel(nil, 101648627965318), -- inferred equivalent call
							"Pulse Trooper can be purchased for 3,250 coins."
						}
					}
				},
				towerChange("Pulse Trooper", nil, {
					{
						Title = "Unlock Details",
						Lines = {
							"<b>Store Cost:</b> 3,250 Coins",
							"<b>Placement Cost:</b> $2,100",
							"<b>Tower Limit:</b> 7",
							"<b>Detection:</b> Lead from Level 2 onward"
						}
					},
					{
						Title = "Level 0 Stats",
						Lines = {
							"<b>Damage:</b> 13",
							"<b>Cooldown:</b> 1.5",
							"<b>Range:</b> 7.5",
							"<b>Max Hits:</b> 1,000",
							"<b>Detection:</b> None"
						}
					},
					{
						Title = "Level 1: Capacitor Boost",
						Lines = {
							"<b>Cost:</b> $700",
							"<b>Damage:</b> 15",
							"<b>Cooldown:</b> 1.2",
							"<b>Range:</b> 7.5",
							"<b>Max Hits:</b> 1,000",
							"<b>Detection:</b> None"
						}
					},
					{
						Title = "Level 2: Pulse Amplifier",
						Lines = {
							"<b>Cost:</b> $3,600",
							"<b>Damage:</b> 25",
							"<b>Cooldown:</b> 1.2",
							"<b>Range:</b> 8.5",
							"<b>Max Hits:</b> 1,000",
							"<b>Detection:</b> Lead"
						}
					},
					{
						Title = "Level 3: Charged Filament",
						Lines = {
							"<b>Cost:</b> $4,900",
							"<b>Damage:</b> 25",
							"<b>Cooldown:</b> 0.55",
							"<b>Range:</b> 8.5",
							"<b>Max Hits:</b> 1,000",
							"<b>Detection:</b> Lead"
						}
					},
					{
						Title = "Level 4: Sweeper",
						Lines = {
							"<b>Cost:</b> $8,500",
							"<b>Damage:</b> 35",
							"<b>Cooldown:</b> 0.55",
							"<b>Range:</b> 9",
							"<b>Max Hits:</b> 1,000",
							"<b>Detection:</b> Lead",
							"<b>Sweeper Damage:</b> 175",
							"<b>Sweeper Duration:</b> 7.5s",
							"<b>Ability Cooldown:</b> 60s",
							"<b>Ability Initial Cooldown:</b> 45s"
						}
					},
					{
						Title = "Level 5: Arc Reactor",
						Lines = {
							"<b>Cost:</b> $17,000",
							"<b>Damage:</b> 50",
							"<b>Cooldown:</b> 0.55",
							"<b>Range:</b> 10",
							"<b>Max Hits:</b> 1,000",
							"<b>Detection:</b> Lead",
							"<b>Sweeper Damage:</b> 300",
							"<b>Sweeper Duration:</b> 6s",
							"<b>Ability Cooldown:</b> 60s",
							"<b>Ability Initial Cooldown:</b> 45s"
						}
					}
				}),
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						HeaderSubject = "Next week, we’ll be releasing a handful of skins to welcome the Fall season, alongside a fall themed and decorated lobby.",
						Points = {}
					}
				}
			}
		}
	}
}