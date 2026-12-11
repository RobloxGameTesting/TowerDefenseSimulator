local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local CutsceneQueue = require(script.Parent.CutsceneQueue)
require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
require(ReplicatedStorage.Client.Modules.CutsceneMediaTimeline)
local CutsceneMediaTracks = require(script.Parent.CutsceneMediaTracks)
local React = require(ReplicatedStorage.Shared.UI.React)
local CutsceneDemoSearch = require(ReplicatedStorage.Client.Modules.CutsceneDemoSearch)

local createElement = React.createElement
local v = {
	panel = Color3.fromRGB(25, 26, 29),
	surface = Color3.fromRGB(36, 38, 42),
	line = Color3.fromRGB(55, 57, 63),
	text = Color3.fromRGB(232, 232, 234),
	muted = Color3.fromRGB(153, 157, 166),
	accent = Color3.fromRGB(239, 181, 88),
	camera = Color3.fromRGB(239, 181, 88),
	rig = Color3.fromRGB(141, 177, 206),
	effects = Color3.fromRGB(170, 156, 207),
	sound = Color3.fromRGB(137, 188, 163),
	scene = Color3.fromRGB(172, 177, 187)
}

local function label(text: string, position: UDim2, size: UDim2, textSize: number, color: Color3?, flag: boolean?)
	local font = if flag then Enum.Font.Code else Enum.Font.GothamMedium
	return createElement("TextLabel", {
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Font = font,
		Text = text,
		TextColor3 = color or v.text,
		TextSize = textSize,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd
	})
end

local function Button(props)
	local v2 = {}
	v2.Active = not props.disabled
	v2.Selectable = not props.disabled
	v2.AutoButtonColor = not props.disabled
	local backgroundColor = if props.active then v.accent else v.surface
	v2.BackgroundColor3 = backgroundColor
	v2.BorderSizePixel = 0
	v2.LayoutOrder = props.order
	v2.Size = UDim2.fromOffset(props.width or 88, 30)
	v2.Font = Enum.Font.GothamMedium
	v2.Text = props.label
	local textColor = if props.active then v.panel else v.text
	v2.TextColor3 = textColor
	v2.TextTransparency = props.disabled and 0.6 or 0
	v2.TextSize = 12
	v2[React.Event.Activated] = function()
		if not props.disabled then
			props.onActivated()
		end
	end

	return createElement("TextButton", v2, {
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 3) })
	})
end

local function row(position: UDim2, size: UDim2, p)
	return createElement("Frame", { BackgroundTransparency = 1, Position = position, Size = size }, {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6)
		}),
		content = createElement(React.Fragment, nil, p)
	})
end

local function panel(position: UDim2, size: UDim2, p) -- 5 equivalent calls inferred from this helper
	return createElement(
		"Frame",
		{ BackgroundColor3 = v.panel, BorderSizePixel = 0, Position = position, Size = size },
		p
	)
end

local function field(text: string, position: UDim2, fn)
	return createElement("TextBox", {
		BackgroundColor3 = v.surface,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.GothamMedium,
		Position = position,
		Size = UDim2.new(1, -28, 0, 30),
		Text = text,
		TextColor3 = v.text,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		[React.Event.FocusLost] = function(p)
			fn(p.Text)
		end
	}, {
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8)
		})
	})
end

local function scroll(position: UDim2, size: UDim2, p)
	return createElement("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = position,
		Size = size,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = v.muted
	}, {
		layout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4)
		}),
		content = createElement(React.Fragment, nil, p)
	})
end

local function timecode(p: number, frameRate: number) -- 13 equivalent calls inferred from this helper
	local v2 = math.max(1, (math.round(frameRate)))
	local v3 = math.max(0, (math.floor(p * v2 + 0.001)))
	return string.format("%02d:%02d:%02d", math.floor(v3 / v2 / 60), math.floor(v3 / v2) % 60, v3 % v2)
end

local memo = React.memo(function(props)
	local v2 = {}

	for k, lane in props.lanes do
		local backgroundColor = v[lane.id] or v.scene
		local children = {}

		for _, time in lane.times do
			children[tostring(time)] = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(
					not (props.duration > 0) and 0 or math.clamp(time / props.duration, 0, 1),
					0.5
				),
				Size = UDim2.fromOffset(4, 4),
				Rotation = 45
			})
		end

		local id = lane.id
		v2[id] = panel(UDim2.fromOffset(0, (k - 1) * 26), UDim2.new(1, 0, 0, 25), { -- inferred equivalent call
			color = createElement("Frame", {
				BackgroundColor3 = backgroundColor,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(12, 9),
				Size = UDim2.fromOffset(3, 8)
			}),
			name = label(lane.label, UDim2.fromOffset(23, 0), UDim2.fromOffset(120, 25), 11),
			count = label(tostring(lane.tracks), UDim2.fromOffset(146, 0), UDim2.fromOffset(32, 25), 11, v.muted, true),
			keys = createElement("Frame", {
				BackgroundColor3 = v.surface,
				BackgroundTransparency = 0.4,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = UDim2.fromOffset(184, 0),
				Size = UDim2.new(1, -198, 1, 0)
			}, children)
		})
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, props.top),
			Size = UDim2.new(1, 0, 0, 130)
		},
		v2
	)
