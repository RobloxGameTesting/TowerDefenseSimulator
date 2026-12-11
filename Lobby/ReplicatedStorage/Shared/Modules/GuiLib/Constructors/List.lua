local parent = script.Parent.Parent
require(parent:WaitForChild("LazyLoader"))
local listButton = parent:WaitForChild("Defaults"):WaitForChild("ListButton")

local _ = { SortOrder = Enum.SortOrder.LayoutOrder }

local function defaultButton(_, text)
	local clone = listButton:Clone()
	clone.Name = text .. "_button"
	clone.Label.Text = text
	return clone
end

return {
	Create = function(list, value, p, p2, p3)
		value = value or 1e999
		p2 = p2 or UDim.new(0, 0)
		local v = p or Enum.FillDirection.Vertical
		local v2 = p3 or defaultButton
		local count = #list
		local v3 = 1 / count

		local v4 = v == Enum.FillDirection.Vertical

		local listFrame = Instance.new("Frame")
		listFrame.Name = "ListFrame"
		listFrame.BorderSizePixel = 0

		local scrollFrame = Instance.new("ScrollingFrame")
		scrollFrame.Name = "ScrollFrame"
		scrollFrame.BackgroundTransparency = 1
		scrollFrame.BorderSizePixel = 0
		scrollFrame.Size = UDim2.new(1, 0, 1, 0)

		local v5 = (count - 1) / count
		local v6 = p2.Scale * v5
		local v7 = p2.Offset * v5
		local udim, udim2

		if v4 then
			udim = UDim2.new(0, 0, count / value, 0)
			udim2 = UDim2.new(1, 0, v3 - v6, -v7)
		else
			udim = UDim2.new(count / value, 0, 0, 0)
			udim2 = UDim2.new(v3 - v6, -v7, 1, 0)
		end

		scrollFrame.CanvasSize = udim

		local v8 = {}

		for i, item in ipairs(list) do
			local v9 = v2(i, item)
			v9.LayoutOrder = i
			v9.Size = udim2
			v9.Position = UDim2.new(0, 0, (i - 1) * v3, 0)

			if v4 then
				v9.Position += UDim2.new(0, 0, p2.Scale / count * (i - 1), p2.Offset / count * (i - 1))
			else
				v9.Position += UDim2.new(p2.Scale / count * (i - 1), p2.Offset / count * (i - 1), 0, 0)
			end

			v8[i] = v9
			v9.Parent = scrollFrame
		end

		listFrame.BackgroundTransparency = v8[1].BackgroundTransparency
		listFrame.BackgroundColor3 = v8[1].BackgroundColor3
		scrollFrame.Parent = listFrame

		return listFrame
	end
}