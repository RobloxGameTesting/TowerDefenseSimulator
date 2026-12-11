return function()
	local copyDeep = require(script.Parent.copyDeep)

	it("should return a copy of the given array", function()
		local v = { 1, 2, 3 }

		local v2 = copyDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.equal(3)
	end)

	it("should copy nested arrays", function()
		local v = {
			1,
			2,
			{ 3, 4 }
		}

		local v2 = copyDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).never.to.equal(v[3])
	end)

	it("should copy metatables", function()
		local v = {
			{ 1, 2, 3 },
			{ 4, 5, 6 },
			(setmetatable({}, {
				__index = function() end
			}))
		}

		local v2 = copyDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(function()
			return (getmetatable(v2[3]))
		end).to.be.a("function")
	end)
end