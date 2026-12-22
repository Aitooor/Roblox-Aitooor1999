--!strict
return function(rate: number, elapsed: number, remainder: number): (number, number)
    local amount = math.max(0, rate) * math.max(0, elapsed) + math.max(0, remainder)
    local whole = math.floor(amount)
    return whole, amount - whole
end
