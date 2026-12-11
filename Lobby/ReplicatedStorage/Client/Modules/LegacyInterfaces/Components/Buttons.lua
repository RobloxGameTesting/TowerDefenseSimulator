local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
require(ReplicatedStorage.Shared.Modules.Utils.table)

game:GetService("TweenService")

local Hover = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Hover)
require(ReplicatedStorage.Shared.Modules.Render)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = {}
local v2 = nil
local v3 = nil

local object = setmetatable({}, {
	__call = function(p, p2)
		return p.new(p2)
	end
})

object.__index = object

local function propertyExists(p, p2) -- 1 equivalent call inferred from this helper
	return pcall(function()
		return p[p2]
	end)
end

function object.init(_, ...)
	v2, v3 = ...
end

function object.new(instance)
	local maid = Maid.new()
	local v4, v5 = Hover.new(instance)

	local object2 = setmetatable({
		instance = instance,
		maid = maid,
		signals = {
			clicked = Signal.new(),
			mouse_up = Signal.new(),
			mouse_down = Signal.new(),
			mouse_enter = Signal.new(),
			mouse_exit = Signal.new()
		}
	}, object)

	function object2:Exit()
		if v[self.instance] ~= nil then
			v[self.instance] = nil
		end

		self.maid:Sweep()
	end

	function object2:IsHovering()
		return self.Hovering
	end

	function object2:IsMouseDown()
		return self.MouseDown
	end

	instance.MouseButton1Down:Connect(function(...)
		object2.signals.mouse_down:Fire(...)
	end)

	instance.MouseButton1Up:Connect(function(...)
		object2.signals.mouse_up:Fire(...)
	end)

	instance.MouseButton1Click:Connect(function(...)
		object2.signals.clicked:Fire(...)
	end)

	v4:Connect(function(...)
		object2.signals.mouse_enter:Fire(...)
	end)

	v5:Connect(function(...)
		object2.signals.mouse_exit:Fire(...)
	end)

	instance.AncestryChanged:Connect(function()
		object2:Exit()
	end)

	return object2
end

function object:Default(onClicked)
	return function(data)
		local multiplierSpeed = data.MultiplierSpeed or 8

		local sizeMultiplyHover = data.SizeMultiplyHover or 1.15

		local sizesByName = {}
		local v4 = 1
		local lerped = 1

		for _, v5 in next, self.instance:GetDescendants() do
			if propertyExists(v5, "Size") and v5.Size then -- inferred equivalent call
				sizesByName[v5.Name] = v5.Size
			end
		end

		sizesByName[self.instance.Name] = self.instance.Size

		local function mouseEntered()
			if not self:IsMouseDown() then
				v4 = sizeMultiplyHover
			end

			self.Hovering = true
		end

		local function mouseLeft()
			v4 = 1
			self.Hovering = false
		end

		local function mouseDown()
			v4 = sizeMultiplyHover + (data.SizeAddDown or 0.05)
			self.MouseDown = true
		end

		local function mouseUp()
			v4 = if self:IsHovering() then sizeMultiplyHover else 1

			self.MouseDown = false
		end

		if onClicked then
			self.maid:Mark(self.signals.clicked:Connect(onClicked))
		end

		self.maid:Mark(self.signals.mouse_enter:Connect(mouseEntered))
		self.maid:Mark(self.signals.mouse_exit:Connect(mouseLeft))

		self.maid:Mark(self.signals.mouse_down:Connect(mouseDown))
		self.maid:Mark(self.signals.mouse_up:Connect(mouseUp))

		v[self.instance] = function(p)
			local min = Math.min(p * multiplierSpeed, 1)

			lerped = Math.lerp(lerped, v4, min)

			local v5 = sizesByName[self.instance.Name]
			self.instance.Size = UDim2.new(
				v5.X.Scale * lerped,
				v5.X.Offset * lerped,
				v5.Y.Scale * lerped,
				v5.Y.Offset * lerped
			)

			for _, descendant in pairs(self.instance:GetDescendants()) do
				if not sizesByName[descendant.Name] then
					continue
				end

				local v6 = sizesByName[descendant.Name]

				descendant.Size = UDim2.new(
					v6.X.Scale * lerped,
					v6.X.Offset * lerped,
					v6.Y.Scale * lerped,
					v6.Y.Offset * lerped
				)
			end
		end

		return self
	end
end

function object.Update(p)
	for _, v4 in pairs(v) do
		v4(p)
	end
end

return object