SMODS.Rarity{
    key = "goober",
    loc_txt = {
        name = "Goober"
    },
    badge_colour = SMODS.Gradients.krp_alt_purple,
    default_weight = 0.25,
    pools = {
        ["Joker"] = true,
    },
    allow_duplicates = false,
    get_weight = function()
        return 0.25
    end
}