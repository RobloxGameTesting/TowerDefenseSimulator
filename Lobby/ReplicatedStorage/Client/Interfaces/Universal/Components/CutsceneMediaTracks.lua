local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
require(ReplicatedStorage.Client.Modules.CutsceneMediaTimeline)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local color = Color3.fromRGB(153, 157, 166)
local color2 = Color3.fromRGB(232, 232, 234)
local color3 = Color3.fromRGB(36, 38, 42)
local color4 = Color3.fromRGB(137, 188, 163)
local v = {
	{ kind = "audio", label = "Sound clips", color = color4 },
	{ kind = "video", label = "Video clips", color = Color3.fromRGB(193, 154, 115) },
	{ kind = "vfx", label = "VFX cues", color = Color3.fromRGB(192, 150, 218) },
	{ kind = "emit", label = "Particle bursts", color = Color3.fromRGB(170, 156, 207) },
	{ kind = "enabled", label = "Effects enabled", color = Color3.fromRGB(139, 151, 205) },
	{ kind = "subtitle", label = "Subtitles", color = Color3.fromRGB(140, 184, 213) },
	{ kind = "title", label = "Title cards", color = Color3.fromRGB(214, 214, 218) }
}

local v2 = { kind = "material", label = "Materials", color = Color3.fromRGB(151, 174, 155) }

local v3 = {
	kind = "material-change",
	label = "Material changes",
	color = Color3.fromRGB(198, 174, 127)
}

local function label(text: string, position: UDim2, size: UDim2, color5: Color3?)
	return createElement("TextLabel", {
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Text = text,
		TextColor3 = color5 or color2,
		TextSize = 10,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd
	})
end

local memo = React.memo(function(p)
	local children = {}

	for k, sample in p.samples do
		children[tostring(k)] = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale((k - 1) / #p.samples, 0.5),
			Size = UDim2.fromScale(1 / #p.samples, math.clamp(math.abs(sample), 0, 1) * 0.9),
			BackgroundColor3 = color4,
			BorderSizePixel = 0
		})
	end

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, children)
end)

local function heatColor(band: number)
	local color5 = Color3.fromRGB(26, 30, 42)
	local color6 = Color3.fromRGB(116, 101, 162)
	local color7 = Color3.fromRGB(245, 190, 88)

	if band < 0.6 then
		return (color5:Lerp(color6, band / 0.6))
	end

	return (color6:Lerp(color7, (band - 0.6) / 0.4))
end

local memo2 = React.memo(function(props)
	local children = {}

	for k, band in props.bands do
		children[tostring(k)] = createElement("Frame", {
			BackgroundColor3 = heatColor(band),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 1 - k / #props.bands),
			Size = UDim2.fromScale(1, 1 / #props.bands)
		})
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale((props.index - 1) / props.columns, 0),
		Size = UDim2.fromScale(1 / props.columns, 1)
	}, children)
end)

