--!strict
-- Run headless: luau tests/capabilities/LocaleTranslator.spec.luau

local Assert = require("../../src/test/testkit/Assert")
local Translator = require("../../src/framework/capabilities/Locale/shared/Translator")

local source = table.concat({
    "Hola|Hello|Olá",
    "Te faltan %s monedas|You need %s more coins|Faltam %s moedas",
    "MalformedLine",
}, "\n")

local tbl = Translator.parse(source, { "ES", "EN", "PT" }, 1)
Assert.equal(Translator.translate(tbl, "Hola"), "Hola", "default ES entry")
Assert.equal(Translator.translate(tbl, "Unknown"), "Unknown", "missing key falls back to key")
Assert.equal(Translator.translate(tbl, "MalformedLine"), "MalformedLine", "malformed row ignored")
Assert.equal(Translator.translate(tbl, "Te faltan %s monedas", 50), "Te faltan 50 monedas", "ES interpolation")

Assert.equal(Translator.cycle(tbl), 2, "cycles to EN")
Assert.equal(Translator.translate(tbl, "Hola"), "Hello", "EN entry")
Assert.equal(Translator.translate(tbl, "Te faltan %s monedas", 25), "You need 25 more coins", "EN interpolation")

Assert.equal(Translator.cycle(tbl), 3, "cycles to PT")
Assert.equal(Translator.translate(tbl, "Hola"), "Olá", "PT entry")

Assert.equal(Translator.cycle(tbl), 1, "wraps back to ES")
Assert.equal(Translator.languageForLocale("en-us", { "es", "en", "pt" }), 2, "en-us resolves to EN")
Assert.equal(Translator.languageForLocale("pt-br", { "es", "en", "pt" }), 3, "pt-br resolves to PT")
Assert.equal(Translator.languageForLocale("fr-fr", { "es", "en", "pt" }), 1, "unknown locale defaults to first")

print("LocaleTranslator OK")
