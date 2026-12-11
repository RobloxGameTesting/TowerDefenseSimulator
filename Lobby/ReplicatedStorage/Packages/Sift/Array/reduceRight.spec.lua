return function()
	local reduceRight = require(script.Parent.reduceRight)

	it("should reduce the given array from the right", function()
		local v = reduceRight({ 1, 2, 3 }, function(p, p2)
			return p + p2
		end, 0)

		expect(v).to.equal(6)
	end)

	it("should reduce the given array from the right, using the last element as the initial value", function()
		local v = reduceRight({ 1, 2, 3 }, function(p, p2)
			return p - p2
		end)

		expect(v).to.equal(0)
	end)

	it("should reduce the array from the right, even if the array has a falsy initial value", function()
		local v = reduceRight({ true, false, true }, function(p, p2)
			return p or p2
		end, false)

		expect(v).to.equal(true)
	end)
end