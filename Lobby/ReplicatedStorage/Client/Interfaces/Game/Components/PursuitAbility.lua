local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CircularRangeRing = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.CircularRangeRing)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useReplicatorBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorBinding)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)
local memo = React.memo
local Fragment = React.Fragment

local color = Color3.new(1, 1, 1)

return memo(function(p)
	local cursorPosition = p.cursorPosition
	local radius = useReplicatorBinding(
		useTagReplicatorInstance(p.model, "TowerReplicator", "Tower"),
		"PatrolRange",
		16
	)
	local ref = useRef()
	local attachment = useRef()
	local v = useRef()

	useEffect(function()
		local flightPos = p.model:FindFirstChild("FlightPos")

		if flightPos then
			attachment.current = flightPos.Node
		end
	end)

	local v2 = {
		ring = createElement(CircularRangeRing, {
			target = ref.current,
			radius = radius,
			color = color,
			alwaysOnTop = true
		}),
		pursuitAbilityPart = 0
	}

	local createPortal = ReactRoblox.createPortal

	local v3 = {
		attachment = createElement("Attachment", { ref = v }),
		beam = createElement("Beam", {
			FaceCamera = true,
			Transparency = NumberSequence.new(0),
			Texture = "rbxassetid://142506854",
			Color = ColorSequence.new(color),
			TextureSpeed = 2,
			TextureLength = 2.25,
			TextureMode = Enum.TextureMode.Static,
			Width0 = 3,
			Width1 = 3,
			Attachment0 = attachment,
			Attachment1 = v
		})
	}
	v2.pursuitAbilityPart = createPortal({
		part = createElement("Part", {
			Size = Vector3.new(1, 1, 1),
			Anchored = true,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			Transparency = 1,
			Position = cursorPosition,
			ref = ref
		}, v3)
	}, workspace)
	return createElement(Fragment, nil, v2)
end)