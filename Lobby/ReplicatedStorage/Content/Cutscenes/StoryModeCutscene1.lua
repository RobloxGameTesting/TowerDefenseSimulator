local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)

return {
	Name = "CUTSCENE1ABANDONEDTOWN",
	PackageId = 132594781843093,
	MusicId = "rbxassetid://139140537348412",
	AspectRatio = 7 / 3,
	Subtitles = {
		{
			delay = 7.04,
			text = "Your mission is to find the survivors and bring them back to base.",
			speaker = CutsceneConfig.Speaker.Dispatcher,
			lifetime = 3.46
		},
		{
			text = "Eliminate the zombies as needed. You don't wanna attract anything you can't handle.",
			speaker = CutsceneConfig.Speaker.Dispatcher,
			lifetime = 4
		},
		{
			delay = 2.5,
			text = "This town held out 6 months longer than anyone expected.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.69
		},
		{
			text = "There were only a few hundred ramaining survivors after the evacuation. All of them said the same thing.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.63
		},
		{
			text = "They'd rather take their chances out here, instead of heading to the city",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 3.28
		},
		{
			delay = 0.73,
			text = "Who could blame them? The cities aren't exactly paradise.",
			speaker = CutsceneConfig.Speaker.Sniper,
			lifetime = 3.42
		},
		{
			text = "They're crowded and every day you're fighting for work just to survive",
			speaker = CutsceneConfig.Speaker.Sniper,
			lifetime = 3.74
		},
		{
			text = "The way I see it. These guys just chose a different kind of survival.",
			speaker = CutsceneConfig.Speaker.Sniper,
			lifetime = 3.51
		},
		{
			delay = 6.93,
			text = "We've attracted the horde, they need to be cleared before moving foward.",
			speaker = CutsceneConfig.Speaker.TruckDriver,
			lifetime = 3.29
		},
		{
			delay = 4.07,
			text = "Everybody, gear up. Secure the area and search for survivors.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 4.12
		},
		{
			delay = 0.19,
			text = "Cmon recruit, let's see what you've got.",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 2.08
		},
		{
			delay = 2.77,
			text = "Over there!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 0.99
		},
		{
			delay = 1.98,
			text = "FIRE!!!",
			speaker = CutsceneConfig.Speaker.Commander,
			lifetime = 1.51
		}
	}
}