end)

local function CutsceneDirector(props)
	local state, setState = React.useState("")
	local state2, setState2 = React.useState(true)
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState(true)
	local state5, setState5 = React.useState(false)
	local state6, setState6 = React.useState(nil)
	local state7, setState7 = React.useState(nil)
	local state8, setState8 = React.useState(nil)
	local state9, setState9 = React.useState(1)
	local state10, setState10 = React.useState(nil)
	local scale, v2 = React.useBinding(1)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	local ref4 = React.useRef(nil)
	local duration = math.max(0, props.duration)
	local v3 = not (duration > 0) and 0 or math.clamp(props.timePosition / duration, 0, 1)
	local v4 = props.playing and not props.loading
	local v5 = (props.media.materialRows or 0) * 22
	local v6 = (state5 and 476 or 346) + v5
	local v7 = state2 and 276 or 12
	local v8 = state4 and 276 or 12
	local media = props.media
	local v9 = math.max(1, props.frameRate)
	local v10

	if state8 then
		v10 = props.titleCards[state8]
	else
		v10 = nil
	end

	local v11 = React.useMemo(function()
		local clips = {}

		for _, clip in media.clips do
			if clip.kind == state7 then
				table.insert(clips, clip)
			end
		end

		return clips
	end, { media, state7 })
	local v12 = math.max(1, (math.ceil(#v11 / 24)))
	local v13 = math.min(state9, v12)
	local onSeek = props.onSeek
	local ref5 = React.useRef(onSeek)
	local onTitleCardChange = props.onTitleCardChange
	local ref6 = React.useRef(onTitleCardChange)

	React.useEffect(function()
		ref5.current = onSeek
	end, { onSeek })

	React.useEffect(function()
		ref6.current = onTitleCardChange
	end, { onTitleCardChange })

	React.useEffect(function()
		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input)
			local current = ref3.current
			local current2 = ref.current
			local v14

			if current then
				v14 = current.input
			else
				v14 = ref2.current
			end

			if not v14 or not current2 or not v4 or current2.AbsoluteSize.X <= 0 then
				return
			end

			if
				input == v14
				or v14.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			then
				if current then
					local v15 = (input.Position.X - current.x) / current2.AbsoluteSize.X * duration
					local v16 = 1 / v9
					local v17 = current.card.time
					local v18 = v17 + current.card.duration

					if current.mode == "start" then
						v17 = math.clamp(v17 + v15, 0, v18 - v16)
					elseif current.mode == "end" then
						v18 = math.clamp(v18 + v15, v17 + v16, duration)
					else
						v17 = math.clamp(v17 + v15, 0, (math.max(0, duration - current.card.duration)))

						v18 = v17 + current.card.duration
					end

					local v19 = math.round(v17 * v9)
					local clone = table.clone(current.card)
					clone.time = v19 / v9
					clone.duration = (math.round(v18 * v9) - v19) / v9
					ref6.current(current.index, clone)
					local current3 = ref5.current
					local v20

					if current.mode == "end" then
						v20 = clone.time + clone.duration
					else
						v20 = clone.time
					end

					current3(v20)
				else
					ref5.current(math.clamp(
						(input.Position.X - current2.AbsolutePosition.X) / current2.AbsoluteSize.X,
						0,
						1
					) * duration)
				end
			end
		end)
		local inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if input == ref2.current or input.UserInputType == Enum.UserInputType.MouseButton1 then
				ref2.current = nil
			end

			if
				ref3.current
				and (input == ref3.current.input or input.UserInputType == Enum.UserInputType.MouseButton1)
			then
				ref3.current = nil
			end
		end)
		local windowFocusReleasedConnection = UserInputService.WindowFocusReleased:Connect(function()
			ref2.current = nil
			ref3.current = nil
		end)
		return function()
			ref2.current = nil
			ref3.current = nil
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()
		end
	end, { v4, duration, v9 })

	local v14 = string.lower(state)
	local count = 0
	local children = {}

	for _, entry in props.entries do
		if not CutsceneDemoSearch.Matches(entry, v14) then
			continue
		end

		count += 1
		local v15 = entry.id == props.selectedId
		local id = entry.id
		local backgroundColor = if v15 then v.surface else v.panel
		local v16 = {
			BackgroundColor3 = backgroundColor,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -6, 0, 52),
			LayoutOrder = count,
			Text = "",
			Selectable = not props.loading,
			[React.Event.Activated] = function()
				if not props.loading then
					setState6(nil)
					setState7(nil)
					props.onSelect(entry.id)
				end
			end
		}
		local selected

		if v15 then
			selected = createElement("Frame", {
				BackgroundColor3 = v.accent,
				BorderSizePixel = 0,
				Size = UDim2.new(0, 2, 1, 0)
			})
		end

		local label2 = entry.label
		local udim = UDim2.fromOffset(10, 5)
		local udim2 = UDim2.new(1, -20, 0, 22)

		local v17 = if v15 then v.accent else v.text
		children[id] = createElement("TextButton", v16, {
			selected = selected,
			name = label(label2, udim, udim2, 11, v17),
			id = label(entry.id, UDim2.fromOffset(10, 28), UDim2.new(1, -20, 0, 18), 10, v.muted, true)
		})
	end

	if count == 0 then
		children.empty = label("No matching scenes", UDim2.new(), UDim2.new(1, -8, 0, 32), 12, v.muted)
	end

	local children2 = {}

	for k, bookmark in props.bookmarks do
		local id = bookmark.id
		children2[id] = createElement(
			"Frame",
			{
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -6, 0, 52),
				LayoutOrder = k
			},
			{
				recall = createElement("TextButton", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -30, 1, 0),
					Text = "",
					Selectable = v4,
					[React.Event.Activated] = function()
						if v4 then
							props.onRecallCue(bookmark.id)
						end
					end
				}, {
					name = label(
						bookmark.label .. (bookmark.hasViewpoint and " / Freecam" or " / Shot"),
						UDim2.fromOffset(10, 5),
						UDim2.new(1, -16, 0, 20),
						11
					),
					time = label(
						timecode(bookmark.time, props.frameRate), -- inferred equivalent call
						UDim2.fromOffset(10, 26),
						UDim2.new(1, -16, 0, 20),
						13,
						v.accent,
						true
					)
				}),
				remove = createElement("TextButton", {
					BackgroundTransparency = 1,
					Position = UDim2.new(1, -30, 0, 0),
					Size = UDim2.fromOffset(30, 52),
					Text = "x",
					Font = Enum.Font.Code,
					TextSize = 14,
					TextColor3 = v.muted,
					[React.Event.Activated] = function()
						props.onRemoveCue(bookmark.id)
					end
				})
			}
		)
	end

	if #props.bookmarks == 0 then
		children2.empty = label("Save a frame with + Cue or B.", UDim2.new(), UDim2.new(1, -8, 0, 32), 11, v.muted)
	end

	local children3 = {}

	for k, titleCard in props.titleCards do
		local v15 = tostring(k)
		children3[v15] = createElement("TextButton", {
			BackgroundColor3 = v.surface,
			BorderSizePixel = 0,
			Size = UDim2.new(1, -6, 0, 52),
			LayoutOrder = k,
			Text = "",
			[React.Event.Activated] = function()
				setState8(k)

				if v4 then
					onSeek(titleCard.time)
				end
			end
		}, {
			name = label(titleCard.title, UDim2.fromOffset(10, 5), UDim2.new(1, -20, 0, 20), 11),
			time = label(
				timecode(titleCard.time, props.frameRate) .. " / " .. timecode( -- inferred equivalent call
					titleCard.time + titleCard.duration,
					props.frameRate
				),
				UDim2.fromOffset(10, 28),
				UDim2.new(1, -20, 0, 18),
				10,
				v.accent,
				true
			)
		})
	end

	if #props.titleCards == 0 then
		children3.empty = label(
			"No title cards. Add one at the playhead.",
			UDim2.new(),
			UDim2.new(1, -8, 0, 32),
			11,
			v.muted
		)
	end

	local children4 = {}
	local children5 = {}
	local children6 = {}
	local count2 = 0

	if state7 then
		for i = (v13 - 1) * 24 + 1, math.min(v13 * 24, #v11) do
			local v15 = v11[i]
			count2 += 1
			local id = v15.id
			children6[id] = createElement("TextButton", {
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Size = UDim2.new(1, -6, 0, 52),
				LayoutOrder = count2,
				Text = "",
				[React.Event.Activated] = function()
					setState6(v15)

					if v4 then
						onSeek(v15.startTime)
					end
				end
			}, {
				name = label(v15.label, UDim2.fromOffset(10, 5), UDim2.new(1, -20, 0, 20), 11),
				time = label(
					timecode(v15.startTime, props.frameRate) .. " / " .. timecode(v15.endTime, props.frameRate), -- inferred equivalent call
					UDim2.fromOffset(10, 28),
					UDim2.new(1, -20, 0, 18),
					10,
					v.accent,
					true
				)
			})
		end

		if count2 == 0 then
			children6.empty = label(
				"No authored clips on this track.",
				UDim2.new(),
				UDim2.new(1, -8, 0, 32),
				11,
				v.muted
			)
		end
	end

	for i = 0, 8 do
		local v15 = tostring(i)
		local v16 = {
			BackgroundColor3 = v.line,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(i / 8, 0),
			Size = UDim2.new(0, 1, 1, 0)
		}
		local time

		if i < 8 then
			time = label(
				timecode(duration * i / 8, props.frameRate), -- inferred equivalent call
				UDim2.fromOffset(6, 0),
				UDim2.fromOffset(90, 22),
				10,
				v.muted,
				true
			)
		end

		children4[v15] = createElement("Frame", v16, { time = time })
	end

	for _, marker in props.markers do
		local id = marker.id
		children5[id] = createElement("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(not (duration > 0) and 0 or math.clamp(marker.time / duration, 0, 1), 0),
			Size = UDim2.fromOffset(10, 22),
			Text = "",
			ZIndex = 5,
			Selectable = v4,
			[React.Event.Activated] = function()
				if v4 then
					onSeek(marker.time)
				end
			end,
			[React.Event.MouseEnter] = function()
				setState10(marker.label .. "  " .. timecode(marker.time, props.frameRate)) -- inferred equivalent call
			end,
			[React.Event.MouseLeave] = function()
				setState10(nil)
			end
		}, {
			mark = createElement("Frame", {
				Position = UDim2.fromOffset(4, 6),
				Size = UDim2.fromOffset(3, 10),
				BackgroundColor3 = v.accent,
				BorderSizePixel = 0,
				ZIndex = 5
			})
		})
	end

	local v15 = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = function(p)
			v2((math.clamp(math.min(p.AbsoluteSize.X / 1200, p.AbsoluteSize.Y / 760), 0.3, 1.25)))
		end
	}
	local v16 = {
		subtitleViewport = createElement("Frame", {
			Name = "SubtitleViewport",
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = scale:map(function(p)
				return UDim2.fromOffset(v7 * p, 68 * p)
			end),
			Size = scale:map(function(p)
				return UDim2.new(1, -(v7 + v8) * p, 1, -(v6 + 88) * p)
			end)
		}, { subtitle = props.subtitle }),
		canvas = 0
	}
	local v17 = {
		BackgroundTransparency = 1,
		Size = scale:map(function(p)
			return UDim2.fromScale(1 / p, 1 / p)
		end)
	}

	local v18 = {
		scale = createElement("UIScale", { Scale = scale }),
		toolbar = panel(UDim2.fromOffset(12, 12), UDim2.new(1, -24, 0, 48), { -- inferred equivalent call
			name = label("CUTSCENE DEBUGGER", UDim2.fromOffset(14, 0), UDim2.fromOffset(202, 48), 13),
			divider = createElement("Frame", {
				BackgroundColor3 = v.line,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(214, 12),
				Size = UDim2.fromOffset(1, 24)
			}),
			scene = label(props.title, UDim2.fromOffset(230, 0), UDim2.new(1, -708, 0, 48), 12, v.muted),
			buttons = row(UDim2.new(1, -466, 0, 9), UDim2.fromOffset(452, 30), {
				diagnostics = createElement(Button, {
					label = "Export diagnostics",
					width = 144,
					order = 0,
					disabled = props.onExportDiagnostics == nil,
					onActivated = props.onExportDiagnostics
				}),
				library = createElement(Button, {
					label = "Scenes",
					width = 66,
					order = 1,
					active = state2,
					onActivated = function()
						setState2(function(p): boolean
							return not p
						end)
					end
				}),
				cues = createElement(Button, {
					label = "Cues",
					width = 58,
					order = 2,
					active = state4,
					onActivated = function()
						setState4(function(p): boolean
							return not p
						end)
					end
				}),
				hide = createElement(Button, {
					label = "Hide UI  H",
					width = 92,
					order = 3,
					onActivated = props.onTogglePresentation
				}),
				close = createElement(Button, {
					label = "Close",
					width = 66,
					order = 4,
					onActivated = props.onClose
				})
			})
		}),
		library = 0,
		cues = 0,
		transport = 0
	}
	local library

	if state2 then
		local udim = UDim2.fromOffset(12, 68)
		local udim2 = UDim2.new(0, 256, 1, -v6 - 88)
		local v19 = {
			heading = label(
				`ALL SCENES  {count}/{#props.entries}`,
				UDim2.fromOffset(14, 6),
				UDim2.fromOffset(180, 28),
				10,
				v.muted
			),
			engine = row(UDim2.fromOffset(12, 38), UDim2.new(1, -24, 0, 30), {
				legacy = createElement(Button, {
					label = "Moonlite v2",
					width = 82,
					order = 1,
					active = props.engine == nil or props.engine == "Moonlite2",
					disabled = props.onEngine == nil,
					onActivated = function()
						if props.onEngine then
							props.onEngine("Moonlite2")
						end
					end
				}),
				preview = createElement(Button, {
					label = "Moonlite v3 (preview)",
					width = 144,
					order = 2,
					active = props.engine == "MoonliteV3",
					disabled = props.onEngine == nil,
					onActivated = function()
						if props.onEngine then
							props.onEngine("MoonliteV3")
						end
					end
				})
			}),
			search = createElement("TextBox", {
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(12, 80),
				Size = UDim2.new(1, -24, 0, 32),
				Font = Enum.Font.GothamMedium,
				Text = state,
				PlaceholderText = "Search all cutscenes...",
				PlaceholderColor3 = v.muted,
				TextColor3 = v.text,
				TextSize = 12,
				ClearTextOnFocus = false,
				[React.Change.Text] = function(p)
					setState(p.Text)
				end
			}),
			list = scroll(UDim2.fromOffset(8, 122), UDim2.new(1, -16, 1, -172), children),
			queueButtons = row(UDim2.new(0, 12, 1, -40), UDim2.fromOffset(232, 30), {
				add = createElement(Button, {
					label = "+ Selected",
					width = 110,
					order = 1,
					disabled = props.loading or props.queueIndex ~= nil or not (props.selectedId and props.onQueueAdd),
					onActivated = props.onQueueAdd
				}),
				open = createElement(Button, {
					label = `Queue ({#(props.queue or {})})`,
					width = 110,
					order = 2,
					onActivated = function()
						setState3(true)
					end
				})
			}),
			queue = 0
		}
		local queue

		if state3 and props.onQueuePlay and props.onQueueRemove then
			queue = createElement(CutsceneQueue, {
				queue = props.queue or {},
				queueIndex = props.queueIndex,
				loading = props.loading,
				onPlay = props.onQueuePlay,
				onRemove = props.onQueueRemove,
				onBack = function()
					setState3(false)
				end
			})
		end

		v19.queue = queue
		library = panel(udim, udim2, v19) -- inferred equivalent call
	end

	v18.library = library
	local cues

	if state4 then
		local udim = UDim2.new(1, -268, 0, 68)
		local udim2 = UDim2.new(0, 256, 1, -v6 - 88)
		local children7

		if state7 == "title" and v10 and state8 then
			children7 = {
				heading = label("TITLE CARD", UDim2.fromOffset(14, 6), UDim2.fromOffset(140, 28), 10, v.accent),
				back = 0,
				time = 0,
				titleLabel = 0,
				title = 0,
				captionLabel = 0,
				caption = 0,
				hint = 0,
				actions = 0
			}

			children7.back = createElement("TextButton", {
				Position = UDim2.fromOffset(166, 8),
				Size = UDim2.fromOffset(78, 26),
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Text = "Track list",
				TextColor3 = v.text,
				TextSize = 11,
				Font = Enum.Font.GothamMedium,
				[React.Event.Activated] = function()
					setState8(nil)
				end
			})
			children7.time = label(
				timecode(v10.time, props.frameRate) .. " / " .. timecode(v10.time + v10.duration, props.frameRate), -- inferred equivalent call
				UDim2.fromOffset(14, 40),
				UDim2.new(1, -28, 0, 22),
				12,
				v.accent,
				true
			)

			children7.titleLabel = label("TITLE", UDim2.fromOffset(14, 70), UDim2.new(1, -28, 0, 18), 10, v.muted)

			children7.title = field(v10.title, UDim2.fromOffset(14, 90), function(title)
				local clone = table.clone(v10)
				clone.title = title
				props.onTitleCardChange(state8, clone)
			end)
			children7.captionLabel = label("CAPTION", UDim2.fromOffset(14, 126), UDim2.new(1, -28, 0, 18), 10, v.muted)

			children7.caption = field(v10.caption or "", UDim2.fromOffset(14, 146), function(caption)
				local clone = table.clone(v10)

				if caption == "" then
					caption = nil
				end

				clone.caption = caption
				props.onTitleCardChange(state8, clone)
			end)

			children7.hint = label(
				"Drag the block to move it. Drag its edges to trim.",
				UDim2.fromOffset(14, 184),
				UDim2.new(1, -28, 0, 20),
				10,
				v.muted
			)

			children7.actions = row(UDim2.new(0, 12, 1, -42), UDim2.fromOffset(232, 30), {
				start = createElement(Button, {
					label = "Go to start",
					width = 113,
					order = 1,
					disabled = not v4,
					onActivated = function()
						onSeek(v10.time)
					end
				}),
				remove = createElement(Button, {
					label = "Remove",
					width = 113,
					order = 2,
					disabled = not v4,
					onActivated = function()
						props.onRemoveTitleCard(state8)
						setState8(nil)
					end
				})
			})
		elseif state7 == "title" then
			children7 = {
				heading = label("TITLE CARDS", UDim2.fromOffset(14, 6), UDim2.fromOffset(148, 28), 10, v.accent),
				back = 0,
				list = 0,
				luau = 0,
				actions = 0
			}

			children7.back = createElement("TextButton", {
				Position = UDim2.fromOffset(166, 8),
				Size = UDim2.fromOffset(78, 26),
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Text = "Cue sheet",
				TextColor3 = v.text,
				TextSize = 11,
				Font = Enum.Font.GothamMedium,
				[React.Event.Activated] = function()
					setState7(nil)
				end
			})

			children7.list = scroll(UDim2.fromOffset(10, 42), UDim2.new(1, -20, 1, -212), children3)

			children7.luau = createElement("TextBox", {
				ref = ref4,
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				ClipsDescendants = true,
				Font = Enum.Font.Code,
				MultiLine = true,
				Position = UDim2.new(0, 14, 1, -162),
				Size = UDim2.new(1, -28, 0, 112),
				Text = props.titleCardsLuau,
				TextColor3 = v.text,
				TextEditable = false,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top
			}, {
				padding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 6),
					PaddingTop = UDim.new(0, 6)
				})
			})

			children7.actions = row(UDim2.new(0, 12, 1, -42), UDim2.fromOffset(232, 30), {
				add = createElement(Button, {
					label = "+ At playhead",
					width = 113,
					order = 1,
					disabled = not v4,
					onActivated = props.onAddTitleCard
				}),
				copy = createElement(Button, {
					label = "Copy Luau",
					width = 113,
					order = 2,
					onActivated = function()
						props.onCopyTitleCards()
						local current = ref4.current

						if current then
							current:CaptureFocus()
							current.SelectionStart = 1
							current.CursorPosition = #current.Text + 1
						end
					end
				})
			})
		elseif state6 then
			children7 = {
				heading = label(
					string.upper(state6.kind),
					UDim2.fromOffset(14, 6),
					UDim2.fromOffset(140, 28),
					10,
					v.accent
				),
				back = 0,
				time = 0,
				detail = 0,
				jump = 0
			}

			children7.back = createElement("TextButton", {
				Position = UDim2.fromOffset(166, 8),
				Size = UDim2.fromOffset(78, 26),
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Text = state7 and "Track list" or "Cue sheet",
				TextColor3 = v.text,
				TextSize = 11,
				Font = Enum.Font.GothamMedium,
				[React.Event.Activated] = function()
					setState6(nil)
				end
			})
			children7.time = label(
				timecode(state6.startTime, props.frameRate) .. " / " .. timecode(state6.endTime, props.frameRate), -- inferred equivalent call
				UDim2.fromOffset(14, 40),
				UDim2.new(1, -28, 0, 22),
				12,
				v.accent,
				true
			)

			children7.detail = scroll(UDim2.fromOffset(14, 72), UDim2.new(1, -28, 1, -124), {
				text = createElement("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -8, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Text = state6.detail,
					TextColor3 = v.text,
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top
				})
			})
			local jump

			if state6.kind ~= "material" then
				jump = row(UDim2.new(0, 14, 1, -42), UDim2.new(1, -28, 0, 30), {
					button = createElement(Button, {
						label = "Go to start",
						width = 224,
						disabled = not v4,
						onActivated = function()
							onSeek(state6.startTime)
						end
					})
				})
			end

			children7.jump = jump
		elseif state7 then
			children7 = {
				heading = label(
					string.upper(state7) .. " CLIPS",
					UDim2.fromOffset(14, 6),
					UDim2.fromOffset(148, 28),
					10,
					v.accent
				),
				back = 0,
				list = 0,
				pages = 0,
				count = 0
			}

			children7.back = createElement("TextButton", {
				Position = UDim2.fromOffset(166, 8),
				Size = UDim2.fromOffset(78, 26),
				BackgroundColor3 = v.surface,
				BorderSizePixel = 0,
				Text = "Cue sheet",
				TextColor3 = v.text,
				TextSize = 11,
				Font = Enum.Font.GothamMedium,
				[React.Event.Activated] = function()
					setState7(nil)
				end
			})

			children7.list = scroll(UDim2.fromOffset(10, 42), UDim2.new(1, -20, 1, -126), children6)

			children7.pages = row(UDim2.new(0, 14, 1, -76), UDim2.fromOffset(228, 30), {
				previous = createElement(Button, {
					label = "<",
					width = 36,
					order = 1,
					disabled = v13 == 1,
					onActivated = function()
						setState9(v13 - 1)
					end
				}),
				page = createElement("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(136, 30),
					LayoutOrder = 2,
					Text = tostring(v13) .. " / " .. tostring(v12),
					TextColor3 = v.muted,
					Font = Enum.Font.Code,
					TextSize = 12
				}),
				next = createElement(Button, {
					label = ">",
					width = 36,
					order = 3,
					disabled = v13 == v12,
					onActivated = function()
						setState9(v13 + 1)
					end
				})
			})

			children7.count = label(
				tostring(#v11) .. " clips on this track",
				UDim2.new(0, 14, 1, -32),
				UDim2.new(1, -28, 0, 24),
				10,
				v.muted
			)
		else
			children7 = {
				heading = label("CUE SHEET", UDim2.fromOffset(14, 6), UDim2.fromOffset(170, 28), 10, v.muted),
				count = label(
					tostring(#props.bookmarks) .. " / 8",
					UDim2.new(1, -55, 0, 6),
					UDim2.fromOffset(45, 28),
					11,
					v.muted,
					true
				),
				list = scroll(UDim2.fromOffset(10, 40), UDim2.new(1, -20, 1, -194), children2),
				camera = 0,
				hint = 0,
				guide = 0,
				note = 0,
				lifetime = 0
			}

			local v19 = props.freecam and "OBSERVER CAMERA" or "AUTHORED CAMERA"
			local udim3 = UDim2.new(0, 14, 1, -145)
			local udim4 = UDim2.new(1, -28, 0, 22)
			local v20

			if props.freecam then
				v20 = v.accent
			else
				v20 = v.muted
			end

			children7.camera = label(v19, udim3, udim4, 10, v20)

			children7.hint = label(
				props.freecam and "RMB look / WASD fly / Q E height" or "C switches to freecam.",
				UDim2.new(0, 14, 1, -122),
				UDim2.new(1, -28, 0, 22),
				11,
				v.text
			)

			children7.guide = row(UDim2.new(0, 12, 1, -92), UDim2.fromOffset(232, 30), {
				frustum = createElement(Button, {
					label = "Shot guide",
					width = 112,
					order = 1,
					active = props.shotGuideEnabled,
					onActivated = props.onToggleShotGuide
				}),
				gizmos = createElement(Button, {
					label = "Scene guides",
					width = 112,
					order = 2,
					active = props.guidesEnabled,
					onActivated = props.onToggleGizmos
				})
			})

			children7.note = label(
				"Cues save time + camera.",
				UDim2.new(0, 14, 1, -54),
				UDim2.new(1, -28, 0, 20),
				11,
				v.muted
			)

			children7.lifetime = label(
				"Kept until this debugger closes.",
				UDim2.new(0, 14, 1, -32),
				UDim2.new(1, -28, 0, 20),
				10,
				v.muted
			)
		end

		cues = panel(udim, udim2, children7) -- inferred equivalent call
	end

	v18.cues = cues

	local udim = UDim2.new(0, 12, 1, -v6 - 12)
	local udim2 = UDim2.new(1, -24, 0, v6)
	local children7 = {
		duration = label(
			"END  " .. timecode(duration, props.frameRate), -- inferred equivalent call
			UDim2.new(1, -238, 0, 8),
			UDim2.fromOffset(224, 20),
			12,
			v.muted,
			true
		),
		playback = label(
			props.loading and "LOADING" or props.paused and "PAUSED" or props.playing and "PLAYING" or "READY",
			UDim2.new(1, -238, 0, 30),
			UDim2.fromOffset(224, 18),
			9,
			v.muted
		),
		time = label(
			timecode(props.timePosition, props.frameRate), -- inferred equivalent call
			UDim2.fromOffset(14, 4),
			UDim2.fromOffset(164, 30),
			23,
			v.accent,
			true
		),
		frame = label(
			string.format(
				"F %05d  /  %d FPS",
				math.floor(props.timePosition * props.frameRate),
				(math.round(props.frameRate))
			),
			UDim2.fromOffset(14, 34),
			UDim2.fromOffset(164, 18),
			10,
			v.muted,
			true
		),
		controls = row(UDim2.fromOffset(184, 10), UDim2.new(1, -198, 0, 30), {
			play = createElement(Button, {
				label = props.loading and "Loading..." or props.playing and "Restart" or "Play scene",
				width = 90,
				order = 1,
				active = not props.playing,
				disabled = props.loading or not props.selectedId,
				onActivated = props.onPlay
			}),
			pause = createElement(Button, {
				label = props.paused and "Resume" or "Pause",
				width = 78,
				order = 2,
				active = props.paused,
				disabled = not v4,
				onActivated = props.onTogglePause
			}),
			previous = createElement(Button, {
				label = "< 1",
				width = 42,
				order = 3,
				disabled = not v4,
				onActivated = function()
					props.onStep(-1)
				end
			}),
			next = createElement(Button, {
				label = "1 >",
				width = 42,
				order = 4,
				disabled = not v4,
				onActivated = function()
					props.onStep(1)
				end
			}),
			freecam = createElement(Button, {
				label = props.freecam and "Return to shot" or "Freecam  C",
				width = 124,
				order = 5,
				active = props.freecam,
				disabled = not v4,
				onActivated = props.onToggleFreecam
			}),
			loop = createElement(Button, {
				label = "Loop",
				width = 60,
				order = 6,
				active = props.looped or props.queueIndex ~= nil,
				disabled = props.queueIndex ~= nil,
				onActivated = props.onToggleLoop
			}),
			cue = createElement(Button, {
				label = "+ Cue  B",
				width = 88,
				order = 7,
				disabled = not v4,
				onActivated = props.onBookmark
			}),
			stop = createElement(Button, {
				label = "Stop",
				width = 60,
				order = 8,
				disabled = not props.playing and not props.loading and props.queueIndex == nil,
				onActivated = props.onStop
			})
		}),
		tracks = createElement("TextButton", {
			Position = UDim2.fromOffset(12, 58),
			Size = UDim2.fromOffset(154, 22),
			BackgroundColor3 = v.surface,
			BorderSizePixel = 0,
			TextColor3 = v.muted,
			Text = state5 and "Property tracks  -" or "Property tracks  +",
			TextSize = 10,
			Font = Enum.Font.GothamMedium,
			[React.Event.Activated] = function()
				setState5(function(p): boolean
					return not p
				end)
			end
		}),
		ruler = createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(184, 58),
			Size = UDim2.new(1, -198, 0, v6 - 88)
		}, children4),
		eventLabel = label(
			"Events  (" .. tostring(#props.markers) .. ")",
			UDim2.fromOffset(23, 80),
			UDim2.fromOffset(155, 22),
			11,
			v.muted
		),
		lanes = 0,
		media = 0,
		empty = 0,
		scrubber = 0,
		playhead = 0,
		events = 0,
		status = 0,
		stats = 0
	}
	local lanes

	if state5 then
		lanes = createElement(memo, {
			lanes = props.lanes,
			duration = duration,
			top = 312 + v5
		})
	end

	children7.lanes = lanes

	local v19 = {
		media = props.media,
		titleCards = props.titleCards,
		selectedTitleCard = 0,
		audio = 0,
		audioMode = 0,
		duration = 0,
		canControl = 0,
		onAudioMode = 0,
		onHover = 0,
		onSelect = 0,
		onTitleCardGrab = 0,
		onBrowse = 0
	}
	local selectedTitleCard

	if state7 == "title" then
		selectedTitleCard = state8
	end

	v19.selectedTitleCard = selectedTitleCard
	v19.audio = props.audio
	v19.audioMode = props.audioMode
	v19.duration = duration
	v19.canControl = v4
	v19.onAudioMode = props.onAudioMode
	v19.onHover = setState10
	function v19.onSelect(p)
		setState6(p)
		setState7(p.kind)
		setState4(true)

		if v4 and p.kind ~= "material" then
			onSeek(p.startTime)
		end
	end
	function v19.onTitleCardGrab(p, mode, input)
		local titleCard = props.titleCards[p]

		if not (titleCard and v4) then
			return
		end

		ref2.current = nil
		ref3.current = {
			input = input,
			index = p,
			mode = mode,
			x = input.Position.X,
			card = titleCard
		}

		setState8(p)
		setState7("title")
		setState6(nil)
		setState4(true)
		local v20

		if mode == "end" then
			v20 = titleCard.time + titleCard.duration
		else
			v20 = titleCard.time
		end

		onSeek(v20)
	end
	function v19.onBrowse(p)
		setState9(1)
		setState7(p)
		setState6(nil)
		setState8(nil)
		setState4(true)
	end

	children7.media = createElement(CutsceneMediaTracks, v19)
	local empty

	if state5 and #props.lanes == 0 then
		empty = label(
			props.loading and "Loading timeline..." or "Play a scene to inspect its authored tracks.",
			UDim2.fromOffset(196, 334 + v5),
			UDim2.new(1, -214, 0, 30),
			12,
			v.muted
		)
	end

	children7.empty = empty

	children7.scrubber = createElement("TextButton", {
		ref = ref,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(184, 58),
		Size = UDim2.new(1, -198, 0, v6 - 88),
		ZIndex = 3,
		Selectable = false,
		Active = v4,
		[React.Event.InputBegan] = function(p, current)
			if
				not v4
				or ref3.current ~= nil
				or current.UserInputType ~= Enum.UserInputType.MouseButton1
				and current.UserInputType ~= Enum.UserInputType.Touch
			then
				return
			end

			ref2.current = current

			if p.AbsoluteSize.X > 0 then
				onSeek(math.clamp((current.Position.X - p.AbsolutePosition.X) / p.AbsoluteSize.X, 0, 1) * duration)
			end
		end
	})

	children7.playhead = createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(184, 58),
		Size = UDim2.new(1, -198, 0, v6 - 88),
		ZIndex = 6
	}, {
		cursor = createElement("Frame", {
			BackgroundColor3 = v.accent,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(v3, 0),
			Size = UDim2.new(0, 1, 1, 0),
			ZIndex = 4
		}, {
			head = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = v.accent,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(9, 5),
				ZIndex = 4
			})
		})
	})

	children7.events = createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(184, 80),
			Size = UDim2.new(1, -198, 0, 22),
			ZIndex = 5
		},
		children5
	)

	children7.status = label(
		state10 or (not (props.media.total > #props.media.clips) and "" or string.format(
			"Showing %d / %d media clips. ",
			#props.media.clips,
			props.media.total
		)) .. props.status,
		UDim2.new(0, 12, 1, -23),
		UDim2.new(0.55, -12, 0, 22),
		10,
		v.muted
	)

	local v20 = string.format(
		"%d tracks / %d keys / %d issues / sampled key display",
		props.stats.tracks,
		props.stats.keyframes,
		props.stats.issues
	)

	local udim3 = UDim2.new(0.55, 4, 1, -23)
	local udim4 = UDim2.new(0.45, -16, 0, 22)

	local v21 = if props.stats.issues > 0 then v.accent else v.muted
	children7.stats = label(v20, udim3, udim4, 10, v21)
	v18.transport = panel(udim, udim2, children7) -- inferred equivalent call
	v16.canvas = createElement("Frame", v17, v18)
	return createElement("Frame", v15, v16)
end

return CutsceneDirector