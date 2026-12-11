local Constants = require(script.Parent.Parent.Constants)
local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
require(script.Parent.Parent.Types)
local VirtualRows = require(script.Parent.Parent.VirtualRows)

local MerchLayout = require(script.Parent.Parent.Parent.Components.MerchLayout)
local MerchSection = require(script.Parent.Parent.Parent.Components.MerchSection)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local Chrome = require(script.Parent.Chrome)
local Section = require(script.Parent.Section)
local BottomBuffer = require(script.Parent.Parent.Elements.BottomBuffer)
local ShowMore = require(script.Parent.Parent.Elements.ShowMore)

return function(props, vector2: Vector2?)
	local effectiveWindowSize = LayoutUtils.getEffectiveWindowSize(vector2)
	local v = {}
	local v2 = 0

	for _, sectionSpec in props.sectionSpecs do
		if sectionSpec.isMerch then
			local chrome = Chrome(v, sectionSpec, v2, effectiveWindowSize)
			local merch = props.merch
			local loading

			if merch then
				loading = merch.loading or false
			else
				loading = false
			end

			local products = merch and merch.products or {}
			local calculated = MerchLayout.calculate(products, props.visibleMerchRows)
			local append = VirtualRows.append
			local v3

			if loading then
				v3 = MerchLayout.EMPTY_HEIGHT
			else
				v3 = calculated.height
			end

			append(v, "Merch_Grid", UDim2.fromOffset(0, v3), effectiveWindowSize, React.createElement(MerchSection, {
				loading = loading,
				visibleRows = props.visibleMerchRows,
				products = products,
				onPrompt = merch and merch.onPrompt or function() end
			}), nil)

			v2 = chrome + 1

			if not loading and calculated.totalRows > MerchLayout.DEFAULT_VISIBLE_ROWS then
				VirtualRows.append(
					v,
					"Merch_ShowMore",
					UDim2.fromScale(1, 0.06),
					effectiveWindowSize,
					ShowMore(calculated.hasMore and "Show More" or "Show Less", v2, function()
						local onShowMoreMerch = props.onShowMoreMerch
						local v4

						if calculated.hasMore then
							v4 = calculated.visibleRows + 1
						else
							v4 = MerchLayout.DEFAULT_VISIBLE_ROWS
						end

						onShowMoreMerch(v4)
					end),
					nil
				)

				v2 += 1
			end
		else
			v2 = Section(
				v,
				sectionSpec,
				v2,
				props.expandedSections[sectionSpec.key] == true,
				props,
				effectiveWindowSize
			)
		end
	end

	VirtualRows.append(v, "BottomBuffer", Constants.BOTTOM_BUFFER_SIZE, effectiveWindowSize, BottomBuffer(v2), nil)

	return v
end