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
	UpdateName = "Hunter Refresh",
	ImageId = 85622550448757,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Hunter Refresh",
						Points = {
							"The Hunter Refresh is available now! The same tower you already know and love, with a fresh new look. The hunt continues with a new model and refreshed animations, as well as visual updates to the following: Blue, Halloween, and Vampire Slayer.",
							imageLabel(117596586358833) -- inferred equivalent call
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Hunter", Skin = "Default" }
						}
					}
				},
				{
					Type = "ShopPurchaseButton",
					Props = { itemType = "tower", itemName = "Hunter", source = "newsfeed_2_22" }
				},
				{
					Type = "ItemChange",
					Props = {
						Item = { Type = "tower", Name = "Hunter" },
						Changes = {
							{
								Title = "General Stats",
								Lines = {
									"<b>Tower Limit:</b> 10",
									"<b>Hidden Detection:</b> Unlocks at Level 3.",
									"<b>Flying Detection:</b> Available at Level 0.",
									"<b>Flying Damage:</b> Shots deal increased damage to flying enemies starting at Level 2."
								}
							},
							{
								Title = "Level 0 Stats",
								Lines = {
									"<b>Placement Cost:</b> $2,000",
									"<b>Damage:</b> 55",
									"<b>Range:</b> 22",
									"<b>Attack Cooldown:</b> 3.6s"
								}
							},
							{
								Title = "Level 1: Quickscope",
								Lines = {
									"<b>Cost:</b> $700",
									"<b>Damage:</b> 55",
									"<b>Range:</b> 22",
									"<b>Attack Cooldown:</b> 2.75s"
								}
							},
							{
								Title = "Level 2: Survivalist's Kit",
								Lines = {
									"<b>Cost:</b> $2,850",
									"<b>Damage:</b> 110",
									"<b>Range:</b> 25",
									"<b>Attack Cooldown:</b> 2.75s",
									"<b>Flying Damage Multiplier:</b> 1.25x"
								}
							},
							{
								Title = "Level 3: Sharp Shooter",
								Lines = {
									"<b>Cost:</b> $9,400",
									"<b>Damage:</b> 200",
									"<b>Range:</b> 25",
									"<b>Attack Cooldown:</b> 2.25s",
									"<b>Flying Damage Multiplier:</b> 1.35x"
								}
							},
							{
								Title = "Level 4: Hunter In The Night",
								Lines = {
									"<b>Cost:</b> $17,500",
									"<b>Damage:</b> 270",
									"<b>Range:</b> 30",
									"<b>Attack Cooldown:</b> 2s",
									"<b>Flying Damage Multiplier:</b> 1.5x"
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
							"Here’s a look at our upcoming Electroshocker Refresh. This will be available <t:1797008400:F>. Don’t miss it!",
							imageLabel(99637144459408) -- inferred equivalent call
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "6251510681932268116" }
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
							"Fixed Biologist, Crook Boss, DJ Booth, Elf Camp, Engineer, Firework Technician, Mercenary Base and Hacker still acting while jailed",
							"Fixed your avatar’s body sometimes missing in the emote wheel",
							"Fixed Sleigh Ride letting you clip into terrain",
							"Fixed Living Statue showing while in Gatling Gun’s first-person mode",
							"Fixed the rocking chair not scaling correctly for other players",
							"Fixed some consumables not damaging Lead enemies",
							"Fixed Air Strike explosions not matching the area that takes damage",
							"Fixed Air Strike giving no cash",
							"Fixed Barricade breaking without dealing damage against stronger enemies",
							"Fixed flying and ghost enemies damaging Barricades as they pass through",
							"Fixed UAV not applying its range buff to some towers",
							"Fixed the code redeem button being unselectable on controller",
							"Fixed the tower upgrade menu disappearing after opening settings or the emote menu",
							"Fixed the Tower Information screen shaking on rapid-fire towers",
							"Fixed the Triumph screen showing the wrong level",
							"Fixed Commander’s ability meter not appearing",
							"Fixed coin packs being listed out of order",
							"Fixed switching emotes quickly breaking parts of the menu",
							"Fixed typing certain characters in the tower search bar breaking the inventory",
							"Fixed equip and unequip sounds being swapped",
							"Fixed the Claim and Track buttons overlapping on completed quests",
							"Fixed Gems and Coins sometimes swapping places",
							"Fixed the tower upgrade menu not updating properly when upgrading",
							"Fixed the Glass modifier being lost after using a Revive Ticket",
							"Fixed towers selling for less than expected when tower prices are increased by a modifier",
							"Fixed the wave timer sometimes becoming infinite after a restart",
							"Fixed Null Medic healing while the game is paused",
							"Fixed Void Cultist’s healing and Clown’s ball not following game speed",
							"Fixed Grave Digger’s lightning effect staying forever when defeated mid-summon",
							"Fixed Clown’s explosions having no effects",
							"Fixed enemies with the Small modifier having decimal health",
							"Fixed Elf Camp animation speeds",
							"Fixed Crystallian hitboxes"
						}
					}
				}
			}
		}
	}
}