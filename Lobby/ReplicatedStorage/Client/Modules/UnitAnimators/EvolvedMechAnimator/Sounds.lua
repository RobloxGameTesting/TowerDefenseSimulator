local emitter = {
	RollOffMaxDistance = 500,
	RollOffMinDistance = 10,
	RollOffMode = Enum.RollOffMode.Linear
}

local default = {}
default.Mech1 = {
	Fire = { id = 77966825082742, volume = 0.5 },
	RocketFire = { id = 123729131604135, volume = 0.5 },
	RocketExplosion = { id = 115285242752123, volume = 0.5 },
	Footstep = { id = 123144661781614, volume = 0.5 },
	Death = { id = 75924835514434, volume = 1 }
}

default.Mech2 = default.Mech1
default.Mech3 = default.Mech1

default.Mech4 = table.clone(default.Mech1)
default.Mech4.Fire = { id = 129181093996655, looped = true, volume = 0.35 }

default.Mech5 = {
	Fire = { id = 77966825082742, volume = 0.5 },
	RocketFire = { id = 123729131604135, volume = 0.5 },
	RocketExplosion = { id = 115285242752123, volume = 0.5 },
	ShieldBash = { id = 110672265924830, volume = 0.5 },
	Footstep = { id = 123144661781614, volume = 0.5 },
	ThrowGrenade = { id = 131474312133260, volume = 0.5 },
	SupportGrenadeExplosion = { id = 116086286879383, volume = 0.5 },
	LandingImpact = { id = 130472450898349, volume = 1 },
	MAD_Intro = { id = 109014235469302, volume = 1, emitter = emitter },
	MAD_Explosion = { id = 102892658421619, volume = 1, emitter = emitter }
}

return { Default = default }