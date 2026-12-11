local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local createElement = React.createElement
local v = {}

local v2 = nil

local function connectToStep(fn)
	if not v2 then
		v2 = HttpService:GenerateGUID(false)

		RunService:BindToRenderStep(v2, Enum.RenderPriority.First.Value, function(p: number)
			if next(v) then
				for k in pairs(v) do
					k(p)
				end
			else
				RunService:UnbindFromRenderStep(v2)
				v2 = nil
			end
		end)
	end

	v[fn] = true

	return function()
		v[fn] = nil
	end
end

local function extractProps(p, items)
	local props = {}

	for _, item in items do
		props[item] = p[item]
		p[item] = nil
	end

	return props
end

local function SpriteSheet(p)
	local clone = table.clone(p)
	local v3 = {}

	for _, v4 in {
		"elementType",
		"sheets",
		"looped",
		"loops",
		"onFinished",
		"playing",
		"from",
		"frameRate"
	} do
		v3[v4] = clone[v4]
		clone[v4] = nil
	end

	local image, v4 = useReactBinding("")
	local imageRectSize, v5 = useReactBinding(Vector2.zero)
	local imageRectOffset, v6 = useReactBinding(Vector2.zero)

	local elementType = v3.elementType or "ImageLabel"
	local sheets = v3.sheets or {}
	local looped = v3.looped ~= false
	local loops = v3.loops
	local playing = v3.playing ~= false
	local from = v3.from
	local frameRate = v3.frameRate or 60

	local ref = React.useRef(v3.onFinished)

	React.useEffect(function()
		ref.current = v3.onFinished
	end, { v3.onFinished })

	React.useEffect(function()
		if not playing then
			return
		end

		local total = 0
		local v7 = from or 1
		local v8 = 1
		local count = 0

		local v9 = nil
		v9 = connectToStep(function(p2: number)
			total += p2

			if total < 1 / frameRate then
				return
			end

			local v10 = sheets[v8]

			if not v10 then
				return
			end

			local grid = v10.grid
			local v11 = (v7 - 1) % grid.X
			local v12 = math.floor((v7 - 1) / grid.X)

			if (v10.max or grid.X * grid.Y) < v7 then
				v11 = 0
				v12 = 0
				v7 = from or 1
				v8 = v8 % #sheets + 1
				v10 = sheets[v8]
				local _grid = v10.grid
				count += 1

				if not looped or loops and loops <= count then
					v9()

					if ref.current then
						ref.current()
					end

					return
				end
			end

			local size = v10.size

			v5(size)
			v4(`rbxassetid://{v10.id}`)
			v6(Vector2.new(v11 * size.X, v12 * size.Y))

			total = 0
			v7 += 1
		end)

		return v9
	end, { sheets, playing, looped, loops, from, frameRate })

	clone.Image = image
	clone.ImageRectSize = imageRectSize
	clone.ImageRectOffset = imageRectOffset

	return createElement(elementType, clone, {})
end

return SpriteSheet