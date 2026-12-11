local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local StudioElements = {}

function StudioElements.strokeThickness(p: number?)
	if not p then
		return 0.02
	end

	if p > 1 then
		return p / 100
	end

	return p
end

function StudioElements.scaledStroke(options, p)
	local clone = table.clone(options or {})
	clone.Thickness = StudioElements.strokeThickness(clone.Thickness)
	clone.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize

	return createElement("UIStroke", clone, p)
end

function StudioElements.textStroke(options, p)
	local clone = table.clone(options or {})
	clone.Thickness = clone.Thickness or 0.05
	clone.LineJoinMode = clone.LineJoinMode or Enum.LineJoinMode.Miter

	return StudioElements.scaledStroke(clone, p)
end

function StudioElements:strokedText(color: Color3?, value: number?, value2: number?)
	local children = self.Children or {}
	self.Children = nil
	children.Stroke = StudioElements.textStroke({
		Color = color or Color3.fromRGB(0, 0, 0),
		Thickness = value or 0.05,
		Transparency = value2 or 0
	})

	return createElement("TextLabel", self, children)
end

return StudioElements