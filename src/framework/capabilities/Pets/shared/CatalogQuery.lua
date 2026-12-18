--!strict
-- Pure pet catalog lookup, purchase/equip eligibility rules, and state snapshots.

local CatalogTypes = require("./CatalogTypes")

export type Pet = CatalogTypes.Pet
export type Row = CatalogTypes.Row

local CatalogQuery = {}

function CatalogQuery.find(pets: { Pet }, id: string): (Pet?, number?)
    for index, pet in ipairs(pets) do
        if pet.Id == id then
            return pet, index
        end
    end
    return nil, nil
end

function CatalogQuery.ownedKey(pet: Pet): string
    return `pet_owned_{pet.Id}`
end

function CatalogQuery.canBuy(pet: Pet, owned: boolean, balance: number): (boolean, string?)
    if owned then
        return false, "already owned"
    end
    if type(balance) ~= "number" or balance ~= balance or balance < pet.Price then
        return false, "not enough coins"
    end
    return true, nil
end

function CatalogQuery.canEquip(pet: Pet, owned: boolean, equippedId: string?): (boolean, string?)
    if not owned then
        return false, "pet not owned"
    end
    if equippedId == pet.Id then
        return false, "already equipped"
    end
    return true, nil
end

function CatalogQuery.snapshot(pets: { Pet }, ownedMap: { [string]: boolean }, equippedId: string?): { Row }
    local rows: { Row } = {}
    for _, pet in ipairs(pets) do
        table.insert(rows, {
            Id = pet.Id,
            Name = pet.Name,
            Price = pet.Price,
            Owned = ownedMap[pet.Id] == true,
            Equipped = equippedId == pet.Id,
        })
    end
    return rows
end

return CatalogQuery
