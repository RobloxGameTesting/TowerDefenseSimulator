local emitter = {
	RollOffMaxDistance = 500,
	RollOffMinDistance = 10,
	RollOffMode = Enum.RollOffMode.Linear
}

local emitter2 = {
	RollOffMaxDistance = 1000,
	RollOffMinDistance = 10,
	RollOffMode = Enum.RollOffMode.Linear
}

local emitter3 = {
	RollOffMaxDistance = 1000,
	RollOffMinDistance = 250,
	RollOffMode = Enum.RollOffMode.Linear
}

return {
	BOF = {
		Default = {
			Fire = { id = 90503980642561, volume = 0.25, looped = true, emitter = emitter2 },
			RocketFire = { id = 102789565968656, volume = 0.2, emitter = emitter2 },
			LaserCharge = { id = 80736974134507, volume = 0.5, emitter = emitter3 },
			LaserShoot = { id = 112512206672386, volume = 1, emitter = emitter3 },
			LaserLoop = { id = 101569741865478, volume = 0.5, looped = true, emitter = emitter3 },
			LaserOutro = { id = 115554120279577, volume = 1, emitter = emitter3 },
			FlyLoop = { id = 92944719422311, volume = 0.25, looped = true, emitter = emitter3 },
			SpawnIntro = { id = 95802293310718, volume = 1, emitter = emitter3 },
			Outro = { id = 127881397993493, volume = 1, emitter = emitter3 }
		}
	},
	Tower = {
		Default = {
			EmergencyOrder = { id = 114865021804665, volume = 1, emitter = emitter },
			BOF_Call = { id = 71612813812388, volume = 1, emitter = emitter }
		}
	},
	ShockBarrier = {
		Default = {
			Idle = { id = 120254187893867, looped = true, volume = 0.1 },
			Zap = { id = 116363747700933, volume = 0.5 }
		}
	}
}