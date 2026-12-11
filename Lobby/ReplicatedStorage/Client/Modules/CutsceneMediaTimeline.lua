local HttpService = game:GetService("HttpService")
local CutsceneDemoTimeline = require(script.Parent.CutsceneDemoTimeline)
local CutsceneVideoEvents = require(script.Parent.CutsceneVideoEvents)

local function finite(value): boolean -- 9 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function clipLess(data, data2): boolean
	if data.startTime ~= data2.startTime then
		return data.startTime < data2.startTime
	end

	if data.kind ~= data2.kind then
		return data.kind < data2.kind
	end

	if data.label == data2.label then
		return tonumber(data.id) < tonumber(data2.id)
	end

	return data.label < data2.label
end

local function mediaText(data)
	local v = not finite(data.Offset) and 0 or data.Offset -- inferred equivalent call
	local v2 = data.Kind .. " · " .. tostring(data.Id) .. " · offset " .. v .. "s"
	local v3

	if data.When == nil then
		v3 = "always"
	else
		local success, result = pcall(HttpService.JSONEncode, HttpService, data.When)
		v3 = not success and "invalid condition data" or result:sub(1, 1024)

		if success and #result > 1024 then
			v3 ..= "…"
		end
	end

	local v4 = "Authored " .. string.lower(data.Kind) .. " window: " .. tostring(data.Id) .. "\nAsset: " .. tostring(data.AssetId) .. "\nMedia offset: " .. v .. "s" .. "\nLooped: " .. tostring(data.Looped == true) .. "\nWhen: " .. v3 .. " (not evaluated)"

	if data.Kind == "Video" then
		v4 ..= "\nFullscreen: " .. tostring(data.Fullscreen == true) .. "\nFit: " .. tostring(data.Fit or "not specified") .. "\nMute soundtrack: " .. tostring(data.MuteSoundtrack == true)
	end

	return v2, v4 .. "\nAuthored timing; media loading and decoded duration can differ."
end

local function path(target, p) -- 6 equivalent calls inferred from this helper
	if target then
		return target:GetFullName()
	end

	if p and p.Path then
		return (table.concat(p.Path, "."))
	end

	return "No target"
end

local function materialName(instance, p: string) -- 2 equivalent calls inferred from this helper
	if instance then
		local moonliteOriginalName = instance:GetAttribute("MoonliteOriginalName")

		if type(moonliteOriginalName) == "string" and moonliteOriginalName ~= "" then
			return moonliteOriginalName
		end
	end

	return p
end

