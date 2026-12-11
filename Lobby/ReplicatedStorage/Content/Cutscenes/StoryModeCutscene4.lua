local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "CUTSCENE4IMPORTTRY8TEST",
	PackageId = 113550013299057,
	MusicId = "rbxassetid://78220663756076",
	AspectRatio = 7 / 3,
	Subtitles = {
		{
			delay = 11.43,
			text = "Turrets online!",
			speaker = CutsceneConfig.Speaker.ProfessorV,
			lifetime = 1.47
		},
		{
			delay = 0.19,
			text = "GET DOWN!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.43
		},
		{
			delay = 30.41,
			text = "Huh, so that's what it does. Neat!",
			speaker = CutsceneConfig.Speaker.ProfessorV,
			lifetime = 3
		},
		{
			delay = 0.9,
			text = "You guys alright?",
			speaker = CutsceneConfig.Speaker.ProfessorV,
			lifetime = 1.28
		},
		{
			delay = 0.13,
			text = "We need to go back and find-",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.15
		},
		{
			text = "Did anyone else come out of that mine?",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 1.63
		},
		{
			delay = 0.19,
			text = "Woah... What are you-",
			speaker = CutsceneConfig.Speaker.ProfessorV,
			lifetime = 1.07
		},
		{
			text = "Please, PLEASE tell me they made it.",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 2.17
		},
		{ delay = 4.82, text = "No...", speaker = CutsceneConfig.Speaker.Soldier, lifetime = 1.03 },
		{
			delay = 0.59,
			text = "They... Flooded the tunnels.",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 3.62
		},
		{
			text = "We barely made it through.",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 2.19
		},
		{
			text = "The zombies grabbed him and dragged him back in.",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 3.81
		},
		{
			delay = 0.5,
			text = "I- I did everything I could. But it wasn't enough.",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 5.67
		},
		{ text = "I'm sorry.", speaker = CutsceneConfig.Speaker.Demoman, lifetime = 1.69 },
		{
			delay = 6.53,
			text = "Ahh we're just messin' with ya'. Were you about to cry-",
			speaker = CutsceneConfig.Speaker.Hops,
			lifetime = 4.1
		},
		{ text = "Hey easy! His idea!", speaker = CutsceneConfig.Speaker.Demoman, lifetime = 2.53 },
		{
			delay = 2.71,
			text = "I'm keeping this now.",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 1.19
		},
		{
			delay = 0.86,
			text = "You know I had to get you back!",
			speaker = CutsceneConfig.Speaker.Hops,
			lifetime = 1.79
		},
		{
			text = "No! You suck, all of you!",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 2.38
		},
		{
			delay = 1.85,
			text = "Are you guys done?",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.22
		},
		{
			delay = 1.2,
			text = "No, I think we're just getting started.",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 2.61
		},
		{
			delay = 12.09,
			text = "Insubordination, retaliation. Arson, allegedly...",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.88
		},
		{
			text = "Assault on a superior, and a stack of paperwork banning you from every major city.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 5.26
		},
		{
			text = "You've been tossed out of every defensive agency, and now you're here.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.59
		},
		{ text = "So, tell me now...", speaker = CutsceneConfig.Speaker.Commander, lifetime = 1.24 },
		{
			text = "Are we gonna have any problems?",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.68
		}
	}
}