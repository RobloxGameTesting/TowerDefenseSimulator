local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local v = utf8.char(8226)

return {
	UpdateName = "🎭 THE FINAL ACT 🎟️",
	ImageId = 110571403559962,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "🎭 The Final Act Event - Winter 2025 🎭",
						HeaderSubject = "Prepare to feast your eyes on this most SPECTACULAR show! Witness a tragic story filled with beauty and madness. Laugh and cry as this breathtaking performance sends you into shock, my dear audience. The stage is set, and my actors are ready. So sit back, my puppets—I mean, my beloved guests—and let the show BEGIN!",
						Points = {
							`{v} 🎄 <b>New Event Mode:</b> 30 waves of spectacular performance!`,
							`{v} 📕 <b>Lots of Talent!:</b> 22 new enemies!`,
							`{v} 👿 <b>Fight the Narrator!:</b> The most anticipated boss fight of the year!`,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Text = "IT'S MY TURN TO SHINE!",
									Image = 110571403559962
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🎥 Spotlight Technician",
						HeaderSubject = "The newest Cliff Tower is here! Shine a burning light on enemies, causing burn damage and exposing hidden enemies!",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Text = "Earned from triumphing <b>The Final Act</b> (Hard Mode)",
									Image = 136630011394299
								})
							end }
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 1636503391 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🎄 Elf Camp",
						HeaderSubject = "You asked, and we delivered! Spread Holiday cheer to Lord Exo with the new Elf Camp rework!",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Text = "T'was a violent night...",
									Image = 99400923735117
								})
							end }
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 112619685 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🎫 <b>THE FINAL ACT</b> Battlepass",
						HeaderSubject = "40 tiers of exclusive rewards await you in this winter's Battlepass! Earn XP by playing any game mode (more in the event) to unlock all ranks!",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 97045554762684,
									Text = "Ends February 9, 2026"
								})
							end }
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Scout",
								Skin = "Penguin",
								Details = "Penguin"
							},
							{
								Type = "tower",
								Name = "Freezer",
								Skin = "Polar Bear",
								Details = "Polar Bear"
							},
							{
								Type = "tower",
								Name = "Assassin",
								Skin = "Saber Tooth Tiger",
								Details = "Saber Tooth Tiger"
							},
							{
								Type = "tower",
								Name = "Trapper",
								Skin = "Holiday",
								Details = "Holiday"
							},
							{
								Type = "tower",
								Name = "Ace Pilot",
								Skin = "Toy Plane",
								Details = "Toy Plane"
							},
							{
								Type = "tower",
								Name = "Pyromancer",
								Skin = "Reindeer",
								Details = "Reindeer"
							},
							{
								Type = "tower",
								Name = "Medic",
								Skin = "Toy Ballerina",
								Details = "Toy Ballerina"
							},
							{ Type = "tower", Name = "Ranger", Skin = "Eskimo", Details = "Eskimo" },
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Rat King",
								Details = "Rat King"
							},
							{
								Type = "tower",
								Name = "DJ Booth",
								Skin = "Gingerbread",
								Details = "Gingerbread"
							},
							{
								Type = "tower",
								Name = "Mortar",
								Skin = "Krampus",
								Details = "Krampus"
							},
							{
								Type = "tower",
								Name = "Necromancer",
								Skin = "Creepy Santa",
								Details = "Creepy Santa"
							},
							{ Type = "tower", Name = "Turret", Skin = "Grinch", Details = "Grinch" },
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Wonderland",
								Details = "Wonderland"
							},
							{
								Type = "tower",
								Name = "Hacker",
								Skin = "Reindeer Mech",
								Details = "Reindeer Mech"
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
						Minimize = 0.8,
						Items = {
							{ Type = "emote", Name = "Bow" },
							{ Type = "emote", Name = "Nutcracker" },
							{ Type = "emote", Name = "Ice Skating" },
							{ Type = "emote", Name = "Rocking Chair" },
							{ Type = "emote", Name = "Old Man Candy Cane" },
							{ Type = "emote", Name = "Winter Express" }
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
							{ Type = "nametag", Name = "Carols" },
							{ Type = "nametag", Name = "Winter Lights" },
							{ Type = "nametag", Name = "Ballerina Spin" },
							{ Type = "nametag", Name = "Showstopper" },
							{ Type = "nametag", Name = "Giftbearer" },
							{ Type = "nametag", Name = "Guiding Star" },
							{ Type = "nametag", Name = "Spirits" },
							{ Type = "nametag", Name = "Frozen Solid" }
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
							{ Type = "sticker", Name = "Clapping Righty and Lefty" },
							{ Type = "sticker", Name = "Reindeer Mech Yipee" },
							{ Type = "sticker", Name = "Side Eye Polar Bear" },
							{ Type = "sticker", Name = "Mischievous Grinchy" },
							{ Type = "sticker", Name = "Narrator Chill Guy" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Consumable 🍬", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "consumable", Name = "Holy Hand Grenade" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "🎥 Show Time Crate Skins", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Accelerator",
								Skin = "Magician",
								Details = "Magician"
							},
							{ Type = "tower", Name = "Assassin", Skin = "Actor", Details = "Actor" },
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Director",
								Details = "Director"
							},
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Victorian",
								Details = "Victorian"
							},
							{ Type = "tower", Name = "Farm", Skin = "Cinema", Details = "Cinema" },
							{
								Type = "tower",
								Name = "Firework Technician",
								Skin = "Inventor",
								Details = "Inventor"
							},
							{
								Type = "tower",
								Name = "Hacker",
								Skin = "Camera Operator",
								Details = "Camera Operator"
							},
							{
								Type = "tower",
								Name = "Medic",
								Skin = "Bartender",
								Details = "Bartender"
							},
							{
								Type = "tower",
								Name = "Pyromancer",
								Skin = "Fire Breather",
								Details = "Fire Breather"
							},
							{
								Type = "tower",
								Name = "Rocketeer",
								Skin = "Trombone",
								Details = "Trombone"
							},
							{
								Type = "tower",
								Name = "Shotgunner",
								Skin = "Trumpeter",
								Details = "Trumpeter"
							},
							{
								Type = "tower",
								Name = "Warlock",
								Skin = "Rockstar",
								Details = "Rockstar"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "🎄 Christmas Crate Skins", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Archer",
								Skin = "Ice Soul",
								Details = "Ice Soul"
							},
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Candy Cane",
								Details = "Candy Cane"
							},
							{ Type = "tower", Name = "Archer", Skin = "Elf", Details = "Elf" },
							{
								Type = "tower",
								Name = "Trapper",
								Skin = "Jolly Tree",
								Details = "Jolly Tree"
							},
							{
								Type = "tower",
								Name = "Mortar",
								Skin = "Festive",
								Details = "Festive"
							},
							{
								Type = "tower",
								Name = "Elf Camp",
								Skin = "Classic",
								Details = "Classic"
							},
							{ Type = "tower", Name = "Farm", Skin = "Xmas", Details = "Xmas" },
							{ Type = "tower", Name = "Rocketeer", Skin = "Xmas", Details = "Xmas" },
							{ Type = "tower", Name = "Minigunner", Skin = "Xmas", Details = "Xmas" },
							{ Type = "tower", Name = "Crook Boss", Skin = "Xmas", Details = "Xmas" },
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Holiday",
								Details = "Holiday"
							},
							{
								Type = "tower",
								Name = "Engineer",
								Skin = "Holiday",
								Details = "Holiday"
							},
							{
								Type = "tower",
								Name = "Shotgunner",
								Skin = "Holiday",
								Details = "Holiday"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "☢️ Toxic Gunner Refresh!",
						HeaderSubject = "Toxic gunner gets a burning new look! She also gets a slight rebalance.. Enjoy! :D",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Text = "Will be on sale in our Xmas Sale! Goes live on December 23rd.",
									Image = 88832489224912
								})
							end }
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 13534630 }
				}
			}
		},
		{
			Name = "🔨 Game Changes:",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Elf Camp",
						Points = {
							"<b>Limit:</b> 2",
							"<b>Lvl 0 Cost:</b> 300",
							"<b>Lvl 1 Cost:</b> 350",
							"<b>Lvl 2 Cost:</b> 1800",
							"<b>Lvl 3 Cost:</b> 4500",
							"<b>Lvl 4 Cost:</b> 10750",
							"<b>Elf:</b>",
							"<b>Spawn Time:</b> 15",
							"<b>Health:</b> 16",
							"<b>Speed:</b> 6",
							"<b>Snowball Elf:</b>",
							"<b>Limit:</b> 4",
							"<b>Spawn Time:</b> 20",
							"<b>Health:</b> 20",
							"<b>Damage:</b> 5",
							"<b>Range:</b> 18",
							"<b>Cooldown:</b> 2.5s",
							"<b>Bomber Elf:</b>",
							"<b>Spawn Time:</b> 25",
							"<b>Health:</b> 22",
							"<b>Damage:</b> 60",
							"<b>Explosion Radius:</b> 8",
							"<b>Speed:</b> 6.35",
							"<b>Cannoneer Elf:</b>",
							"<i>Detects Hidden Enemies</i>",
							"<b>Limit:</b> 4",
							"<b>Spawn Time:</b> 25",
							"<b>Health:</b> 30",
							"<b>Damage:</b> 5",
							"<b>Range:</b> 22",
							"<b>Cooldown:</b> 0.5",
							"<b>Guardian Elf:</b>",
							"<b>Limit:</b> 4",
							"<b>Lvl 0 Spawn Time:</b> 20",
							"<b>Lvl 1 Spawn Time:</b> 20",
							"<b>Lvl 0 Health:</b> 75",
							"<b>Lvl 1 Health:</b> 100",
							"<b>Lvl 0 Defense:</b> 30",
							"<b>Lvl 1 Defense:</b> 50",
							"<b>Lvl 0 Damage:</b> 28",
							"<b>Lvl 1 Damage:</b> 42",
							"<b>Lvl 0 Range:</b> 7.5",
							"<b>Lvl 1 Range:</b> 7.5",
							"<b>Lvl 0 Cooldown:</b> 0.5",
							"<b>Lvl 1 Cooldown:</b> 0.5",
							"<b>Gunner Elf:</b>",
							"<i>Detects Flying Enemies (Lvl 1 Only)</i>",
							"<b>Limit:</b> 4",
							"<b>Lvl 0 Spawn Time:</b> 30",
							"<b>Lvl 1 Spawn Time:</b> 30",
							"<b>Lvl 0 Health:</b> 40",
							"<b>Lvl 1 Health:</b> 50",
							"<b>Lvl 0 Damage:</b> 5",
							"<b>Lvl 1 Damage:</b> 7",
							"<b>Lvl 0 Range:</b> 22",
							"<b>Lvl 1 Range:</b> 25",
							"<b>Lvl 0 Cooldown:</b> 0.2",
							"<b>Lvl 1 Cooldown:</b> 0.2",
							"<b>Gift Bomber:</b>",
							"<i>Detects Hidden, Flying, and Lead enemies</i>",
							"<b>Limit:</b> 2",
							"<b>Spawn Time:</b> 50",
							"<b>Health:</b> 500",
							"<b>Damage:</b> 150",
							"<b>Range:</b> 14",
							"<b>Cooldown:</b> 0.5",
							"<b>Explosion Radius:</b> 6",
							"<b>Ripped Elf:</b>",
							"<b>Limit:</b> 1",
							"<b>Spawn Time:</b> 80",
							"<b>Health:</b> 800",
							"<b>Damage:</b> 360",
							"<b>Range:</b> 40",
							"<b>Cooldown:</b> 6.7",
							"<b>Explosion Radius:</b> 12"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Spotlight Technician",
						Points = {
							"<b>Limit:</b> 1",
							"<b>Lvl 0 Cost:</b> 3225",
							"<b>Lvl 1 Cost:</b> 1865",
							"<b>Lvl 2 Cost:</b> 4820",
							"<b>Lvl 3 Cost:</b> 12560",
							"<b>Lvl 4 Cost:</b> 16320",
							"<b>Lvl 0 Cooldown:</b> 0.3",
							"<b>Lvl 1 Cooldown:</b> 0.3",
							"<b>Lvl 2 Cooldown:</b> 0.3",
							"<b>Lvl 3 Cooldown:</b> 0.2",
							"<b>Lvl 4 Cooldown:</b> 0.2",
							"<b>Lvl 0 Range:</b> 30",
							"<b>Lvl 1 Range:</b> 30",
							"<b>Lvl 2 Range:</b> 35",
							"<b>Lvl 3 Range:</b> 35",
							"<b>Lvl 4 Range:</b> 40",
							"<b>Lvl 0 Damage:</b> 4",
							"<b>Lvl 1 Damage:</b> 8",
							"<b>Lvl 2 Damage:</b> 8",
							"<b>Lvl 3 Damage:</b> 12",
							"<b>Lvl 4 Damage:</b> 15",
							"<b>Lvl 0 Spotlight Radius:</b> 2",
							"<b>Lvl 1 Spotlight Radius:</b> 3.5",
							"<b>Lvl 2 Spotlight Radius:</b> 4.5",
							"<b>Lvl 3 Spotlight Radius:</b> 4.5",
							"<b>Lvl 4 Spotlight Radius:</b> 5.5",
							"<b>Lvl 1 Burn Damage:</b> 1",
							"<b>Lvl 2 Burn Damage:</b> 2",
							"<b>Lvl 3 Burn Damage:</b> 5",
							"<b>Lvl 4 Burn Damage:</b> 10",
							"<b>Lvl 1 Burn Time:</b> 2",
							"<b>Lvl 2 Burn Time:</b> 2",
							"<b>Lvl 3 Burn Time:</b> 4",
							"<b>Lvl 4 Burn Time:</b> 6",
							"<b>Lvl 1 Burn Tick:</b> 0.25",
							"<b>Lvl 2 Burn Tick:</b> 0.25",
							"<b>Lvl 3 Burn Tick:</b> 0.25",
							"<b>Lvl 4 Burn Tick:</b> 0.25",
							"<b>Lvl 4 Confusion Meter:</b> 1800",
							"<b>Lvl 4 Confusion Time:</b> 2.5",
							"<b>Lvl 4 Confusion Cooldown:</b> 7.5"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Rocketeer",
						Points = {
							"<b>Lvl 0 Cost:</b> 1500 → <font color=\"rgb(100,255,100)\">2000</font>",
							"<b>Lvl 1 Cost:</b> 250 → <font color=\"rgb(100,255,100)\">400</font>",
							"<b>Lvl 2 Cost:</b> 1750 → <font color=\"rgb(255,100,100)\">1600</font>",
							"<b>Lvl 3 Cost:</b> 6500 → <font color=\"rgb(255,100,100)\">5000</font>",
							"<b>Lvl 4 Cost:</b> 20000 → <font color=\"rgb(255,100,100)\">15000</font>",
							"<b>Lvl 0 Damage:</b> 25 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 1 Damage:</b> 25 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 3 Damage:</b> 135 → <font color=\"rgb(255,100,100)\">85</font>",
							"<b>Lvl 4 Damage:</b> 65x4 → <font color=\"rgb(100,255,100)\">85x</font>4",
							"<b>Lvl 0 Cooldown:</b> 3.5 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 1 Cooldown:</b> 3 → <font color=\"rgb(100,255,100)\">3.5</font>",
							"<b>Lvl 2 Cooldown:</b> 3 → <font color=\"rgb(100,255,100)\">3.5</font>",
							"<b>Lvl 4 Cooldown:</b> 2.75 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 0 Range:</b> 17 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 1 Range:</b> 17 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 2 Range:</b> 19 → <font color=\"rgb(100,255,100)\">22.5</font>",
							"<b>Lvl 0 Deadzone:</b> 0 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 1 Deadzone:</b> 0 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 2 Deadzone:</b> 0 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 3 Deadzone:</b> 0 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 4 Deadzone:</b> 0 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 2 Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 3 Explosion Radius:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 4 Spread Angle:</b> 60 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Lvl 4 Accuracy:</b> 0.35 → <font color=\"rgb(255,100,100)\">0.25</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Military Base",
						Points = {
							"<b>Lvl 0 Spawn Time:</b> 45s → <font color=\"rgb(100,255,100)\">50s</font>",
							"<b>Lvl 1 Spawn Time:</b> 30s → <font color=\"rgb(100,255,100)\">35s</font>",
							"<b>Lvl 2 Spawn Time:</b> 30s → <font color=\"rgb(100,255,100)\">35s</font>",
							"<b>Lvl 3 Spawn Time:</b> 30s → <font color=\"rgb(100,255,100)\">35s</font>",
							"<b>Lvl 4 Spawn Time:</b> 30s → <font color=\"rgb(100,255,100)\">35s</font>",
							"<b>Lvl 5 Spawn Time:</b> 30s → <font color=\"rgb(100,255,100)\">35s</font>",
							"<b>Lvl 3 Cost:</b> 1750 → <font color=\"rgb(255,100,100)\">1600</font>",
							"<b>Lvl 3 Humvee Damage:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 4 Tank Damage:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 5 Railgun Tank Damage:</b> 25 → <font color=\"rgb(255,100,100)\">22</font>",
							"<b>Lvl 5 Railgun Tank Explosion Damage:</b> 80 → <font color=\"rgb(100,255,100)\">100</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Firework Technician",
						Points = {
							"Slightly reduced the chance to proc fireworks with burst towers",
							"Re-enabled shotgunner with Firework tech. Also nerfed shotgunner's\nproc chance for fireworks",
							"Nerfed Soldier's proc chance for fireworks"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Warden",
						Points = {
							"<b>Lvl 0 Cost:</b> 1000 → <font color=\"rgb(255,100,100)\">800</font>",
							"<b>Lvl 1 Cost:</b> 400 → <font color=\"rgb(255,100,100)\">350</font>",
							"<b>Lvl 4 Cost:</b> 15000 → <font color=\"rgb(100,255,100)\">17500</font>",
							"<b>Lvl 0 Cooldown:</b> 0.55 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"<b>Lvl 1 Cooldown:</b> 0.55 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"<b>Lvl 2 Cooldown:</b> 0.75 → <font color=\"rgb(255,100,100)\">0.6</font>",
							"<b>Lvl 3 Cooldown:</b> 0.75 → <font color=\"rgb(255,100,100)\">0.6</font>",
							"<b>Lvl 4 Cooldown:</b> 0.75 → <font color=\"rgb(255,100,100)\">0.5</font>",
							"<b>Lvl 0 Range:</b> 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 2 Range:</b> 6 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 4 Range:</b> 7 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 2 Damage:</b> 18 → <font color=\"rgb(255,100,100)\">16</font>",
							"<b>Lvl 3 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"<b>Lvl 4 Damage:</b> 115 → <font color=\"rgb(255,100,100)\">85</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Toxic Gunner",
						Points = {
							"<i>Gains Flying Detection at Level 3</i>",
							"<b>Lvl 3 Cooldown:</b> 0.085 → <font color=\"rgb(100,255,100)\">0.1</font>",
							"<b>Lvl 3 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 4 Cooldown:</b> 0.085 → <font color=\"rgb(100,255,100)\">0.135</font>",
							"<b>Lvl 4 Damage:</b> 7 → <font color=\"rgb(100,255,100)\">11</font>"
						}
					}
				}
			}
		}
	}
}