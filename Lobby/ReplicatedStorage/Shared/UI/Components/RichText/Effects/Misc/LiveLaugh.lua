local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local LiveLaugh = {}
LiveLaugh.DesiredType = "Word"
LiveLaugh.Particle = "LiveLaugh"

function LiveLaugh.getColor(_)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
	})
end

function LiveLaugh.render(state)
	local parent = state.container:Get()

	if parent == state.root then
		parent = state.labels:Get()[1]
	end

	if not state.created then
		for _, v in ipairs(state.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
			v.FontFace = Font.new(
				"rbxasset://fonts/families/IndieFlower.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Italic
			)
		end

		Create("UIGradient", { Name = "UIGradient", Parent = parent })

		Create("UIStroke", { Name = "UIStroke", Thickness = 3, Transparency = 0.4, Parent = parent })

		state.created = true
	end

	local adornee = state.adornee

	if not adornee then
		return
	end

	for _, beam in adornee["1"]:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee["1"]
		beam.Attachment1 = adornee["2"]
	end

	return true
end

function LiveLaugh.cleanUp(p)
	local adornee = p.adornee

	if not adornee then
		return
	end

	for _, attachment in adornee:GetChildren() do
		if attachment:IsA("Attachment") then
			attachment:Destroy()
		end
	end
end

return LiveLaugh