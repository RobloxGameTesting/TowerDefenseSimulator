local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "❤️ Valentine's Day 2026 ❤️",
	ImageId = 73600025721283,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "❤️ Valentines 2026 Crate ❤️",
						Points = {
							"The Valentines 2026 Crate is here! Featuring new community workshop skins along with some returning favorites, available for <b><font color=\"rgb(255,215,0)\">4,500 Coins</font></b>.",
							"Last year's Valentine mission quests are back! Complete them to earn exclusive skins. Available until <b><font color=\"rgb(255,33,0)\">February 25, 2026</font></b>.",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 98151184786019
								})
							end
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{
								Type = "tower",
								Name = "Electroshocker",
								Skin = "Lovestriker",
								Details = "Lovestriker"
							},
							{
								Type = "tower",
								Name = "Medic",
								Skin = "Second Chance",
								Details = "Second Chance"
							},
							{
								Type = "tower",
								Name = "Minigunner",
								Skin = "Chocolatier",
								Details = "Chocolatier"
							},
							{
								Type = "tower",
								Name = "Trapper",
								Skin = "Chocolatier",
								Details = "Chocolatier"
							},
							{
								Type = "tower",
								Name = "Elf Camp",
								Skin = "Chocolatier",
								Details = "Chocolatier"
							},
							{
								Type = "tower",
								Name = "Mortar",
								Skin = "Valentines",
								Details = "Valentines"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Skin Credits",
						Points = {
							"<b>Lovestriker Electroshocker</b> - {$userId:136633403}",
							"<b>Second Chance Medic</b> - {$userId:269669626}",
							"<b>Chocolatier Minigunner</b> - {$userId:136633403}, {$userId:5384420440}",
							"<b>Chocolatier Trapper</b> - {$userId:2839626873}",
							"<b>Chocolatier Elf Camp</b> - {$userId:445244958}, {$userId:754741806}",
							"<b>Valentines Mortar</b> - {$userId:3833605172}, {$userId:242843583}, {$userId:502260577}"
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "💥 Older Skins 💥", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Scout",
								Skin = "Valentines",
								Details = "Valentines"
							},
							{
								Type = "tower",
								Name = "Sniper",
								Skin = "Valentines",
								Details = "Valentines"
							},
							{
								Type = "tower",
								Name = "Soldier",
								Skin = "Valentines",
								Details = "Valentines"
							},
							{
								Type = "tower",
								Name = "Cowboy",
								Skin = "Valentines",
								Details = "Valentines"
							},
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Valentines",
								Details = "Valentines"
							},
							{
								Type = "tower",
								Name = "Militant",
								Skin = "Chocolatier",
								Details = "Chocolatier"
							},
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Cupid",
								Details = "Cupid"
							},
							{
								Type = "tower",
								Name = "Accelerator",
								Skin = "Cupid",
								Details = "Cupid"
							},
							{
								Type = "tower",
								Name = "Engineer",
								Skin = "Heartbreak",
								Details = "Heartbreak"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🧧 Lunar New Year Crate 🧧",
						Points = { "The Lunar New Year Crate is returning on <b><font color=\"rgb(255,33,0)\">February 17, 2026</font></b> with new community workshop skins! Available for <b><font color=\"rgb(255,215,0)\">5,000 Coins</font></b>." }
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Brawler", Skin = "Horse", Details = "Horse" },
							{ Type = "tower", Name = "Warlock", Skin = "Tiger", Details = "Tiger" },
							{ Type = "tower", Name = "Minigunner", Skin = "Ox", Details = "Ox" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Skin Credits",
						Points = {
							"<b>Tiger Warlock</b> - {$userId:766089497}",
							"<b>Ox Minigunner</b> - {$userId:1664988514}, {$userId:136633403}",
							"<b>Horse Brawler</b> - {$userId:754741806}"
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "💥 Older Skins 💥", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Harvester",
								Skin = "Lunar",
								Details = "Lunar"
							},
							{
								Type = "tower",
								Name = "Rocketeer",
								Skin = "Lunar",
								Details = "Lunar"
							},
							{
								Type = "tower",
								Name = "Hallow Punk",
								Skin = "Lunar",
								Details = "Lunar"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🎭 FINAL ACT EXTENSION!",
						Points = {
							"The Final Act will be extended to <b><font color=\"rgb(255,33,0)\">March 2, 2026</font></b>.",
							"Spotlight tower will not be obtainable.",
							"Badge for Hard mode will still be awarded and give the Forsaken Noli Narrator skin.",
							"Showtime crates will remain in the game until the 'Final Act' is removed."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "📖 Fallen Mode Dialogue 📖",
						HeaderSubject = "Updated dialogue for Fallen Mode is here! Collect the Fallen army's lore books to uncover their past, and gain a glimpse into the fate of Queen.",
						Points = {}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔧 Game Changes",
						Points = {
							"Adjusted matchmaking to account for age groups.",
							"Fixed Tesla Tower preview model.",
							"Added missing skin icons.",
							"Updated Toyboard to use correct materials.",
							"Fixed broken crates.",
							"Fixed broken Elf Camp Gift Bomber unit.",
							"The Christmas 2025 Crate is no longer on sale."
						}
					}
				}
			}
		},
		{
			Name = "🔨 Tower Changes:",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Shotgunner",
						Points = {
							"<b>Limit:</b> 9 → N/A",
							"<b>Lvl 0 Cost:</b> $950 → <font color=\"rgb(255,100,100)\">$800</font>",
							"<b>Lvl 1 Cost:</b> $350 → <font color=\"rgb(255,100,100)\">$300</font>",
							"<b>Lvl 2 Cost:</b> $1,350 → <font color=\"rgb(255,100,100)\">$1,200</font>",
							"<b>Lvl 3 Cost:</b> $3,750 → <font color=\"rgb(255,100,100)\">$3,400</font>",
							"<b>Lvl 4 Cost:</b> $10,500 → <font color=\"rgb(255,100,100)\">$9,500</font>",
							"<b>Lvl 4 Damage:</b> 11 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 0 Bullet Spread:</b> 120 → <font color=\"rgb(255,100,100)\">100</font>",
							"<b>Lvl 1 Bullet Spread:</b> 120 → <font color=\"rgb(255,100,100)\">100</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Crook Boss",
						Points = {
							"<b>Lvl 4 Cost:</b> $30,000 → <font color=\"rgb(100,255,100)\">$52,000</font>",
							"<b>Lvl 2 Damage:</b> 24 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 3 Damage:</b> 24 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 4 Damage:</b> 28 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 0 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 1 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 2 Range:</b> 17 → <font color=\"rgb(100,255,100)\">17.5</font>",
							"<b>Lvl 3 Range:</b> 18.5 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 4 Range:</b> 18.5 → <font color=\"rgb(100,255,100)\">22</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Crook Boss",
						Points = {
							"<b>Lvl 3 Cost:</b> $18,500 → <font color=\"rgb(255,100,100)\">$17,000</font>",
							"<b>Lvl 4 Cost:</b> $35,000 → <font color=\"rgb(100,255,100)\">$54,000</font>",
							"<b>Lvl 4 Damage:</b> 36 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 0 Firerate:</b> 0.8s → <font color=\"rgb(100,255,100)\">0.85s</font>",
							"<b>Lvl 0 Range:</b> 15 → <font color=\"rgb(100,255,100)\">16.5</font>",
							"<b>Lvl 1 Range:</b> 15 → <font color=\"rgb(100,255,100)\">16.5</font>",
							"<b>Lvl 2 Range:</b> 17.5 → <font color=\"rgb(100,255,100)\">19</font>",
							"<b>Lvl 3 Range:</b> 21 → <font color=\"rgb(100,255,100)\">23</font>",
							"<b>Lvl 4 Range:</b> 21 → <font color=\"rgb(100,255,100)\">23</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Pyromancer",
						Points = {
							"<b>Lvl 0 Cost:</b> $750 → <font color=\"rgb(100,255,100)\">$800</font>",
							"<b>Lvl 2 Cost:</b> $800 → <font color=\"rgb(100,255,100)\">$850</font>",
							"<b>Lvl 0 Burn Time:</b> 5s → <font color=\"rgb(255,100,100)\">4s</font>",
							"<b>Lvl 1 Burn Time:</b> 5s → <font color=\"rgb(255,100,100)\">4s</font>",
							"<b>Lvl 2 Burn Time:</b> 5s → <font color=\"rgb(255,100,100)\">4s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Farm",
						Points = {
							"<b>Lvl 0 Cost:</b> $300 → <font color=\"rgb(255,100,100)\">$275</font>",
							"<b>Lvl 1 Cost:</b> $250 → <font color=\"rgb(255,100,100)\">$225</font>",
							"<b>Lvl 5 Income:</b> $1,150 → <font color=\"rgb(100,255,100)\">$1,250</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Electroshocker",
						Points = {
							"<b>Lvl 0 Cost:</b> $425 → <font color=\"rgb(255,100,100)\">$375</font>",
							"<b>Lvl 2 Cost:</b> $625 → <font color=\"rgb(100,255,100)\">$650</font>",
							"<b>Lvl 3 Cost:</b> $2,500 → <font color=\"rgb(255,100,100)\">$2,350</font>",
							"<b>Lvl 0 Damage:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 2 Damage:</b> 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 3 Damage:</b> 20 → <font color=\"rgb(255,100,100)\">12</font>",
							"<b>Lvl 4 Damage:</b> 125 → <font color=\"rgb(255,100,100)\">115</font>",
							"<b>Lvl 5 Damage:</b> 200 → <font color=\"rgb(100,255,100)\">225</font>",
							"<b>Lvl 2 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.65s</font>",
							"<b>Lvl 0 Range:</b> 10 → <font color=\"rgb(100,255,100)\">11</font>",
							"<b>Lvl 1 Range:</b> 10 → <font color=\"rgb(100,255,100)\">12.5</font>",
							"<b>Lvl 3 Range:</b> 14 → <font color=\"rgb(255,100,100)\">13.5</font>",
							"<b>Lvl 4 Range:</b> 16 → <font color=\"rgb(255,100,100)\">15</font>",
							"<b>Lvl 3 Max Hits:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 0 Stun Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.05s</font>",
							"<b>Lvl 1 Stun Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.05s</font>",
							"<b>Lvl 2 Stun Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.08s</font>",
							"<b>Lvl 3 Stun Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.08s</font>",
							"<b>Lvl 4 Stun Time:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.18s</font>",
							"<b>Lvl 5 Stun Time:</b> 0.15s → <font color=\"rgb(100,255,100)\">0.3s</font>",
							"<b>Lvl 0 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">5%</font>",
							"<b>Lvl 1 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">5%</font>",
							"<b>Lvl 2 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">10%</font>",
							"<b>Lvl 3 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">10%</font>",
							"<b>Lvl 4 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">15%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Rocketeer",
						Points = { "<b>Lvl 4 Firerate:</b> 5s → <font color=\"rgb(255,100,100)\">4.5s</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Turret",
						Points = {
							"<b>Lvl 0 Cost:</b> $5,000 → <font color=\"rgb(100,255,100)\">$8,250</font>",
							"<b>Lvl 1 Cost:</b> $1,250 → <font color=\"rgb(100,255,100)\">$3,250</font>",
							"<b>Lvl 2 Cost:</b> $7,250 → <font color=\"rgb(100,255,100)\">$7,500</font>",
							"<b>Lvl 3 Cost:</b> $15,000 → <font color=\"rgb(100,255,100)\">$20,000</font>",
							"<b>Lvl 4 Cost:</b> $30,000 → <font color=\"rgb(100,255,100)\">$35,000</font>",
							"<b>Lvl 5 Cost:</b> $52,500 → <font color=\"rgb(100,255,100)\">$85,000</font>",
							"<b>Lvl 0 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 1 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 2 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 3 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">40</font>",
							"<b>Lvl 4 Damage:</b> 40 → <font color=\"rgb(100,255,100)\">65</font>",
							"<b>Lvl 5 Damage:</b> 75 → <font color=\"rgb(100,255,100)\">87</font>",
							"<b>Lvl 0 Firerate:</b> 0.35s → <font color=\"rgb(100,255,100)\">0.4s</font>",
							"<b>Lvl 3 Firerate:</b> 0.15s → <font color=\"rgb(100,255,100)\">0.16s</font>",
							"<b>Lvl 4 Firerate:</b> 0.15s → <font color=\"rgb(100,255,100)\">0.16s</font>",
							"<b>Lvl 5 Firerate:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.12s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base",
						Points = {
							"<b>Rifleman Unit:</b>",
							"<b>Lvl 1 Damage:</b> 10 → <font color=\"rgb(255,100,100)\">9</font>",
							"<b>Lvl 2 Damage:</b> 19 → <font color=\"rgb(255,100,100)\">18</font>",
							"<b>Grenadier Unit:</b>",
							"<b>Lvl 1 Damage:</b> 35 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 2 Damage:</b> 60 → <font color=\"rgb(255,100,100)\">40</font>",
							"<b>Lvl 2 Firerate:</b> 1.3s → <font color=\"rgb(255,100,100)\">1.2s</font>",
							"<b>Lvl 2 Range:</b> 22 → <font color=\"rgb(255,100,100)\">21.5</font>",
							"<b>Lvl 1 Explosion Radius:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 2 Explosion Radius:</b> 7 → <font color=\"rgb(255,100,100)\">6</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Cowboy",
						Points = {
							"<b>Lvl 2 Hidden Detection:</b> Disabled → Enabled",
							"<b>Lvl 2 Cost:</b> $450 → <font color=\"rgb(100,255,100)\">$850</font>",
							"<b>Lvl 3 Cost:</b> $2,400 → <font color=\"rgb(100,255,100)\">$3,000</font>",
							"<b>Lvl 4 Cost:</b> $4,600 → <font color=\"rgb(100,255,100)\">$5,500</font>",
							"<b>Lvl 5 Cost:</b> $8,500 → <font color=\"rgb(100,255,100)\">$12,500</font>",
							"<b>Lvl 2 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 5 Damage:</b> 22 → <font color=\"rgb(100,255,100)\">28</font>",
							"<b>Lvl 0 Firerate:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 1 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.45s</font>",
							"<b>Lvl 2 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.45s</font>",
							"<b>Lvl 3 Firerate:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 4 Firerate:</b> 0.35s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 2 Income:</b> $30 → <font color=\"rgb(100,255,100)\">$40</font>",
							"<b>Lvl 3 Income:</b> $65 → <font color=\"rgb(100,255,100)\">$75</font>",
							"<b>Lvl 4 Income:</b> $135 → <font color=\"rgb(100,255,100)\">$150</font>",
							"<b>Lvl 5 Income:</b> $180 → <font color=\"rgb(100,255,100)\">$250</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Cowboy",
						Points = {
							"<b>Lvl 0 Cost:</b> $600 → <font color=\"rgb(255,100,100)\">$550</font>",
							"<b>Lvl 2 Cost:</b> $1,000 → <font color=\"rgb(255,100,100)\">$900</font>",
							"<b>Lvl 3 Cost:</b> $4,500 → <font color=\"rgb(255,100,100)\">$3,500</font>",
							"<b>Lvl 4 Cost:</b> $7,500 → <font color=\"rgb(255,100,100)\">$5,500</font>",
							"<b>Lvl 5 Cost:</b> $15,000 → <font color=\"rgb(100,255,100)\">$17,000</font>",
							"<b>Lvl 5 Damage:</b> 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 3 Firerate:</b> 0.4s → <font color=\"rgb(100,255,100)\">0.5s</font>",
							"<b>Lvl 4 Firerate:</b> 0.2s → <font color=\"rgb(100,255,100)\">0.25s</font>",
							"<b>Lvl 5 Firerate:</b> 0.2s → <font color=\"rgb(100,255,100)\">0.25s</font>",
							"<b>Lvl 4 Range:</b> 19 → <font color=\"rgb(100,255,100)\">21</font>",
							"<b>Lvl 0 Income:</b> $20 → <font color=\"rgb(100,255,100)\">$25</font>",
							"<b>Lvl 1 Income:</b> $20 → <font color=\"rgb(100,255,100)\">$25</font>",
							"<b>Lvl 2 Income:</b> $40 → <font color=\"rgb(100,255,100)\">$50</font>",
							"<b>Lvl 3 Income:</b> $75 → <font color=\"rgb(100,255,100)\">$85</font>",
							"<b>Lvl 4 Income:</b> $150 → <font color=\"rgb(100,255,100)\">$170</font>",
							"<b>Lvl 5 Income:</b> $225 → <font color=\"rgb(100,255,100)\">$325</font>",
							"<b>Lvl 5 Spin Duration:</b> 1s → <font color=\"rgb(255,100,100)\">0.75s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Tesla",
						Points = {
							"<b>Lvl 0 Chain Range:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 1 Chain Range:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 2 Chain Range:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 3 Chain Range:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 4 Chain Range:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Minigunner",
						Points = { "<b>Lvl 4 Firerate:</b> 0.1s → <font color=\"rgb(255,100,100)\">0.09s</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Ranger",
						Points = {
							"<b>Lvl 4 Firerate:</b> 8.5s → <font color=\"rgb(255,100,100)\">8s</font>",
							"<b>Lvl 4 Explosion Max Hits:</b> 1 → <font color=\"rgb(100,255,100)\">3</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Brawler",
						Points = {
							"<b>Lvl 5 Cost:</b> $9,999 → <font color=\"rgb(255,100,100)\">$8,250</font>",
							"<b>Lvl 4 Damage:</b> 34 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 3 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 0 Range:</b> 5.75 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 1 Range:</b> 5.75 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 2 Range:</b> 5.75 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 4 Final Hit Damage:</b> 51 → <font color=\"rgb(100,255,100)\">70</font>",
							"<b>Lvl 5 Final Hit Damage:</b> 100 → <font color=\"rgb(100,255,100)\">111</font>",
							"<b>Lvl 3 Reposition Damage:</b> 15 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 4 Reposition Damage:</b> 25 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 5 Reposition Damage:</b> 60 → <font color=\"rgb(100,255,100)\">100</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Necromancer",
						Points = {
							"<b>Lvl 4 Cost:</b> $65,000 → <font color=\"rgb(100,255,100)\">$70,000</font>",
							"<b>Lvl 3 Souls:</b> 540 → <font color=\"rgb(255,100,100)\">405</font>",
							"<b>Lvl 4 Souls:</b> 2,020 → <font color=\"rgb(255,100,100)\">1,620</font>",
							"<b>Skeleton Unit:</b>",
							"<b>Health:</b> 120 → <font color=\"rgb(255,100,100)\">90</font>",
							"<b>Sword Skeleton Unit:</b>",
							"<b>Health:</b> 150 → <font color=\"rgb(255,100,100)\">120</font>",
							"<b>Giant Skeleton Unit:</b>",
							"<b>Health:</b> 1,500 → <font color=\"rgb(255,100,100)\">1,200</font>",
							"<b>Skeleton Knight Unit:</b>",
							"<b>Health:</b> 335 → <font color=\"rgb(255,100,100)\">235</font>",
							"<b>Damage:</b> 100 → <font color=\"rgb(255,100,100)\">90</font>",
							"<b>Firerate:</b> 0.55s → <font color=\"rgb(100,255,100)\">0.7s</font>",
							"<b>Hallow Guard Unit:</b>",
							"<b>Health:</b> 2,500 → <font color=\"rgb(255,100,100)\">2,000</font>",
							"<b>Executioner Skeleton Unit:</b>",
							"<b>Health:</b> 3,500 → <font color=\"rgb(255,100,100)\">3,000</font>",
							"<b>Damage:</b> 100 → <font color=\"rgb(255,100,100)\">75</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Accelerator",
						Points = {
							"<b>Lvl 3 Cost:</b> $5,000 → <font color=\"rgb(100,255,100)\">$6,000</font>",
							"<b>Lvl 4 Cost:</b> $30,000 → <font color=\"rgb(255,100,100)\">$27,500</font>",
							"<b>Lvl 5 Cost:</b> $67,500 → <font color=\"rgb(255,100,100)\">$60,000</font>",
							"<b>Lvl 1 Damage:</b> 20 → <font color=\"rgb(255,100,100)\">15</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hacker",
						Points = {
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(255,100,100)\">$125</font>",
							"<b>Lvl 3 Cost:</b> $7,500 → <font color=\"rgb(255,100,100)\">$6,500</font>",
							"<b>Lvl 5A Cost:</b> $63,500 → <font color=\"rgb(255,100,100)\">$60,001</font>",
							"<b>Lvl 2 Range:</b> 14 → <font color=\"rgb(255,100,100)\">12.5</font>",
							"<b>Lvl 2 Slowness:</b> 15% → <font color=\"rgb(100,255,100)\">17.5%</font>",
							"<b>Lvl 2 Conversion EV:</b> 0.5 → <font color=\"rgb(100,255,100)\">0.55</font>",
							"<b>Lvl 4 Conversion EV:</b> 0.725 → <font color=\"rgb(100,255,100)\">0.75</font>",
							"<b>Lvl 5B Conversion EV:</b> 0.725 → <font color=\"rgb(100,255,100)\">0.75</font>",
							"<b>Lvl 3 Clone Cost:</b> 90% → <font color=\"rgb(255,100,100)\">20%</font>",
							"<b>Lvl 4 Clone Cost:</b> 90% → <font color=\"rgb(255,100,100)\">20%</font>",
							"<b>Lvl 5A Clone Cost:</b> 90% → <font color=\"rgb(255,100,100)\">15%</font>",
							"<b>Lvl 3 Clone Lifetime:</b> 60s → <font color=\"rgb(255,100,100)\">25s</font>",
							"<b>Lvl 4 Clone Lifetime:</b> 75s → <font color=\"rgb(255,100,100)\">25s</font>",
							"<b>Lvl 5A Clone Lifetime:</b> 75s → <font color=\"rgb(255,100,100)\">30s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Gladiator",
						Points = {
							"<b>Lvl 3 Firerate:</b> 1.15s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 4 Firerate:</b> 1.15s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 3 Range:</b> 5.75 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 4 Range:</b> 5.75 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 5 Range:</b> 6 → <font color=\"rgb(100,255,100)\">6.5</font>",
							"<b>Lvl 3 Warrior's Call:</b> 60 → <font color=\"rgb(100,255,100)\">65</font>",
							"<b>Lvl 4 Warrior's Call:</b> 60 → <font color=\"rgb(100,255,100)\">65</font>",
							"<b>Lvl 5 Warrior's Call:</b> 60 → <font color=\"rgb(100,255,100)\">65</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Frost Blaster",
						Points = {
							"<b>Lvl 0 Cost:</b> $750 → <font color=\"rgb(100,255,100)\">$800</font>",
							"<b>Lvl 2 Cost:</b> $1,100 → <font color=\"rgb(100,255,100)\">$1,350</font>",
							"<b>Lvl 4 Cost:</b> $12,000 → <font color=\"rgb(255,100,100)\">$8,500</font>",
							"<b>Lvl 0 Damage:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 1 Damage:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 2 Damage:</b> 9 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 3 Damage:</b> 9 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 4 Damage:</b> 75 → <font color=\"rgb(255,100,100)\">53</font>",
							"<b>Lvl 0 Firerate:</b> 0.9s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 1 Firerate:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Lvl 2 Firerate:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Lvl 3 Firerate:</b> 0.25s → <font color=\"rgb(100,255,100)\">0.3s</font>",
							"<b>Lvl 4 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.9s</font>",
							"<b>Lvl 0 Max Hits:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 1 Max Hits:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 2 Max Hits:</b> 2 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 3 Max Hits:</b> 2 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 4 Max Hits:</b> 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 0 Hit Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">50%</font>",
							"<b>Lvl 1 Hit Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">50%</font>",
							"<b>Lvl 2 Hit Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">75%</font>",
							"<b>Lvl 3 Hit Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">75%</font>",
							"<b>Lvl 4 Hit Slowness:</b> 35% → <font color=\"rgb(100,255,100)\">75%</font>",
							"<b>Lvl 0 Max Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">50%</font>",
							"<b>Lvl 1 Max Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">50%</font>",
							"<b>Lvl 2 Max Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">75%</font>",
							"<b>Lvl 3 Max Slowness:</b> 5% → <font color=\"rgb(100,255,100)\">75%</font>",
							"<b>Lvl 4 Max Slowness:</b> 35% → <font color=\"rgb(100,255,100)\">75%</font>",
							"<b>Lvl 0 Slowness Time:</b> 3s → <font color=\"rgb(255,100,100)\">0.45s</font>",
							"<b>Lvl 1 Slowness Time:</b> 3s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 2 Slowness Time:</b> 3s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 3 Slowness Time:</b> 3s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 4 Slowness Time:</b> 4s → <font color=\"rgb(255,100,100)\">1.5s</font>",
							"<b>Lvl 0 Freeze Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.45s</font>",
							"<b>Lvl 1 Freeze Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"<b>Lvl 2 Freeze Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"<b>Lvl 3 Freeze Time:</b> 0s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"<b>Lvl 4 Freeze Time:</b> 0s → <font color=\"rgb(100,255,100)\">1.5s</font>",
							"<b>Lvl 2 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 3 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 4 Defense Melt:</b> 20% → <font color=\"rgb(100,255,100)\">35%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Archer",
						Points = { "No Archer changes this update." }
					}
				}
			}
		}
	}
}