local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Sound

if RunService:IsRunning() then
	Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
else
	Sound = nil
end

local Assets = ReplicatedStorage:WaitForChild("Assets")

local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)
require(ReplicatedStorage.Shared.Modules.GameState)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Client.Interfaces.Components.RichText)
require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)

local v = not RunService:IsRunning() and {
	State = { TimeScale = 1 }
} or GameState

local useTween = ReactFlow.useTween
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local flag = true
local color = Color3.fromRGB(0, 0, 0)

local v2 = {
	["Fallen King"] = { Rage = 18703413345 },
	["Giga AJ"] = { Default = 6782390382, Scared = 6782390112, Aggressive = 6782389815 },
	["Void Caster"] = {
		Default = 5666897699,
		Laugh = 5666897534,
		Aggressive = 5666897413,
		Challenge = 5666897090,
		Command = 5666897227,
		Depressed = 5666897326,
		Chant = 5666897830
	},
	Narrator = { Default = 5886599151, Evil = 5886599496, Sinister = 5886599834 },
	Jaxe = {
		Default = 7894201849,
		Aggressive = 7894201974,
		Scared = 7894201679,
		Taunt = 7894201438
	},
	["Swamp Monster"] = {
		Default = 7894210791,
		Aggressive = 7894211007,
		Scared = 7894210628,
		Taunt = 7894210479
	},
	Penumbras = {
		Default = 7894218958,
		Aggressive = 7894219174,
		Scared = 7894218734,
		Taunt = 7894218357
	},
	["The Umbra"] = {
		Default = 7894224041,
		Aggressive = 7894224207,
		Scared = 7894223845,
		Taunt = 7894223537
	}
}

local function getPlainText(value: string?, flag2: boolean?) -- 10 equivalent calls inferred from this helper
	if not value then
		return ""
	end

	if flag2 then
		return (value:gsub("<br%s*/>", "\n"):gsub("<[^<>]->", ""))
	end

	return value
end

local function getGraphemeCount(p: string?, flag2: boolean?)
	local count = 0
	p = getPlainText(p, flag2) -- inferred equivalent call

	for _ in utf8.graphemes(p) do
		count += 1
	end

	return count
end

local function getWordCount(value: string) -- 1 equivalent call inferred from this helper
	local count = 0

	for _ in string.gmatch(value, "%S+") do
		count += 1
	end

	return Math.max(5, count)
end

local function getPageReadDelay(p: string, richText: boolean?) -- 1 equivalent call inferred from this helper
	p = getPlainText(p, richText) -- inferred equivalent call
	local v3 = getWordCount(p) / 3 -- inferred equivalent call

	return Math.clamp(v3 * 0.45, 0.75, 2.25)
end

local function hasOpenRichTextTag(value: string): boolean
	local matches = {}

	for k in value:gmatch("<(.-)>") do
		if k:match("^%s*br%s*/?%s*$") or k:match("/%s*$") then
			continue
		end

		local match = k:match("^%s*/%s*([%w]+)")

		if match then
			for i = #matches, 1, -1 do
				if matches[i] == match then
					table.remove(matches, i)
					break
				end
			end
		else
			local match2 = k:match("^%s*([%w]+)")

			if match2 then
				table.insert(matches, match2)
			end
		end
	end

	return #matches > 0
end

local function textFitsPage(p: string, flag2: boolean?, p2: number): boolean
	p = getPlainText(p, flag2) -- inferred equivalent call
	return TextService:GetTextSize(p, p2, Enum.Font.GothamBold, Vector2.new(512, 10000)).Y <= 108
end

local function trimLeadingWhitespace(value: string) -- 1 equivalent call inferred from this helper
	return (value:gsub("^%s+", ""))
end

local function isNaturalBreak(value: string, flag2: boolean?): boolean -- 1 equivalent call inferred from this helper
	value = getPlainText(value, flag2) -- inferred equivalent call
	return value:gsub("%s+$", ""):match("[%.%!%?%;:,]$") ~= nil
end

local function canUseNaturalBreak(value: string, flag2: boolean?)
	if flag2 and hasOpenRichTextTag(value) then
		return false
	end

	local v3 = false
	local count = 0
	local plainText = getPlainText(value, flag2) -- inferred equivalent call

	for _ in utf8.graphemes(plainText) do
		count += 1
	end

	if count >= 70 then
		return isNaturalBreak(value, flag2) -- inferred equivalent call
	end

	return v3