return {
	Compile = function(p, data)
		local clips = {}

		if not p then
			return { clips = clips, total = 0 }
		end

		local inspection = CutsceneDemoTimeline.ReadInspection(p)
		local frameRate = inspection.FrameRate
		local v = (not finite(frameRate) or frameRate <= 0) and 60 or frameRate -- inferred equivalent call

		local v2 = inspection.Duration

		if not finite(v2) then -- inferred equivalent call
			v2 = (inspection.Frames or 0) / v
		end

		local v3 = {}

		for _, v4 in inspection.Targets or {} do
			v3[v4.Id] = v4
		end

		local count = 0
		local function add(kind: string, min: number, value: number, label: string, detail: string)
			if finite(min) and finite(value) and not (min < 0 or v2 <= min) then -- inferred equivalent call
				count += 1
				local v4 = {
					id = tostring(count),
					kind = kind,
					startTime = min,
					endTime = math.clamp(value, min, v2),
					label = label,
					detail = detail
				}

				local v5 = #clips
				local v6 = 1

				while v6 <= v5 do
					local v7 = math.floor((v6 + v5) / 2)

					if clipLess(clips[v7], v4) then
						v6 = v7 + 1
					else
						v5 = v7 - 1
					end
				end

				if v6 <= 1024 then
					table.insert(clips, v6, v4)

					if #clips > 1024 then
						table.remove(clips)
					end
				end
			end
		end
		local materialVariantsByName = {}
		local customMaterials = data and data.customMaterials

		if customMaterials and customMaterials:IsA("Folder") then
			for _, materialVariant in customMaterials:GetDescendants() do
				if materialVariant:IsA("MaterialVariant") then
					materialVariantsByName[materialVariant.Name] = materialVariant
				end
			end

			local v4 = {}

			for _, v5 in materialVariantsByName do
				table.insert(v4, v5)
			end

			table.sort(v4, function(a, b): boolean
				return a.Name < b.Name
			end)

			for _, v5 in v4 do
				local label = materialName(v5, v5.Name) -- inferred equivalent call
				local moonlitePartCount = v5:GetAttribute("MoonlitePartCount")
				add(
					"material",
					0,
					v2,
					label,
					"Custom material: " .. label .. "\nBase material: " .. tostring(v5.BaseMaterial) .. "\nParts using it: " .. tostring(moonlitePartCount or "unknown") .. "\nInstalled for this cutscene and removed after playback."
				)
			end
		end

		for _, v4 in inspection.Tracks or {} do
			if v4.Property ~= "MaterialVariant" then
				continue
			end

			local v5 = v3[v4.TargetId]
			local target = v4.Target or v5 and v5.Instance

			for _, v6 in v4.Keys or {} do
				if not (finite(v6.Frame) and type(v6.Value) == "string") then -- inferred equivalent call
					continue
				end

				local label = materialName(materialVariantsByName[v6.Value], v6.Value) -- inferred equivalent call
				add(
					"material-change",
					v6.Frame / v,
					v6.Frame / v,
					label,
					"Material change: " .. label .. "\nTarget: " .. path(target, v5) -- inferred equivalent call
				)
			end
		end

		for _, v4 in inspection.Media or {} do
			if not (type(v4) == "table" and (v4.Kind == "Sound" or v4.Kind == "Video") and finite(v4.StartFrame)) then -- inferred equivalent call
				continue
			end

			if not finite(v4.EndFrame) or v4.EndFrame <= v4.StartFrame then -- inferred equivalent call
				continue
			end

			local label, detail = mediaText(v4)
			add(v4.Kind == "Sound" and "audio" or "video", v4.StartFrame / v, v4.EndFrame / v, label, detail)
		end

		local compile = CutsceneVideoEvents.Compile(
			inspection.Cues or {},
			inspection.Frames or math.ceil(v2 * v),
			data and data.videoFrames
		)

		for _, v4 in compile do
			local label, detail = mediaText(v4)
			add("video", v4.StartFrame / v, v4.EndFrame / v, label, detail)
		end

		for _, v4 in inspection.Cues or {} do
			if not (v4.Kind == "AnimationEvent" and v4.Name == "VFX") then
				continue
			end

			local v5 = v3[v4.TargetId]
			local target = v4.Target or v5 and v5.Instance
			local v6

			if type(v4.Parameter) == "string" and v4.Parameter ~= "" then
				v6 = v4.Parameter
			else
				v6 = path(target, v5) -- inferred equivalent call
			end

			add(
				"vfx",
				v4.Frame / v,
				v4.Frame / v,
				v6,
				"VFX trigger: " .. v6 .. "\nTarget: " .. path(target, v5) .. "\nAuthored trigger; seeking does not replay this effect." -- inferred equivalent call
			)
		end

		local v4 = {}

		for _, v5 in inspection.Tracks or {} do
			local information = v3[v5.TargetId]
			local target = v5.Target or information and information.Instance
			local class

			if target then
				class = target.ClassName
			else
				class = information and information.ItemType
			end

			if not (class == "ParticleEmitter" or class == "Beam" or class == "Trail") then
				continue
			end

			local v6 = v4[v5.TargetId]

			if not v6 then
				v6 = { Target = target, Information = information, Class = class, Props = {} }
				v4[v5.TargetId] = v6
			end

			v6.Props[v5.Property] = v5
		end

		for _, v5 in v4 do
			local target = v5.Target
			local information = v5.Information
			local v6

			if target then
				v6 = target.Name
			else
				v6 = not (information and information.Path) and "Effect" or information.Path[#information.Path]
			end

			local emit = v5.Props.Emit

			if v5.Class == "ParticleEmitter" and emit then
				for _, key in emit.Keys do
					if not (key.Value == true or type(key.Value) == "number" and key.Value > 0) then
						continue
					end

					local v7

					if key.Value == true then
						if target then
							v7 = target:GetAttribute("EmitCount")
						end
					else
						v7 = key.Value
					end

					local v8 = type(v7) ~= "number" and 1 or v7

					if not (v8 <= 0) then
						add(
							"emit",
							key.Frame / v,
							key.Frame / v,
							v6,
							"Particle burst: " .. v6 .. "\nTarget: " .. path(target, information) .. "\nAuthored count: " .. tostring(v8) .. "\nParticle lifetime is not represented by the trigger." -- inferred equivalent call
						)
					end
				end
			end

			local enabled = v5.Props.Enabled

			if not enabled then
				continue
			end

			local clone = table.clone(enabled.Keys)
			table.sort(clone, function(a, b): boolean
				return a.Frame < b.Frame
			end)

			local v7 = enabled.Default == true and 0 or nil

			for _, v8 in clone do
				if not finite(v8.Frame) then -- inferred equivalent call
					continue
				end

				local v9 = math.clamp(v8.Frame / v, 0, v2)

				if v8.Value == true and v7 == nil then
					v7 = v9
				elseif v8.Value == false and v7 ~= nil then
					if v7 < v9 then
						add(
							"enabled",
							v7,
							v9,
							v6,
							"Enabled: " .. path(target, information) .. "\nAuthored Enabled interval; emitted particles can outlive it." -- inferred equivalent call
						)
					end

					v7 = nil
				end
			end

			if v7 ~= nil and v7 < v2 then
				add(
					"enabled",
					v7,
					v2,
					v6,
					"Enabled: " .. path(target, information) .. "\nEnabled through the end of the scene." -- inferred equivalent call
				)
			end
		end

		if data then
			local subtitleFrameRate = data.subtitleFrameRate

			for _, v5 in data.subtitles or {} do
				local subTitle = v5.subTitle
				local v6 = tostring(subTitle.speaker or "")

				if type(subTitle.speaker) == "table" then
					local v7 = {}
					local v8

					if subTitle.speaker.Name then
						v8 = { subTitle.speaker }
					else
						v8 = subTitle.speaker
					end

					for _, v9 in v8 do
						local v10

						if type(v9) == "table" then
							v10 = v9.Name or "Speaker"
						else
							v10 = tostring(v9)
						end

						table.insert(v7, v10)
					end

					if #v7 > 0 then
						v6 = table.concat(v7, ", ")
					else
						v6 = "Speaker"
					end
				end

				local v7 = tostring(subTitle.text or ""):gsub("<[^>]->", "")
				add(
					"subtitle",
					v5.startFrame / subtitleFrameRate,
					v5.endFrameExclusive / subtitleFrameRate,
					v6 .. ": " .. v7,
					v6 .. "\n" .. v7
				)
			end
		end

		local v5 = false
		local v6 = false

		for _, v7 in clips do
			v5 = v5 or v7.kind == "material"
			v6 = v6 or v7.kind == "material-change"
		end

		return {
			clips = clips,
			total = count,
			materialRows = (v5 and 1 or 0) + (v6 and 1 or 0)
		}
	end
}