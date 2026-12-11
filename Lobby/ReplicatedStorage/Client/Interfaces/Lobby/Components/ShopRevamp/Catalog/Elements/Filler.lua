local Constants = require(script.Parent.Parent.Constants)
local Container = require(script.Parent.Container)

return function()
	return Container(Constants.CONTENT_WIDTH_SCALE * Constants.SECTION_WIDTH_SCALE, {})
end