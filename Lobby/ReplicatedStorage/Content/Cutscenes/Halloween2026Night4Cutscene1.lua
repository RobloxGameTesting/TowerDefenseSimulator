local CutsceneConfig = require(game.ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "N4C1_STAGING",
	PackageId = 94857681941838,
	VisualFrameRate = 30,
	MusicId = "rbxassetid://70386633015016",
	AspectRatio = 7 / 3,
	Subtitles = {
		{
			delay = 11.5,
			text = "WAIT, CEASE FIRE!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2
		},
		{
			delay = 1.155317,
			text = "Jane.. is that... you?",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.308055
		},
		{
			delay = 0.171794,
			text = "Oh that's sweet. Don't wanna hurt your friend?",
			speaker = CutsceneConfig.Speaker.Umbra,
			lifetime = 5.722048
		},
		{
			delay = 10.100912,
			text = "UMBRA!!!",
			speaker = CutsceneConfig.Speaker.Penumbras,
			lifetime = 1.961017
		},
		{ delay = 0, text = "Hm?", speaker = CutsceneConfig.Speaker.Umbra, lifetime = 1.152965 },
		{
			delay = 4.749631,
			text = "After hundreds of years, it seems you've forgotten your place beside me.",
			speaker = CutsceneConfig.Speaker.Umbra,
			lifetime = 6.377023
		},
		{
			delay = 0,
			text = "Now you can die along with the rest.",
			speaker = CutsceneConfig.Speaker.Umbra,
			lifetime = 3.34812
		}
	}
}