--!strict
-- Locale (client): manages active language selection and bound TextLabel updates.

local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Translator = require(ReplicatedStorage.Framework.Capability.Locale.Translator)

local Locale = { Id = "Locale" }

function Locale.Init(ctx: any): any
    local cfg = if type(ctx.Config) == "table" and type(ctx.Config.Locale) == "table" then ctx.Config.Locale else {}
    local languages: { string } = if type(cfg.Languages) == "table" then cfg.Languages else { "ES", "EN", "PT" }
    local codes: { string } = if type(cfg.Codes) == "table" then cfg.Codes else { "es", "en", "pt" }
    local source = if type(cfg.Source) == "string" then cfg.Source else ""
    local initial = Translator.languageForLocale(LocalizationService.RobloxLocaleId, codes)
    local tbl = Translator.parse(source, languages, initial)
    local bound: { [TextLabel]: string } = {}

    local function t(key: string, arg: any?): string
        return Translator.translate(tbl, key, arg)
    end

    local function bind(label: TextLabel, key: string)
        label.AutoLocalize = false
        bound[label] = key
        label.Text = t(key)
        label.Destroying:Once(function()
            bound[label] = nil
        end)
    end

    local function cycle(): number
        local nextId = Translator.cycle(tbl)
        for label, key in bound do
            if label.Parent then
                label.Text = t(key)
            end
        end
        return nextId
    end

    return {
        names = tbl.languages,
        dict = tbl.dict,
        labels = bound,
        getId = function(): number
            return tbl.id
        end,
        setSource = function(newSource: string, preserveId: boolean?)
            local nextTbl = Translator.parse(newSource, languages, if preserveId then tbl.id else initial)
            tbl.dict = nextTbl.dict
            tbl.id = nextTbl.id
            for label, key in bound do
                if label.Parent then
                    label.Text = t(key)
                end
            end
        end,
        t = t,
        bind = bind,
        cycle = cycle,
    }
end

return Locale
