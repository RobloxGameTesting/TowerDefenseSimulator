local CutsceneConfig = require(game.ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "N1C1_SHORTENED",
	PackageId = 82553924756466,
	VisualFrameRate = 30,
	MusicId = "rbxassetid://75754121770519",
	AspectRatio = 7 / 3,
	Subtitles = {
		{ delay = 8.514142, text = "Where are we?", speaker = "Engineer", lifetime = 2.1366 },
		{
			delay = 0,
			text = "What? You don't remember where you tried to kill me?",
			speaker = "Narrator",
			lifetime = 2.847442
		},
		{ delay = 0, text = "No? Only me?", speaker = "Narrator", lifetime = 1.799976 },
		{
			delay = 0.853437,
			text = "It was so scaryyy...",
			speaker = "Narrator",
			lifetime = 2.40514
		},
		{
			delay = 1.962905,
			text = "That doesn't expl-",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.187053
		},
		{
			delay = 0,
			text = "It's also known as the most dramatic tragedy in history!",
			speaker = "Narrator",
			lifetime = 3.393194
		},
		{
			delay = 0,
			text = "The suffering. The betrayal. It's all so! It's all… so!",
			speaker = "Narrator",
			lifetime = 4.868075
		},
		{ delay = 0.624949, text = "Delicious!", speaker = "Narrator", lifetime = 2.238708 },
		{
			delay = 0.185649,
			text = "Now! Let's get a move on. The animators are holding the writer at gunpoint.",
			speaker = "Narrator",
			lifetime = 4.663064
		},
		{ delay = 3.313199, text = "Who's... There?", speaker = "Penumbras", lifetime = 2.736078 },
		{
			delay = 0.50725,
			text = "Narrator we could really use your help!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.39791
		},
		{ delay = 0.338167, text = "Good luck!!!", speaker = "Narrator", lifetime = 1.660092 }
	}
}