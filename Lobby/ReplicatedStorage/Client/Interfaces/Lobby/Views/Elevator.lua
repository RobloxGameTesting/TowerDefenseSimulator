local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ElevatorConfig = require(ReplicatedStorage.Shared.Modules.ElevatorConfig)
local React = require(ReplicatedStorage.Shared.UI.React)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local world = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Elevator.world)

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useAttributes = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttributes)

local Fragment = React.Fragment
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local createElement = React.createElement
local memo = React.memo(function(props)
	local screen = props.screen
	local neon = props.neon
	local railing = props.railing
	local light = props.light
	local glow = props.glow
	local beams = props.beams

	local settings = useAttributes(props.model)
	local timer = settings.Timer
	local map = settings.Map
	local players = settings.Players
	local customIcon = settings.CustomIcon or nil
	local forcedColor = settings.ForcedColor or nil
	local forcedDifficulty = settings.ForcedDifficulty or nil
	local dontChangeColor = settings.DontChangeColor or nil
	local gameModeColor = ElevatorConfig.getGameModeColor(settings.Type, settings.Difficulty)

	local display = props.model:FindFirstChild("Display")

	local v = useMemo(function()
		return Instance.new("Color3Value")
	end, {})

	useEffect(function()
		local changedConnection = v.Changed:Connect(function(color)
			if glow then
				glow.Color = color
			end

			for _, beam in beams do
				beam.Color = ColorSequence.new(color)
			end
		end)

		return function()
			changedConnection:Disconnect()
		end
	end, { beams, glow, v })

	useEffect(function()
		return function()
			spr.stop(v)

			if neon then
				spr.stop(neon)
			end

			if railing then
				spr.stop(railing)
			end

			if light then
				spr.stop(light)
			end

			v:destroy()
		end
	end, { light, neon, railing, v })

	useEffect(function()
		if not gameModeColor or dontChangeColor then
			return
		end

		if neon then
			spr.target(neon, 1, 2, { Color = gameModeColor })
		end

		if railing then
			spr.target(railing, 1, 2, { Color = gameModeColor })
		end

		if light then
			spr.target(light, 1, 2, { Color = gameModeColor })
		end

		spr.target(v, 1, 2, { Value = gameModeColor })

		return function()
			if neon then
				spr.stop(neon)
			end

			if railing then
				spr.stop(railing)
			end

			if light then
				spr.stop(light)
			end
		end
	end, { gameModeColor, light, neon, railing, v, dontChangeColor })

	if screen then
		return ReactRoblox.createPortal(createElement("SurfaceGui", {
			AutoLocalize = false,
			CanvasSize = Vector2.new(600, 432),
			ClipsDescendants = true,
			PixelsPerStud = 20,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Adornee = screen
		}, {
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5)
			}),
			content = createElement(world, {
				settings = settings,
				timer = timer,
				map = map,
				forcedIcon = customIcon,
				forcedColor = forcedColor,
				forcedDifficulty = forcedDifficulty,
				players = players,
				has3DPlayerCount = display,
				onMap = function() end
			})
		}), screen)
	end

	return nil
end)

return function()
	local state, setState = useState({})

	useEffect(function()
		local function addElevator(folder)
			local screen

			if folder:GetAttribute("NoScreen") then
				screen = nil
			else
				screen = folder:FindFirstChild("Screen")
			end

			local glow = folder:FindFirstChild("Glow")
			local surfaceAppearance = nil
			local pointLight = nil
			local neon = folder:FindFirstChild("Neon")
			local railing = folder:FindFirstChild("Railing", true)

			if not (railing and railing:IsA("BasePart")) then
				railing = nil
			end

			local beams = {}

			for _, beam in folder:GetDescendants() do
				if beam:IsA("Beam") then
					table.insert(beams, beam)
				end
			end

			if screen then
				local surfaceGui = screen:FindFirstChild("SurfaceGui")

				if surfaceGui then
					surfaceGui:Destroy()
				end

				pointLight = screen:FindFirstChild("PointLight")

				if pointLight then
					pointLight.Brightness = 0.95
				end
			end

			if glow then
				surfaceAppearance = glow:FindFirstChild("SurfaceAppearance")
			end

			setState(function(p)
				local clone = table.clone(p)

				clone[folder] = {
					beams = beams,
					model = folder,
					light = pointLight,
					neon = neon,
					railing = railing,
					glow = surfaceAppearance,
					screen = screen
				}

				return clone
			end)
		end

		local connection = CollectionService:GetInstanceAddedSignal("Elevator"):Connect(addElevator)
		local connection2 = CollectionService:GetInstanceRemovedSignal("Elevator"):Connect(function(p)
			setState(function(p2)
				if not p2[p] then
					return p2
				end

				local clone = table.clone(p2)
				clone[p] = nil
				return clone
			end)
		end)

		for _, v in CollectionService:GetTagged("Elevator") do
			addElevator(v)
		end

		return function()
			connection:Disconnect()
			connection2:Disconnect()
		end
	end, {})

	return createElement(Fragment, {}, (useMemo(function()
		local children = {}

		for _, v in state do
			children[v.model] = createElement(memo, v)
		end

		return children
	end, { state })))
end