end

local function splitDialogText(text: string?, richText: boolean?, p: number)
	if not text or text == "" then
		return { "" }
	end

	if TextService:GetTextSize(getPlainText(text, richText), p, Enum.Font.GothamBold, Vector2.new(512, 10000)).Y <= 108 then -- inferred equivalent call
		return { text }
	end

	local v3 = ""
	local v4 = nil
	local result = {}

	for k, v5 in text:gmatch("(%s*)(%S+)") do
		local v6

		if v3 == "" then
			v6 = v5
		else
			v6 = k .. v5
		end

		local v7 = v3 .. v6

		if v3 == "" then
			v3 = v7
		elseif
			TextService:GetTextSize(getPlainText(v7, richText), p, Enum.Font.GothamBold, Vector2.new(512, 10000)).Y <= 108 -- inferred equivalent call
			or richText and hasOpenRichTextTag(v3)
		then
			v3 = v7
		else
			if v4 then
				table.insert(result, v4)
				v3 = trimLeadingWhitespace(v3:sub(#v4 + 1) .. v6) -- inferred equivalent call
			else
				table.insert(result, v3)
				v3 = v5
			end

			v4 = nil
		end

		local flag2

		if richText and hasOpenRichTextTag(v3) then
			flag2 = false
		else
			flag2 = false
			local count = 0
			local plainText = getPlainText(v3, richText) -- inferred equivalent call

			for _ in utf8.graphemes(plainText) do
				count += 1
			end

			if count >= 70 then
				if getPlainText(v3, richText):gsub("%s+$", ""):match("[%.%!%?%;:,]$") == nil then -- inferred equivalent call
					flag2 = false
				else
					flag2 = true
				end
			end
		end

		if flag2 then
			v4 = v3
		end
	end

	if v3 ~= "" then
		table.insert(result, v3)
	end

	return result
end

local function toggleTransparency(folder, flag2: boolean) -- 2 equivalent calls inferred from this helper
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = flag2 and 0 or 1
		end
	end
end

local function applySilhouette(folder)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Color = color
			descendant.Material = Enum.Material.SmoothPlastic

			if descendant.Transparency < 1 then
				descendant.Transparency = 0
			end

			if descendant:IsA("MeshPart") then
				descendant.TextureID = ""
			end
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			descendant.Transparency = 1
		elseif descendant:IsA("SurfaceAppearance") then
			descendant:Destroy()
		elseif descendant:IsA("SpecialMesh") then
			descendant.TextureId = ""
		elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
			descendant.ImageColor3 = color
		end
	end
end

local function isDialogHidden(speaker: string?, hidden: boolean?) -- 1 equivalent call inferred from this helper
	if hidden ~= nil then
		return hidden == true
	end

	if not speaker then
		return false
	end

	local asset = Asset("Dialog", speaker, true)
	return asset and asset.Hidden == true and true or false
end

local function toggleProp(clone: boolean, prop: string) -- 1 equivalent call inferred from this helper
	local props = clone:FindFirstChild("Props")
	local child = props and props:FindFirstChild(prop)

	if child then
		toggleTransparency(child, true) -- inferred equivalent call
	end
end

local function DialogCharacter(props)
	local state, setState = useState(nil)
	local state2, setState2 = useState(false)

	local ref = useRef(nil)
	local v3 = useRef(nil)

	local transparency = props.Transparency or 0
	local speaker = props.Speaker or "Commander"
	local emotion = props.Emotion or "Default"
	local flipped = props.Flipped
	local hidden = props.Hidden == true

	useEffect(function()
		local v4 = v2[speaker]

		if v4 and v4[emotion] then
			setState(v4[emotion])
		end
	end, { speaker, emotion })

	useEffect(function()
		if not (ref.current and v3.current) then
			return
		end

		local dialog = Assets:FindFirstChild("Dialog")

		if dialog then
			local child = dialog:FindFirstChild(speaker)

			if not child then
				setState2(true)
				return
			end

			local clone = child:Clone()

			if hidden then
				applySilhouette(clone)
			end

			local asset = Asset("Dialog", speaker, true)

			local poses = asset and asset.Poses
			clone:PivotTo(poses and (poses[emotion] or poses.Default or poses.Neutral) or CFrame.new())
			clone.Parent = ref.current

			local prop = clone:FindFirstChild("Prop")

			if prop then
				toggleTransparency(prop, false) -- inferred equivalent call
			end

			local heartbeatConnection = nil
			local child2 = clone.Animations:FindFirstChild(emotion)

			if child2 then
				local animationController = clone:FindFirstChildOfClass("AnimationController")
					or clone:FindFirstChildOfClass("Humanoid")

				if animationController then
					animationController:LoadAnimation(child2):Play(0, 1, asset and asset.AnimationSpeed or 1)

					if RunService:IsStudio() and not RunService:IsRunning() then
						heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
							ref.current:StepPhysics(dt)
						end)
					end
				end

				local prop2 = child2:GetAttribute("Prop")

				if prop2 then
					toggleProp(clone, prop2) -- inferred equivalent call
				end
			else
				warn(`Animation "{emotion}" not found for {speaker}`)
			end

			setState2(false)

			return function()
				if heartbeatConnection then
					heartbeatConnection:Disconnect()
					heartbeatConnection = nil
				end

				clone:Destroy()
			end
		end

		if flag then
			flag = false
			warn("Missing folder 'Dialog' from Assets in ReplicatedStorage. Make sure assets are in sync")
		end

		setState2(true)
	end, { speaker, emotion, hidden, ref, v3 })

	local createElement2 = React.createElement
	local fragment = React.Fragment
	local v4 = {
		Visible = not state2,
		Ambient = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1, 1),
		AnchorPoint = Vector2.new(0, 1),
		ImageColor3 = 0,
		ImageTransparency = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		Selectable = true,
		Size = 0,
		ZIndex = 2,
		CurrentCamera = 0
	}
	local imageColor

	if hidden then
		imageColor = color
	else
		imageColor = Color3.fromRGB(255, 255, 255)
	end

	v4.ImageColor3 = imageColor
	v4.ImageTransparency = transparency
	v4.BackgroundColor3 = Color3.fromRGB(0, 0, 0)

	v4.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v4.Position = UDim2.new(flipped and 1 or 0, -136, 1, 0)

	v4.Size = UDim2.fromOffset(320, 320)

	v4.CurrentCamera = v3
	local children = {
		dialogCharacter = createElement("ViewportFrame", v4, {
			camera = createElement("Camera", {
				CFrame = CFrame.new(0, 1.5, -4) * CFrame.Angles(0, -Math.rad(180), 0),
				ref = v3
			}),
			gradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.8, 0),
					NumberSequenceKeypoint.new(0.9, 0.2),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			worldModel = createElement("WorldModel", { ref = ref })
		}),
		dialogIcon = 0
	}

	local v5 = {
		Visible = state2,
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(flipped and 1 or 0, -95, 1, 0),
		Selectable = true,
		Size = UDim2.fromOffset(210, 210),
		Image = 0,
		ImageColor3 = 0,
		ImageTransparency = 0,
		ZIndex = 2
	}
	state = not temp and `rbxassetid://{state or 0}` or state
	v5.Image = state
	local imageColor2

	if hidden then
		imageColor2 = color
	else
		imageColor2 = Color3.fromRGB(255, 255, 255)
	end

	v5.ImageColor3 = imageColor2
	v5.ImageTransparency = transparency
	children.dialogIcon = createElement("ImageLabel", v5, {
		gradient = createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.8, 0),
				NumberSequenceKeypoint.new(0.9, 0.2),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})
	return createElement2(fragment, {}, children)
