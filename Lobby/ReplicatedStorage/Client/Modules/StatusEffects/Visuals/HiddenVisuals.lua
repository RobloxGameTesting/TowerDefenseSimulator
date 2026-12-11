local HiddenVisuals = {}

function HiddenVisuals.onAdded(p, _)
	local model = p.Model

	if not model then
		return nil
	end

	local transparenciesByDescendant = {}

	for _, descendant in model:GetDescendants() do
		if not (descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture")) then
			continue
		end

		transparenciesByDescendant[descendant] = descendant.Transparency
		descendant.Transparency += (1 - descendant.Transparency) * 0.5
	end

	return { originals = transparenciesByDescendant }
end

function HiddenVisuals.onRemoved(_, _, p)
	if not (p and p.originals) then
		return
	end

	for k, original in p.originals do
		if k and k.Parent then
			k.Transparency = original
		end
	end
end

return HiddenVisuals