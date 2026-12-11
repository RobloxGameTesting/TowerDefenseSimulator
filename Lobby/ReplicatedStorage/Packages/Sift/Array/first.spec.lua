return function()
	local first = require(script.Parent.first)

	it("should return the first element of the given array", function()
		local v = first({ 1, 2, 3 })

		expect(v).to.equal(1)
	end)
end