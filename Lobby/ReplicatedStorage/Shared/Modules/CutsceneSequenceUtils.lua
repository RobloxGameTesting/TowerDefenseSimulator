local function getCutsceneName(value) -- 7 equivalent calls inferred from this helper
	if type(value) == "string" and value ~= "" then
		return value
	end

	if type(value) == "table" and type(value.Name) == "string" and value.Name ~= "" then
		return value.Name
	end

	return nil
end

local function addItem(list, p: string, label: string, trigger: string, waveNumber: number?) -- 7 equivalent calls inferred from this helper
	table.insert(list, {
		Label = label,
		RawId = p,
		PackageName = p,
		Trigger = trigger,
		WaveNumber = waveNumber
	})
end

local function addWaveCutscene(list, waveNumber: number, p, value: string)
	p = getCutsceneName(p) -- inferred equivalent call

	if not p then
		return
	end

	addItem(list, p, `Wave {waveNumber} {string.lower(value)}`, `Wave {waveNumber} / {value}`, waveNumber) -- inferred equivalent call
end

local CutsceneSequenceUtils = {}

function CutsceneSequenceUtils.FromWaveLayout(p: string, p2: string, p3)
	if type(p3) ~= "table" then
		return nil
	end

	local items = {}
	local waves = p3.Waves

	if type(waves) == "table" then
		for i, wave in ipairs(waves) do
			if not (type(i) == "number" and type(wave) == "table") then
				continue
			end

			local cutScene = wave.CutScene
			local timing

			if type(cutScene) == "table" then
				timing = cutScene.Timing or nil
			end

			if timing == 1 then
				local cutsceneName = getCutsceneName(cutScene) -- inferred equivalent call

				if cutsceneName then
					addItem(items, cutsceneName, `Wave {i} {string.lower("Pre-wave")}`, `Wave {i} / Pre-wave`, i) -- inferred equivalent call
				end
			end

			local waveTimeline = wave.WaveTimeline
			local enemies

			if type(waveTimeline) == "table" then
				enemies = waveTimeline.Enemies or nil
			end

			if type(enemies) == "table" then
				for j, enemy in ipairs(enemies) do
					local v

					if type(enemy) == "table" then
						v = getCutsceneName(enemy.CutScene) or nil -- inferred equivalent call
					end

					if v then
						addItem(items, v, `Wave {i} enemy {j}`, `Wave {i} / Enemy {j}`, i) -- inferred equivalent call
					end
				end
			end

			if timing == 2 then
				cutScene = getCutsceneName(cutScene) -- inferred equivalent call

				if cutScene then
					addItem(items, cutScene, `Wave {i} {string.lower("Post-wave")}`, `Wave {i} / Post-wave`, i) -- inferred equivalent call
				end
			elseif cutScene and timing ~= 1 then
				cutScene = getCutsceneName(cutScene) -- inferred equivalent call

				if cutScene then
					addItem(items, cutScene, `Wave {i} {string.lower("Unspecified")}`, `Wave {i} / Unspecified`, i) -- inferred equivalent call
				end
			end
		end
	end

	local extraOptions = p3.ExtraOptions
	local v

	if type(extraOptions) == "table" then
		v = getCutsceneName(extraOptions.WinCutScene) or nil -- inferred equivalent call
	end

	if v then
		addItem(items, v, "Win cutscene", "Match / Win", type(waves) ~= "table" and 1 or #waves + 1) -- inferred equivalent call
	end

	if #items == 0 then
		return nil
	end

	return { Key = `{p}/{p2}`, DisplayName = `{p} / {p2}`, Items = items }
end

function CutsceneSequenceUtils.FromStoryChapter(p: string, p2)
	if type(p2) ~= "table" or type(p2.Cutscenes) ~= "table" then
		return nil
	end

	local items = {}

	for i, cutscene in ipairs(p2.Cutscenes) do
		if type(cutscene) ~= "table" then
			continue
		end

		local cutsceneName = getCutsceneName(cutscene.CutsceneName) -- inferred equivalent call

		if not cutsceneName then
			continue
		end

		local beforeMission = cutscene.BeforeMission
		local afterMission = cutscene.AfterMission
		local v

		if type(beforeMission) == "number" then
			v = `Before Mission {beforeMission}`
		else
			v = cutscene.TutorialIntro == true and "New player tutorial"
				or type(afterMission) ~= "number" and "Story sequence"
				or `After Mission {afterMission}`
		end

		addItem(items, cutsceneName, cutscene.Title or `Cutscene {i}`, v) -- inferred equivalent call
	end

	if #items == 0 then
		return nil
	end

	return {
		Key = `StoryMode/{p}/Cinematics`,
		DisplayName = `StoryMode / {p} Cinematics`,
		Items = items
	}
end

function CutsceneSequenceUtils.ResolvePackageNames(items, callback)
	for _, item in items do
		for _, item2 in item.Items do
			item2.PackageName = callback(item2.RawId) or item2.RawId
		end
	end
end

return CutsceneSequenceUtils