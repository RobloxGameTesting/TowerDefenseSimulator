return function()
	local removeValues = require(script.Parent.removeValues)

	it("should remove the elements with the given values", function()
		local v = removeValues({ 1, 2, 3, 4, 5 }, 2, 4)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).to.equal(5)
		expect(v[4]).never.to.be.ok()
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3, 4, 5 }

		removeValues(v, 2, 4)

		expect(v[4]).to.equal(4)
	end)
end