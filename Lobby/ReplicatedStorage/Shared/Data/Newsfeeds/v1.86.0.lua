local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "☘️ St. Patrick's Day 2026 ☘️",
	ImageId = 102935686407987,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "☘️ Shamrock Crate ☘️",
						Points = {
							"The Shamrock Crate is here! Featuring new St. Patrick's Day themed skins, available for <b><font color=\"rgb(255,215,0)\">5,000 Coins</font></b>.",
							"Available until <b><font color=\"rgb(255,33,0)\">April 8</font></b>."
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Warden",
								Skin = "Shamrock",
								Details = "Shamrock"
							},
							{
								Type = "tower",
								Name = "Medic",
								Skin = "Shamrock",
								Details = "Shamrock"
							},
							{
								Type = "tower",
								Name = "Cowboy",
								Skin = "Shamrock",
								Details = "Shamrock"
							},
							{
								Type = "tower",
								Name = "Farm",
								Skin = "Pot Of Gold",
								Details = "Pot Of Gold"
							},
							{
								Type = "tower",
								Name = "Rocketeer",
								Skin = "Leprechaun",
								Details = "Leprechaun"
							},
							{
								Type = "tower",
								Name = "Engineer",
								Skin = "Springtime",
								Details = "Springtime"
							},
							{
								Type = "tower",
								Name = "Slasher",
								Skin = "Spring Time",
								Details = "Springtime"
							},
							{
								Type = "tower",
								Name = "Commander",
								Skin = "Spring Time",
								Details = "Springtime"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Coming Soon 🔥",
						Points = {
							"🐰 Spring Battlepass",
							"💀 Hardcore Rework",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Text = "",
									Image = 106709039447876
								})
							end,
							"👀 New Lobby"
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
						SubjectName = "Status Effects",
						Points = { "Flying enemies are no longer immune \nto freeze towers by default." }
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
						SubjectName = "Scout",
						Points = {
							"<b>Lvl 0 Cost:</b> $150 → <font color=\"rgb(255,100,100)\">$125</font>",
							"<b>Lvl 2 Cost:</b> $200 → <font color=\"rgb(100,255,100)\">$375</font>",
							"<b>Lvl 3 Cost:</b> $950 → <font color=\"rgb(100,255,100)\">$1,350</font>",
							"<b>Lvl 4 Cost:</b> $2,500 → <font color=\"rgb(255,100,100)\">$2,200</font>",
							"<b>Lvl 2 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 3 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 0 Firerate:</b> 1.1s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 1 Firerate:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"<b>Lvl 2 Firerate:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"<b>Lvl 3 Firerate:</b> 0.7s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 4 Firerate:</b> 0.35s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 3 Range:</b> 14 → <font color=\"rgb(100,255,100)\">16</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Sniper",
						Points = {
							"<b>Placement Size:</b> 1.5 → <font color=\"rgb(255,100,100)\">1.25</font>",
							"<b>Lvl 0 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$450</font>",
							"<b>Lvl 1 Cost:</b> $150 → <font color=\"rgb(100,255,100)\">$200</font>",
							"<b>Lvl 2 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$750</font>",
							"<b>Lvl 3 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$2,250</font>",
							"<b>Lvl 4 Cost:</b> $4,000 → <font color=\"rgb(100,255,100)\">$4,500</font>",
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 1 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 2 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 3 Damage:</b> 30 → <font color=\"rgb(100,255,100)\">60</font>",
							"<b>Lvl 4 Damage:</b> 40 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Lvl 0 Firerate:</b> 4s → <font color=\"rgb(100,255,100)\">5s</font>",
							"<b>Lvl 1 Firerate:</b> 3.5s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 2 Firerate:</b> 3.5s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 3 Firerate:</b> 3.5s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 4 Firerate:</b> 2s → <font color=\"rgb(100,255,100)\">3.5s</font>",
							"<b>Lvl 0 Range:</b> 27.5 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Lvl 1 Range:</b> 27.5 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Lvl 2 Range:</b> 32.5 → <font color=\"rgb(255,100,100)\">28</font>",
							"<b>Lvl 4 Range:</b> 45 → <font color=\"rgb(255,100,100)\">40</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Demoman",
						Points = {
							"Now unlocks Hidden Detection at Lvl 3.",
							"<b>Lvl 2 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$800</font>",
							"<b>Lvl 3 Cost:</b> $2,100 → <font color=\"rgb(100,255,100)\">$2,325</font>",
							"<b>Lvl 4 Cost:</b> $6,500 → <font color=\"rgb(255,100,100)\">$5,750</font>",
							"<b>Lvl 2 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 3 Damage:</b> 22 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 4 Damage:</b> 47 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 0 Firerate:</b> 2.8s → <font color=\"rgb(255,100,100)\">2.4s</font>",
							"<b>Lvl 1 Firerate:</b> 2s → <font color=\"rgb(255,100,100)\">1.75s</font>",
							"<b>Lvl 2 Firerate:</b> 2s → <font color=\"rgb(255,100,100)\">1.75s</font>",
							"<b>Lvl 3 Firerate:</b> 1.7s → <font color=\"rgb(255,100,100)\">1.5s</font>",
							"<b>Lvl 0 Explosion Radius:</b> 4.75 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 1 Explosion Radius:</b> 4.75 → <font color=\"rgb(100,255,100)\">5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Soldier",
						Points = {
							"<b>Lvl 0 Cost:</b> $350 → <font color=\"rgb(100,255,100)\">$400</font>",
							"<b>Lvl 3 Cost:</b> $2,250 → <font color=\"rgb(255,100,100)\">$1,350</font>",
							"<b>Lvl 4 Cost:</b> $4,600 → <font color=\"rgb(100,255,100)\">$5,000</font>",
							"<b>Lvl 3 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 1 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 2 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 3 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 4 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 3 Burst Count:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 4 Burst Count:</b> 8 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 0 Burst Cooldown:</b> 0.85s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 1 Burst Cooldown:</b> 0.85s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 2 Burst Cooldown:</b> 0.85s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 3 Burst Cooldown:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.4s</font>",
							"<b>Lvl 4 Burst Cooldown:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.4s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Militant",
						Points = {
							"Moved to \"Intermediate\" category. Coin price increase from 500 → <font color=\"rgb(100,255,100)\">800</font>.",
							"<b>Lvl 1 Cost:</b> $150 → <font color=\"rgb(100,255,100)\">$300</font>",
							"<b>Lvl 2 Cost:</b> $1,050 → <font color=\"rgb(255,100,100)\">$850</font>",
							"<b>Lvl 3 Cost:</b> $3,125 → <font color=\"rgb(255,100,100)\">$2,750</font>",
							"<b>Lvl 4 Cost:</b> $5,750 → <font color=\"rgb(100,255,100)\">$8,000</font>",
							"<b>Lvl 4 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 1 Firerate:</b> 0.2s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 0 Range:</b> 13 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 4 Range:</b> 19 → <font color=\"rgb(100,255,100)\">20</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Pyromancer",
						Points = {
							"<b>Lvl 2 Cost:</b> $915 → <font color=\"rgb(100,255,100)\">$1,000</font>",
							"<b>Lvl 3 Cost:</b> $1,750 → <font color=\"rgb(100,255,100)\">$2,000</font>",
							"<b>Lvl 4 Cost:</b> $3,400 → <font color=\"rgb(100,255,100)\">$3,750</font>",
							"<b>Lvl 5 Cost:</b> $7,000 → <font color=\"rgb(100,255,100)\">$7,500</font>",
							"<b>Lvl 4 Burn Damage:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 5 Burn Damage:</b> 35 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Lvl 0 Burn Time:</b> 4s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 1 Burn Time:</b> 4s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 2 Burn Time:</b> 4s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 3 Burn Time:</b> 8s → <font color=\"rgb(255,100,100)\">6s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Rocketeer",
						Points = {
							"<b>Lvl 1 Cost:</b> $400 → <font color=\"rgb(100,255,100)\">$1,600</font>",
							"<b>Lvl 2 Cost:</b> $1,600 → <font color=\"rgb(100,255,100)\">$1,800</font>",
							"<b>Lvl 3 Cost:</b> $5,000 → <font color=\"rgb(100,255,100)\">$6,000</font>",
							"<b>Lvl 3 Damage:</b> 85 → <font color=\"rgb(100,255,100)\">95</font>",
							"<b>Lvl 4 Damage:</b> 85 → <font color=\"rgb(100,255,100)\">95</font>",
							"<b>Lvl 0 Firerate:</b> 4s → <font color=\"rgb(255,100,100)\">3.75s</font>",
							"<b>Lvl 1 Firerate:</b> 3.5s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 2 Firerate:</b> 3.5s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 3 Firerate:</b> 3s → <font color=\"rgb(255,100,100)\">2.75s</font>",
							"<b>Lvl 1 Deadzone:</b> 10 → <font color=\"rgb(255,100,100)\">$9</font>",
							"<b>Lvl 2 Deadzone:</b> 10 → <font color=\"rgb(255,100,100)\">$9</font>",
							"<b>Lvl 3 Deadzone:</b> 10 → <font color=\"rgb(255,100,100)\">$9</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Ace Pilot",
						Points = { "Hidden Assist moved from Lvl 4 → Lvl 5." }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Farm",
						Points = {
							"<b>Limit:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 0 Cost:</b> $275 → <font color=\"rgb(100,255,100)\">$300</font>",
							"<b>Lvl 1 Cost:</b> $225 → <font color=\"rgb(255,100,100)\">$200</font>",
							"<b>Lvl 2 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$600</font>",
							"<b>Lvl 3 Cost:</b> $1,050 → <font color=\"rgb(100,255,100)\">$1,250</font>",
							"<b>Lvl 4 Cost:</b> $2,100 → <font color=\"rgb(100,255,100)\">$2,500</font>",
							"<b>Lvl 5 Cost:</b> $4,000 → <font color=\"rgb(100,255,100)\">$4,500</font>",
							"<b>Lvl 0 Cash:</b> $50 → <font color=\"rgb(100,255,100)\">$60</font>",
							"<b>Lvl 2 Cash:</b> $200 → <font color=\"rgb(100,255,100)\">$225</font>",
							"<b>Lvl 3 Cash:</b> $400 → <font color=\"rgb(100,255,100)\">$500</font>",
							"<b>Lvl 4 Cash:</b> $750 → <font color=\"rgb(100,255,100)\">$900</font>",
							"<b>Lvl 5 Cash:</b> $1,250 → <font color=\"rgb(100,255,100)\">$1,500</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Crook Boss",
						Points = {
							"<b>Lvl 0 Cost:</b> $1,800 → <font color=\"rgb(255,100,100)\">$1,600</font>",
							"<b>Lvl 1 Cost:</b> $1,200 → <font color=\"rgb(255,100,100)\">$1,150</font>",
							"<b>Lvl 2 Cost:</b> $3,650 → <font color=\"rgb(255,100,100)\">$3,400</font>",
							"<b>Lvl 3 Cost:</b> $13,750 → <font color=\"rgb(255,100,100)\">$13,500</font>",
							"<b>Lvl 4 Cost:</b> $52,500 → <font color=\"rgb(255,100,100)\">$47,500</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Ranger",
						Points = { "Lead Detection moved from Lvl 0 → Lvl 1." }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Turret",
						Points = {
							"Lead Detection moved Lvl 2 → Lvl 4.",
							"<b>Lvl 5 Cost:</b> $85,000 → <font color=\"rgb(255,100,100)\">$75,000</font>",
							"<b>Lvl 5 Damage:</b> 87 → <font color=\"rgb(255,100,100)\">78</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Pursuit",
						Points = {
							"Lead Detection removed from guns.\nCan still indirectly damage leads via missiles.",
							"Hidden detection given to level 5B"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Pyromancer",
						Points = {
							"<b>Lvl 0 Cost:</b> $800 → <font color=\"rgb(100,255,100)\">$850</font>",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$325</font>",
							"<b>Lvl 2 Cost:</b> $850 → <font color=\"rgb(100,255,100)\">$900</font>",
							"<b>Lvl 3 Cost:</b> $2,444 → <font color=\"rgb(100,255,100)\">$2,777</font>",
							"<b>Lvl 4 Burn Damage:</b> 15 → <font color=\"rgb(255,100,100)\">12</font>",
							"<b>Lvl 5 Burn Damage:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 1 Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 5 Max Hits:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 3 Burn Time:</b> 9s → <font color=\"rgb(255,100,100)\">7s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Crook Boss",
						Points = {
							"<b>Lvl 0 Cost:</b> $2,250 → <font color=\"rgb(255,100,100)\">$2,000</font>",
							"<b>Lvl 1 Cost:</b> $1,325 → <font color=\"rgb(255,100,100)\">$1,250</font>",
							"<b>Lvl 2 Cost:</b> $3,650 → <font color=\"rgb(255,100,100)\">$3,400</font>",
							"<b>Lvl 3 Cost:</b> $17,000 → <font color=\"rgb(255,100,100)\">$16,500</font>",
							"<b>Lvl 4 Cost:</b> $54,000 → <font color=\"rgb(255,100,100)\">$50,000</font>",
							"<b>Lvl 3 Range:</b> 23 → <font color=\"rgb(255,100,100)\">22</font>",
							"<b>Lvl 4 Range:</b> 23 → <font color=\"rgb(255,100,100)\">22</font>",
							"<b>Golden Tommy Goon Lvl 0 Range:</b> 20 → <font color=\"rgb(100,255,100)\">22.5</font>",
							"<b>Golden Tommy Goon Lvl 1 Range:</b> 21 → <font color=\"rgb(100,255,100)\">24</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Scout",
						Points = { "Lead Detection moved from Lvl 2 → Lvl 3." }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Soldier",
						Points = {
							"<b>Lvl 1 Cost:</b> $100 → <font color=\"rgb(100,255,100)\">$150</font>",
							"<b>Lvl 2 Cost:</b> $750 → <font color=\"rgb(100,255,100)\">$800</font>",
							"<b>Lvl 3 Cost:</b> $4,600 → <font color=\"rgb(255,100,100)\">$3,750</font>",
							"<b>Lvl 4 Cost:</b> $11,111 → <font color=\"rgb(100,255,100)\">$12,000</font>",
							"<b>Lvl 4 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 0 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.15s</font>",
							"<b>Lvl 1 Firerate:</b> 0.08s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 2 Firerate:</b> 0.08s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 3 Firerate:</b> 0.12s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 4 Firerate:</b> 0.12s → <font color=\"rgb(100,255,100)\">0.125s</font>",
							"<b>Lvl 0 Burst Count:</b> 2 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 1 Burst Count:</b> 2 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 2 Burst Count:</b> 2 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 0 Burst Cooldown:</b> 0.33s → <font color=\"rgb(100,255,100)\">0.35s</font>",
							"<b>Lvl 1 Burst Cooldown:</b> 0.33s → <font color=\"rgb(255,100,100)\">0.25s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Brawler",
						Points = {
							"<b>Reposition Cooldown:</b> 15s → <font color=\"rgb(100,255,100)\">20s</font>",
							"<b>Reposition Shockwave Radius:</b> 10 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 3 Reposition Damage:</b> 30 → <font color=\"rgb(255,100,100)\">20</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Slasher",
						Points = {
							"Now gains Lead Detection at Lvl 2.",
							"Now gains Freeze Immune at Lvl 2.",
							"Now gains Stun Immune at Lvl 4.",
							"<b>Bleed Base Damage:</b> 7 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Bleed Collapse Cooldown Re-added:</b> 0s → <font color=\"rgb(100,255,100)\">5s</font>",
							"<b>Max Bleed Stacks:</b> 300 → <font color=\"rgb(100,255,100)\">450</font>",
							"<b>Exponential Value (HP scaled collapse damage):</b> 0.175 → <font color=\"rgb(100,255,100)\">0.25</font>",
							"<b>Lvl 0 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$2,400</font>",
							"<b>Lvl 1 Cost:</b> $1,250 → <font color=\"rgb(255,100,100)\">$1,000</font>",
							"<b>Lvl 2 Cost:</b> $4,750 → <font color=\"rgb(100,255,100)\">$4,800</font>",
							"<b>Lvl 3 Cost:</b> $8,250 → <font color=\"rgb(100,255,100)\">$11,003</font>",
							"<b>Lvl 4 Cost:</b> $25,000 → <font color=\"rgb(100,255,100)\">$40,000</font>",
							"<b>Lvl 0 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 1 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 2 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">15</font>",
							"<b>Lvl 3 Damage:</b> 50 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Lvl 4 Damage:</b> 50 → <font color=\"rgb(255,100,100)\">40</font>",
							"<b>Lvl 0 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.4s</font>",
							"<b>Lvl 1 Firerate:</b> 0.35s → <font color=\"rgb(100,255,100)\">0.4s</font>",
							"<b>Lvl 2 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 3 Firerate:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 0 Range:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 1 Range:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 2 Range:</b> 7.5 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 3 Range:</b> 7.5 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 4 Range:</b> 8.5 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 0 Critical Damage:</b> 11 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 1 Critical Damage:</b> 15 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 2 Critical Damage:</b> 100 → <font color=\"rgb(255,100,100)\">32</font>",
							"<b>Lvl 3 Critical Damage:</b> 188 → <font color=\"rgb(255,100,100)\">63</font>",
							"<b>Lvl 4 Critical Damage:</b> 200 → <font color=\"rgb(255,100,100)\">160</font>",
							"<b>Lvl 2 Bleed Stacks Per Hit:</b> 1 → <font color=\"rgb(100,255,100)\">13</font>",
							"<b>Lvl 3 Bleed Stacks Per Hit:</b> 1 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 4 Bleed Stacks Per Hit:</b> 3 → <font color=\"rgb(100,255,100)\">45</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Jester",
						Points = {
							"<b>Equip Bombs Ability Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">0s</font> (No Cooldown)",
							"<b>Lvl 0 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$650</font>",
							"<b>Lvl 1 Cost:</b> $100 → <font color=\"rgb(100,255,100)\">$400</font>",
							"<b>Lvl 2 Cost:</b> $550 → <font color=\"rgb(100,255,100)\">$670</font>",
							"<b>Lvl 3 Cost:</b> $2,250 → <font color=\"rgb(100,255,100)\">$2,750</font>",
							"<b>Lvl 0 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 1 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 2 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 3 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 4 Damage:</b> 22 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 0 Firerate:</b> 1.5s → <font color=\"rgb(255,100,100)\">1.2s</font>",
							"<b>Lvl 4 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 1 Range:</b> 12 → <font color=\"rgb(100,255,100)\">12.3</font>",
							"<b>Lvl 2 Range:</b> 12 → <font color=\"rgb(100,255,100)\">13</font>",
							"<b>Lvl 3 Range:</b> 12 → <font color=\"rgb(100,255,100)\">13</font>",
							"<b>Lvl 4 Range:</b> 14 → <font color=\"rgb(100,255,100)\">16</font>",
							"<b>Lvl 0 Fire Bomb Burn Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 0 Fire Bomb Burn Time:</b> 3s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 0 Fire Bomb Burn Tick:</b> 1s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 0 Fire Bomb Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 0 Fire Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 1 Fire Bomb Burn Time:</b> 3s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 2 Fire Bomb Burn Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 2 Fire Bomb Burn Time:</b> 4s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 2 Fire Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 3 Fire Bomb Burn Damage:</b> 6 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 3 Fire Bomb Burn Time:</b> 6s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 3 Fire Bomb Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 3 Fire Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 4 Fire Bomb Burn Damage:</b> 11 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 4 Fire Bomb Burn Time:</b> 6s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 4 Fire Bomb Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 4 Fire Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 2 Ice Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 3 Ice Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 3 Ice Bomb Hit Slowness:</b> 30% → <font color=\"rgb(100,255,100)\">40%</font>",
							"<b>Lvl 2 Ice Bomb Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 3 Ice Bomb Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 4 Ice Bomb Damage:</b> 11 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 4 Ice Bomb Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 4 Ice Bomb Hit Slowness:</b> 30% → <font color=\"rgb(100,255,100)\">50%</font>",
							"<b>Lvl 3 Ice Bomb Maximum Slowness:</b> 60% → <font color=\"rgb(255,100,100)\">50%</font>",
							"<b>Lvl 3 Ice Bomb Slowness Time:</b> 2s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 3 Poison Bomb Poison Damage:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 4 Poison Bomb Poison Damage:</b> 7 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 3 Poison Bomb Poison Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.4s</font>",
							"<b>Lvl 3 Poison Bomb Poison Duration:</b> 10s → <font color=\"rgb(100,255,100)\">30s</font>",
							"<b>Lvl 4 Poison Bomb Poison Duration:</b> 10s → <font color=\"rgb(100,255,100)\">30s</font>",
							"<b>Lvl 4 Confusion Bomb Damage:</b> 11 → <font color=\"rgb(255,100,100)\">0</font>",
							"<b>Lvl 4 Confusion Bomb Confusion Cooldown:</b> 8s → <font color=\"rgb(255,100,100)\">6s</font>",
							"<b>Lvl 4 Confusion Bomb Max Hits:</b> 5 → <font color=\"rgb(255,100,100)\">4</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hallow Punk",
						Points = {
							"<b>Placement Limit:</b> 7 → <font color=\"rgb(100,255,100)\">10</font>",
							"Now gains Hidden Detection at Lvl 2.",
							"Flying Detection moved Lvl 2 → Lvl 3.",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$350</font>",
							"<b>Lvl 2 Cost:</b> $2,000 → <font color=\"rgb(100,255,100)\">$2,450</font>",
							"<b>Lvl 3 Cost:</b> $8,500 → <font color=\"rgb(255,100,100)\">$7,500</font>",
							"<b>Lvl 1 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">18</font>",
							"<b>Lvl 2 Damage:</b> 30 → <font color=\"rgb(100,255,100)\">52</font>",
							"<b>Lvl 3 Damage:</b> 120 → <font color=\"rgb(100,255,100)\">180</font>",
							"<b>Lvl 0 Firerate:</b> 5s → <font color=\"rgb(255,100,100)\">4.5s</font>",
							"<b>Lvl 1 Firerate:</b> 4s → <font color=\"rgb(100,255,100)\">4.15s</font>",
							"<b>Lvl 2 Firerate:</b> 4s → <font color=\"rgb(100,255,100)\">4.15s</font>",
							"<b>Lvl 0 Range:</b> 20 → <font color=\"rgb(255,100,100)\">18</font>",
							"<b>Lvl 1 Range:</b> 23 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 2 Range:</b> 23 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 3 Range:</b> 25 → <font color=\"rgb(255,100,100)\">21</font>",
							"<b>Lvl 0 Deadzone Range:</b> 0 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 1 Deadzone Range:</b> 0 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 2 Deadzone Range:</b> 0 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 3 Deadzone Range:</b> 0 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 0 Knockback:</b> 12.5 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 1 Knockback:</b> 12.5 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 2 Knockback:</b> 15 → <font color=\"rgb(255,100,100)\">12.5</font>",
							"<b>Lvl 3 Knockback:</b> 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"<b>Lvl 0 Rocket Speed:</b> 25 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 1 Rocket Speed:</b> 25 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 2 Rocket Speed:</b> 30 → <font color=\"rgb(100,255,100)\">40</font>",
							"<b>Lvl 3 Rocket Speed:</b> 35 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 1 Burn Damage:</b> 1 → <font color=\"rgb(255,100,100)\">0</font>",
							"<b>Lvl 2 Burn Damage:</b> 2 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 3 Burn Damage:</b> 5 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 2 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 3 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 2 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">6s</font>",
							"<b>Lvl 3 Burn Time:</b> 5s → <font color=\"rgb(100,255,100)\">7s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Harvester",
						Points = {
							"Now gains Hidden Detection at Lvl 3.",
							"<b>Lvl 0 Cost:</b> $1,750 → <font color=\"rgb(100,255,100)\">$2,000</font>",
							"<b>Lvl 1 Cost:</b> $650 → <font color=\"rgb(255,100,100)\">$625</font>",
							"<b>Lvl 2 Cost:</b> $1,800 → <font color=\"rgb(255,100,100)\">$1,500</font>",
							"<b>Lvl 3 Cost:</b> $4,750 → <font color=\"rgb(255,100,100)\">$4,000</font>",
							"<b>Lvl 4 Cost:</b> $10,000 → <font color=\"rgb(255,100,100)\">$8,750</font>",
							"<b>Lvl 5 Cost:</b> $37,500 → <font color=\"rgb(255,100,100)\">$24,300</font>",
							"<b>Lvl 0 Damage:</b> 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 1 Damage:</b> 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 2 Damage:</b> 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 4 Damage:</b> 105 → <font color=\"rgb(255,100,100)\">90</font>",
							"<b>Lvl 5 Damage:</b> 875 → <font color=\"rgb(255,100,100)\">420</font>",
							"<b>Lvl 0 Firerate:</b> 1.75s → <font color=\"rgb(255,100,100)\">1.4s</font>",
							"<b>Lvl 4 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"<b>Lvl 5 Firerate:</b> 3.5s → <font color=\"rgb(255,100,100)\">1.75s</font>",
							"<b>Lvl 4 Range:</b> 23.5 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 5 Range:</b> 27.5 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 0 Projectile Speed:</b> 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 1 Projectile Speed:</b> 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 2 Projectile Speed:</b> 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 3 Projectile Speed:</b> 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 4 Projectile Speed:</b> 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 5 Projectile Speed:</b> 45 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Lvl 0 Thorn Damage:</b> 5 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Thorn Damage:</b> 8 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 2 Thorn Damage:</b> 10 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 3 Thorn Damage:</b> 25 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 4 Thorn Damage:</b> 35 → <font color=\"rgb(255,100,100)\">9</font>",
							"<b>Lvl 5 Thorn Damage:</b> 40 → <font color=\"rgb(255,100,100)\">14</font>",
							"<b>Lvl 0 Thorn Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 1 Thorn Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 2 Thorn Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 3 Thorn Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 4 Thorn Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 5 Thorn Tick:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 0 Thorn Range:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 1 Thorn Range:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 2 Thorn Range:</b> 12 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 4 Thorn Range:</b> 16 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 0 Thorn Duration:</b> 4.5s → <font color=\"rgb(100,255,100)\">8s</font>",
							"<b>Lvl 1 Thorn Duration:</b> 4.5s → <font color=\"rgb(100,255,100)\">8s</font>",
							"<b>Lvl 2 Thorn Duration:</b> 5s → <font color=\"rgb(100,255,100)\">11s</font>",
							"<b>Lvl 3 Thorn Duration:</b> 5s → <font color=\"rgb(100,255,100)\">11s</font>",
							"<b>Lvl 4 Thorn Duration:</b> 5.5s → <font color=\"rgb(100,255,100)\">12s</font>",
							"<b>Lvl 5 Thorn Duration:</b> 6s → <font color=\"rgb(100,255,100)\">15s</font>",
							"<b>Lvl 0 Thorn Slowdown:</b> 15% → <font color=\"rgb(100,255,100)\">20%</font>",
							"<b>Lvl 1 Thorn Slowdown:</b> 15% → <font color=\"rgb(100,255,100)\">20%</font>",
							"<b>Lvl 2 Thorn Slowdown:</b> 20% → <font color=\"rgb(100,255,100)\">25%</font>",
							"<b>Lvl 3 Thorn Slowdown:</b> 20% → <font color=\"rgb(100,255,100)\">25%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Swarmer",
						Points = {
							"Max Bee Stacks Cap increased to 10,000 (effectively infinite).",
							"Main attack and Bee Bomb ability now share the same max stacks\nand should not conflict anymore."
						}
					}
				}
			}
		}
	}
}