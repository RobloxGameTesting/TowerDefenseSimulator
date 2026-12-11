local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "CUTSCENEINTRODUCTION2",
	PackageId = 128562819551787,
	MusicId = "rbxassetid://92949655287692",
	AspectRatio = 7 / 3,
	Skippable = false,
	WorldOffset = Vector3.new(0, 1024, 0),
	Subtitles = {
		{
			delay = 4.600449,
			text = "Hey, you.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.870304
		},
		{
			text = "You're finally awake.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.363796
		},
		{
			delay = 1.500694,
			text = "As you already know...",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.157678
		},
		{
			text = "There aren't many places left under our control.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.894196
		},
		{
			text = "Everything you see in red are where the zombie infestation had taken over.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.891084
		},
		{
			text = "Only a few major cities, and industrial zone remain. That's it.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.137628
		},
		{
			text = "Your job, is to think stragetically, and guide our team to success.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.705747
		},
		{
			text = "T.D.S. is the foundation of our society's defense system",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.794611
		},
		{
			text = "We are the only thing standing between survival and extinction.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.204019
		},
		{
			text = "Out of every possible candidate, you stood out on top.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.236593
		},
		{
			text = "From here on out, your team's lives will be in your hands.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.358442
		},
		{
			text = "Today, you're going on your first mission with them.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.393222
		},
		{
			text = "Do NOT let the team down.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.358234
		}
	}
}