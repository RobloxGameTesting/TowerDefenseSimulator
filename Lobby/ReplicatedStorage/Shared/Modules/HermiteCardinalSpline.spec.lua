return function()
	local HermiteCardinalSpline = require(script.Parent.HermiteCardinalSpline)

	it("Should not be in debug mode", function()
		expect(HermiteCardinalSpline.DEBUG).to.equal(false)
	end)
end