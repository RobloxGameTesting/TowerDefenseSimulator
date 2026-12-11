local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(image) -- 3 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image
		})
	end
end

return {
	UpdateName = "Militant Refresh",
	ImageId = 82925409209152,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Militant Refresh",
						Points = {
							"The Militant Refresh is available now! This refresh gives Militant a fresh look, new sounds, and new animations to keep it up to date.",
							imageLabel(98701733737641), -- inferred equivalent call
							"The Ducky, Ghost, Hazmat and Pumpkin Militant skins have also been modernized to bring them up to speed visually with our current skins.",
							imageLabel(121789404034352) -- inferred equivalent call
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Militant", Skin = "Default" }
						}
					}
				},
				{
					Type = "ShopPurchaseButton",
					Props = { itemType = "tower", itemName = "Militant", source = "newsfeed_2_20" }
				},
				{
					Type = "ItemChange",
					Props = {
						Item = { Type = "tower", Name = "Militant" },
						Changes = {
							{
								Title = "General Stats",
								Lines = {
									"<b>Hidden Detection:</b> Unlocks at Level 1.",
									"<b>Flying Detection:</b> Unlocks at Level 1."
								}
							},
							{
								Title = "Level 0 Stats",
								Lines = {
									"<b>Placement Cost:</b> $600",
									"<b>Damage:</b> 1",
									"<b>Range:</b> 14",
									"<b>Attack Cooldown:</b> 0.2s"
								}
							},
							{
								Title = "Level 1: Radio Comms",
								Lines = {
									"<b>Cost:</b> $150",
									"<b>Damage:</b> 1",
									"<b>Range:</b> 14",
									"<b>Attack Cooldown:</b> 0.17s"
								}
							},
							{
								Title = "Level 2: Field Ops",
								Lines = {
									"<b>Cost:</b> $925",
									"<b>Damage:</b> 2",
									"<b>Range:</b> 17",
									"<b>Attack Cooldown:</b> 0.17s"
								}
							},
							{
								Title = "Level 3: Guerrilla Tactics",
								Lines = {
									"<b>Cost:</b> $2,175",
									"<b>Damage:</b> 4",
									"<b>Range:</b> 17",
									"<b>Attack Cooldown:</b> 0.15s"
								}
							},
							{
								Title = "Level 4: Stealth Mercenary",
								Lines = {
									"<b>Cost:</b> $5,400",
									"<b>Damage:</b> 7",
									"<b>Range:</b> 20",
									"<b>Attack Cooldown:</b> 0.12s"
								}
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						Points = {
							"Here’s a look at our next Evolved tower, Mecha Base. You’ll get your hands on this tower a week from today, on November 27th. ",
							imageLabel(136265737338361) -- inferred equivalent call
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "6211896064130286232" }
				}
			}
		},
		{
			Name = "Bug Fixes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Fixed Pyromancer VFX",
							"Fixed Shop Preview camera mouse not locking when dragging",
							"Gatling Gun FPS mode now highlights enemies",
							"Fixed Engineer / Sentry hitboxes",
							"Fixed Toxic Gunner reload animations",
							"Add Cash Counter to Hacker and DJ",
							"Fixed Clown Trapper VFX"
						}
					}
				}
			}
		}
	}
}