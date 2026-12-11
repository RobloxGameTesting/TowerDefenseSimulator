local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "👻 NULL & VOID EVENT 🎃",
	ImageId = 119648483341127,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "🍬 Null & Void Event - Halloween 2025 🍬",
						HeaderSubject = "Happy Halloween! We finally gathered enough God Shards.. now we’re finally ready to merge them together!.. The <b><font color=\"rgb(255,0,198)\">Null & Void</font></b> event is live! Kick off Night 1 with new skins, emotes, stickers, and charms in this year's battle pass!",
						Points = {
							"Defend Outpost 16 against 20 relentless wave!",
							"Is that our... COMMANDER? Fight against the Null Commander boss!",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 119648483341127,
									Text = "Night 1 Hard and Easy are live!"
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Night 2 - Preview 🔥",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 110005008276124,
									Text = "October 25, 2025 @ 5:00 PM (ET)"
								})
							end }
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "7580940348633645628" }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Null & Void Battlepass",
						HeaderSubject = "The <b><font color=\"rgb(255,0,198)\">Null & Void</font></b> battle pass brings in 40 new rewards! To celebrate this year's Halloween event, x1.5 Gum Drops will be activated for the first 48 of the event's launch! This pass will be available untill November 26, 2025.",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 113122152909087,
									Text = "Lots of spooky rewards to unlock!"
								})
							end }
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
							{ Type = "tower", Name = "Demoman", Skin = "Ghost", Details = "Ghost" },
							{ Type = "tower", Name = "Shotgunner", Skin = "Null", Details = "Null" },
							{ Type = "tower", Name = "Soldier", Skin = "Null", Details = "Null" },
							{ Type = "tower", Name = "Medic", Skin = "Plague", Details = "Plague" },
							{
								Type = "tower",
								Name = "Militant",
								Skin = "Undead",
								Details = "Undead"
							},
							{
								Type = "tower",
								Name = "Pyromancer",
								Skin = "Hallow Punk",
								Details = "Hallow Punk"
							},
							{
								Type = "tower",
								Name = "Rocketeer",
								Skin = "Ghost",
								Details = "Ghost"
							},
							{
								Type = "tower",
								Name = "Cowboy",
								Skin = "Vampire Hunter",
								Details = "Vampire Hunter"
							},
							{ Type = "tower", Name = "Crook Boss", Skin = "Null", Details = "Null" },
							{
								Type = "tower",
								Name = "Mercenary Base",
								Skin = "Graveyard",
								Details = "Graveyard"
							},
							{
								Type = "tower",
								Name = "Minigunner",
								Skin = "Cursed",
								Details = "Cursed"
							},
							{
								Type = "tower",
								Name = "Brawler",
								Skin = "Werewolf",
								Details = "Werewolf"
							},
							{
								Type = "tower",
								Name = "Farm",
								Skin = "Null Soul",
								Details = "Null Soul"
							},
							{ Type = "tower", Name = "Engineer", Skin = "Ghost", Details = "Ghost" },
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Werewolf",
								Details = "Werewolf"
							},
							{
								Type = "tower",
								Name = "Pursuit",
								Skin = "Dragon",
								Details = "Dragon"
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
							{ Type = "emote", Name = "Dracula Dance" },
							{ Type = "emote", Name = "Living Statue" },
							{ Type = "emote", Name = "Headless" },
							{ Type = "emote", Name = "Rifted Away" },
							{ Type = "emote", Name = "Slime" },
							{ Type = "emote", Name = "Necromancer’s Tome" },
							{ Type = "emote", Name = "Free Spirit" }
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
							{ Type = "nametag", Name = "GreenSlime" },
							{ Type = "nametag", Name = "Blood Moon" },
							{ Type = "nametag", Name = "Null Dimension" },
							{ Type = "nametag", Name = "Solar Eclipse" },
							{ Type = "nametag", Name = "Cultist Runes" },
							{ Type = "nametag", Name = "Unholy Fire" },
							{ Type = "nametag", Name = "Spirits" }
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
							{ Type = "sticker", Name = "Worried Scout" },
							{ Type = "sticker", Name = "Job Application" },
							{ Type = "sticker", Name = "Werewolf Commander" },
							{ Type = "sticker", Name = "Poor Titus" },
							{ Type = "sticker", Name = "Ok Walker" }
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
						Items = {
							{ Type = "consumable", Name = "Unholy Storm" },
							{ Type = "consumable", Name = "Necromancer's Tome" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Slasher and Hallow Punk return on sale!",
						HeaderSubject = "These previous Halloween event towers will be return as gamepasses until <b><font color=\"rgb(255,33,0)\">Oct. 25, 2025</font></b>.",
						Points = {}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Slasher",
								Skin = "Default",
								Details = "Slasher"
							}
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 7386135 }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Hallow Punk",
								Skin = "Default",
								Details = "Hallow Punk"
							}
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 954430263 }
				}
			}
		},
		{
			Name = "🔨 Game Changes:",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Slasher",
						Points = {
							"<b>Limit:</b> 12 → 8",
							"<b>Lv. 0 Cost:</b> 1250 → 1500",
							"<b>Lv. 1 Cost:</b> 800 → 1250",
							"<b>Lv. 2 Cost:</b> 3000 → 4750",
							"<b>Lv. 3 Cost:</b> 6500 → 8250",
							"<b>Lv. 4 Cost:</b> 20000 → 25000",
							"<b>Lv. 0 Damage:</b> 5 → 6",
							"<b>Lv. 2 Damage:</b> 20 → 40",
							"<b>Lv. 3 Damage:</b> 45 → 50",
							"<b>Lv. 4 Damage:</b> 60 → 50",
							"<b>Lv. 0 Range:</b> 5 → 6",
							"<b>Lv. 1 Range:</b> 5 → 6",
							"<b>Lv. 2 Range:</b> 5.5 → 7.5",
							"<b>Lv. 3 Range:</b> 5.5 → 7.5",
							"<b>Lv. 4 Range:</b> 6 → 8.5",
							"<b>Lv. 0 Cooldown:</b> 0.4 → 0.5",
							"<b>Lv. 2 Cooldown:</b> 0.7 → 0.75",
							"<b>Lv. 0 Critical Hit Multiplier:</b> 2.5 → 1.75",
							"<b>Lv. 1 Critical Hit Multiplier:</b> 3 → 2.5",
							"<b>Lv. 3 Critical Hit Multiplier:</b> 3.5 → 3.75",
							"<b>Max Bleed Stacks:</b> 30 → 300",
							"<b>Bleed Exponential Value:</b> 0.31 → 0.175",
							"<b>Bleed Base Damage:</b> 2 → 7"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hallow Punk",
						Points = {
							"<b>Limit:</b> 12 → 7",
							"<b>Lv. 0 Cost:</b> 300 → 450",
							"<b>Lv. 1 Cost:</b> 450 → 300",
							"<b>Lv. 2 Cost:</b> 2750 → 2000",
							"<b>Lv. 3 Cost:</b> 5000 → 8500",
							"<b>Lv. 0 Damage:</b> 3 → 10",
							"<b>Lv. 1 Damage:</b> 6 → 10",
							"<b>Lv. 2 Damage:</b> 25 → 30",
							"<b>Lv. 3 Damage:</b> 60 → 120",
							"<b>Lv. 0 Range:</b> 18 → 20",
							"<b>Lv. 1 Range:</b> 20 → 23",
							"<b>Lv. 2 Range:</b> 22.5 → 23",
							"<b>Lv. 3 Range:</b> 26 → 25",
							"<b>Lv. 1 Cooldown:</b> 3.75 → 4",
							"<b>Lv. 2 Cooldown:</b> 3.75 → 4",
							"<b>Lv. 3 Cooldown:</b> 3.75 → 4",
							"<b>Lv. 0 Knockback:</b> 10 → 12.5",
							"<b>Lv. 1 Knockback:</b> 10 → 12.5",
							"<b>Lv. 2 Knockback:</b> 12.5 → 17.5",
							"<b>Lv. 3 Knockback:</b> 17.5 → 20",
							"<b>Lv. 3 Explosion Radius:</b> 5.5 → 6",
							"<b>Lv. 1 Burn Damage:</b> 1",
							"<b>Lv. 2 Burn Damage:</b> 2",
							"<b>Lv. 3 Burn Damage:</b> 5",
							"<b>Lv. 1 Burn Duration:</b> 3 Seconds",
							"<b>Lv. 2 Burn Duration:</b> 3 Seconds",
							"<b>Lv. 3 Burn Duration:</b> 5 Seconds",
							"<b>Lv. 1 Burn Tick-Rate:</b> 0.5 Seconds",
							"<b>Lv. 2 Burn Tick-Rate:</b> 0.5 Seconds",
							"<b>Lv. 3 Burn Tick-Rate:</b> 0.25 → 0.5 Seconds"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Harvester ",
						Points = {
							"<b>Limit:</b> 4 → 5",
							"<b>Hidden Detection</b> unlocked at <b>Lv. 5</b>",
							"<b>Lv. 0 Cost:</b> 1400 → 1750",
							"<b>Lv. 2 Cost:</b> 2000 → 1600",
							"<b>Lv. 3 Cost:</b> 5000 → 4750",
							"<b>Lv. 4 Cost:</b> 8500 → 10000",
							"<b>Lv. 5 Cost:</b> 20000 → 37500",
							"<b>Lv. 0 Damage:</b> 6 → 10",
							"<b>Lv. 1 Damage:</b> 8 → 18",
							"<b>Lv. 2 Damage:</b> 10 → 30",
							"<b>Lv. 3 Damage:</b> 20 → 65",
							"<b>Lv. 4 Damage:</b> 30 → 105",
							"<b>Lv. 5 Damage:</b> 90 → 875",
							"<b>Lv. 0 Cooldown:</b> 1.2 → 1.75",
							"<b>Lv. 1 Cooldown:</b> 1.2 → 1.2",
							"<b>Lv. 2 Cooldown:</b> 0.85 → 1.2",
							"<b>Lv. 3 Cooldown:</b> 0.85 → 1.2",
							"<b>Lv. 4 Cooldown:</b> 0.75 → 1.0",
							"<b>Lv. 5 Cooldown:</b> 1.5 → 3.5",
							"<b>Lv. 0 Range:</b> 13 → 20",
							"<b>Lv. 1 Range:</b> 15 → 20",
							"<b>Lv. 2 Range:</b> 15 → 20",
							"<b>Lv. 3 Range:</b> 15 → 20",
							"<b>Lv. 4 Range:</b> 17.5 → 23.5",
							"<b>Lv. 5 Range:</b> 22.5 → 27.5",
							"<b>Lv. 0 Max Hits:</b> 2 → 1",
							"<b>Lv. 1 Max Hits:</b> 2 → 1",
							"<b>Lv. 2 Max Hits:</b> 3 → 1",
							"<b>Lv. 3 Max Hits:</b> 3 → 1",
							"<b>Lv. 4 Max Hits:</b> 3 → 1",
							"<b>Lv. 5 Max Hits:</b> 4 → 1",
							"<b>Lv. 0 Thorn Damage:</b> 2 → 5",
							"<b>Lv. 1 Thorn Damage:</b> 4 → 8",
							"<b>Lv. 2 Thorn Damage:</b> 6 → 10",
							"<b>Lv. 3 Thorn Damage:</b> 12 → 25",
							"<b>Lv. 4 Thorn Damage:</b> 20 → 35",
							"<b>Lv. 5 Thorn Damage:</b> 30 → 40",
							"<b>Lv. 0 Thorn Duration:</b> 8 → 4.5",
							"<b>Lv. 1 Thorn Duration:</b> 8 → 4.5",
							"<b>Lv. 2 Thorn Duration:</b> 10 → 5",
							"<b>Lv. 3 Thorn Duration:</b> 10 → 5",
							"<b>Lv. 4 Thorn Duration:</b> 16 → 5.5",
							"<b>Lv. 5 Thorn Duration:</b> 16 → 6",
							"<b>Lv. 5 Thorn Slowness:</b> 30 → 40",
							"<b>Lv. 4 Thorn Range:</b> 18 → 16",
							"<b>Lv. 5 Thorn Range:</b> 20 → 18"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Archer",
						Points = {
							"<b>Flying Detection:</b> Removed",
							"<b>Lv. 4 Burn Damage:</b> 4 → 3",
							"<b>Lv. 4 Shock Max Hits:</b> 3 → 2",
							"<b>Lv. 5 Cost:</b> 7375 → 8575",
							"<b>Lv. 5 Burn Damage:</b> 8 → 6",
							"<b>Lv. 5 Burn Arrow Max Hits:</b> 4 → 6",
							"<b>Lv. 5 Explosion Damage:</b> 48 → 35",
							"<b>Lv. 5 Shock Max Hits:</b> 5 → 3"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Scout",
						Points = {
							"<b>Lv. 0 Cost:</b> 300 → 250",
							"<b>Lv. 1 Cost:</b> 100 → 150",
							"<b>Lv. 3 Cost:</b> 1500 → 2325",
							"<b>Lv. 4 Cost:</b> 4500 → 5500",
							"<b>Lv. 0 Cooldown:</b> 1 → 0.8",
							"<b>Lv. 1 Cooldown:</b> 1 → 0.5",
							"<b>Lv. 2 Cooldown:</b> 0.75 → 0.5",
							"<b>Lv. 3 Cooldown:</b> 0.6 → 1.2",
							"<b>Lv. 4 Cooldown:</b> 0.3 → 0.6",
							"<b>Lv. 0 Damage:</b> 3 → 2",
							"<b>Lv. 1 Damage:</b> 4 → 2",
							"<b>Lv. 2 Damage:</b> 6 → 5",
							"<b>Lv. 3 Damage:</b> 12 → 40",
							"<b>Lv. 4 Damage:</b> 16 → 50",
							"<b>Lv. 1 Range:</b> 14 → 15",
							"<b>Lv. 2 Range:</b> 16 → 15",
							"<b>Hidden Detection:</b> Lv. 2 → Lv. 1",
							"<b>Lead Detection:</b> Lv. 3 → Lv. 2"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Swarmer ",
						Points = {
							"<b>Lv. 0 Cost:</b> 450 → 900",
							"<b>Lv. 1 Cost:</b> 300 → 600",
							"<b>Lv. 2 Cost:</b> 600 → 1200",
							"<b>Lv. 3 Cost:</b> 2000 → 2500",
							"<b>Lv. 4 Cost:</b> 5000 → 6000",
							"<b>Lv. 5 Cost:</b> 9500 → 12000",
							"<b>Lv. 0 Cooldown:</b> 2 → 1.2",
							"<b>Lv. 1 Cooldown:</b> 2 → 1.2",
							"<b>Lv. 2 Cooldown:</b> 1.5 → 1",
							"<b>Lv. 3 Cooldown:</b> 1.25 → 2",
							"<b>Lv. 4 Cooldown:</b> 1 → 1.6",
							"<b>Lv. 5 Cooldown:</b> 0.5 → 1.2",
							"<b>Lv. 0 Damage:</b> 1 → 2",
							"<b>Lv. 3 Damage:</b> 10 → 0",
							"<b>Lv. 4 Damage:</b> 15 → 0",
							"<b>Lv. 5 Damage:</b> 25 → 0",
							"<b>Lv. 1 Max Bee Stacks Per Tower:</b> 10 → 5",
							"<b>Lv. 2 Max Bee Stacks Per Tower:</b> 15 → 10",
							"<b>Lv. 5 Max Bee Stacks Per Tower:</b> 30 → 40",
							"<b>Lv. 0 Bee Tick Rate:</b> 1s → 1.25s",
							"<b>Lv. 1 Bee Tick Rate:</b> 1s → 1.25s",
							"<b>Lv. 2 Bee Tick Rate:</b> 0.75s → 1.0s",
							"<b>Lv. 5 Bee Tick Rate:</b> 0.5s → 0.75s",
							"<b>Lv. 4 Bee Duration:</b> 5.5s → 7.5s",
							"<b>Lv. 5 Bee Duration:</b> 8s → 15s",
							"<b>Lv. 3 Bee Grenade Damage:</b> 10 → 50",
							"<b>Lv. 4 Bee Grenade Damage:</b> 30 → 75",
							"<b>Lv. 5 Bee Grenade Damage:</b> 50 → 125"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Soldier",
						Points = { "Removed Lead Detection" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base",
						Points = {
							"<b>Lv. 0 Cost:</b> 2000 → 2750",
							"<b>Lv. 1 Cost:</b> 1000 → 1350",
							"<b>Lv. 2 Cost:</b> 2000 → 2750",
							"<b>Lv. 3 Cost:</b> 7000 → 6500",
							"<b>Lv. 5 Cost:</b> 15000 → 12650",
							"<b>Lv. 6 Cost:</b> 35000 → 36000",
							"<b>Lv. 0 Rifleman Cooldown:</b> 45 → 40",
							"<b>Lv. 1 Grenadier Cooldown:</b> 40 → 35",
							"<b>Lv. 3 Grenadier Cooldown:</b> 40 → 37.5",
							"<b>Lv. 5 Field Medic Cooldown:</b> 35 → 30",
							"<b>Lv. 5 Damage Buff:</b> 0 → 15"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Rifleman",
						Points = {
							"<b>Lv. 0/1/2 Damage:</b> 5 → 6",
							"<b>Lv. 0/1/2 Range:</b> 18 → 20",
							"<b>Lv. 0/1/2 Burst Cooldown:</b> 1.5 → 1",
							"<b>Lv. 3/4/5 Health:</b> 70 → 75",
							"<b>Lv. 3/4/5 Range:</b> 23 → 24",
							"<b>Lv. 3/4/5 Burst Cooldown:</b> 1.5 → 1",
							"<b>Lv. 6 Health:</b> 250 → 275",
							"<b>Lv. 6 Damage:</b> 18 → 30",
							"<b>Lv. 6 Range:</b> 28 → 30",
							"<b>Lv. 6 Burst Size:</b> 10 → 6"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Grenadier",
						Points = {
							"<b>Lv. 1/2 Damage:</b> 35 → 25",
							"<b>Lv. 3/4/5 Damage:</b> 65 → 45",
							"<b>Lv. 6 Damage:</b> 100 → 80",
							"<b>Lv. 1/2 Range:</b> 18 → 19",
							"<b>Lv. 3/4/5 Range:</b> 19 → 20",
							"<b>Lv. 6 Range:</b> 20 → 22",
							"<b>Lv. 1/2 Cooldown:</b> 1.75 → 1.5",
							"<b>Lv. 3/4/5 Cooldown:</b> 1.5 → 1.25",
							"<b>Lv. 6 Cooldown:</b> 1.25 → 1.1",
							"<b>Lv. 1/2 Explosion Radius:</b> 3 → 4.5",
							"<b>Lv. 3/4/5 Explosion Radius:</b> 4.5 → 5.5",
							"<b>Lv. 6 Explosion Radius:</b> 4.5 → 7"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Field Medic",
						Points = {
							"<b>Lv. 5 Range:</b> 30 → 35",
							"<b>Lv. 5 Heals Per Second:</b> 25 → 75",
							"<b>Lv. 5 Max Targets:</b> 4 → 6",
							"<b>Lv. 6 Health:</b> 600 → 750",
							"<b>Lv. 6 Heals Per Second:</b> 50 → 100"
						}
					}
				}
			}
		}
	}
}