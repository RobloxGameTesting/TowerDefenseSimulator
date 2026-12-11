local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 3 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
end

local function changeLine(p, p2, p3, p4)
	return `<b>{p}:</b> <font color="{p4}">{p2} -> {p3}</font>`
end

local function statLine(p, p2)
	return `<b>{p}:</b> {p2}`
end

local function itemChange(name, displayName, changes, skin, value, icon, minimize)
	return {
		Type = "ItemChange",
		Props = {
			Minimize = minimize,
			Item = {
				Type = value or "tower",
				Name = name,
				Skin = skin,
				DisplayName = displayName,
				Icon = icon
			},
			Changes = changes
		}
	}
end

return {
	UpdateName = "Story Mode",
	ImageId = 106097512978206,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Story Mode Introduced",
						HeaderSubject = "Introducing Story Mode! We’re really excited to debut this to you all. Follow Commander and his crew as they navigate through the Tower Defense Simulator story. This is our first installment and its intention is to be a vehicle to introduce new players, and satisfy veteran fan’s desire for more story.",
						Points = {
							"In this first installment of Chapter 1, you’ll navigate 4 missions, one of which is a brand new map — which you can see below.",
							imageLabel(nil, 102449024933785), -- inferred equivalent call
							"Next Friday, we’ll drop the next installment: Missions 5 - 8 for you and your friends to venture through. We’re eager to see the loadouts and memories you all create in this mode, and you can expect news on Chapter 2 when that time comes."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "New Matchmaking UI",
						HeaderSubject = "We’ve introduced new Matchmaking UI to improve navigation and make queueing into your favorite game modes better. You can expect to see all modes displayed here, including the brand new Story Mode!",
						Points = { imageLabel(nil, 86051591831171) } -- inferred equivalent call
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "New Lobby",
						HeaderSubject = "With Story Mode, and the updated Matchmaking UI, we felt it was time to give the lobby a much-deserved overhaul. You’ll still see the things you know and love: Leaderboards, event countdown timers, but if you venture around enough… you’ll find some hidden gems.",
						Points = { imageLabel(nil, 117515796310909) } -- inferred equivalent call
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "New weekly cadence",
						HeaderSubject = "We’re excited to share that we’ll be moving to a weekly update schedule.",
						Points = {
							"This means you can expect new content, balance changes, bug fixes, and quality-of-life improvements on a much more consistent basis. While some weeks will naturally be larger than others, our goal is to keep delivering regular updates that continue to improve and expand the game.",
							"We’re looking forward to sharing what’s next and can’t wait for you to see what we have in the weeks ahead."
						}
					}
				}
			}
		},
		{
			Name = "Game Changes:",
			Minimize = 0.765,
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Story Mode includes new dialogue, cutscenes, mission progression, star objectives, suggested towers, first-clear rewards, and party-aware mission access.",
							"The tutorial has been folded into Story Mode as an onboarding chapter with updated prompts, progression, and full tower refunds.",
							"Story Mode triumphs are excluded from standard leaderboard win tracking.",
							"Cutscene and dialogue systems received updates for story sequences, speaker presentation, subtitles, timing, and debugging tools.",
							"Tower information, reward stats, hotbar behavior, objectives, and several lobby HUD elements received UI polish and fixes.",
							"Elementalist, enemy stats, story mission balance, and mission wave cash have received supporting adjustments."
						}
					}
				}
			}
		},
		{
			Name = "Balance Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderSubject = "Operator has received changes to his early to mid-game performance, including a shorter burst cooldown and better cost to DPS ratio across the board. The Shared Optics passive has been moved to level 5 and level 4 has been buffed significantly to compensate.",
						Points = {}
					}
				},
				itemChange("EvolvedOperator", "Operator", {
					{
						Title = "Early Game Changes",
						Lines = {
							"<b>Tower Limit:</b> <font color=\"rgb(255,100,100)\">20 -> 16</font>",
							"<b>Level 0-1 Burst Cooldown:</b> <font color=\"rgb(80,255,130)\">1.5s -> 1.4s</font>",
							"<b>Level 2 Coordination Radius:</b> <font color=\"rgb(80,255,130)\">3.75 -> 4</font>",
							"<b>Level 3 Coordination Radius:</b> <font color=\"rgb(80,255,130)\">3.75 -> 4</font>"
						}
					},
					{
						Title = "Level 4-6 Changes",
						Lines = {
							"<b>Level 4 Cost:</b> <font color=\"rgb(80,255,130)\">$2,575 -> $1,950</font>",
							"<b>Level 4 Damage:</b> <font color=\"rgb(80,255,130)\">5 -> 6</font>",
							"<b>Shared Optics:</b> Moved from Level 4 to Level 5",
							"<b>Level 5 Cooldown:</b> <font color=\"rgb(80,255,130)\">0.17 -> 0.16</font>",
							"<b>Level 6 Cost:</b> <font color=\"rgb(255,100,100)\">$4,250 -> $7,000</font>",
							"<b>Level 6 Damage:</b> <font color=\"rgb(80,255,130)\">6 -> 10</font>",
							"<b>Level 6 Cooldown:</b> <font color=\"rgb(255,100,100)\">0.13 -> 0.16</font>"
						}
					}
				})
			}
		}
	}
}