return function()
	local removeIndices = require(script.Parent.removeIndices)

	it("should remove the elements at the given indices", function()
		local v = removeIndices({ 1, 2, 3, 4, 5 }, 2, 4)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).to.equal(5)
		expect(v[4]).never.to.be.ok()
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3, 4, 5 }

		removeIndices(v, 2, 4)

		expect(v[4]).to.equal(4)
	end)

	it("should remove indices at given negative indices", function()
		local v = removeIndices({ 1, 2, 3, 4, 5 }, -1, -3)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(3)
		expect(v[3]).to.equal(5)
		expect(v[4]).never.to.be.ok()
	end)
end