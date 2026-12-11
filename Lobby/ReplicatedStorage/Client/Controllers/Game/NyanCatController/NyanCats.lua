local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Sift = require(ReplicatedStorage.Packages.Sift)
local SpriteSheet = require(ReplicatedStorage.Client.Interfaces.Components.SpriteSheet)

local createElement = React.createElement

local NyanCats = {}

function NyanCat(p)
	local part = p.part

	local element = createElement("SurfaceGui", { Adornee = part }, { createElement(SpriteSheet, {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			sheets = {
				{
					id = 104735412893211,
					grid = Vector2.new(4, 1),
					size = Vector2.new(204.2, 143),
					max = 5
				}
			},
			frameRate = 18
		}) })

	return ReactRoblox.createPortal(element, part)
end

function NyanCatApp(p)
	return Sift.Array.map(p.parts, function(part, p2)
		return createElement(NyanCat, { key = p2, part = part })
	end)
end

function NyanCats.create()
	local v = Maid.new()

	local nyanCats = Instance.new("Folder")
	nyanCats.Name = "NyanCats"
	v:Mark(nyanCats)

	local parts = {}

	for _ = 1, 20 do
		local part = Instance.new("Part")
		part.Transparency = 1
		part.Anchored = true
		part.CanCollide = false
		part.Size = Vector3.new(26, 16, 1)
		part.Parent = nyanCats

		table.insert(parts, part)
	end

	local root = ReactRoblox.createRoot(Instance.new("Folder"))
	v:Mark(function()
		root:unmount()
	end)

	root:render(createElement(NyanCatApp, { parts = parts }))

	local total = 0

	RunService:BindToRenderStep("nyan-cats", Enum.RenderPriority.Camera.Value - 1, function(p)
		total += p

		for i = 1, 20 do
			local v2 = parts[i]

			if not v2 then
				continue
			end

			local v3 = (i - 1) / 20 * 3.141592653589793 * 2 + total * 0.5235987755982988

			v2.CFrame = CFrame.new(
				math.cos(v3) * 90,
				math.sin(v3 * 4 + i * 3.141592653589793 / 7 * 33) * 4 + 15,
				math.sin(v3) * 90
			) * CFrame.Angles(0, -v3 + 1.5707963267948966, 0)
		end
	end)

	v:Mark(function()
		RunService:UnbindFromRenderStep("nyan-cats")
	end)

	nyanCats.Parent = workspace

	return function()
		v:Sweep()
	end
end

return NyanCats