end

local function DialogActions(p)
	local actions = p.Actions or {}
	local flipped = p.Flipped
	local count = 0
	local children = {}

	for _ in actions do
		count += 1

		if count > 4 then
			break
		end
	end

	for k, action in actions do
		children[k] = createElement(Button, {
			Clicked = action.Clicked,
			Text = action.Text,
			Color = action.Color,
			Disabled = action.Disabled,
			LayoutOrder = action.LayoutOrder,
			Size = UDim2.new(1 / (count + 0.5), 0, 0, 48)
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0.5, flipped and -52 or 104, 1, 0),
		Size = UDim2.new(1, 0, 0, 64),
		ZIndex = 2
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, Math.map(count, 2, 4, 32, 10)),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		buttons = React.createElement(React.Fragment, {}, children)
	})
end

local function DialogContent(props)
	local v3 = useSound(props.Blip or "Blip", true)
	local maxVisibleGraphemes, v4 = useReactBinding(-1)
	local v5, v6 = useReactBinding(UDim2.fromOffset(0, 0))
	local textSize = useFontScale({ size = 22, min = 22, max = 22 })

	local textSize2 = useFontScale({ size = 32, min = 32, max = 32 })

	local state, setState = useState(1)
	local v7 = useRef(nil)
	local v8 = useRef(nil)
	local v9 = useRef(nil)
	local v10 = useRef(0)
	local v11 = useRef(nil)
	local v12 = useRef(nil)
	local v13 = useRef(nil)
	local v14 = useRef(false)
	local v15 = useRef(0)
	local v16 = useRef(false)

	local transparency = props.Transparency or 0
	local dialogId = props.DialogId
	local text = props.Text
	local richText = props.RichText
	local v17 = splitDialogText(text, richText, textSize)
	local clamped = Math.clamp(state, 1, #v17)
	local v18 = v17[clamped] or ""
	local flipped = props.Flipped
	local timeScaled = props.TimeScaled ~= false
	v12.current = props.VoiceLength
	v13.current = props.PageDurations
	v14.current = props.HasVoice == true

	local speaker = props.Speaker
	local text2

	if props.Hidden == true then
		text2 = "???"
	else
		text2 = props.DisplayName or speaker

		local asset = Asset("Dialog", speaker, true)
		text2 = asset and not props.DisplayName and asset.DisplayName or text2
	end

	local v19 = CutsceneConfig.SpeakerByName[text2]
	local textColor

	if v19 then
		textColor = v19.Color
	else
		textColor = CutsceneConfig.DefaultSpeakerColor
	end

	local function stopPageTimer() -- 5 equivalent calls inferred from this helper
		if v9.current then
			v9.current:Disconnect()
			v9.current = nil
		end
	end

	local function stopDialogTimer() -- 2 equivalent calls inferred from this helper
		if v11.current then
			v11.current:Disconnect()
			v11.current = nil
		end
	end

	local function stopTextAnimation() -- 3 equivalent calls inferred from this helper
		if v7.current then
			v7.current:Disconnect()
			v7.current = nil
		end

		if v8.current then
			v8.current:Disconnect()
			v8.current = nil
		end
	end

	local function skipTextAnimation(): boolean -- 1 equivalent call inferred from this helper
		if v15.current <= 0 or maxVisibleGraphemes:getValue() >= v15.current then
			return false
		end

		v16.current = true
		v4(v15.current)
		stopTextAnimation() -- inferred equivalent call
		return true
	end

	local function advancePage() -- 4 equivalent calls inferred from this helper
		if clamped >= #v17 then
			return
		end

		stopPageTimer() -- inferred equivalent call
		setState(clamped + 1)
	end

	local function scheduleNextPage() -- 3 equivalent calls inferred from this helper
		stopPageTimer() -- inferred equivalent call

		if clamped >= #v17 then
			return
		end

		local total = 0
		local pageReadDelay = getPageReadDelay(v18, richText) -- inferred equivalent call
		v9.current = RunService.Heartbeat:Connect(function(dt)
			local v20 = not timeScaled and 1 or v.State.TimeScale
			total += dt * v20

			local current = v13.current

			if current and current[clamped] then
				local v21 = current[clamped]

				if total < v21 then
					return
				end

				advancePage() -- inferred equivalent call
			else
				local current2 = v12.current

				if v14.current and current2 and current2 > 0 and #v17 > 1 then
					local v21 = current2 * (clamped / #v17)

					if total < 0.75 or v10.current < v21 then
						return
					end

					advancePage() -- inferred equivalent call
				else
					if total < pageReadDelay then
						return
					end

					advancePage() -- inferred equivalent call
				end
			end
		end)
	end

	useEffect(function()
		v10.current = 0
		stopDialogTimer() -- inferred equivalent call
		v11.current = RunService.Heartbeat:Connect(function(dt)
			local v20 = not timeScaled and 1 or v.State.TimeScale
			v10.current += dt * v20
		end)

		return function()
			stopDialogTimer() -- inferred equivalent call
		end
	end, { dialogId, text, timeScaled })

	useEffect(function()
		setState(1)
	end, { dialogId, text, richText, textSize })

	useEffect(function()
		if text == nil then
			return
		end

		local plainText = getPlainText(v18, richText) -- inferred equivalent call
		local total = 0
		local count = 0

		for _ in utf8.graphemes(plainText) do
			total += props.Glitch and Random.new():NextNumber(0.01, 0.2) * 1.1 or 0.02
			count += 1
		end

		local heartbeatConnection = nil
		local heartbeatConnection2 = nil
		v16.current = false
		v15.current = count
		stopPageTimer() -- inferred equivalent call
		stopTextAnimation() -- inferred equivalent call
		local thread = task.spawn(function()
			if v16.current then
				return
			end

			v4(-1)

			local v20 = not timeScaled and 1 or v.State.TimeScale

			if props.Glitch then
				local lastTime = tick()
				heartbeatConnection = RunService.Heartbeat:Connect(function()
					local v21 = tick() - lastTime

					if 0.02 * v20 < v21 then
						v6(UDim2.fromOffset((0.5 - Math.random()) * 8, (0.5 - Math.random()) * 8))

						lastTime = tick()
					end
				end)
				v8.current = heartbeatConnection
			end

			local total2 = 0

			if count <= 0 then
				v4(0)
				scheduleNextPage() -- inferred equivalent call
			else
				if v16.current then
					return
				end

				heartbeatConnection2 = RunService.Heartbeat:Connect(function(dt)
					total2 += dt * v20

					local clamped2 = Math.clamp(total2 / total, 0, 1)

					local floor = Math.floor(clamped2 * count)
					local value = maxVisibleGraphemes:getValue()

					if floor == value then
						return
					end

					if count <= floor then
						if heartbeatConnection then
							heartbeatConnection:Disconnect()
							heartbeatConnection = nil
							v8.current = nil
						end

						heartbeatConnection2:Disconnect()
						heartbeatConnection2 = nil
						v7.current = nil
					end

					if value < floor and props.Enabled then
						v3((1 + (0.15 - Math.random() * 0.3)) * v20)
					end

					v4(floor)

					if count <= floor then
						scheduleNextPage() -- inferred equivalent call
					end
				end)
				v7.current = heartbeatConnection2
			end
		end)

		return function()
			stopPageTimer() -- inferred equivalent call
			stopTextAnimation() -- inferred equivalent call
			task.cancel(thread)
		end
	end, { dialogId, textSize, text, v18, richText, clamped })

	local v20 = {
		Active = props.DisableSkip ~= true,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = transparency:map(function(p)
			return 0.6 + 0.4 * p
		end),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Position = UDim2.fromOffset(flipped and -50 or 104, 0),
		Size = UDim2.fromOffset(576, 180),
		[React.Event.InputBegan] = function(_, p)
			if
				p.UserInputType ~= Enum.UserInputType.MouseButton1 and p.UserInputType ~= Enum.UserInputType.Touch
				or props.DisableSkip == true
			then
				return
			end

			if skipTextAnimation() then -- inferred equivalent call
				scheduleNextPage() -- inferred equivalent call
			elseif clamped < #v17 then
				advancePage() -- inferred equivalent call
			elseif props.OnSkipDialog then
				stopPageTimer() -- inferred equivalent call
				props.OnSkipDialog()
			end
		end
	}
	local v21 = {
		uIStroke = createElement(
			"UIStroke",
			{
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2,
				Transparency = transparency
			},
			{
				uIGradient = createElement("UIGradient", {
					Rotation = flipped and 45 or 125,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}
		),
		speaker = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = text2,
			TextTransparency = transparency,
			TextColor3 = textColor,
			TextSize = textSize2,
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(34, 34, 34),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(-20, 0),
			Size = UDim2.fromOffset(0, 40)
		}, {
			uIStroke1 = createElement("UIStroke", {
				Color = Color3.fromRGB(39, 39, 39),
				Transparency = transparency,
				Thickness = 4
			}),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8)
			})
		}),
		uICorner = createElement("UICorner"),
		dialogRichText = 0
	}

	local v22 = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = 0,
		TextTransparency = 0,
		MaxVisibleGraphemes = 0,
		TextColor3 = 0,
		TextScaled = false,
		TextSize = 0,
		TextWrapped = true,
		RichText = 0,
		TextXAlignment = 0,
		TextYAlignment = 0,
		AnchorPoint = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		Size = 0
	}
	local text3

	if props.RichText then
		text3 = transparency:map(function(p)
			return `<stroke color="#272727" thickness="4" transparency="{p}">{v18}</stroke>`
		end)
	else
		text3 = v18
	end

	v22.Text = text3

	v22.TextTransparency = transparency
	v22.MaxVisibleGraphemes = maxVisibleGraphemes
	v22.TextColor3 = Color3.fromRGB(255, 255, 255)

	v22.TextSize = textSize

	v22.RichText = props.RichText
	v22.TextXAlignment = Enum.TextXAlignment.Left
	v22.TextYAlignment = Enum.TextYAlignment.Top
	v22.AnchorPoint = Vector2.new(0.5, 0.5)
	v22.BackgroundColor3 = Color3.fromRGB(34, 34, 34)

	v22.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v22.Position = v5:map(function(p)
		return UDim2.fromScale(0.5, 0.5) + p
	end)

	v22.Size = UDim2.fromScale(1, 1)
	v21.dialogRichText = createElement("TextLabel", v22, {
		uIStroke2 = createElement("UIStroke", {
			Color = Color3.fromRGB(39, 39, 39),
			Thickness = 4,
			Transparency = transparency
		}),
		uIPadding1 = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 32),
			PaddingLeft = UDim.new(0, 32),
			PaddingRight = UDim.new(0, 32),
			PaddingTop = UDim.new(0, 32)
		})
	})
	return createElement("Frame", v20, v21)
