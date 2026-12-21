--!strict
-- Art-directed templates. Other species use the procedural character builder.
local models: { [string]: string } = {
    mew_cat = "BrainrotCat",
    glitch_cat = "BrainrotCat",
    pizza_dino = "BrainrotDino",
    skibi_slime = "BrainrotAlien",
}
return function(id: string): string
    return models[id] or id
end
