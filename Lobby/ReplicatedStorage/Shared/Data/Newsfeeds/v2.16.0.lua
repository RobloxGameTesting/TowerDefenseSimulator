local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(image) -- 2 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image
		})
	end
end

local function buffLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(80,255,130)">{p2} → {p3}</font>`
end

local function nerfLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(255,100,100)">{p2} → {p3}</font>`
end

local function buffNote(p)
	return `<font color="rgb(80,255,130)">{p}</font>`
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
	UpdateName = "Solar Requiem - Night III",
	ImageId = 110599583603226,
	Sections = {
		{
			Name = "Solar Requiem - Night III",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Solar Requiem - Night III is here!",
						HeaderSubject = "Take on the Echo of Guilt as Penumbras' past reveals itself further, unveiling the secrets of their promise, and the consequences of his actions.",
						Points = {
							"Prepare to climb the tower in the penultimate night of Solar Requiem and take on The Umbra once and for all!",
							imageLabel(131309313345109), -- inferred equivalent call
							"Best of luck triumphing Night III. You'll need it."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Hollow Crate",
						HeaderSubject = "Alongside Night III, we're releasing the Hollow Crate to celebrate the spooky season. There are 7 skins in total, and you can see the contents below:",
						Points = {}
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{ Type = "crate", Name = "Spooky2026" },
							{
								Type = "tower",
								Name = "Accelerator",
								Skin = "Spooky",
								Details = "Spooky"
							},
							{ Type = "tower", Name = "Tesla", Skin = "Spooky", Details = "Spooky" },
							{ Type = "tower", Name = "Medic", Skin = "Spooky", Details = "Spooky" },
							{
								Type = "tower",
								Name = "Sledger",
								Skin = "Spooky",
								Details = "Spooky"
							},
							{
								Type = "tower",
								Name = "Necromancer",
								Skin = "Spooky",
								Details = "Spooky"
							},
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Vampire",
								Details = "Vampire"
							},
							{
								Type = "tower",
								Name = "Jester",
								Skin = "Pumpkin",
								Details = "Pumpkin"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						HeaderSubject = "No… What— what has Exo done to you?",
						Points = {
							imageLabel(76824676624612), -- inferred equivalent call
							"The final night of the Solar Requiem event arrives on the 30th of October. Alongside the final act coming to a close, we'll also be releasing our Event tower to celebrate the conclusion of this 4 part event."
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "5902823270226461265" }
				}
			}
		},
		{
			Name = "Bug Fixes and Changes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Fixed Jester tower so particles no longer float",
							"Fixed Trapper landmine VFX not exploding as intended"
						}
					}
				}
			}
		},
		{
			Name = "Balance Changes",
			Content = { towerChange("Slasher", nil, {
					{
						Title = "Base Changes",
						Lines = {
							"<b>Damage:</b> <font color=\"rgb(255,100,100)\">10 → 8</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">0.4s → 0.3s</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>"
						}
					},
					{
						Title = "Level 1 Changes",
						Lines = {
							"<b>Damage:</b> <font color=\"rgb(255,100,100)\">14 → 10</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">0.4s → 0.25s</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>"
						}
					},
					{
						Title = "Level 2 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$4,800 → $5,600</font>",
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">14 → 32</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>",
							"<font color=\"rgb(80,255,130)\">Now immune to stuns (Level 2 and above).</font>"
						}
					},
					{
						Title = "Level 3 Changes",
						Lines = {
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">24 → 40</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>",
							"<b>Bleed Stacks:</b> <font color=\"rgb(80,255,130)\">20 → 22</font>"
						}
					},
					{
						Title = "Level 4 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(80,255,130)\">$40,000 → $32,500</font>",
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">38 → 55</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>"
						}
					}
				}) }
		}
	}
}