end

return function(props)
	local scale = useScale(1)
	local position = props.Position or UDim2.new(0.5, 0, 1, -96 * scale - 32)
	local v3 = useRef(nil)

	local v4 = useRef(props)
	local current

	if v4.current and props.Text ~= v4.current.Text and props.Text == nil then
		current = v4.current
	else
		current = props
	end

	if current.Text then
		v4.current = current
	end

	local text = current.Text
	local dialogId = current.DialogId
	local speaker = current.Speaker
	local emotion = current.Emotion
	local richText = current.RichText
	local flipped

	if current.Flipped == nil then
		flipped = current.Flip
	else
		flipped = current.Flipped
	end

	local blip = current.Blip
	local voice = current.Voice
	local voiceLength = current.VoiceLength
	local glitch = props.Glitch
	local dialogHidden = isDialogHidden(speaker, current.Hidden) -- inferred equivalent call
	local timeScaled = props.TimeScaled ~= false

	local enabled = props.Visible

	if enabled then
		if text == nil then
			enabled = false
		else
			enabled = speaker ~= nil
		end
	end

	local transparency, v5 = useTween({ start = 1, target = 1, info = TweenInfo.new(0.2) })

	useEffect(function()
		local v6 = 1 / (not timeScaled and 1 or v.State.TimeScale)
		local v7 = v6 == Math.huge and 0 or v6

		v5({
			target = enabled and 0 or 1,
			info = TweenInfo.new(0.2 * v7)
		})
	end, { enabled })

	useEffect(function()
		if not (enabled and voice and Sound) then
			return
		end

		local sound2 = Sound("Voice", {
			Properties = {
				Volume = 1,
				SoundId = voice,
				PlaybackSpeed = not timeScaled and 1 or v.State.TimeScale
			},
			Tag = "Dialog"
		})

		v3.current = sound2.Sound

		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			local sound = sound2.Sound

			if not sound then
				return
			end

			if not sound.IsPlaying then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			sound.PlaybackSpeed = not timeScaled and 1 or v.State.TimeScale
		end)

		sound2:Play()

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end

			sound2:Stop()
			v3.current = nil
		end
	end, { dialogId, voice, enabled, timeScaled })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.fromOffset(576, 180),
		Position = transparency:map(function(p)
			return position + UDim2.fromOffset(0, 40 * p * scale)
		end),
		Visible = transparency:map(function(p): boolean
			return p < 1
		end)
	}, {
		uiScale = createElement("UIScale", { Scale = scale }),
		buttons = props.Actions and createElement(DialogActions, {
			Actions = props.Actions,
			Flipped = flipped
		}),
		content = createElement(DialogContent, {
			DialogId = dialogId,
			Text = text,
			Speaker = speaker,
			DisplayName = current.DisplayName,
			RichText = richText,
			Hidden = dialogHidden,
			Flipped = flipped,
			Transparency = transparency,
			Blip = blip,
			Glitch = glitch,
			Enabled = enabled,
			HasVoice = voice ~= nil,
			VoiceLength = voiceLength,
			PageDurations = current.PageDurations,
			DisableSkip = current.DisableSkip,
			TimeScaled = timeScaled,
			OnSkipDialog = current.OnSkipDialog
		}),
		character = createElement(DialogCharacter, {
			Speaker = speaker,
			Emotion = emotion,
			Hidden = dialogHidden,
			Flipped = flipped,
			Transparency = transparency
		})
	})
end