local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "🥊 PVP Release 🔥",
	ImageId = 109843754242349,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "🥊 PVP Gamemode",
						Points = {
							"Get ready to flex your tower-building skills and strategic genius in our all-new competitive PvP Mode! Compete side-by-side in mirrored arenas, defend your lane, and send waves of attackers to overwhelm your rivals. Glory and bragging rights await!",
							"⚔️ Head-to-Head Battles: Compete solo in intense 1v1 duels or team up for thrilling 2v2 showdowns—four players, two lanes, zero mercy.",
							"🎯 Skill-Based Matchmaking: Battle opponents with similar ELO scores for consistently balanced and exciting matches.",
							"🔄 Dual-Focus Gameplay: Master defense and offense simultaneously—construct powerful towers while strategically sending units to sabotage your opponent.",
							"♟️ Dynamic Strategy: Choose your approach carefully—fortify your defenses or relentlessly pressure your enemy. Adapt your tactics to claim victory!",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 81574381546147,
									Text = "New PVP Map: Desert Oasis"
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New PVP Skin 🔥", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Accelerator",
								Skin = "Champion",
								Details = "Champion"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New PVP Emotes 🕺", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "emote", Name = "Kudos" },
							{ Type = "emote", Name = "Victory's Kiss" },
							{ Type = "emote", Name = "Ascended" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New PVP Stickers 🎨", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "sticker", Name = "GLHF" },
							{ Type = "sticker", Name = "Stay Cool" },
							{ Type = "sticker", Name = "Molten Rage" },
							{ Type = "sticker", Name = "Despair" },
							{ Type = "sticker", Name = "LET'S GOOO" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New PVP Nametags 🏷️", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "nametag", Name = "Woodland" },
							{ Type = "nametag", Name = "Tan Camo" },
							{ Type = "nametag", Name = "Arctic Camo" },
							{ Type = "nametag", Name = "Team Fury" },
							{ Type = "nametag", Name = "Navy Camo" },
							{ Type = "nametag", Name = "Crimson Camo" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New PVP Consumables 🍬", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "consumable", Name = "Slingshot" },
							{ Type = "consumable", Name = "Energy Drink" },
							{ Type = "consumable", Name = "Airhorn" },
							{ Type = "consumable", Name = "Protein Shake" },
							{ Type = "consumable", Name = "Graveyard" },
							{ Type = "consumable", Name = "Lockdown Shutters" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Coming Soon 🔥",
						Points = {
							"🚀 New Evergreen Tower!",
							"❤️ Medic Rework",
							"💥 Turret Refresh",
							"⚔️ PVP Clans & Quests",
							"...keep an eye on our socials for more info! 📢"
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
						SubjectName = "Improvements",
						Points = {
							"Updated emote wheel to show emote icons and previews on hover",
							"Added more elevators to the lobby and moved spawns over to the\n elevators",
							"Added logic to spawn back to the pvp area",
							"All the statues have been removed",
							"Updated Pursuit model to reduce part count",
							"Renamed Eggy Pursuit's name to Easter Pursuit to make it\n consistent with Easter Ace Pilot",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 110825278917224,
									Text = "Pursuit updated to look for enemies within its patrol range + tower range"
								})
							end
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Warden (PVP)",
						Points = {
							"Lvl 0 Cost: 1000 → <font color=\"rgb(255,100,100)\">800</font>",
							"Lvl 1 Cost: 400 → <font color=\"rgb(255,100,100)\">350</font>",
							"Lvl 4 Cost: 15000 → <font color=\"rgb(100,255,100)\">17500</font>",
							"Lvl 0 Range: 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 2 Range: 6 → <font color=\"rgb(100,255,100)\">7</font>",
							"Lvl 4 Range: 7 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"Lvl 0 Cooldown: 0.55s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"Lvl 1 Cooldown: 0.55s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"Lvl 2 Cooldown: 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"Lvl 3 Cooldown: 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"Lvl 4 Cooldown: 0.75s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"Lvl 0 Stun Length: 1s → <font color=\"rgb(255,100,100)\">0.65s</font>",
							"Lvl 1 Stun Length: 1s → <font color=\"rgb(255,100,100)\">0.65s</font>",
							"Lvl 2 Stun Length: 2s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 3 Stun Length: 2s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 4 Stun Length: 2.5 → <font color=\"rgb(255,100,100)\">1.75s</font>",
							"Lvl 2 Damage: 18 → <font color=\"rgb(255,100,100)\">16</font>",
							"Lvl 3 Damage: 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"Lvl 4 Damage: 115 → <font color=\"rgb(255,100,100)\">85</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Turret (PVP)",
						Points = {
							"Lvl 0 Cost: 6000 → <font color=\"rgb(255,100,100)\">4000</font>",
							"Lvl 2 Cost: 4250 → <font color=\"rgb(255,100,100)\">2750</font>",
							"Lvl 3 Cost: 12000 → <font color=\"rgb(255,100,100)\">9000</font>",
							"Lvl 4 Cost: 26000 → <font color=\"rgb(255,100,100)\">20000</font>",
							"Lvl 5 Cost: 56250 → <font color=\"rgb(255,100,100)\">42500</font>",
							"Lvl 0 Cooldown: 0.3 → <font color=\"rgb(100,255,100)\">0.35</font>",
							"Lvl 0 Range: 15 → <font color=\"rgb(100,255,100)\">16.5</font>",
							"Lvl 1 Range: 20 → <font color=\"rgb(100,255,100)\">21</font>",
							"Lvl 2 Range: 20 → <font color=\"rgb(100,255,100)\">21</font>",
							"Lvl 3 Range: 22 → <font color=\"rgb(100,255,100)\">23</font>",
							"Lvl 4 Range: 24 → <font color=\"rgb(100,255,100)\">24.5</font>",
							"Lvl 5 Range: 26 → <font color=\"rgb(100,255,100)\">26.5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Soldier (PVP)",
						Points = {
							"Lvl 0 Cost: 350 → <font color=\"rgb(100,255,100)\">450</font>",
							"Lvl 1 Cost: 100 → <font color=\"rgb(100,255,100)\">200</font>",
							"Lvl 2 Cost: 400 → <font color=\"rgb(100,255,100)\">800</font>",
							"Lvl 3 Cost: 1500 → <font color=\"rgb(100,255,100)\">3000</font>",
							"Lvl 4 Cost: 4750 → <font color=\"rgb(100,255,100)\">8000</font>",
							"Lvl 0 Range: 13 → <font color=\"rgb(100,255,100)\">17</font>",
							"Lvl 1 Range: 15 → <font color=\"rgb(100,255,100)\">17</font>",
							"Lvl 2 Range: 16 → <font color=\"rgb(100,255,100)\">19</font>",
							"Lvl 3 Range: 16 → <font color=\"rgb(100,255,100)\">21</font>",
							"Lvl 4 Range: 18 → <font color=\"rgb(100,255,100)\">21</font>",
							"Lvl 0 Burst Size: 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 1 Burst Size: 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 2 Burst Size: 4 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 3 Burst Size: 5 → <font color=\"rgb(100,255,100)\">8</font>",
							"Lvl 4 Burst Size: 7 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 0 Burst Cooldown: 1 → <font color=\"rgb(255,100,100)\">0.4</font>",
							"Lvl 1 Burst Cooldown: 1 → <font color=\"rgb(255,100,100)\">0.3</font>",
							"Lvl 2 Burst Cooldown: 1 → <font color=\"rgb(255,100,100)\">0.3</font>",
							"Lvl 3 Burst Cooldown: 0.8 → <font color=\"rgb(255,100,100)\">0.3</font>",
							"Lvl 4 Burst Cooldown: 0.8 → <font color=\"rgb(255,100,100)\">0.2</font>",
							"Lvl 3 Damage: 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"Lvl 4 Damage: 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 1 Cooldown: 0.15 → <font color=\"rgb(255,100,100)\">0.12</font>",
							"Lvl 2 Cooldown: 0.15 → <font color=\"rgb(255,100,100)\">0.12</font>",
							"Lvl 3 Cooldown: 0.15 → <font color=\"rgb(255,100,100)\">0.12</font>",
							"Lvl 4 Cooldown: 0.125 → <font color=\"rgb(255,100,100)\">0.1</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Sniper (PVP)",
						Points = {
							"Lvl 0 Cost: 300 → <font color=\"rgb(100,255,100)\">500</font>",
							"Lvl 1 Cost: 150 → <font color=\"rgb(100,255,100)\">350</font>",
							"Lvl 2 Cost: 500 → <font color=\"rgb(100,255,100)\">1500</font>",
							"Lvl 3 Cost: 1500 → <font color=\"rgb(100,255,100)\">2750</font>",
							"Lvl 4 Cost: 4000 → <font color=\"rgb(100,255,100)\">5500</font>",
							"Lvl 0 Cooldown: 4 → <font color=\"rgb(255,100,100)\">2.5</font>",
							"Lvl 1 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 2 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 3 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">0.7</font>",
							"Lvl 4 Cooldown: 2 → <font color=\"rgb(255,100,100)\">0.7</font>",
							"Lvl 0 Range: 27.5 → <font color=\"rgb(255,100,100)\">25</font>",
							"Lvl 1 Range: 27.5 → <font color=\"rgb(255,100,100)\">25</font>",
							"Lvl 2 Range: 32.5 → <font color=\"rgb(255,100,100)\">30</font>",
							"Lvl 3 Range: 35 → <font color=\"rgb(255,100,100)\">30</font>",
							"Lvl 4 Range: 45 → <font color=\"rgb(255,100,100)\">35</font>",
							"Lvl 0 Damage: 4 → <font color=\"rgb(100,255,100)\">8</font>",
							"Lvl 1 Damage: 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"Lvl 2 Damage: 12 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 3 Damage: 30 → <font color=\"rgb(255,100,100)\">20</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Shotgunner (PVP)",
						Points = {
							"Lvl 2 Cost: 950 → <font color=\"rgb(100,255,100)\">1000</font>",
							"Lvl 3 Cost: 2500 → <font color=\"rgb(100,255,100)\">2750</font>",
							"Lvl 4 Cost: 6500 → <font color=\"rgb(100,255,100)\">7000</font>",
							"Lvl 2 Cooldown: 1.2 → <font color=\"rgb(100,255,100)\">1.4</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Scout (PVP)",
						Points = {
							"Lvl 0 Cost: 150 → <font color=\"rgb(100,255,100)\">300</font>",
							"Lvl 1 Cost: 50 → <font color=\"rgb(100,255,100)\">100</font>",
							"Lvl 2 Cost: 200 → <font color=\"rgb(100,255,100)\">650</font>",
							"Lvl 3 Cost: 950 → <font color=\"rgb(100,255,100)\">1600</font>",
							"Lvl 4 Cost: 2500 → <font color=\"rgb(100,255,100)\">3250</font>",
							"Lvl 0 Damage: 1 → <font color=\"rgb(100,255,100)\">3</font>",
							"Lvl 1 Damage: 1 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 2 Damage: 2 → <font color=\"rgb(100,255,100)\">8</font>",
							"Lvl 3 Damage: 6 → <font color=\"rgb(100,255,100)\">12</font>",
							"Lvl 4 Damage: 8 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 0 Cooldown: 1.1 → <font color=\"rgb(255,100,100)\">0.9</font>",
							"Lvl 1 Cooldown: 0.8 → <font color=\"rgb(100,255,100)\">0.9</font>",
							"Lvl 2 Cooldown: 0.8 → <font color=\"rgb(255,100,100)\">0.75</font>",
							"Lvl 3 Cooldown: 0.7 → <font color=\"rgb(255,100,100)\">0.5</font>",
							"Lvl 4 Cooldown: 0.35 → <font color=\"rgb(255,100,100)\">0.3</font>",
							"Lvl 0 Range: 12 → <font color=\"rgb(100,255,100)\">14</font>",
							"Lvl 1 Range: 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"Lvl 2 Range: 14 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 3 Range: 14 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 4 Range: 16 → <font color=\"rgb(100,255,100)\">18</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Ranger (PVP)",
						Points = {
							"Limit: 7 → <font color=\"rgb(100,255,100)\">8</font>",
							"Range Buff Duration: 20s → <font color=\"rgb(100,255,100)\">120s</font>",
							"Explosion Damage 150 → <font color=\"rgb(255,100,100)\">25</font>",
							"Lvl 0 Cost: 4500 → <font color=\"rgb(255,100,100)\">3000</font>",
							"Lvl 1 Cost: 1500 → <font color=\"rgb(255,100,100)\">650</font>",
							"Lvl 2 Cost: 4500 → <font color=\"rgb(255,100,100)\">3250</font>",
							"Lvl 3 Cost: 13500 → <font color=\"rgb(255,100,100)\">10000</font>",
							"Lvl 4 Cost: 30000 → <font color=\"rgb(255,100,100)\">20000</font>",
							"Lvl 0 Damage: 80 → <font color=\"rgb(255,100,100)\">40</font>",
							"Lvl 1 Damage: 80 → <font color=\"rgb(255,100,100)\">40</font>",
							"Lvl 2 Damage: 140 → <font color=\"rgb(255,100,100)\">75</font>",
							"Lvl 3 Damage: 300 → <font color=\"rgb(255,100,100)\">150</font>",
							"Lvl 4 Damage: 1050 → <font color=\"rgb(255,100,100)\">275</font>",
							"Lvl 0 Cooldown: 4.5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 1 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">2.5</font>",
							"Lvl 2 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">2.5</font>",
							"Lvl 3 Cooldown: 3.25 → <font color=\"rgb(255,100,100)\">2</font>",
							"Lvl 4 Cooldown: 7 → <font color=\"rgb(255,100,100)\">2</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Paintballer (PVP)",
						Points = {
							"Lvl 0 Cost: 400 → <font color=\"rgb(255,100,100)\">200</font>",
							"Lvl 1 Cost: 200 → <font color=\"rgb(255,100,100)\">125</font>",
							"Lvl 2 Cost: 675 → <font color=\"rgb(255,100,100)\">500</font>",
							"Lvl 3 Cost: 1000 → <font color=\"rgb(255,100,100)\">800</font>",
							"Lvl 4 Cost: 2250 → <font color=\"rgb(255,100,100)\">1500</font>",
							"Lvl 5 Cost: 4000 → <font color=\"rgb(255,100,100)\">3000</font>",
							"Lvl 0 Range: 7 → <font color=\"rgb(100,255,100)\">9</font>",
							"Lvl 1 Range: 8 → <font color=\"rgb(100,255,100)\">9.5</font>",
							"Lvl 2 Range: 8 → <font color=\"rgb(100,255,100)\">9.5</font>",
							"Lvl 3 Range: 8 → <font color=\"rgb(100,255,100)\">9.5</font>",
							"Lvl 4 Range: 9 → <font color=\"rgb(100,255,100)\">11</font>",
							"Lvl 5 Range: 10 → <font color=\"rgb(100,255,100)\">13</font>",
							"Lvl 3 Damage: 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"Lvl 4 Damage: 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"Lvl 5 Damage: 15 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 2 Cooldown: 1.6 → <font color=\"rgb(255,100,100)\">1.3</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Necromancer (PVP)",
						Points = {
							"Lvl 0 Cost: 1650 → <font color=\"rgb(255,100,100)\">1100</font>",
							"Lvl 1 Cost: 1150 → <font color=\"rgb(255,100,100)\">750</font>",
							"Lvl 2 Cost: 3950 → <font color=\"rgb(255,100,100)\">1750</font>",
							"Lvl 3 Cost: 11320 → <font color=\"rgb(255,100,100)\">7500</font>",
							"Lvl 4 Cost: 44000 → <font color=\"rgb(255,100,100)\">30000</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mortar (PVP)",
						Points = {
							"Lvl 0 Cost: 900 → <font color=\"rgb(100,255,100)\">1000</font>",
							"Lvl 1 Cost: 325 → <font color=\"rgb(100,255,100)\">400</font>",
							"Lvl 3 Cost: 3250 → <font color=\"rgb(255,100,100)\">3000</font>",
							"Lvl 4 Cost: 12000 → <font color=\"rgb(255,100,100)\">10000</font>",
							"Lvl 5 Cost: 25000 → <font color=\"rgb(255,100,100)\">20000</font>",
							"Lvl 0 Cooldown: 4 → <font color=\"rgb(255,100,100)\">3.75</font>",
							"Lvl 1 Cooldown: 3 → <font color=\"rgb(100,255,100)\">3.25</font>",
							"Lvl 2 Cooldown: 3 → <font color=\"rgb(100,255,100)\">3.25</font>",
							"Lvl 1 Damage: 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"Lvl 2 Damage: 24 → <font color=\"rgb(100,255,100)\">28</font>",
							"Lvl 3 Damage: 55 → <font color=\"rgb(100,255,100)\">60</font>",
							"Lvl 1 Range: 20 → <font color=\"rgb(100,255,100)\">22</font>",
							"Lvl 2 Range: 24 → <font color=\"rgb(100,255,100)\">25</font>",
							"Lvl 3 Range: 27 → <font color=\"rgb(100,255,100)\">30</font>",
							"Lvl 4 Range: 27 → <font color=\"rgb(100,255,100)\">32</font>",
							"Lvl 5 Range: 30 → <font color=\"rgb(100,255,100)\">35</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Minigunner (PVP)",
						Points = {
							"Limit: 12",
							"Lvl 0 Cost: 1850 → <font color=\"rgb(100,255,100)\">2550</font>",
							"Lvl 1 Cost: 400 → <font color=\"rgb(100,255,100)\">850</font>",
							"Lvl 2 Cost: 1500 → <font color=\"rgb(100,255,100)\">1550</font>",
							"Lvl 3 Cost: 7000 → <font color=\"rgb(100,255,100)\">8500</font>",
							"Lvl 4 Cost: 17500 → <font color=\"rgb(100,255,100)\">18750</font>",
							"Lvl 0 Damage: 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"Lvl 1 Damage: 2 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 2 Damage: 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 3 Damage: 7 → <font color=\"rgb(100,255,100)\">15</font>",
							"Lvl 4 Damage: 17 → <font color=\"rgb(100,255,100)\">24</font>",
							"Lvl 0 Cooldown: 0.15 → <font color=\"rgb(100,255,100)\">0.18</font>",
							"Lvl 1 Cooldown: 0.12 → <font color=\"rgb(100,255,100)\">0.17</font>",
							"Lvl 2 Cooldown: 0.12 → <font color=\"rgb(100,255,100)\">0.17</font>",
							"Lvl 3 Cooldown: 0.1 → <font color=\"rgb(100,255,100)\">0.15</font>",
							"Lvl 0 Range: 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 1 Range: 15 → <font color=\"rgb(100,255,100)\">17</font>",
							"Lvl 2 Range: 18 → <font color=\"rgb(100,255,100)\">18.5</font>",
							"Lvl 3 Range: 18 → <font color=\"rgb(100,255,100)\">19</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Military Base (PVP)",
						Points = {
							"Lvl 0 Spawn Time: 45s → <font color=\"rgb(255,100,100)\">40s</font>",
							"Lvl 1 Spawn Time: 30s → <font color=\"rgb(255,100,100)\">25s</font>",
							"Lvl 0 Humvee Health 50 → <font color=\"rgb(100,255,100)\">60</font>",
							"Lvl 2 Humvee Health 80 → <font color=\"rgb(100,255,100)\">100</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Militant (PVP)",
						Points = {
							"Lvl 0 Cost: 700 → <font color=\"rgb(100,255,100)\">1600</font>",
							"Lvl 1 Cost: 200 → <font color=\"rgb(100,255,100)\">700</font>",
							"Lvl 2 Cost: 900 → <font color=\"rgb(100,255,100)\">1000</font>",
							"Lvl 3 Cost: 2750 → <font color=\"rgb(100,255,100)\">3500</font>",
							"Lvl 4 Cost: 9000 → <font color=\"rgb(100,255,100)\">10000</font>",
							"Lvl 0 Damage: 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"Lvl 1 Damage: 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"Lvl 2 Damage: 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"Lvl 4 Damage: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 1 Cooldown: 0.18 → <font color=\"rgb(255,100,100)\">0.15</font>",
							"Lvl 2 Cooldown: 0.18 → <font color=\"rgb(255,100,100)\">0.15</font>",
							"Lvl 3 Cooldown: 0.15 → <font color=\"rgb(255,100,100)\">0.1</font>",
							"Lvl 4 Cooldown: 0.15 → <font color=\"rgb(255,100,100)\">0.1</font>",
							"Lvl 0 Range: 13 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 1 Range: 16 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 2 Range: 16 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 3 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 4 Range: 21 → <font color=\"rgb(255,100,100)\">20</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hunter (PVP)",
						Points = {
							"Limit: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 0 Cost: 750 → <font color=\"rgb(100,255,100)\">1750</font>",
							"Lvl 1 Cost: 200 → <font color=\"rgb(100,255,100)\">650</font>",
							"Lvl 2 Cost: 800 → <font color=\"rgb(100,255,100)\">2000</font>",
							"Lvl 3 Cost: 3250 → <font color=\"rgb(100,255,100)\">8000</font>",
							"Lvl 4 Cost: 9400 → <font color=\"rgb(100,255,100)\">16500</font>",
							"Lvl 0 Damage: 8 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 1 Damage: 8 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 2 Damage: 14 → <font color=\"rgb(100,255,100)\">35</font>",
							"Lvl 3 Damage: 36 → <font color=\"rgb(100,255,100)\">100</font>",
							"Lvl 4 Damage: 120 → <font color=\"rgb(100,255,100)\">225</font>",
							"Lvl 0 Cooldown: 2.25 → <font color=\"rgb(255,100,100)\">2</font>",
							"Lvl 1 Cooldown: 1.75 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 2 Cooldown: 1.75 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 3 Cooldown: 1.6 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 4 Cooldown: 2 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 0 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 1 Range: 18 → <font color=\"rgb(100,255,100)\">22.5</font>",
							"Lvl 2 Range: 22 → <font color=\"rgb(100,255,100)\">25</font>",
							"Lvl 4 Range: 28 → <font color=\"rgb(100,255,100)\">30</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hacker (PVP)",
						Points = {
							"Lvl 3 Clone Cost: 90% → <font color=\"rgb(255,100,100)\">35%</font>",
							"Lvl 4 Clone Cost: 90% → <font color=\"rgb(255,100,100)\">30%</font>",
							"Lvl 5A Clone Cost: 90% → <font color=\"rgb(255,100,100)\">30%</font>",
							"Lvl 5B Clone Cost: 65% → <font color=\"rgb(255,100,100)\">25%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Gatling Gun (PVP)",
						Points = {
							"Levels 0 - 3 Wind-down Time: 3.2s → <font color=\"rgb(255,100,100)\">2s</font>",
							"Levels 4 - 6 Wind-down Time: 2s → <font color=\"rgb(100,255,100)\">3.2s</font>",
							"Lvl 0 Cost: 5250 → <font color=\"rgb(255,100,100)\">4500</font>",
							"Lvl 1 Cost: 3000 → <font color=\"rgb(255,100,100)\">2500</font>",
							"Lvl 5 Cost: 50000 → <font color=\"rgb(255,100,100)\">42000</font>",
							"Lvl 2 Damage: 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"Lvl 3 Damage: 16 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 4 Damage: 25 → <font color=\"rgb(100,255,100)\">30</font>",
							"Lvl 5 Damage: 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"Lvl 6 Damage: 85 → <font color=\"rgb(100,255,100)\">100</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Freezer (PVP)",
						Points = {
							"Lvl 0 Max Slow: 50% → <font color=\"rgb(255,100,100)\">30%</font>",
							"Lvl 1 Max Slow: 60% → <font color=\"rgb(255,100,100)\">40%</font>",
							"Lvl 1 Slow on Hit: 15% → <font color=\"rgb(255,100,100)\">10%</font>",
							"Lvl 3 Max Slow: 75% → <font color=\"rgb(255,100,100)\">60%</font>",
							"Lvl 3 Slow on Hit: 25% → <font color=\"rgb(255,100,100)\">20%</font>",
							"Lvl 3 Burst Cooldown: 0.75 → <font color=\"rgb(100,255,100)\">0.8</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Engineer (PVP)",
						Points = {
							"Limit: 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"Lvl 0 Cost: 750 → <font color=\"rgb(255,100,100)\">700</font>",
							"Lvl 4 Cost: 3000 → <font color=\"rgb(255,100,100)\">2600</font>",
							"Lvl 5 Cost: 12500 → <font color=\"rgb(255,100,100)\">11500</font>",
							"Lvl 6 Cost: 35000 → <font color=\"rgb(255,100,100)\">27500</font>",
							"Lvl 3 Damage: 12 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 4 Damage: 18 → <font color=\"rgb(100,255,100)\">22</font>",
							"Lvl 4 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 5 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 6 Range: 20 → <font color=\"rgb(100,255,100)\">22</font>",
							"Lvl 0 -2 Sentry Damage: 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"Lvl 3 Sentry Scrap Cost: 36 → <font color=\"rgb(255,100,100)\">32</font>",
							"Lvl 3 Sentry Cooldown: 0.3 → <font color=\"rgb(255,100,100)\">0.2</font>",
							"Lvl 4 Sentry Cooldown: 0.16 → <font color=\"rgb(255,100,100)\">0.15</font>",
							"Lvl 4 Sentry Damage: 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 5 Sentry Cooldown: 0.12 → <font color=\"rgb(255,100,100)\">0.1</font>",
							"Lvl 5 Sentry Damage: 8 → <font color=\"rgb(100,255,100)\">10</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Demoman (PVP)",
						Points = {
							"Lvl 2 Cost: 475 → <font color=\"rgb(100,255,100)\">500</font>",
							"Lvl 3 Cost: 1650 → <font color=\"rgb(255,100,100)\">1500</font>",
							"Lvl 4 Cost: 6250 → <font color=\"rgb(255,100,100)\">6000</font>",
							"Lvl 0 Explosion Radius: 3.5 → <font color=\"rgb(100,255,100)\">4.5</font>",
							"Lvl 1 Explosion Radius: 3.5 → <font color=\"rgb(100,255,100)\">4.5</font>",
							"Lvl 2 Explosion Radius: 4 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"Lvl 3 Explosion Radius: 4 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"Lvl 4 Explosion Radius: 4 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"Lvl 0 Cooldown: 2.6 → <font color=\"rgb(255,100,100)\">1.75</font>",
							"Lvl 1 Cooldown: 2.25 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 2 Cooldown: 2.25 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 3 Cooldown: 1.75 → <font color=\"rgb(255,100,100)\">1.35</font>",
							"Lvl 4 Cooldown: 1.5 → <font color=\"rgb(255,100,100)\">1.0</font>",
							"Lvl 3 Damage: 18 → <font color=\"rgb(255,100,100)\">15</font>",
							"Lvl 4 Damage: 50 → <font color=\"rgb(255,100,100)\">35</font>",
							"Lvl 4 Range: 15 → <font color=\"rgb(100,255,100)\">16</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Crook Boss (PVP)",
						Points = {
							"Lvl 0 Cost: 600 → <font color=\"rgb(100,255,100)\">700</font>",
							"Lvl 1 Cost: 300 → <font color=\"rgb(100,255,100)\">525</font>",
							"Lvl 2 Cost: 900 → <font color=\"rgb(100,255,100)\">1100</font>",
							"Lvl 3 Cost: 4250 → <font color=\"rgb(100,255,100)\">5000</font>",
							"Lvl 4 Cost: 20000 → <font color=\"rgb(255,100,100)\">15250</font>",
							"Lvl 0 Damage: 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"Lvl 1 Damage: 4 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 2 Damage: 6 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 3 Damage: 6 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 0 Range: 12.5 → <font color=\"rgb(100,255,100)\">14</font>",
							"Lvl 1 Range: 12.5 → <font color=\"rgb(100,255,100)\">14</font>",
							"Lvl 2 Range: 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"Lvl 3 Range: 15 → <font color=\"rgb(100,255,100)\">16.5</font>",
							"Lvl 4 Range: 16.5 → <font color=\"rgb(100,255,100)\">17.5</font>",
							"Pistol Crook Health: 15 → <font color=\"rgb(100,255,100)\">25</font>",
							"Pistol Crook Cooldown: 1 → <font color=\"rgb(255,100,100)\">0.9</font>",
							"Tommy Crook Health: 100 → <font color=\"rgb(100,255,100)\">125</font>",
							"Tommy Crook Cooldown: 0.2 → <font color=\"rgb(100,255,100)\">0.25</font>",
							"Tommy Crook Damage: 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"Tommy Crook Range: 17 → <font color=\"rgb(100,255,100)\">17.5</font>",
							"Upgraded Tommy Crook Health: 175 → <font color=\"rgb(100,255,100)\">225</font>",
							"Upgraded Tommy Crook Damage: 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"Upgraded Tommy Crook Range: 18 → <font color=\"rgb(100,255,100)\">20</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Cowboy (PVP)",
						Points = {
							"Lvl 0 Cost: 500 → <font color=\"rgb(100,255,100)\">550</font>",
							"Lvl 1 Cost: 150 → <font color=\"rgb(100,255,100)\">200</font>",
							"Lvl 2 Cost: 550 → <font color=\"rgb(255,100,100)\">500</font>",
							"Lvl 3 Cost: 1500 → <font color=\"rgb(100,255,100)\">2000</font>",
							"Lvl 4 Cost: 3000 → <font color=\"rgb(100,255,100)\">3825</font>",
							"Lvl 5 Cost: 5250 → <font color=\"rgb(100,255,100)\">7500</font>",
							"Lvl 0 Damage: 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 1 Damage: 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 2 Damage: 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 3 Damage: 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 4 Damage: 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 5 Damage: 15 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 0 Income: 30 → <font color=\"rgb(100,255,100)\">45</font>",
							"Lvl 1 Income: 30 → <font color=\"rgb(100,255,100)\">45</font>",
							"Lvl 2 Income: 50 → <font color=\"rgb(100,255,100)\">55</font>",
							"Lvl 3 Income: 50 → <font color=\"rgb(100,255,100)\">65</font>",
							"Lvl 4 Income: 100 → <font color=\"rgb(100,255,100)\">125</font>",
							"Lvl 5 Income: 200 → <font color=\"rgb(100,255,100)\">225</font>",
							"Lvl 0 Spin Duration: 1.5s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 1 Spin Duration: 1.25s → <font color=\"rgb(255,100,100)\">1s</font>",
							"Lvl 2 Spin Duration: 1.25s → <font color=\"rgb(255,100,100)\">1s</font>",
							"Lvl 3 Spin Duration: 1s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"Lvl 4 Spin Duration: 1s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"Lvl 5 Spin Duration: 1s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"Lvl 0 Cooldown: 1s → <font color=\"rgb(100,255,100)\">1.25s</font>",
							"Lvl 1 Cooldown: 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"Lvl 2 Cooldown: 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"Lvl 3 Cooldown: 0.5s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"Lvl 4 Cooldown: 0.25s → <font color=\"rgb(100,255,100)\">0.3s</font>",
							"Lvl 5 Cooldown: 0.25s → <font color=\"rgb(100,255,100)\">0.3s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Brawler (PVP)",
						Points = {
							"Lvl 2 Cost: 850 → <font color=\"rgb(100,255,100)\">950</font>",
							"Lvl 3 Cost: 2000 → <font color=\"rgb(100,255,100)\">2250</font>",
							"Lvl 4 Cost: 5000 → <font color=\"rgb(100,255,100)\">6000</font>",
							"Lvl 5 Cost: 12500 → <font color=\"rgb(255,100,100)\">12000</font>",
							"Lvl 0 Damage: 6 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 1 Damage: 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 5 Damage: 85 → <font color=\"rgb(255,100,100)\">75</font>",
							"Lvl 0 Cooldown: 0.6 → <font color=\"rgb(100,255,100)\">1</font>",
							"Lvl 1 Cooldown: 0.6 → <font color=\"rgb(100,255,100)\">0.75</font>",
							"Lvl 3 Ground Smash Damage: 0 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 4 Ground Smash Damage: 100 → <font color=\"rgb(255,100,100)\">50</font>",
							"Lvl 5 Ground Smash Damage: 200 → <font color=\"rgb(255,100,100)\">100</font>",
							"Lvl 4 Final Hit Damage: 80 → <font color=\"rgb(255,100,100)\">70</font>",
							"Lvl 5 Final Hit Damage: 170 → <font color=\"rgb(255,100,100)\">150</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Accelerator (PVP)",
						Points = {
							"Lvl 0 Cost: 4500 → <font color=\"rgb(255,100,100)\">3000</font>",
							"Lvl 1 Cost: 1000 → <font color=\"rgb(255,100,100)\">750</font>",
							"Lvl 2 Cost: 2500 → <font color=\"rgb(255,100,100)\">2125</font>",
							"Lvl 3 Cost: 4750 → <font color=\"rgb(255,100,100)\">3250</font>",
							"Lvl 4 Cost: 11250 → <font color=\"rgb(255,100,100)\">8250</font>",
							"Lvl 5 Cost: 36000 → <font color=\"rgb(255,100,100)\">30000</font>",
							"Laser Cooldown: 2.5s → <font color=\"rgb(255,100,100)\">2s</font>",
							"Lvl 3 Damage: 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"Lvl 4 Damage: 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"Lvl 5 Damage: 100 → <font color=\"rgb(255,100,100)\">90</font>"
						}
					}
				}
			}
		}
	}
}