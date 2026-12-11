local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "CUTSCENE2BRIDGE",
	PackageId = 134689647599998,
	MusicId = "rbxassetid://132708153063508",
	AspectRatio = 7 / 3,
	Subtitles = {
		{
			delay = 3.9,
			text = "We need to go, NOW!",
			speaker = CutsceneConfig.Speaker.Hops,
			lifetime = 1.54
		},
		{
			delay = 8.08,
			text = "The charge is stuck! I need a few more seconds...",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 2.68
		},
		{
			text = "Just go! I'm right behind you!",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 2.12
		},
		{
			delay = 2.67,
			text = "I'M NOT LEAVING YOU BEHIND!",
			speaker = CutsceneConfig.Speaker.Hops,
			lifetime = 1.82
		},
		{
			delay = 7.34,
			text = "MOVE! GET TO THE TUNNELS!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.83
		},
		{
			text = "HEY, WE'RE LEAVING!!!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.51
		},
		{
			delay = 0.16,
			text = "You think setting a bomb is EASY?!?",
			speaker = CutsceneConfig.Speaker.Demoman,
			lifetime = 1.88
		},
		{ text = "DEMO!", speaker = CutsceneConfig.Speaker.Hops, lifetime = 0.8 },
		{ text = "Almost...", speaker = CutsceneConfig.Speaker.Demoman, lifetime = 1.31 },
		{ delay = 0.53, text = "Oh NO!", speaker = CutsceneConfig.Speaker.Demoman, lifetime = 1.22 },
		{ delay = 0.58, text = "RUN!", speaker = CutsceneConfig.Speaker.Demoman, lifetime = 0.84 },
		{ delay = 8.49, text = "NOOO!", speaker = CutsceneConfig.Speaker.Soldier, lifetime = 2.06 }
	}
}