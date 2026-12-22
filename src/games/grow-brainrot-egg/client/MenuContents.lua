--!strict
local render = require(script.Parent.ModalRender).tab
local daily = require(script.Parent.DailyCards)
local codes = require(script.Parent.CodeEntry)

return function(tab: string, state: any, remotes: any, t: any, pages: any, refresh: () -> (), navigate: (string) -> ())
    pages.begin(tab)
    if tab == "daily" then
        daily(state, remotes, t, pages.add)
    elseif tab == "codes" then
        codes(pages.widget, remotes, t, pages.add)
    else
        render(tab, state, remotes, t, pages.add, refresh, navigate)
    end
    pages.draw()
end
