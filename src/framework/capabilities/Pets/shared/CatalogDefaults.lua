--!strict
-- Default pet definitions used when no custom catalog is configured.

local CatalogTypes = require("./CatalogTypes")

export type Pet = CatalogTypes.Pet

local DEFAULTS: { Pet } = {
    {
        Id = "spark_slime",
        Name = "Spark Slime",
        Price = 50,
        Color = { 90, 220, 255 },
        EyeColor = { 255, 255, 255 },
        Size = 2.0,
    },
    {
        Id = "ember_cube",
        Name = "Ember Cube",
        Price = 150,
        Color = { 255, 115, 70 },
        EyeColor = { 255, 235, 120 },
        Size = 2.2,
    },
    {
        Id = "void_wisp",
        Name = "Void Wisp",
        Price = 400,
        Color = { 165, 95, 255 },
        EyeColor = { 120, 255, 240 },
        Size = 2.4,
    },
}

return DEFAULTS
