local v = {
	background = Color3.fromRGB(24, 24, 24),
	surface = Color3.fromRGB(38, 38, 38),
	raised = Color3.fromRGB(56, 56, 56),
	hover = Color3.fromRGB(70, 70, 70),
	outline = Color3.fromRGB(90, 90, 90),
	text = Color3.fromRGB(255, 255, 255),
	muted = Color3.fromRGB(200, 200, 200),
	accent = Color3.fromRGB(0, 170, 255),
	onAccent = Color3.fromRGB(255, 255, 255),
	danger = Color3.fromRGB(220, 37, 37),
	onDanger = Color3.fromRGB(255, 255, 255),
	warning = Color3.fromRGB(255, 205, 75),
	success = Color3.fromRGB(80, 255, 83),
	font = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
	strongFont = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
}

return table.freeze(v)