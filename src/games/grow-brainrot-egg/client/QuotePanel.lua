--!strict
local Quote = require(script.Parent.RobuxQuote)

return function(offer: any, t: any, remotes: any, pages: any, close: () -> (), current: () -> boolean)
    local draw: (any) -> ()
    local function paint()
        if not current() then
            return
        end
        pages.begin("robux")
        draw(pages.add)
        pages.draw()
    end
    draw = Quote(offer, t, function(key: string)
        remotes.BuyRobuxItem:FireServer(key)
        close()
    end, paint)
    paint()
end
