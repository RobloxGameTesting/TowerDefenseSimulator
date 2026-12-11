local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib"))
return {
	DropShadow = function(props)
		return React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24)
		})
	end
}