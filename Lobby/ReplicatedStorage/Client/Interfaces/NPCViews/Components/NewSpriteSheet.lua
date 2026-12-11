local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useBinding = React.useBinding

local function extractProps(p, items)
	local props = {}

	for _, item in items do
		props[item] = p[item]
		p[item] = nil
	end

	return props
end

return React.memo(function(data)
	local clone = table.clone(data.native or {})
	local v = {}

	for _, v2 in { "elementType", "sheets", "looped", "playing", "from", "frameRate" } do
		v[v2] = data[v2]
		data[v2] = nil
	end

	local image, v2 = useBinding("")
	local imageRectSize, v3 = useBinding(Vector2.zero)
	local imageRectOffset, v4 = useBinding(Vector2.zero)

	local elementType = v.elementType or "ImageLabel"
	local sheets = v.sheets or {}
	local looped = v.looped ~= false
	local playing = v.playing ~= false
	local from = v.from
	local frameRate = v.frameRate or 60

	local ref = React.useRef(nil)

	React.useEffect(function()
		local v5 = Maid.new()

		for _, sheet in sheets do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Image = `rbxassetid://{sheet.id}`
			imageLabel.Size = UDim2.fromOffset(23, 23)
			imageLabel.BackgroundTransparency = 1
			imageLabel.ImageTransparency = 0.99
			imageLabel.Position = UDim2.fromScale(0.5, 0.1)
			imageLabel.Parent = ref.current
			v5:Mark(imageLabel)
		end

		return function()
			v5:Sweep()
		end
	end, { ref })

	React.useEffect(function()
		if not playing then
			return
		end

		local total = 0
		local v5 = from or 1
		local v6 = 1
		local count = 0

		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			total += dt

			if total < 1 / frameRate then
				return
			end

			local v7 = sheets[v6]

			if not v7 then
				return
			end

			local grid = v7.grid
			local v8 = (v5 - 1) % grid.X
			local v9 = math.floor((v5 - 1) / grid.X)

			if (v7.max or grid.X * grid.Y) < v5 then
				v8 = 0
				v9 = 0
				v5 = from or 1
				v6 = v6 % #sheets + 1
				v7 = sheets[v6]
				local _grid = v7.grid
				count += 1

				if not looped then
					heartbeatConnection:Disconnect()
					return
				end
			end

			local size = v7.size

			v3(size)
			v2(`rbxassetid://{v7.id}`)
			v4(Vector2.new(v8 * size.X, v9 * size.Y))

			total = 0
			v5 += 1
		end)

		return function()
			pcall(function()
				heartbeatConnection:Disconnect()
			end)
		end
	end, data.deps or { sheets, playing, looped, from, frameRate })

	clone.Image = image
	clone.ImageRectSize = imageRectSize
	clone.ImageRectOffset = imageRectOffset
	clone.ref = ref

	return createElement(elementType, clone, data.children)
end)