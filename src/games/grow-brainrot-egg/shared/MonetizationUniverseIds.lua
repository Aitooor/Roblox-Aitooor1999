--!strict
-- Columns: DEV (10791950585) and PROD (10792505334). Keep IDs isolated by universe.

local IDS: { [string]: { number } } = {
    x2_luck = { 2132610677, 2132172609 },
    x4_luck = { 2132196464, 2132166651 },
    triple_hatch = { 2129288561, 2132754607 },
    super_magnet = { 2132640497, 2130654592 },
    x2_coins = { 2129668528, 2132424511 },
    x2_damage = { 2132142195, 2128894860 },
    vip = { 2129108789, 2129548805 },
    super_speed = { 2130750802, 2130804866 },
    instant_hatch = { 3749845397, 3749843944 },
    server_meteor_shower = { 3749845419, 3749843965 },
    server_glitch_boss = { 3749845521, 3749844094 },
    boost_x5_15m = { 3749794283, 3749793629 },
    boost_x10_30m = { 3749794287, 3749793637 },
    skip_rebirth = { 3749794297, 3749793646 },
    secret_egg_pack = { 3749794301, 3749793653 },
    spins_x5 = { 3749794309, 3749793660 },
    season_pass_premium = { 3749794314, 3749793666 },
    skip_pass_tier = { 3749794321, 3749793675 },
    flash_sale = { 3749845533, 3749844105 },
    gift_vip = { 3749845543, 3749844117 },
    avatar_5 = { 3749794329, 3749793685 },
    avatar_6 = { 3749794337, 3749793698 },
    avatar_7 = { 3749794342, 3749793708 },
}

return IDS
