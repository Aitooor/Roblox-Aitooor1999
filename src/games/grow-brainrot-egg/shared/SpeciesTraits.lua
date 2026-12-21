--!strict
local v, rgb = Vector3.new, Color3.fromRGB
local dark, white, gold = rgb(31, 20, 61), rgb(255, 249, 226), rgb(255, 184, 30)
return function(id: string, shape: any, base: Color3, accent: Color3)
    local bird = id == "bonk_duck" or id == "drip_penguin"
    local frog = id == "oof_frog" or id == "omega_frog"
    local bot = id == "banana_bot"
    local capy = id == "sigma_capy" or id == "void_capy_king"
    if bird then
        shape("Belly", v(0, -0.55, 0.65), v(1.6, 1.15, 0.59), white)
        shape("Bill", v(0, -0.27, 1.04), v(if id == "bonk_duck" then 1.32 else 0.74, 0.48, 0.96), rgb(255, 128, 29))
    elseif bot then
        shape("Smile", v(0, -0.32, 1.05), v(0.58, 0.11, 0.14), white, 0, true)
        shape("Antenna", v(0, 1.23, 0), v(0.18, 0.7, 0.18), dark, 0, true)
        shape("Signal", v(0, 1.59, 0), v(0.46, 0.46, 0.46), accent).Material = Enum.Material.Neon
    elseif frog then
        shape("Smile", v(0, -0.17, 1), v(1.42, 0.34, 0.2), dark)
        shape("Tongue", v(0.25, -0.36, 1.06), v(0.49, 0.39, 0.2), rgb(255, 99, 159))
    else
        shape("Snout", v(0, -0.35, 0.91), v(if capy then 1.45 else 1.08, 0.76, 0.62), if capy then accent else white)
        shape("Nose", v(0, -0.23, 1.24), v(0.46, 0.28, 0.21), dark)
    end
    for _, s in { -1, 1 } do
        if bird then
            shape("Wing", v(s * 1.09, -0.18, 0), v(0.54, 1.32, 0.82), base, -s * 0.43)
        elseif bot then
            shape("Headphones", v(s * 1.15, 0, 0), v(0.51, 1.23, 1.18), accent)
        elseif frog then
            shape("Blush", v(s * 0.83, 0.02, 0.78), v(0.4, 0.23, 0.16), rgb(255, 134, 176))
        elseif id == "taco_crab" or id == "cosmic_shrimp" then
            shape("Arm", v(s * 1.05, 0, 0), v(0.5, 1.16, 0.5), base, -s * 0.85)
            shape("Claw", v(s * 1.49, 0.47, 0), v(0.84, 0.9, 0.82), accent)
            shape("Pincer", v(s * 1.67, 0.9, 0), v(0.34, 0.62, 0.44), accent, -s * 0.4)
        elseif id == "turbo_axolotl" or id == "galaxy_brain" then
            for k = -1, 1 do
                shape("Frill", v(s * 1.23, k * 0.53, 0), v(1, 0.42, 0.49), accent, k * s * 0.53)
            end
        else
            local tall = id == "laser_llama" or id == "rizz_doge"
            local col = if id == "yeet_panda" then dark else base
            shape("Ear", v(s * 0.82, 0.9, 0), v(0.79, if tall then 1.44 else 0.85, 0.62), col, -s * 0.45)
            shape("InnerEar", v(s * 0.86, 1, 0.23), v(0.48, if tall then 0.97 else 0.43, 0.21), accent, -s * 0.45)
        end
    end
    if id == "omega_frog" or id == "void_capy_king" then
        shape("Crown", v(0, 1.06, 0), v(1.45, 0.42, 1.03), gold)
        for i = -1, 1 do
            shape("Gem", v(i * 0.51, 1.35, 0), v(0.38, 0.8, 0.42), gold, -i * 0.38)
        end
    elseif id == "drip_penguin" or id == "rizz_doge" then
        shape("Scarf", v(0, -0.77, 0), v(2.25, 0.36, 1.98), rgb(242, 48, 93))
    elseif id == "neon_shark" then
        shape("Fin", v(0, 1.18, 0), v(0.32, 1.38, 0.8), accent, -0.5)
    end
end
