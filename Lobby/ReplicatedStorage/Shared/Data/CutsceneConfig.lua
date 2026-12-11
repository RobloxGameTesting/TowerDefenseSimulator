local function speaker(name: string, color: Color3) -- 23 equivalent calls inferred from this helper
	return table.freeze({ Name = name, Color = color })
end

local v = {
	DefaultSpeakerColor = Color3.fromRGB(255, 255, 255),
	Speaker = table.freeze({
		Commander = speaker("Commander", Color3.fromRGB(58, 81, 209)), -- inferred equivalent call
		Dispatcher = speaker("Dispatcher", Color3.fromRGB(0, 174, 255)), -- inferred equivalent call
		Sniper = speaker("Sniper", Color3.fromRGB(50, 202, 50)), -- inferred equivalent call
		TruckDriver = speaker("Truck Driver", Color3.fromRGB(255, 215, 0)), -- inferred equivalent call
		Demoman = speaker("Demoman", Color3.fromRGB(183, 65, 14)), -- inferred equivalent call
		Hops = speaker("Hops", Color3.fromRGB(0, 100, 0)), -- inferred equivalent call
		ProfessorV = speaker("Professor V", Color3.fromRGB(170, 32, 255)), -- inferred equivalent call
		Soldier = speaker("Soldier", Color3.fromRGB(44, 101, 29)), -- inferred equivalent call
		["Lord Exo"] = speaker("Lord Exo", Color3.fromRGB(107, 0, 230)), -- inferred equivalent call
		Umbra = speaker("Umbra", Color3.fromRGB(250, 22, 151)), -- inferred equivalent call
		Queen = speaker("Queen", Color3.fromRGB(225, 169, 192)), -- inferred equivalent call
		["Royal Guard"] = speaker("Royal Guard", Color3.fromRGB(204, 184, 122)), -- inferred equivalent call
		["Portal Scientist"] = speaker("Portal Scientist", Color3.fromRGB(96, 190, 206)), -- inferred equivalent call
		["Nerd Duck"] = speaker("Nerd Duck", Color3.fromRGB(245, 193, 64)), -- inferred equivalent call
		Medic = speaker("Medic", Color3.fromRGB(97, 210, 171)), -- inferred equivalent call
		Engineer = speaker("Engineer", Color3.fromRGB(170, 170, 255)), -- inferred equivalent call
		Unidentified = speaker("???", Color3.fromRGB(192, 196, 202)), -- inferred equivalent call
		["Professor Gray"] = speaker("Professor Gray", Color3.fromRGB(192, 196, 202)), -- inferred equivalent call
		["Lead Portal Technician"] = speaker("Lead Portal Technician", Color3.fromRGB(120, 191, 214)), -- inferred equivalent call
		Narrator = speaker("Narrator", Color3.fromRGB(209, 0, 63)), -- inferred equivalent call
		["Mini Narrator"] = speaker("Mini Narrator", Color3.fromRGB(246, 212, 139)), -- inferred equivalent call
		Penumbras = speaker("Penumbras", Color3.fromRGB(172, 133, 226)), -- inferred equivalent call
		["Echo of Resentment"] = speaker("Echo of Resentment", Color3.fromRGB(150, 205, 255)) -- inferred equivalent call
	})
}

local v2 = {}

for _, v3 in v.Speaker do
	v2[v3.Name] = v3
end

v.SpeakerByName = table.freeze(v2)

return table.freeze(v)