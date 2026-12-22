--!strict
return function(t: (string) -> string, add: any, theme: any)
    local items = {
        { "Banana Astronaut", 8 },
        { "egg_neon", 22 },
        { "egg_crystal", 30 },
        { "coins", 40 },
    }
    for _, item in items do
        add(t(item[1]) .. "\n" .. tostring(item[2]) .. "%", theme.BG_TOP, nil)
    end
end
