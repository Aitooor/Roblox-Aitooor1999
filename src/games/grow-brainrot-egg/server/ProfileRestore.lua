--!strict
return function(profile: any, data: any)
    if not data then
        return
    end
    profile.starterEgg = data.starterEgg == true
    if not data.milestoneTimes and data.creatures and #data.creatures > 0 then
        profile.milestoneTimes.FirstPet = -1
    end
    for key, value in pairs(data) do
        if key == "ownedAvatars" or key == "claimedPlaytime" then
            local flags = {}
            for id, flag in pairs(value) do
                flags[tonumber(id) or 0] = flag
            end
            profile[key] = flags
        elseif key == "giantEggReserve" or profile[key] ~= nil then
            profile[key] = value
        end
    end
    for _, pet in profile.creatures do
        pet.baseCps = pet.baseCps or pet.cps or 1
    end
end
