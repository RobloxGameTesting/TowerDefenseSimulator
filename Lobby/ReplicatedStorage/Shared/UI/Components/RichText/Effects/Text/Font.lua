return {
	DesiredType = "Word",
	render = function(p): boolean
		local props = p.props
		local v = p.labels:Get()

		for _, v2 in ipairs(v) do
			if props.color then
				v2.TextColor3 = Color3.fromHex(props.color)
			end

			if props.style then
				v2.Font = props.style
			end

			if props.stroke then
				(v2:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", v2)).Thickness = tonumber(props.stroke)
			end

			if not props.strokeTransparency then
				continue
			end

			local uiStroke = v2:FindFirstChildOfClass("UIStroke")

			if uiStroke then
				uiStroke.Transparency = tonumber(props.strokeTransparency)
			end
		end

		return true
	end
}