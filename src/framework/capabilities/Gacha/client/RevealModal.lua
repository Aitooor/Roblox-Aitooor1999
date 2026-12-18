--!strict
-- Manages the themed GachaReveal ScreenGui modal.

local Players = game:GetService("Players")

local Constants = require(script.Parent.Constants)
local ModalWidgets = require(script.Parent.ModalWidgets)

local RevealModal = {}

function RevealModal.new(theme: any): { show: (result: any) -> (), close: () -> () }
    local modalGui: ScreenGui? = nil

    local function close()
        if modalGui then
            modalGui:Destroy()
            modalGui = nil
        end
    end

    local function show(result: any)
        close()

        local player = Players.LocalPlayer
        local playerGui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
        if not playerGui then
            return
        end

        local item = if type(result.Item) == "table" then result.Item else {}
        local rarity = tostring(result.Rarity or item.Rarity or "Common")
        local rarityChannels = Constants.RARITY_COLORS[rarity] or theme.Accent
        local font = Constants.FONT_MAP[theme.Font] or Enum.Font.GothamBold
        local radius = if theme.Style == "Cyber" then 0 else theme.Corner

        local gui = Instance.new("ScreenGui")
        gui.Name = "GachaReveal"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 50
        gui.Parent = playerGui
        modalGui = gui

        local backdrop = ModalWidgets.createBackdrop(gui)
        local card = ModalWidgets.createCard(backdrop, theme, rarityChannels, radius)

        local badgeText = if result.IsPity then `{string.upper(rarity)} · PITY!` else string.upper(rarity)
        ModalWidgets.createLabel(
            card,
            "Rarity",
            UDim2.fromScale(0.5, 0.08),
            UDim2.fromOffset(280, 28),
            font,
            theme.TextSize,
            Constants.color3(rarityChannels),
            badgeText
        )
        ModalWidgets.createLabel(
            card,
            "ItemName",
            UDim2.fromScale(0.5, 0.25),
            UDim2.fromOffset(300, 36),
            font,
            theme.TitleSize,
            Constants.color3(theme.Text),
            tostring(item.Name or "Unknown Item")
        )

        local stats = if type(item.Stats) == "table" then item.Stats else {}
        local detailText =
            `{tostring(item.Slot or "Gear")} · ATK {stats.Attack or 0} · DEF {stats.Defense or 0} · SPD {stats.Speed or 0}`
        local detail = ModalWidgets.createLabel(
            card,
            "Detail",
            UDim2.fromScale(0.5, 0.45),
            UDim2.fromOffset(300, 44),
            font,
            theme.TextSize - 2,
            Constants.color3(theme.Muted),
            detailText
        )
        detail.TextWrapped = true

        local okButton = ModalWidgets.createCloseButton(card, font, theme, radius)
        okButton.Activated:Connect(close)
        backdrop.Activated:Connect(close)
    end

    return {
        show = show,
        close = close,
    }
end

return RevealModal
