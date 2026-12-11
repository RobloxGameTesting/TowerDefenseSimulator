local Mission1 = require(script.Mission1)
local Mission2 = require(script.Mission2)
local Mission3 = require(script.Mission3)
local Mission4 = require(script.Mission4)
return {
	Image = 16494074891,
	MaxPlayers = 1,
	Title = "TDS: Boot Camp",
	Description = "Train under Commander, master your first towers, and survive the day boot camp becomes a battlefield.",
	Missions = { Mission1, Mission2, Mission3, Mission4 },
	Cutscenes = {
		{
			Title = "Welcome Recruit",
			Image = 127998628320707,
			AfterMission = 0,
			CutsceneName = "StoryModeTutorialIntro",
			TutorialIntro = true
		}
	}
}