local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "🛠️ Bug Fixes & Improvements",
	ImageId = 138348767066618,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "🌉 Reworked Map: Dusty Bridge",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 98829560713320
								})
							end }
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "💻 Reworked End-Game Screen",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 128746889887664
								})
							end }
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Coming Soon 🔥",
						Points = {
							"🖥️ New Shop & Inventory UI",
							"⚒️ Toggleable game modifiers!",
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
							"Tutorial has been cut in half (6 → <font color=\"rgb(255,100,100)\">3 waves</font>) to shorten the onboarding\n for new players.",
							"Mission quests have been adjusted to remove coin rewards but\n also reduce the cost to purchase the quests as well",
							"Fixed issues with the \"Raft Wars\" mission quest not tracking progress",
							"Fixed an issue with tower targetting where towers like\nnecromancer would not track all targets",
							"Fixed an issue with medic causing the game to error out upon restarting",
							"Fixed an issue with the Polluted Wasteland mission not correctly \ntracking progress",
							"Updated battle-pass to hide the banner once the battlepass is over",
							"Updated restart timers to utilize a ready vote over a 120s countdown"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Assassin",
						Points = {
							"Lvl 0 Cooldown: 0.6 → <font color=\"rgb(100,255,100)\">0.65</font>",
							"Lvl 2 Cost: 950 → <font color=\"rgb(100,255,100)\">1000</font>",
							"Lvl 2 Damage: 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"Lvl 2 Cooldown: 0.5 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"Lvl 2 Whirlwind Damage: 10 → <font color=\"rgb(255,100,100)\">6</font>",
							"Lvl 3 Damage: 25 → <font color=\"rgb(255,100,100)\">24</font>",
							"Lvl 3 Cooldown: 0.5 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"Lvl 3 Cost: 2350 → <font color=\"rgb(100,255,100)\">2750</font>",
							"Lvl 3 Whirlwind Damage: 25 → <font color=\"rgb(255,100,100)\">18</font>",
							"Lvl 4 Damage: 50 → <font color=\"rgb(255,100,100)\">40</font>",
							"Lvl 4 Cooldown: 0.4 → <font color=\"rgb(100,255,100)\">0.5</font>",
							"Lvl 4 Whirlwind Damage: 50 → <font color=\"rgb(255,100,100)\">30</font>",
							"Lvl 4 Knife Damage Threshold: 400 → <font color=\"rgb(100,255,100)\">500</font>",
							"Lvl 4 Knife Damage: 100 → <font color=\"rgb(255,100,100)\">60</font>",
							"Lvl 4 Cost: 7250 → <font color=\"rgb(100,255,100)\">7600</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Commando",
						Points = {
							"Removed Burst Functionality",
							"Lvl 0 Cooldown: 0.5 → <font color=\"rgb(255,100,100)\">0.2</font>",
							"Lvl 1 Cooldown: 0.5 → <font color=\"rgb(255,100,100)\">0.15</font>",
							"Lvl 2 Cooldown: 0.5 → <font color=\"rgb(255,100,100)\">0.15</font>",
							"Lvl 3 Cooldown: 0.35 → <font color=\"rgb(255,100,100)\">0.13</font>",
							"Lvl 4 Cooldown: 0.3 → <font color=\"rgb(255,100,100)\">0.13</font>",
							"Lvl 0 Range: 12 → <font color=\"rgb(100,255,100)\">13</font>",
							"Lvl 1 Range: 12 → <font color=\"rgb(100,255,100)\">13</font>",
							"Lvl 2 Range: 13.5 → <font color=\"rgb(100,255,100)\">14.5</font>",
							"Lvl 3 Range: 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 0 Damage: 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"Lvl 1 Damage: 8 → <font color=\"rgb(255,100,100)\">5</font>",
							"Lvl 2 Damage: 12 → <font color=\"rgb(255,100,100)\">8</font>",
							"Lvl 4 Damage: 20 → <font color=\"rgb(100,255,100)\">24</font>",
							"Lvl 0 Reload Time 2.5s → <font color=\"rgb(100,255,100)\">3s</font>",
							"Lvl 1 Reload Time 2.5s → <font color=\"rgb(255,100,100)\">2s</font>",
							"Lvl 4 Cost: 20000 → <font color=\"rgb(255,100,100)\">18000</font>",
							"Flying is Acquired at level 0",
							"Lvl 3 Missile Damage 150 → <font color=\"rgb(255,100,100)\">100</font>",
							"Lvl 4 Missile Damage 200 → <font color=\"rgb(255,100,100)\">125</font>",
							"Lvl 3 Missile Stun Time: 1.5s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"Lvl 4 Missile Stun Time: 2s → <font color=\"rgb(255,100,100)\">1s</font>",
							"Lvl 3 Missile Expire Time 60s → <font color=\"rgb(100,255,100)\">360s</font>",
							"Lvl 4 Missile Expire Time: 60s → <font color=\"rgb(100,255,100)\">360s</font>",
							"Lvl 3 Pierce: 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"Lvl 4 Pierce: 3 → <font color=\"rgb(255,100,100)\">2</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Engineer",
						Points = {
							"Lvl 0 Cost: 750 → <font color=\"rgb(255,100,100)\">600</font>",
							"Lvl 1 Cost: 250 → <font color=\"rgb(100,255,100)\">350</font>",
							"Lvl 2 Cost: 400 → <font color=\"rgb(100,255,100)\">550</font>",
							"Lvl 3 Cost: 1800 → <font color=\"rgb(100,255,100)\">2250</font>",
							"Lvl 4 Cost: 3000 → <font color=\"rgb(100,255,100)\">4750</font>",
							"Lvl 5 Cost: 12500 → <font color=\"rgb(100,255,100)\">13500</font>",
							"Lvl 1 Cooldown: 1.2 → <font color=\"rgb(255,100,100)\">1.0</font>",
							"Lvl 2 Cooldown: 1.2 → <font color=\"rgb(255,100,100)\">1.0</font>",
							"Lvl 3 Cooldown: 1.2 → <font color=\"rgb(255,100,100)\">1.0</font>",
							"Lvl 1 Range: 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"Lvl 2 Range: 17 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 3 Range: 17 → <font color=\"rgb(100,255,100)\">18</font>",
							"Lvl 4 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 5 Range: 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"Lvl 6 Range: 20 → <font color=\"rgb(100,255,100)\">22.5</font>",
							"Lvl 2 Damage: 6 → <font color=\"rgb(100,255,100)\">10</font>",
							"Lvl 3 Damage: 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"Lvl 4 Damage: 18 → <font color=\"rgb(100,255,100)\">30</font>",
							"Lvl 5 Damage: 30 → <font color=\"rgb(100,255,100)\">60</font>",
							"Lvl 6 Damage: 50 → <font color=\"rgb(100,255,100)\">85</font>",
							"Lvl 2 Max Units: 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"Lvl 4 Buildzone: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 5 Buildzone: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 6 Buildzone: 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"Lvl 0 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 1 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 2 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 3 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 4 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 5 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 6 Deadzone: 1 → <font color=\"rgb(100,255,100)\">1.5</font>",
							"Lvl 0 Sentry Scrap Cost: 16 → <font color=\"rgb(255,100,100)\">8</font>",
							"Lvl 1 Sentry Scrap Cost: 16 → <font color=\"rgb(255,100,100)\">8</font>",
							"Lvl 2 Sentry Scrap Cost: 16 → <font color=\"rgb(255,100,100)\">8</font>",
							"Lvl 3 Sentry Scrap Cost: 36 → <font color=\"rgb(100,255,100)\">45</font>",
							"Lvl 4 Sentry Scrap Cost: 36 → <font color=\"rgb(100,255,100)\">45</font>",
							"Lvl 5 Sentry Scrap Cost: 140 → <font color=\"rgb(100,255,100)\">180</font>",
							"Lvl 6 Sentry Scrap Cost: 250 → <font color=\"rgb(100,255,100)\">340</font>",
							"Lvl 0 Sentry Cooldown: 0.45 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"Lvl 1 Sentry Cooldown: 0.45 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"Lvl 2 Sentry Cooldown: 0.45 → <font color=\"rgb(100,255,100)\">0.6</font>",
							"Lvl 3 Sentry Cooldown: 0.3 → <font color=\"rgb(255,100,100)\">0.25</font>",
							"Lvl 4 Sentry Cooldown: 0.3 → <font color=\"rgb(255,100,100)\">0.25</font>",
							"Lvl 5 Sentry Cooldown: 0.16 → <font color=\"rgb(255,100,100)\">0.1</font>",
							"Lvl 6 Sentry Scrap Cost: 0.12 → <font color=\"rgb(255,100,100)\">0.1</font>",
							"Lvl 5 Sentry Damage: 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 6 Sentry Damage: 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Lvl 6 Sentry Missile Damage: 35 → <font color=\"rgb(100,255,100)\">70</font>",
							"Lvl 6 Sentry Health: 250 → <font color=\"rgb(100,255,100)\">300</font>"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						SubjectName = "Mission Quests",
						Points = {
							"Abyssal Bruiser Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Back From Infernal Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"You're Begin Recorded Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"Chance of Drizzle Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"A Cold Tyrant Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"Condemned Vigilante Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Corrupted Touch Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Dark Harvest Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Dark Radiance Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Ducky Went Down to Georgia Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Eagle Screech Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Enemy of Redcliff Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Fallen Angel Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"For the Commander Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Forbidden Magic Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Frozen Impact Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Hazardous Haste Quest Cost: 1500 → <font color=\"rgb(255,100,100)\">1000 Coins</font>",
							"Heart Smasher Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Heartbreaker Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Joker of Hearts Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Korblox Beatdown Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Love Launcher Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"Mysterious Drifter Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Happy New Years Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Nuclear Winter Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Oppressive Bombardment Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Pls Defense Simulator Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Raft Wars Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Rise for the Pledge Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Romantic Reaper Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Shadowforge Tinkerer Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Suppressing Fire Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"T.D.S Commandos Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Tech Tactician Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"The Little Medic Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Undead Soldier Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"The Underworld Dreg Quest Cost: 800 → <font color=\"rgb(255,100,100)\">525 Coins</font>",
							"Underworld Warden Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Unyielding Shooter Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>",
							"Place Farm, Live Better Quest Cost: 1000 → <font color=\"rgb(255,100,100)\">650 Coins</font>",
							"Wednesday the 30th Quest Cost: 1250 → <font color=\"rgb(255,100,100)\">825 Coins</font>"
						}
					}
				}
			}
		}
	}
}