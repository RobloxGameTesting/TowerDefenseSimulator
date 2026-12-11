local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "🚁 Pursuit 🚁",
	ImageId = 133521365788414,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Pursuit Rework 🚁",
						Points = {
							"The long awaited Pursuit rework is finally here!",
							"New active Ability \"Retarget\" select a place on the map for the pursuit to patrol around.",
							"New Movement System",
							"Unlock at level 100 and cost 15k coins or purchase it early with the gamepass!",
							"Final Level includes an alternate upgrade path.",
							"<b><u>Upgrade Option 1:</u></b> Focuses on single target damage with some AOE capabilities.",
							"<b><u>Upgrade Option 2:</u></b> Focuses on AOE damage with some single target capabilities.",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 74004451964368,
									Text = "Multi path!"
								})
							end,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 136024801778870,
									Text = "Move your pursuit around!"
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Black Friday Sale 🛍️",
						Points = {
							"Black Friday Sale is now <font color=\"#fa4848\">live</font>!",
							"All Coins and Gems purchases are <font color=\"#fa4848\">15% off</font>!",
							"VIP is <font color=\"#fa4848\">20% off</font>!",
							"Hexscape Battle Pass Ranks are <font color=\"#fa4848\">25% off</font>!",
							"Hexscape Premium is <font color=\"#fa4848\">40% off</font>!",
							"Sale ends on the 30th of November @ 12:00PM ET"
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
								Name = "Pursuit",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">25% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Commando",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">20% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Harvester",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">20% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Jester",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">20% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Engineer",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">20% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Gatling Gun",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">20% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Hallow Punk",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">35% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Mercenary Base",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">25% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Cowboy",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">35% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Turret",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">25% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">25% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Mortar",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">25% OFF</font>"
							},
							{
								Type = "tower",
								Name = "Warden",
								Skin = "Default",
								Details = "<font color=\"#fa4848\">40% OFF</font>"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Pyromancer Plushie 🔥",
						Points = {
							"New Pyromancer Plushie will launch on the 29th of November @ 12:00AM ET!",
							"<font color=\"#fa4848\">Limited Time</font> only!",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 105899268156222,
									Text = "Plushie & Pin!"
								})
							end
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Pyromancer",
								Skin = "Plushie",
								Details = "Plushie"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🛠️ Game Changes 🛠️",
						Points = { "Fixed ability sorting" }
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Coming Up 🔥",
						Points = {
							"Molten Rework (Next week??)",
							"Operation I.C.E. ❄️",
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
					Type = "ItemChange",
					Props = {
						SubjectName = "Shotgunner",
						Points = {
							"Lvl 0 Spread: 60 → <font color=\"rgb(255,100,100)\">55</font>",
							"Lvl 1 Spread: 60 → <font color=\"rgb(255,100,100)\">55</font>",
							"Lvl 2 Spread: 50 → <font color=\"rgb(255,100,100)\">45</font>",
							"Lvl 3 Spread: 50 → <font color=\"rgb(255,100,100)\">45</font>",
							"Lvl 0 Range: 7 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"Lvl 1 Range: 7 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"Lvl 0 Cost: 1.85 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 1 Cost: 1.55 → <font color=\"rgb(255,100,100)\">1.25</font>",
							"Lvl 2 Cost: 1.55 → <font color=\"rgb(255,100,100)\">1.25</font>",
							"Lvl 3 Cost: 1.25 → <font color=\"rgb(255,100,100)\">1.1</font>",
							"Lvl 3 Cost: 1 → <font color=\"rgb(255,100,100)\">0.9</font>",
							"Lvl 4 Shot Size: 11 → <font color=\"rgb(255,100,100)\">10 Pellets</font>",
							"Lvl 4 Cost: 8200 → <font color=\"rgb(255,100,100)\">6000</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Commando",
						Points = {
							"Lvl 1 Pierce: 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"Lvl 2 Pierce: 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"Lvl 3 Pierce: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 4 Pierce: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 2 Damage: 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"Lvl 4 Damage: 16 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 3 Missile Damage: 125 → <font color=\"rgb(100,255,100)\">150</font>",
							"Lvl 4 Missile Damage: 175 → <font color=\"rgb(100,255,100)\">200</font>",
							"Lvl 3 Missile Stun Time: 1.25 → <font color=\"rgb(100,255,100)\">1.50</font>",
							"Lvl 4 Missile Stun Time: 1.75 → <font color=\"rgb(100,255,100)\">2.00</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Gatling Gun",
						Points = {
							"Lvl 0 Cost: 5000 → <font color=\"rgb(100,255,100)\">5750</font>",
							"Lvl 2 Cost: 8250 → <font color=\"rgb(255,100,100)\">7250</font>",
							"Lvl 6 Cost: 100000 → <font color=\"rgb(100,255,100)\">115000</font>",
							"Lvl 3 Cooldown: 0.12 → <font color=\"rgb(100,255,100)\">0.13</font>",
							"Lvl 0 Damage: 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"Lvl 2 Damage: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Lvl 3 Damage: 18 → <font color=\"rgb(255,100,100)\">14</font>",
							"Lvl 4 Damage: 28 → <font color=\"rgb(255,100,100)\">20</font>",
							"Lvl 5 Damage: 55 → <font color=\"rgb(255,100,100)\">38</font>",
							"Lvl 6 Damage: 100 → <font color=\"rgb(255,100,100)\">65</font>",
							"Lvl 0 Range Angle: 45 → <font color=\"rgb(255,100,100)\">30</font>",
							"Lvl 1 Range Angle: 45 → <font color=\"rgb(255,100,100)\">30</font>",
							"Lvl 2 Range Angle: 45 → <font color=\"rgb(255,100,100)\">35</font>",
							"Lvl 3 Range Angle: 60 → <font color=\"rgb(255,100,100)\">40</font>",
							"Lvl 4 Range Angle: 60 → <font color=\"rgb(255,100,100)\">45</font>",
							"Lvl 5 Range Angle: 75 → <font color=\"rgb(255,100,100)\">50</font>",
							"Lvl 6 Range Angle: 75 → <font color=\"rgb(255,100,100)\">60</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base",
						Points = {
							"Lvl 0 Cost: 1200 → <font color=\"rgb(100,255,100)\">2000</font>",
							"Lvl 2 Cost: 2200 → <font color=\"rgb(255,100,100)\">2000</font>",
							"Lvl 4 Cost: 12500 → <font color=\"rgb(255,100,100)\">10000</font>",
							"Air-Drop Cooldown: 60 → <font color=\"rgb(100,255,100)\">75</font>",
							"Grenadier now unlocks on level 1",
							"2nd Unit Queue unlocks on level 2",
							"Lvl 0: Rifleman Spawn time (37.5 → <font color=\"rgb(100,255,100)\">45 Seconds</font>)",
							"Lvl 3: Rifleman Spawn time (32.5 → <font color=\"rgb(100,255,100)\">40 Seconds</font>)",
							"Lvl 6: Rifleman Spawn time (27.5 → <font color=\"rgb(100,255,100)\">35 Seconds</font>)",
							"Lvl 1: Grenadier Spawn time (45 → <font color=\"rgb(255,100,100)\">40 Seconds</font>)",
							"Lvl 6: Grenadier Spawn time (37.5 → <font color=\"rgb(100,255,100)\">40 Seconds</font>)",
							"Lvl 4: Riot Guard Spawn time (60 → <font color=\"rgb(255,100,100)\">50 Seconds</font>)",
							"Lvl 5: Field Medic Spawn time (37.5 → <font color=\"rgb(255,100,100)\">35 Seconds</font>)",
							"Lvl 6: Field Medic Spawn time (32.5 → <font color=\"rgb(255,100,100)\">30 Seconds</font>)"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base (Rifleman)",
						Points = {
							"Lvl 0 Health: 35 → <font color=\"rgb(100,255,100)\">40</font>",
							"Lvl 6 Health: 195 → <font color=\"rgb(100,255,100)\">250</font>",
							"Lvl 0 Damage: 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"Lvl 3 Damage: 9 → <font color=\"rgb(100,255,100)\">12</font>",
							"Lvl 6 Damage: 12 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 0 Burst: 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"Lvl 3 Burst: 7 → <font color=\"rgb(100,255,100)\">8</font>",
							"Lvl 6 Burst: 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 0 Burst Cooldown: 1.25 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 3 Burst Cooldown: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 6 Burst Cooldown: 0.75 → <font color=\"rgb(100,255,100)\">1</font>",
							"Lvl 6 Range: 26 → <font color=\"rgb(100,255,100)\">28</font>",
							"Lifespan: 150 → <font color=\"rgb(100,255,100)\">240</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base (Grenadier)",
						Points = {
							"Lvl 1 Health: 45 → <font color=\"rgb(100,255,100)\">50</font>",
							"Lvl 3 Health: 120 → <font color=\"rgb(100,255,100)\">125</font>",
							"Lvl 6 Health: 260 → <font color=\"rgb(100,255,100)\">300</font>",
							"Lvl 1 Range: 17 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 3 Range: 17 → <font color=\"rgb(100,255,100)\">19</font>",
							"Lvl 6 Range: 19 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 1 Damage: 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"Lvl 3 Damage: 50 → <font color=\"rgb(100,255,100)\">65</font>",
							"Lvl 6 Damage: 60 → <font color=\"rgb(100,255,100)\">100</font>",
							"Lvl 1 Cooldown: 2 → <font color=\"rgb(255,100,100)\">1.75</font>",
							"Lvl 3 Cooldown: 1.75 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"Lvl 6 Cooldown: 60 → <font color=\"rgb(100,255,100)\">100</font>",
							"Lvl 1 Explosion Radius: 3.5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 3 Explosion Radius: 5 → <font color=\"rgb(255,100,100)\">4.5</font>",
							"Lvl 6 Explosion Radius: 6 → <font color=\"rgb(255,100,100)\">4.5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base (Riot Guard)",
						Points = {
							"Lvl 4 Health: 1000 → <font color=\"rgb(100,255,100)\">1200</font>",
							"Lvl 6 Health: 2000 → <font color=\"rgb(100,255,100)\">2500</font>",
							"Lvl 4 Damage: 20 → <font color=\"rgb(100,255,100)\">50</font>",
							"Lvl 6 Damage: 30 → <font color=\"rgb(100,255,100)\">50</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base (Field Medic)",
						Points = {
							"Lvl 4 Health: 400 → <font color=\"rgb(255,100,100)\">300</font>",
							"Lvl 4 Range: 25 → <font color=\"rgb(100,255,100)\">30</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Pursuit",
						Points = {
							"Flying Detection Unlocked at level 0",
							"Lead Detection Unlocked at level 1",
							"Hidden Detection Unlocked at Level 6 (Path A)",
							"Lvl 0 Cost: 3000",
							"Lvl 1 Cost: 1200",
							"Lvl 2 Cost: 1850",
							"Lvl 3 Cost: 4750",
							"Lvl 4(A) Cost: 17500",
							"Lvl 4(B) Cost: 13500",
							"Lvl 5(A) Cost: 35000",
							"Lvl 5(B) Cost: 40000",
							"Lvl 0 Damage: 6",
							"Lvl 1 Damage: 8",
							"Lvl 2 Damage: 10",
							"Lvl 3 Damage: 10",
							"Lvl 4(A) Damage: 10",
							"Lvl 4(B) Damage: 10",
							"Lvl 5(A) Damage: 28",
							"Lvl 5(B) Damage: 20",
							"Lvl 0 Cooldown: 0.25",
							"Lvl 1 Cooldown: 0.25",
							"Lvl 2 Cooldown: 0.25",
							"Lvl 3 Cooldown: 0.25",
							"Lvl 4(A) Cooldown: 0.1",
							"Lvl 4(B) Cooldown: 0.2",
							"Lvl 5(A) Cooldown: 0.085",
							"Lvl 5(B) Cooldown: 0.2",
							"Lvl 0 Range: 8",
							"Lvl 1 Range: 8",
							"Lvl 2 Range: 9.5",
							"Lvl 3 Range: 10.5",
							"Lvl 4(A) Range: 10.5",
							"Lvl 4(B) Range: 10.5",
							"Lvl 5(A) Range: 12",
							"Lvl 5(B) Range: 10.5",
							"Lvl 0 Max Ammo: 35",
							"Lvl 1 Max Ammo: 35",
							"Lvl 2 Max Ammo: 35",
							"Lvl 3 Max Ammo: 75",
							"Lvl 4(A) Max Ammo: 150",
							"Lvl 4(B) Max Ammo: 75",
							"Lvl 5(A) Max Ammo: 200",
							"Lvl 5(B) Max Ammo: 75",
							"Lvl 0 Reload Time: 3",
							"Lvl 1 Reload Time: 3",
							"Lvl 2 Reload Time: 3",
							"Lvl 3 Reload Time: 2.5",
							"Lvl 4(A) Reload Time: 2.25",
							"Lvl 4(B) Reload Time: 2.25",
							"Lvl 5(A) Reload Time: 1.75",
							"Lvl 5(B) Reload Time: 2.25",
							"Missiles unlocked at level 3",
							"Lvl 3 Missile Damage: 35",
							"Lvl 4(A) Missile Damage: 35",
							"Lvl 4(B) Missile Damage: 45",
							"Lvl 5(A) Missile Damage: 35",
							"Lvl 5(B) Missile Damage: 60",
							"Lvl 3 Missile Burst: 2",
							"Lvl 4(A) Missile Burst: 4",
							"Lvl 4(B) Missile Burst: 6",
							"Lvl 5(A) Missile Burst: 4",
							"Lvl 5(B) Missile Burst: 8",
							"Lvl 3 Missile Cooldown: 7",
							"Lvl 4(A) Missile Cooldown: 6",
							"Lvl 4(B) Missile Cooldown: 5",
							"Lvl 5(A) Missile Cooldown: 6",
							"Lvl 5(B) Missile Cooldown: 3.5",
							"Lvl 3 Explosion Radius: 3",
							"Lvl 4(A) Explosion Radius: 3",
							"Lvl 4(B) Explosion Radius: 5",
							"Lvl 5(A) Explosion Radius: 4",
							"Lvl 5(B) Explosion Radius: 6",
							"Retarget cooldown: 20 seconds",
							"Lvl 0 Patrol Range: 14",
							"Lvl 1 Patrol Range: 14",
							"Lvl 2 Patrol Range: 16",
							"Lvl 3 Patrol Range: 16",
							"Lvl 4(A) Patrol Range: 18.5",
							"Lvl 4(B) Patrol Range: 17.5",
							"Lvl 5(A) Patrol Range: 21",
							"Lvl 5(B) Patrol Range: 19.5"
						}
					}
				}
			}
		}
	}
}