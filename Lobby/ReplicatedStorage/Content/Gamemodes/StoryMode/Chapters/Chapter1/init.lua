local dateTime = DateTime.fromUniversalTime(2026, 8, 7, 16, 0, 0)

local Mission1 = require(script.Mission1)
local missions = { Mission1(), nil, nil, nil, nil, nil, nil, nil }
local Mission2 = require(script.Mission2)
missions[2] = Mission2()
local Mission3 = require(script.Mission3)
missions[3] = Mission3()
local Mission4 = require(script.Mission4)
missions[4] = Mission4()
local Mission5 = require(script.Mission5)
missions[5] = Mission5(dateTime)
local Mission6 = require(script.Mission6)
missions[6] = Mission6(dateTime)
local Mission7 = require(script.Mission7)
missions[7] = Mission7(dateTime)
local Mission8 = require(script.Mission8)
missions[8] = Mission8(dateTime)
return {
	Image = 102445581890397,
	Title = "TDS: Origins",
	Description = "Do we even need this?",
	Missions = missions,
	Cutscenes = {
		{
			Title = "The Beginning",
			Image = 125722495262868,
			AfterMission = 0,
			BeforeMission = 1,
			UnlockOnMissionStart = true,
			CutsceneName = "StoryModeCutscene1"
		},
		{
			Title = "A Growing Threat",
			Image = 123451400919779,
			AfterMission = 4,
			CutsceneName = "StoryModeCutscene2"
		},
		{
			Title = "The Final Approach",
			Image = 109567720364830,
			AfterMission = 7,
			CutsceneName = "StoryModeCutscene3"
		},
		{
			Title = "Aftermath",
			Image = 79126131154643,
			AfterMission = 8,
			CutsceneName = "StoryModeCutscene4"
		}
	}
}