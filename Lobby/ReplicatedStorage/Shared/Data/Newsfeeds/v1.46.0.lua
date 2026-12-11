local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "Operation I.C.E",
	ImageId = 95455129490904,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "❄️ Operation I.C.E ❄️",
						Points = {
							"🧊 In the wake of the Hexscape incident, our brightest mind, Professor V, has been leading classified research into the enigmatic science of cross-world travel. Outpost 32, our most advanced facility, has been repurposed for these critical experiments.",
							"However, during a routine test on the portal, a catastrophic malfunction occurred—tearing a rift to the Frost Dimension. Now, waves of Frost Invaders are pouring through, threatening to obliterate the facility and its vital research.",
							"The Frost Spirit and his army are invading! Protect Outpost 32 and its critical research—failure is not an option.",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 119455792420604,
									Text = "Two new Event Towers! The Snowballer and Elementalist join the fight against the Frost Invasion."
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Sandbox Mode",
						Points = {
							"Logbooks drop from enemies",
							"While weaker then the Fallen, the molten forces are here to provide a solid and fair challenge to experienced players.",
							"Spawn enemies, use maps and gamemodes by collecting logbooks and triumphing",
							"Toggle any music in the game",
							"Give any enemy any modifier",
							"Set timescale up to 2 and down to 0 freely"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Admin Mode",
						Points = {
							"Use any modifier, automatically unlock all enemies/maps/gamemodes, get access to exclusive content (enemies, gamemodes, etc) in the future",
							"Freely toggle any challenge in the game",
							"Stat editor to change stats of any tower",
							"Set timescale up to 10",
							"Access to invincibility option"
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Skins 🔥", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Trapper",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Soldier",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Electroshocker",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Warden",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Engineer",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Mortar",
								Skin = "Dark Frost",
								Details = "Dark Frost"
							},
							{
								Type = "tower",
								Name = "Mercenary Base",
								Skin = "Frost Legion",
								Details = "Frost Legion"
							},
							{
								Type = "tower",
								Name = "Sniper",
								Skin = "Frost Legion",
								Details = "Frost Legion"
							},
							{
								Type = "tower",
								Name = "Freezer",
								Skin = "Frost Legion",
								Details = "Frost Legion"
							},
							{ Type = "tower", Name = "Mortar", Skin = "Frost", Details = "Frost" },
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Santa",
								Details = "Santa "
							},
							{
								Type = "tower",
								Name = "Farm",
								Skin = "Cozy Camp",
								Details = "Cozy Camp"
							},
							{
								Type = "tower",
								Name = "Brawler",
								Skin = "Rudolph",
								Details = "Rudolph"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Emotes 🕺", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{ Type = "emote", Name = "Jolly Tree" },
							{ Type = "emote", Name = "Double Chunk Cookie" },
							{ Type = "emote", Name = "Chilly" },
							{ Type = "emote", Name = "Snowman" },
							{ Type = "emote", Name = "Caroling" },
							{ Type = "emote", Name = "Sleigh Ride" },
							{ Type = "emote", Name = "Snowball" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Nametags 🏷️", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{ Type = "nametag", Name = "Reindeer" },
							{ Type = "nametag", Name = "Blizzard" },
							{ Type = "nametag", Name = "Gingerbread" },
							{ Type = "nametag", Name = "Aurora" },
							{ Type = "nametag", Name = "Firework" },
							{ Type = "nametag", Name = "MeltingIce" },
							{ Type = "nametag", Name = "Northstar" },
							{ Type = "nametag", Name = "StarryNight" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Stickers 🎨", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "sticker", Name = "Chilly" },
							{ Type = "sticker", Name = "Goofy Sledger" },
							{ Type = "sticker", Name = "Elf Present" },
							{ Type = "sticker", Name = "Frost Spirit" },
							{ Type = "sticker", Name = "Krampus" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Consumables 🍬", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "consumable", Name = "Festive Tree" },
							{ Type = "consumable", Name = "Present Cluster Bomb" },
							{ Type = "consumable", Name = "Fruit Cake" },
							{ Type = "consumable", Name = "Santa’s Air Strike" },
							{ Type = "consumable", Name = "Molten Monster" }
						}
					}
				}
			}
		},
		{
			Name = "🔨 Game Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						SubjectName = "Small Changes",
						Points = {
							"Fixed various rare situational issues with replication",
							"Freeze tick damage properly scaled with time",
							"Grenadier properly plays audio and muzzle flash on fire"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Elementalist",
						Points = {
							"Unlocked by completing Frost Invasion on Hard mode",
							"Comes with the ability to toggle frost or fire mode changing what active\nability or debuff is available.",
							"Tower Limit of 5",
							"Level 0 Cost: 2000",
							"Level 1 Cost: 1500",
							"Level 2 Cost: 4000",
							"Level 3 Cost: 8000",
							"Level 4 Cost: 15000",
							"Level 0 Damage: 3",
							"Level 1 Damage: 5",
							"Level 2 Damage: 10",
							"Level 3 Damage: 12",
							"Level 4 Damage: 15",
							"Level 0 Range: 12",
							"Level 1 Range: 15",
							"Level 2 Range: 17",
							"Level 3 Range: 17",
							"Level 4 Range: 17",
							"Level 0 Cooldown: 0.6",
							"Level 1 Cooldown: 0.6",
							"Level 2 Cooldown: 0.6",
							"Level 3 Cooldown: 0.5",
							"Level 4 Cooldown: 0.4",
							"Level 0 Burst Size: 3",
							"Level 1 Burst Size: 4",
							"Level 2 Burst Size: 4",
							"Level 3 Burst Size: 5",
							"Level 4 Burst Size: 7",
							"Level 0 Burst Cooldown: 0.2",
							"Level 1 Burst Cooldown: 0.2",
							"Level 2 Burst Cooldown: 0.2",
							"Level 3 Burst Cooldown: 0.2",
							"Level 4 Burst Cooldown: 0.125",
							"Level 0 Frost Mode Debuff Duration: 2 Seconds",
							"Level 1 Frost Mode Debuff Duration: 2 Seconds",
							"Level 2 Frost Mode Debuff Duration: 2 Seconds",
							"Level 3 Frost Mode Debuff Duration: 2 Seconds",
							"Level 4 Frost Mode Debuff Duration: 2 Seconds",
							"Level 0 Frost Mode Slow Percent on Hit: 5%",
							"Level 1 Frost Mode Slow Percent on Hit: 7.5%",
							"Level 2 Frost Mode Slow Percent on Hit: 7.5%",
							"Level 3 Frost Mode Slow Percent on Hit: 10%",
							"Level 4 Frost Mode Slow Percent on Hit: 12.5%",
							"Level 0 Frost Mode Max Slow Percentage: 45%",
							"Level 1 Frost Mode Max Slow Percentage: 45%",
							"Level 2 Frost Mode Max Slow Percentage: 50%",
							"Level 3 Frost Mode Max Slow Percentage: 50%",
							"Level 4 Frost Mode Max Slow Percentage: 60%",
							"Level 0 Fire Mode Debuff Duration: 2 Seconds",
							"Level 1 Fire Mode Debuff Duration: 3 Seconds",
							"Level 2 Fire Mode Debuff Duration: 4 Seconds",
							"Level 3 Fire Mode Debuff Duration: 2 Seconds",
							"Level 4 Fire Mode Debuff Duration: 4 Seconds",
							"Level 0 Fire Mode Burn Damage: 5",
							"Level 1 Fire Mode Burn Damage: 8",
							"Level 2 Fire Mode Burn Damage: 8",
							"Level 3 Fire Mode Burn Damage: 10",
							"Level 4 Fire Mode Burn Damage: 10",
							"Level 0 Fire Mode Burn Tick Rate: 0.5 Seconds",
							"Level 1 Fire Mode Burn Tick Rate: 0.5 Seconds",
							"Level 2 Fire Mode Burn Tick Rate: 0.5 Seconds",
							"Level 3 Fire Mode Burn Tick Rate: 0.25 Seconds",
							"Level 4 Fire Mode Burn Tick Rate: 0.25 Seconds",
							"Level 2 Unlocks Ice Turret or Heatwave active ability depending on what\nmode Elementalist is in.",
							"Level 2 Ice Turret Damage: 10",
							"Level 3 Ice Turret Damage: 20",
							"Level 4 Ice Turret Damage: 30",
							"Level 2 Ice Turret Cooldown: 0.45",
							"Level 3 Ice Turret Cooldown: 0.35",
							"Level 4 Ice Turret Cooldown: 0.3",
							"Ice Turret Lifespan: 40 Seconds",
							"Ice Turret Can Freeze on Max Slow",
							"Ice Turret Range: 10",
							"Level 2 Ice Turret Slow Percent on Hit: 25%",
							"Level 3 Ice Turret Slow Percent on Hit: 25%",
							"Level 4 Ice Turret Slow Percent on Hit: 30%",
							"Level 2 Ice Turret Max Slow Percentage: 50%",
							"Level 3 Ice Turret Max Slow Percentage: 50%",
							"Level 4 Ice Turret Max Slow Percentage: 60%",
							"Level 2 Heatwave Damage: 150",
							"Level 3 Heatwave Damage: 250",
							"Level 4 Heatwave Damage: 400",
							"Level 2 Heatwave Range: 12.5",
							"Level 3 Heatwave Range: 13.5",
							"Level 4 Heatwave Range: 15",
							"Level 2 Heatwave Knockback: 20",
							"Level 3 Heatwave Knockback: 22.5",
							"Level 4 Heatwave Knockback: 25",
							"Level 2 Heatwave Burn Damage: 10",
							"Level 3 Heatwave Burn Damage: 15",
							"Level 4 Heatwave Burn Damage: 20",
							"Level 2 Heatwave Burn Duration: 5",
							"Level 3 Heatwave Burn Duration: 5",
							"Level 4 Heatwave Burn Duration: 5",
							"Heatwave Burn Tick Rate: 0.5 Seconds"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Snowballer",
						Points = {
							"Unlocked by completing Frost Invasion on Easy mode",
							"Level 0 Cost: 300",
							"Level 1 Cost: 150",
							"Level 2 Cost: 650",
							"Level 3 Cost: 2500",
							"Level 0 Damage: 4",
							"Level 1 Damage: 4",
							"Level 2 Damage: 8",
							"Level 3 Damage: 15",
							"Level 0 Range: 12",
							"Level 1 Range: 12",
							"Level 2 Range: 14",
							"Level 3 Range: 18",
							"Level 0 Cooldown: 3",
							"Level 1 Cooldown: 2.5",
							"Level 2 Cooldown: 2.5",
							"Level 3 Cooldown: 2",
							"Level 0 Slow Percentage on Hit: 15%",
							"Level 1 Slow Percentage on Hit: 20%",
							"Level 2 Slow Percentage on Hit: 30%",
							"Level 3 Slow Percentage on Hit: 30%",
							"Level 0 Max Slow: 30%",
							"Level 1 Max Slow: 40%",
							"Level 2 Max Slow: 60%",
							"Level 3 Max Slow: 60%",
							"Level 3 Can Freeze",
							"Level 3 Freeze Time: 2 Seconds",
							"Level 3 Explosion Radius: 4"
						}
					}
				}
			}
		}
	}
}