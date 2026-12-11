local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "💻 Hacker Tower",
	ImageId = 117371994674456,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "💻 New Tower: Hacker",
						Points = {
							"Hack defeated enemies to convert them into friendly units with health based on EV.",
							"Clone other towers temporarily based on their total cost.",
							"<b>Special Mission:</b> Complete the Corrupted Touch mission to get the Fallen Hacker skin.",
							"<b>Special Skin:</b> The first 50 people that completed the Hidden Wave will receive the Triumphant Hacker skin.",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 125641711628574,
									Text = "A defense/support tower that give the team greater eco rewards from killing enemies, hacking defeated enemies to turn them into friendly units, and being able to clone other towers for a price."
								})
							end,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 93558288452976,
									Text = "The Enemies being attacked by Hacker will have slow applied"
								})
							end,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 128357405947471,
									Text = "Enemies killed within Hacker's range will have an increase to their eco rewards on death."
								})
							end,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 84997221625606,
									Text = "Enemies damage and killed in Hacker's Range will be hacked and converted into a friendly unit. How health it has is based on (Enemies Max Health)^EV."
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "🔒 Hacker Skins", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Hacker", Skin = "Fallen", Details = "Fallen" },
							{
								Type = "tower",
								Name = "Hacker",
								Skin = "Triumphant",
								Details = "Triumphant"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "Hacker Nametags 🔥", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "nametag", Name = "CircuitHacker" },
							{ Type = "nametag", Name = "EvilHacker" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Coming Soon 🔥",
						Points = {
							"Skill-Tree refund and rebalances!",
							"☀️ Summer Battlepass",
							"🥊 PVP Gamemode",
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
						Minimize = 0.65,
						SubjectName = "Improvements",
						Points = {
							"Fixed caroling emote sounds not muting correctly",
							"Fixed swarmer sounds not muting correctly",
							"Fixed spelling in Undead Soldier Quest 3",
							"Fixed spelling and info description for Ranger Level 3 Upgrade",
							"Fixed spelling in Dark Radiance Quest 3",
							"Fixed transparency of Eggy Pursuit",
							"Fixed broken animations for Classic Electroshocker",
							"Fixed transparency of weapon for Classic Electroshocker",
							"Fixed Electroshocker sounds not muting correctly",
							"Fixed Biologist's plants not deleting correctly when the tower is removed",
							"Fixed Chilly emote sound not muting correctly"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						SubjectName = "Fallen",
						Points = {
							"Addressed power creep with targeted buffs and tweaks.",
							"Some enemy stats and behaviors have been adjusted.",
							"Wave layouts overhauled for improved pacing."
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hacker",
						Points = {
							"Tower Limit: 2",
							"Lvl 0 Cost: 1400",
							"Lvl 1 Cost: 600",
							"Lvl 2 Cost: 1250",
							"Lvl 3 Cost: 7500",
							"Lvl 4 Cost: 22000",
							"Lvl 5(A) Cost: 63500",
							"Lvl 5(B) Cost: 48000",
							"Lvl 0 Damage: 4x1 Synapses",
							"Lvl 1 Damage: 4x1 Synapses",
							"Lvl 2 Damage: 6x2 Synapses",
							"Lvl 3 Damage: 20x2 Synapses",
							"Lvl 4 Damage: 20x2 Synapses",
							"Lvl 5(A) Damage: 15x4 Synapses",
							"Lvl 5(B) Damage: 18x3 Synapses",
							"Lvl 0 Cooldown: 0.8",
							"Lvl 1 Cooldown: 0.5",
							"Lvl 2 Cooldown: 0.5",
							"Lvl 3 Cooldown: 0.5",
							"Lvl 4 Cooldown: 0.3",
							"Lvl 5(A) Cooldown: 0.1",
							"Lvl 5(B) Cooldown: 0.3",
							"Lvl 0 Range: 11",
							"Lvl 1 Range: 14",
							"Lvl 2 Range: 14",
							"Lvl 3 Range: 15",
							"Lvl 4 Range: 16",
							"Lvl 5(A) Range: 18.5",
							"Lvl 5(B) Range: 21",
							"Lvl 2 Slowness: 15%",
							"Lvl 3 Slowness: 15%",
							"Lvl 4 Slowness: 20%",
							"Lvl 5(A) Slowness: 15%",
							"Lvl 5(B) Slowness: 25%",
							"Lvl 0 EV: 0.6",
							"Lvl 1 EV: 0.6",
							"Lvl 2 EV: 0.65",
							"Lvl 3 EV: 0.725",
							"Lvl 4 EV: 0.825",
							"Lvl 5(A) EV: 0.9",
							"Lvl 5(B) EV: 0.825",
							"Lvl 1 Cash Reward Increase: 7.5%",
							"Lvl 2 Cash Reward Increase: 10%",
							"Lvl 3 Cash Reward Increase: 10%",
							"Lvl 4 Cash Reward Increase: 12.5%",
							"Lvl 5(A) Cash Reward Increase: 12.5%",
							"Lvl 5(B) Cash Reward Increase: 20%",
							"Clone Cooldown: 60s",
							"Lvl 3 Clone Cost: 90% of Tower's Total Cost",
							"Lvl 4 Clone Cost: 90% of Tower's Total Cost",
							"Lvl 5(A) Clone Cost: 90% of Tower's Total Cost",
							"Lvl 5(B) Clone Cost: 65% of Tower's Total Cost",
							"Lvl 3 Clone Lifetime: 60s",
							"Lvl 4 Clone Lifetime: 75s",
							"Lvl 5(A) Clone Lifetime: 75s",
							"Lvl 5(B) Clone Lifetime: 120s"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Cowboy",
						Points = {
							"Tower Limit: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 0 Damage: 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"Lvl 2 Damage: 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"Lvl 4 Damage: 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"Lvl 5 Damage: 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"Lvl 0 Cost: 450 → <font color=\"rgb(100,255,100)\">500</font>",
							"Lvl 1 Cost: 250 → <font color=\"rgb(255,100,100)\">150</font>",
							"Lvl 2 Cost: 300 → <font color=\"rgb(100,255,100)\">550</font>",
							"Lvl 4 Cost: 4000 → <font color=\"rgb(255,100,100)\">3000</font>",
							"Lvl 5 Cost: 7500 → <font color=\"rgb(255,100,100)\">5250</font>",
							"Lvl 0 Range: 11 → <font color=\"rgb(100,255,100)\">14</font>",
							"Lvl 4 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 5 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 0 Spin Duration: 1.7s → <font color=\"rgb(255,100,100)\">1.5s</font>",
							"Lvl 1 Spin Duration: 1.7s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 2 Spin Duration: 1.7s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 3 Spin Duration: 1.2s → <font color=\"rgb(255,100,100)\">1s</font>",
							"Lvl 4 Spin Duration: 1.2s → <font color=\"rgb(255,100,100)\">1s</font>",
							"Lvl 5 Spin Duration: 0.85s → <font color=\"rgb(100,255,100)\">1s</font>",
							"Lvl 0 Income: 25 → <font color=\"rgb(100,255,100)\">30</font>",
							"Lvl 1 Income: 25 → <font color=\"rgb(100,255,100)\">30</font>",
							"Lvl 2 Income: 40 → <font color=\"rgb(100,255,100)\">50</font>",
							"Lvl 3 Income: 40 → <font color=\"rgb(100,255,100)\">50</font>",
							"Lvl 4 Income: 120 → <font color=\"rgb(255,100,100)\">100</font>",
							"Lvl 5 Income: 180 → <font color=\"rgb(100,255,100)\">200</font>",
							"Lvl 1 Cooldown: 0.8s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"Lvl 2 Cooldown: 0.8s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"Lvl 3 Cooldown: 0.7s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"Lvl 4 Cooldown: 0.35s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"Lvl 5 Cooldown: 0.3s → <font color=\"rgb(255,100,100)\">0.25s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Accelerator",
						Points = {
							"Lvl 0 Damage: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 1 Damage: 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"Lvl 2 Damage: 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"Lvl 3 Damage: 30 → <font color=\"rgb(100,255,100)\">40</font>",
							"Lvl 4 Damage: 30 → <font color=\"rgb(100,255,100)\">40</font>",
							"Lvl 5 Damage: 40 → <font color=\"rgb(100,255,100)\">100</font>",
							"Lvl 0 Range: 17.5 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 1 Range: 17.5 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 2 Range: 19 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 3 Range: 19 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 4 Range: 20.5 → <font color=\"rgb(100,255,100)\">22.5</font>",
							"Lvl 5 Range: 22 → <font color=\"rgb(100,255,100)\">25</font>",
							"Lvl 0 Cost: 5000 → <font color=\"rgb(255,100,100)\">4500</font>",
							"Lvl 1 Cost: 1200 → <font color=\"rgb(255,100,100)\">1000</font>",
							"Lvl 2 Cost: 2250 → <font color=\"rgb(100,255,100)\">2500</font>",
							"Lvl 3 Cost: 4000 → <font color=\"rgb(100,255,100)\">4750</font>",
							"Lvl 4 Cost: 9500 → <font color=\"rgb(100,255,100)\">11250</font>",
							"Lvl 5 Cost: 30000 → <font color=\"rgb(100,255,100)\">36000</font>",
							"Lvl 0 Max Ammo: 240 → <font color=\"rgb(100,255,100)\">300</font>",
							"Lvl 1 Max Ammo: 240 → <font color=\"rgb(100,255,100)\">300</font>",
							"Lvl 2 Max Ammo: 420 → <font color=\"rgb(100,255,100)\">600</font>",
							"Lvl 4 Max Ammo: 1050 → <font color=\"rgb(100,255,100)\">1280</font>",
							"Lvl 5 Max Ammo: 4800 → <font color=\"rgb(255,100,100)\">2400</font>",
							"Lvl 1 Laser Time: 6s → <font color=\"rgb(255,100,100)\">4s</font>",
							"Lvl 2 Laser Time: 6s → <font color=\"rgb(100,255,100)\">8s</font>",
							"Lvl 3 Laser Time: 6s → <font color=\"rgb(255,100,100)\">3s</font>",
							"Lvl 4 Laser Time: 6s → <font color=\"rgb(255,100,100)\">4.8s</font>",
							"Lvl 5 Laser Time: 6s → <font color=\"rgb(255,100,100)\">2s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Cowboy",
						Points = {
							"Tower Limit: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 0 Damage: 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 1 Damage: 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"Lvl 2 Damage: 4 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 3 Damage: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 4 Damage: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 1 Cost: 225 → <font color=\"rgb(255,100,100)\">150</font>",
							"Lvl 2 Cost: 500 → <font color=\"rgb(100,255,100)\">600</font>",
							"Lvl 3 Cost: 2000 → <font color=\"rgb(255,100,100)\">1750</font>",
							"Lvl 4 Cost: 5850 → <font color=\"rgb(255,100,100)\">4750</font>",
							"Lvl 5 Cost: 17500 → <font color=\"rgb(255,100,100)\">9500</font>",
							"Lvl 1 Range: 16 → <font color=\"rgb(255,100,100)\">14</font>",
							"Lvl 4 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 5 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 0 Spin Duration: 1.7s → <font color=\"rgb(255,100,100)\">1.5s</font>",
							"Lvl 1 Spin Duration: 1.35s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 2 Spin Duration: 1.35s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"Lvl 5 Spin Duration: 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"Lvl 0 Income: 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"Lvl 1 Income: 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"Lvl 2 Income: 50 → <font color=\"rgb(100,255,100)\">60</font>",
							"Lvl 3 Income: 50 → <font color=\"rgb(100,255,100)\">60</font>",
							"Lvl 5 Income: 250 → <font color=\"rgb(255,100,100)\">225</font>",
							"Lvl 1 Cooldown: 0.7s → <font color=\"rgb(100,255,100)\">0.75s</font>",
							"Lvl 2 Cooldown: 0.7s → <font color=\"rgb(100,255,100)\">0.75s</font>",
							"Lvl 3 Cooldown: 0.7s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"Lvl 4 Cooldown: 0.3s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"Lvl 5 Cooldown: 0.2s → <font color=\"rgb(100,255,100)\">0.25s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Trapper",
						Points = {
							"Lvl 2 Landmine Damage: 60 → <font color=\"rgb(255,100,100)\">50</font>",
							"Lvl 3 Max Traps: 8 → <font color=\"rgb(255,100,100)\">7</font>",
							"Lvl 3 Spike Trap Damage: 25 → <font color=\"rgb(100,255,100)\">40</font>",
							"Lvl 3 Spike Trap Cooldown: 7.5s → <font color=\"rgb(255,100,100)\">5s</font>",
							"Lvl 3 Spike Trap Health: 200 → <font color=\"rgb(100,255,100)\">280</font>",
							"Lvl 4 Max Traps: 10 → <font color=\"rgb(255,100,100)\">9</font>",
							"Lvl 4 Spike Trap Damage: 40 → <font color=\"rgb(100,255,100)\">60</font>",
							"Lvl 4 Spike Trap Cooldown: 6s → <font color=\"rgb(255,100,100)\">4.5s</font>",
							"Lvl 4 Spike Trap Health: 450 → <font color=\"rgb(100,255,100)\">600</font>",
							"Lvl 4 Landmine Cooldown: 2s → <font color=\"rgb(100,255,100)\">2.5s</font>",
							"Lvl 4 Landmine Explosive Radius: 7 → <font color=\"rgb(255,100,100)\">6</font>",
							"Lvl 4 Beartrap Damage: 300 → <font color=\"rgb(100,255,100)\">350</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mortar",
						Points = {
							"Lvl 3 Damage: 60 → <font color=\"rgb(255,100,100)\">55</font>",
							"Lvl 4 Damage: 120 → <font color=\"rgb(255,100,100)\">100</font>",
							"Lvl 5 Damage: 200 → <font color=\"rgb(255,100,100)\">150</font>",
							"Lvl 5 Explosion Radius: 10 → <font color=\"rgb(255,100,100)\">9</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Gatling Gun",
						Points = {
							"Lvl 0 Cost: 5750 → <font color=\"rgb(255,100,100)\">5250</font>",
							"Lvl 2 Cost: 7250 → <font color=\"rgb(100,255,100)\">7500</font>",
							"Lvl 3 Cost: 17500 → <font color=\"rgb(255,100,100)\">15000</font>",
							"Lvl 4 Cost: 35000 → <font color=\"rgb(255,100,100)\">32500</font>",
							"Lvl 5 Cost: 60000 → <font color=\"rgb(255,100,100)\">50000</font>",
							"Lvl 2 Damage: 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"Lvl 3 Damage: 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 6 Damage: 75 → <font color=\"rgb(100,255,100)\">85</font>"
						}
					}
				}
			}
		}
	}
}