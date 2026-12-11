local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Controllers = ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local MatchmakingStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ViewController = require(Controllers.ViewController)

local useAtom = require(Hooks.useAtom)
local useFFlag = require(Hooks.useFFlag)
local useMediaQuery = require(Hooks.useMediaQuery)
local useScale = require(Hooks.useScale)
local useSound = require(Hooks.useSound)
local useSpring = require(Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef

local function useMatchmakingState() -- 1 equivalent call inferred from this helper
	if RunService:IsRunning() then
		return useAtom(MatchmakingStore.getCanStartMatchmaking)
	end

	return true
end

local function HudPlayButton(props)
	local visible = props.Visible ~= false
	local v = useMatchmakingState() -- inferred equivalent call
	local v2 = (RunService:IsStudio() or useFFlag("matchmaking.play-button-disabled", false) ~= true) and v
	local v3 = useSound("Click")

	local v4, v5 = useSpring(1, 0.6, 40, true)
	local v6, v7 = useSpring(0, 0.8, 20, true)
	local mapped = v6:map(function(p)
		return 1 - p
	end)

	local v8, v9 = ReactFlow.useSpring({ speed = 2, damper = 0.5, start = 2, target = 6 })

	local v10, v11 = useBinding(false)
	local v12 = useRef(tick())
	local v13 = useScale(1)

	useEffect(function()
		if not visible then
			return
		end

		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if tick() - v12.current > 4 then
				v12.current = tick()
				v9({ force = 5 })
			end
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { visible })

	useEffect(function()
		v7(visible and v2 and 1 or 0)
	end, { visible, v2 })

	return createElement("Frame", {
		LayoutOrder = props.LayoutOrder,
		Size = props.Size or UDim2.fromOffset(200, 10),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.new(0.5, 0, 1, -140 * (useMediaQuery("large") and 1 or 0.75)),
		Visible = v6:map(function(p): boolean
			return p > 0.01
		end)
	}, {
		aspectRatio = props.disableAspectRatio ~= true and createElement("UIAspectRatioConstraint", {
			AspectRatio = 4,
			AspectType = Enum.AspectType.ScaleWithParentSize
		}),
		content = createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(80, 255, 86),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			ImageColor3 = Color3.fromRGB(89, 255, 186),
			ScaleType = Enum.ScaleType.Tile,
			Selectable = true,
			TileSize = UDim2.fromOffset(45, 45),
			BackgroundTransparency = mapped,
			Size = UDim2.fromScale(1, 1),
			Position = mapped:map(function(p)
				return UDim2.new(0.5, 0, 0.5, 0) + UDim2.new(0, 0, 0, 40 * p)
			end),
			[React.Event.MouseButton1Down] = function()
				v5(1 - 0.1 * v13)
			end,
			[React.Event.MouseButton1Up] = function()
				v5(v10:getValue() and 1 + 0.1 * v13 or 1)
				v3()

				if not RunService:IsRunning() then
					return
				end

				ViewController:setView("PromptMatchmaking")
			end,
			[React.Event.MouseEnter] = function()
				v5(1 + 0.1 * v13)
				v11(true)
			end,
			[React.Event.MouseLeave] = function()
				v5(1)
				v11(false)
			end
		}, {
			scale = createElement("UIScale", {
				Scale = v4:map(function(p)
					return p * (props.phone and 0.7 or 1)
				end)
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			dropShadow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Image = "rbxassetid://18610113607",
				ImageColor3 = Color3.fromRGB(85, 255, 82),
				ImageTransparency = mapped,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 16, 1, 16),
				SliceCenter = Rect.new(8, 8, 54, 54),
				Visible = v10:map(function(p)
					return p
				end),
				ZIndex = -1
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
				}),
				Rotation = 90
			}),
			uIStroke1 = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Transparency = mapped,
				Thickness = React.joinBindings({ v6, v8 }):map(function(list)
					return list[2] * list[1] * 2
				end)
			}),
			textLabel1 = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.5),
				Text = "PLAY",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = mapped,
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true
			}, {
				uIStroke2 = createElement("UIStroke", {
					Color = Color3.fromRGB(40, 68, 17),
					LineJoinMode = Enum.LineJoinMode.Bevel,
					Transparency = mapped,
					Thickness = 3
				})
			})
		})
	})
end

return React.memo(HudPlayButton)