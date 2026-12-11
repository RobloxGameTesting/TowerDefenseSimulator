local Container = require(script.Parent.Container)
local PrecisionState = {
	Version = 1,
	VERSION_ATTRIBUTE = "MoonliteCameraPrecisionVersion",
	COUNT_ATTRIBUTE = "MoonliteCameraPrecisionValues",
	VALUE_ATTRIBUTE = "MoonliteCameraCFrameV1",
	GENERATION_ATTRIBUTE = "MoonlitePrecisionGeneration",
	HEADER_ATTRIBUTE = "MoonlitePreparedHeader",
	ASSET_REQUIRED_ATTRIBUTE = "MoonlitePreparedAssetRequired",
	SCENE_REFERENCE_NAME = "_MoonlitePreparedScene",
	ASSET_REFERENCE_NAME = "_MoonlitePreparedAsset"
}

function PrecisionState.IsReady(instance)
	if instance:GetAttribute(PrecisionState.VERSION_ATTRIBUTE) ~= PrecisionState.Version then
		return false
	end

	local attribute = instance:GetAttribute(PrecisionState.COUNT_ATTRIBUTE)

	if
		type(attribute) ~= "number"
		or attribute ~= attribute
		or attribute < 0
		or attribute >= 1e999
		or attribute % 1 ~= 0
	then
		return false
	end

	local scene = instance:FindFirstChild("Scene")

	if not (scene and scene:IsA("StringValue")) then
		return false
	end

	if Container.IsContainer(scene) then
		local attribute2 = instance:GetAttribute(PrecisionState.GENERATION_ATTRIBUTE)
		local objectValue = instance:FindFirstChild(PrecisionState.SCENE_REFERENCE_NAME)
		local objectValue2 = instance:FindFirstChild(PrecisionState.ASSET_REFERENCE_NAME)
		local asset = instance:FindFirstChild("Asset")
		local attribute3 = instance:GetAttribute(PrecisionState.ASSET_REQUIRED_ATTRIBUTE)
		local v

		if
			attribute == 0
			and type(attribute2) == "string"
			and #attribute2 > 0
			and scene:GetAttribute(PrecisionState.GENERATION_ATTRIBUTE) == attribute2
			and scene:GetAttribute(PrecisionState.HEADER_ATTRIBUTE) == scene.Value
			and objectValue ~= nil
		then
			v = objectValue:IsA("ObjectValue")

			if v then
				if objectValue.Value == scene and objectValue2 ~= nil then
					v = objectValue2:IsA("ObjectValue")

					if v then
						if
							attribute3 == true and asset ~= nil and objectValue2.Value == asset
							or attribute3 == false and asset == nil and objectValue2.Value == nil
						then
							return (Container.IsReady(scene))
						end

						return false
					end
				else
					return false
				end
			end
		else
			return false
		end

		return v
	else
		if attribute == 0 then
			return true
		end

		local count = 0

		for _, cframeValue in scene:GetDescendants() do
			if not cframeValue:IsA("CFrameValue") then
				continue
			end

			local attribute2 = cframeValue:GetAttribute(PrecisionState.VALUE_ATTRIBUTE)

			if not (type(attribute2) == "string" and #attribute2 > 0) then
				continue
			end

			count += 1

			if attribute <= count then
				return true
			end
		end

		return false
	end
end

return PrecisionState