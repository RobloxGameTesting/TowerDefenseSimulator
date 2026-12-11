local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "NEWCUTSCENE3FRAMING",
	PackageId = 82853917722920,
	MusicId = "rbxassetid://87302598135761",
	AspectRatio = 7 / 3,
	Subtitles = {
		{
			delay = 4.9,
			text = "Devensive positions!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.68
		},
		{
			text = "Hey, Soldier. I need you here, now!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.72
		},
		{
			delay = 8.46,
			text = "Ok, raise the platform.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.05
		},
		{ text = "Raising it now.", speaker = CutsceneConfig.Speaker.ProfessorV, lifetime = 0.97 },
		{
			delay = 7.23,
			text = "We need to wait for Demo and Hops.",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 1.82
		},
		{
			delay = 0.35,
			text = "We can't wait, theres just too many zombies.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.94
		},
		{
			text = "They'll have to fight their own way out.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.61
		},
		{
			delay = 0.66,
			text = "I hope you're right.",
			speaker = CutsceneConfig.Speaker.Soldier,
			lifetime = 1.28
		}
	}
}