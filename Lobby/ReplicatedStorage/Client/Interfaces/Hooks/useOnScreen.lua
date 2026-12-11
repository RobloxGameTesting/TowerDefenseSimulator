local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useState = React.useState

local function isRectVisible(vector2: Vector2, vector2_2: Vector2, absolutePosition: Vector2, absoluteSize: Vector2): boolean -- 2 equivalent calls inferred from this helper
	local v = vector2 + vector2_2
	local v2 = absolutePosition + absoluteSize

	return v2.X > vector2.X and absolutePosition.X < v.X and v2.Y > vector2.Y and absolutePosition.Y < v.Y
end

local function isVisibleInHierarchy(current): boolean
	while current do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end

		if current:IsA("LayerCollector") and not current.Enabled then
			return false
		end

		current = current.Parent
	end

	return true
end

local function useOnScreen(data)
	local enabled = data.enabled ~= false
	local state, setState = useState(false)

	useEffect(function()
		if not enabled then
			setState(false)
			return
		end

		local current = data.targetRef.current
		local current2

		if data.viewportRef then
			current2 = data.viewportRef.current
		else
			current2 = nil
		end

		local currentCamera

		if current2 then
			currentCamera = nil
		else
			currentCamera = workspace.CurrentCamera
		end

		if not current then
			setState(false)
			return
		end

		local v = false
		local connections = {}
		local thread = nil
		local instanceSet = {}

		local function updateVisibility()
			if v or not (current.Parent and isVisibleInHierarchy(current)) then
				if not v then
					setState(false)
				end
			else
				local v2 = true

				if current2 then
					if current2.Parent and isVisibleInHierarchy(current2) then
						local v3

						if current2:IsA("ScrollingFrame") then
							v3 = current2.AbsoluteWindowSize
						else
							v3 = current2.AbsoluteSize
						end

						v2 = isRectVisible( -- inferred equivalent call
							current2.AbsolutePosition,
							v3,
							current.AbsolutePosition,
							current.AbsoluteSize
						)
					else
						v2 = false
					end
				elseif currentCamera then
					v2 = isRectVisible( -- inferred equivalent call
						Vector2.zero,
						currentCamera.ViewportSize,
						current.AbsolutePosition,
						current.AbsoluteSize
					)
				end

				setState(v2)
			end
		end

		local function observe(instance, propertyName: string) -- 9 equivalent calls inferred from this helper
			table.insert(connections, instance:GetPropertyChangedSignal(propertyName):Connect(updateVisibility))
		end

		local function observeVisibilityHierarchy(current3)
			while current3 do
				if not instanceSet[current3] then
					if current3:IsA("GuiObject") then
						observe(current3, "Visible") -- inferred equivalent call
						instanceSet[current3] = true
					elseif current3:IsA("LayerCollector") then
						observe(current3, "Enabled") -- inferred equivalent call
						instanceSet[current3] = true
					end
				end

				current3 = current3.Parent
			end
		end

		observe(current, "AbsolutePosition") -- inferred equivalent call
		observe(current, "AbsoluteSize") -- inferred equivalent call
		observeVisibilityHierarchy(current)

		if current2 then
			observe(current2, "AbsolutePosition") -- inferred equivalent call
			observe(current2, "AbsoluteSize") -- inferred equivalent call
			observeVisibilityHierarchy(current2)

			if current2:IsA("ScrollingFrame") then
				observe(current2, "AbsoluteWindowSize") -- inferred equivalent call
				observe(current2, "CanvasPosition") -- inferred equivalent call
			end
		elseif currentCamera then
			observe(currentCamera, "ViewportSize") -- inferred equivalent call
		end

		thread = task.defer(function()
			thread = nil
			updateVisibility()
		end)

		return function()
			v = true

			if thread then
				task.cancel(thread)
			end

			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { enabled, data.targetRef, data.viewportRef })

	return state
end

return useOnScreen