local function CutsceneMediaTracks(props)
	local audio = props.audio
	local v4 = props.audioMode == "spectrum"
	local children = {}

	if v4 then
		for k, bands in audio.spectrum do
			children[tostring(k)] = createElement(memo2, {
				index = k,
				columns = audio.columns,
				bands = bands
			})
		end
	end

	local media = props.media
	local clone = table.clone(v)

	if (media.materialRows or 0) > 0 then
		local v5 = false
		local v6 = false

		for _, clip in media.clips do
			v5 = v5 or clip.kind == "material"
			v6 = v6 or clip.kind == "material-change"
		end

		if v5 then
			table.insert(clone, v2)
		end

		if v6 then
			table.insert(clone, v3)
		end
	end

	local v5 = React.useMemo(function()
		local clones = {}

		for _, clip in media.clips do
			local v5 = clip.kind .. ":" .. tostring(clip.startTime) .. ":" .. tostring(clip.endTime)
			local v6 = clones[v5]

			if v6 then
				v6.count += 1
				table.insert(v6.details, clip.detail)
				v6.label = tostring(v6.count) .. (clip.kind == "subtitle" and " subtitles" or clip.kind == "audio" and " sound clips" or clip.kind == "video" and " video clips" or clip.kind == "material" and " materials" or clip.kind == "material-change" and " material changes" or " effects")
			else
				local clone2 = table.clone(clip)
				clone2.count = 1
				clone2.details = { clip.detail }
				clones[v5] = clone2
			end
		end

		for _, v5 in clones do
			v5.detail = table.concat(v5.details, "\n\n")
		end

		return clones
	end, { media })
	local children2 = {}

	for k, v6 in clone do
		local children3 = {}
		local v7

		if v6.kind == "title" then
			v7 = #props.titleCards

			for k2, titleCard in props.titleCards do
				local v8 = k2 == props.selectedTitleCard
				local v9 = tostring(k2)
				local v10 = {
					["Position"] = nil,
					["Position"] = nil,
					["Position"] = nil,
					Position = UDim2.fromScale(not (props.duration > 0) and 0 or titleCard.time / props.duration, 0),
					Size = UDim2.new(not (props.duration > 0) and 0 or titleCard.duration / props.duration, 0, 1, -3),
					AutoButtonColor = false,
					BackgroundColor3 = v6.color,
					BackgroundTransparency = v8 and 0.45 or 0.68,
					BorderSizePixel = 0,
					Text = " " .. titleCard.title,
					TextColor3 = color2,
					TextSize = 10,
					Font = Enum.Font.GothamMedium,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Selectable = true,
					ZIndex = 5
				}
				local v11 = k2

				v10[React.Event.InputBegan] = function(p, p2)
					if
						p2.UserInputType ~= Enum.UserInputType.MouseButton1
						and p2.UserInputType ~= Enum.UserInputType.Touch
					then
						return
					end

					local v12 = p2.Position.X - p.AbsolutePosition.X
					local v13 = math.min(6, p.AbsoluteSize.X / 3)
					props.onTitleCardGrab(
						v11,
						v12 <= v13 and "start" or p.AbsoluteSize.X - v13 <= v12 and "end" or "move",
						p2
					)
				end

				local v12 = titleCard

				v10[React.Event.MouseEnter] = function()
					props.onHover(v12.title)
				end
				v10[React.Event.MouseLeave] = function()
					props.onHover(nil)
				end

				children3[v9] = createElement("TextButton", v10, {
					start = createElement("Frame", {
						BackgroundColor3 = v6.color,
						BorderSizePixel = 0,
						Size = UDim2.new(0, 2, 1, 0),
						ZIndex = 5
					}),
					finish = createElement("Frame", {
						AnchorPoint = Vector2.new(1, 0),
						BackgroundColor3 = v6.color,
						BorderSizePixel = 0,
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.new(0, 2, 1, 0),
						ZIndex = 5
					})
				})
			end
		else
			v7 = 0
		end

		for k2, v8 in v5 do
			if v8.kind ~= v6.kind then
				continue
			end

			v7 += v8.count
			local v9 = not (props.duration > 0) and 0 or v8.startTime / props.duration
			local v10 = not (props.duration > 0) and 0 or (v8.endTime - v8.startTime) / props.duration

			local v11 = {
				["Position"] = UDim2.fromScale(v9, 0),
				Size = UDim2.new(v10, v10 == 0 and 10 or 0, 1, -3),
				BackgroundColor3 = v6.color,
				BackgroundTransparency = v10 > 0 and 0.68 or 0.15,
				BorderSizePixel = 0,
				Text = not (v10 > 0) and "" or " " .. v8.label,
				TextColor3 = color2,
				TextSize = 10,
				Font = Enum.Font.GothamMedium,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Selectable = true,
				ZIndex = 5
			}
			local v12 = v8

			v11[React.Event.Activated] = function()
				props.onSelect(v12)
			end

			local v13 = v8

			v11[React.Event.MouseEnter] = function()
				props.onHover(v13.label)
			end
			v11[React.Event.MouseLeave] = function()
				props.onHover(nil)
			end

			children3[k2] = createElement("TextButton", v11)
		end

		local kind = v6.kind
		children2[kind] = createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 56 + (k - 1) * 22),
			Size = UDim2.new(1, 0, 0, 22)
		}, {
			name = createElement("TextButton", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(23, 0),
				Size = UDim2.fromOffset(120, 20),
				Text = v6.label .. " >",
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				TextColor3 = v6.color,
				TextXAlignment = Enum.TextXAlignment.Left,
				Selectable = true,
				[React.Event.Activated] = function()
					props.onBrowse(v6.kind)
				end
			}),
			count = label(tostring(v7), UDim2.fromOffset(146, 0), UDim2.fromOffset(30, 20), color),
			rail = createElement("Frame", {
				Position = UDim2.fromOffset(184, 0),
				Size = UDim2.new(1, -198, 1, -1),
				BackgroundColor3 = color3,
				BackgroundTransparency = 0.4,
				BorderSizePixel = 0,
				ClipsDescendants = true
			}, children3)
		})
	end

	local v6

	if audio.state == "none" then
		v6 = "No soundtrack"
	elseif audio.state == "loading" or audio.state == "unavailable" then
		v6 = audio.message
	elseif v4 and next(audio.spectrum) == nil then
		v6 = "Play to record spectrum. Unvisited time stays empty."
	elseif not (v4 or #audio.waveform ~= 0) then
		v6 = audio.message
	end

	local v7 = {
		BackgroundTransparency = 1,
		ZIndex = 5,
		Position = UDim2.fromOffset(0, 102),
		Size = UDim2.new(1, 0, 0, #clone * 22 + 56)
	}
	local children3 = {
		name = label(
			v4 and "SOUNDTRACK / 40 Hz–24 kHz" or "SOUNDTRACK",
			UDim2.fromOffset(12, 0),
			UDim2.fromOffset(166, 20),
			color4
		),
		mode = createElement("TextButton", {
			Position = UDim2.fromOffset(12, 25),
			Size = UDim2.fromOffset(154, 24),
			BackgroundColor3 = color3,
			BorderSizePixel = 0,
			Font = Enum.Font.GothamMedium,
			Text = v4 and "Spectrogram  / switch" or "Waveform  / switch",
			TextSize = 10,
			TextColor3 = color4,
			Selectable = true,
			[React.Event.Activated] = function()
				props.onAudioMode(v4 and "waveform" or "spectrum")
			end
		}),
		audio = 0,
		rows = 0
	}

	local v8 = {
		Position = UDim2.fromOffset(184, 0),
		Size = UDim2.new(1, -198, 0, 52),
		BackgroundColor3 = Color3.fromRGB(22, 24, 27),
		BorderSizePixel = 0,
		ClipsDescendants = true
	}

	local v9 = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(not (props.duration > 0) and 1 or math.clamp(audio.duration / props.duration, 0, 1), 1)
	}
	local waveform

	if not v4 then
		waveform = createElement(memo, { samples = audio.waveform })
	end

	local spectrum

	if v4 then
		spectrum = createElement(React.Fragment, nil, children)
	end

	local v10 = {
		plot = createElement("Frame", v9, { waveform = waveform, spectrum = spectrum }),
		empty = 0
	}
	local empty

	if v6 then
		empty = label(v6, UDim2.fromOffset(12, 14), UDim2.new(1, -24, 0, 22), color)
	end

	v10.empty = empty
	children3.audio = createElement("Frame", v8, v10)

	children3.rows = createElement(React.Fragment, nil, children2)
	return createElement("Frame", v7, children3)
end

return CutsceneMediaTracks