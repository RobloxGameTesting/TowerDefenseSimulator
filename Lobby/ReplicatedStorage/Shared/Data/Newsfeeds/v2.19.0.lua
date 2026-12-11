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

return {
	UpdateName = "Paintballer Refresh",
	ImageId = 117263747484227,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Paintballer Refresh",
						Points = {
							"First we paint. Then we ball. Let’s Paintball.",
							"The Paintballer Refresh is available now! The same tower you already know and love, with a fresh coat of paint. This refresh gives Paintballer an updated model and updated animations. Also added Hidden Detection and Defense Melt, to increase dynamic gameplay.",
							imageLabel(93449293947685) -- inferred equivalent call
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Paintballer", Skin = "Default" }
						}
					}
				},
				{
					Type = "ShopPurchaseButton",
					Props = {
						itemType = "tower",
						itemName = "Paintballer",
						source = "newsfeed_2_19"
					}
				},
				{
					Type = "ItemChange",
					Props = {
						Item = { Type = "tower", Name = "Paintballer" },
						Changes = {
							{
								Title = "General Stats",
								Lines = {
									"<b>Hidden Detection:</b> Available at placement.",
									"<b>Splash Damage:</b> Paintballs explode on impact starting at Level 2.",
									"<b>Lead Detection:</b> Unlocks at Level 2.",
									"<b>Hidden Reveal and Defense Melt:</b> Unlock at Level 3."
								}
							},
							{
								Title = "Level 0 Stats",
								Lines = {
									"<b>Placement Cost:</b> $200",
									"<b>Damage:</b> 1",
									"<b>Range:</b> 8",
									"<b>Attack Cooldown:</b> 0.6s"
								}
							},
							{
								Title = "Level 1: Heavier Paintballs",
								Lines = {
									"<b>Cost:</b> $150",
									"<b>Damage:</b> 2",
									"<b>Range:</b> 8",
									"<b>Attack Cooldown:</b> 0.6s"
								}
							},
							{
								Title = "Level 2: Splattering Paintballs",
								Lines = {
									"<b>Cost:</b> $550",
									"<b>Damage:</b> 2",
									"<b>Range:</b> 9",
									"<b>Attack Cooldown:</b> 0.4s",
									"<b>Explosion Radius:</b> 3"
								}
							},
							{
								Title = "Level 3: Revealing Paintballs",
								Lines = {
									"<b>Cost:</b> $850",
									"<b>Damage:</b> 4",
									"<b>Range:</b> 9",
									"<b>Attack Cooldown:</b> 0.4s",
									"<b>Hidden Reveal:</b> 3s",
									"<b>Defense Melt:</b> 2.5% per hit, up to 10%."
								}
							},
							{
								Title = "Level 4: Extreme Paintballs",
								Lines = {
									"<b>Cost:</b> $1,250",
									"<b>Damage:</b> 4",
									"<b>Range:</b> 10",
									"<b>Attack Cooldown:</b> 0.25s",
									"<b>Explosion Radius:</b> 3.5"
								}
							},
							{
								Title = "Level 5: Maximum Paintballs",
								Lines = {
									"<b>Cost:</b> $1,850",
									"<b>Damage:</b> 6",
									"<b>Range:</b> 10",
									"<b>Attack Cooldown:</b> 0.25s",
									"<b>Explosion Radius:</b> 3.5",
									"<b>Hidden Reveal:</b> 6s",
									"<b>Defense Melt:</b> 3% per hit, up to 15%."
								}
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "REMINDER!",
						Points = { "The Halloween Event and Battlepass will both end on November 20th, so don’t miss out while it’s still around." }
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						Points = {
							"Here’s a little peek at our upcoming Militant Refresh, featuring updated animations and a refreshed model. You’ll get your hands on this a week from today, on Friday, November 20th.",
							imageLabel(110852731159812) -- inferred equivalent call
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "2234459833088737923" }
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
							"Fix the Set Priority list not properly scrolling in settings",
							"Add Total Cash counter for Income towers"
						}
					}
				}
			}
		}
	}
}