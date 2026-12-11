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
	UpdateName = "Time Dilator",
	ImageId = 140341457285719,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Time Dilator",
						HeaderSubject = "Introducing the Time Dilator! This is a Hardcore ranged AOE buff and debuff tower that adjusts the speed of any object in its field, whether friend or foe.",
						Points = {
							imageLabel(88924810361313), -- inferred equivalent call
							"Time Dilator is available now for 3000 gems at Level 50. It can also be purchased via the Gamepass or gifted to a friend. Get it now!"
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Time Dilator", Skin = "Default" }
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 2066732231 }
				},
				{
					Type = "ItemChange",
					Props = {
						Item = { Type = "tower", Name = "Time Dilator" },
						Changes = {
							{
								Title = "General Stats",
								Lines = {
									"<b>Tower Limit:</b> 2",
									"<b>Range:</b> 26 at all levels",
									"<b>Time Field:</b> Slows or speeds up everything inside it, including enemies, units and projectiles.",
									"<b>Tower Cooldowns:</b> Attack cooldowns are affected from placement.",
									"<b>Bosses:</b> Ignore Slow mode, but Fast mode still speeds them up.",
									"<b>Stacking:</b> Fields don’t stack. The highest level takes priority, then the first placed.",
									"<b>Stuns, Freezes and Jails:</b> Break the field until the tower recovers and its shield recharges.",
									"<b>Hacker:</b> Can’t clone Time Dilator."
								}
							},
							{
								Title = "Level 0 Stats",
								Lines = {
									"<b>Placement Cost:</b> $4,500",
									"<b>Slow / Fast Speed:</b> 90% / 110%",
									"<b>Time Warp Cooldown:</b> 50s",
									"<b>Shield Recharge Time:</b> 6s"
								}
							},
							{
								Title = "Level 1: Active Time Battle",
								Lines = {
									"<b>Cost:</b> $4,000",
									"<b>Slow / Fast Speed:</b> 90% / 115%",
									"Time Field now affects consumable cooldowns while your character is inside it."
								}
							},
							{
								Title = "Level 2: Paradox Limiters",
								Lines = { "<b>Cost:</b> $6,000", "Time Field now affects unit spawn cooldowns." }
							},
							{
								Title = "Level 3: Hourglass Stabilizers",
								Lines = { "<b>Cost:</b> $13,000", "<b>Slow / Fast Speed:</b> 85% / 120%" }
							},
							{
								Title = "Level 4: Warp Drive",
								Lines = {
									"<b>Cost:</b> $17,000",
									"<b>Slow / Fast Speed:</b> 80% / 120%",
									"<b>Time Warp Cooldown:</b> 25s",
									"Time Field now affects tower ability cooldowns."
								}
							},
							{
								Title = "Level 5: B.U.N.N.Y",
								Lines = {
									"<b>Cost:</b> $25,000",
									"<b>Slow / Fast Speed:</b> 75% / 130%",
									"<b>Shield Recharge Time:</b> 3s"
								}
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						HeaderSubject = "",
						Points = {
							"Here’s a little peek at our upcoming Paintballer refresh, featuring updated animations and a refreshed model. You’ll get your hands on him next Friday, November 13th.",
							imageLabel(113571888257813) -- inferred equivalent call
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "8200655165215343223" }
				}
			}
		},
		{ Name = "Balance Changes", Content = {} },
		{
			Name = "Bug Fixes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Improved join loading times",
							"Fixed Forest Camp and several other maps missing from the Sandbox map list"
						}
					}
				}
			}
		}
	}
}