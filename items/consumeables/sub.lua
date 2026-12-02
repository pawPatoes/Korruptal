SMODS.Consumable{
    set = "Tarot",
    key = "sub",
    atlas = "krp_consumeables",
    discovered = false,
    unlocked = true,
    pos = {x=0,y=0},
    loc_txt = {
        name = "{C:krp_alt_purple}Gifted Subscription",
        text = {
            {
                "Create a random {C:krp_purple}Goober{}.",
                "{C:inactive}(Must have room)"
            },
            {
                "{C:inactive}Snowers be like:"
            },
        },
    },
    can_use = function (self, card)
        if Krp_check_room("joker") then
            return true
        else
            return false
        end
    end,
    use = function (self, card, area, copier)
        local goobers = {}
        for _, v in ipairs(G.P_JOKER_RARITY_POOLS["krp_goober"]) do
            if SMODS.showman(v.key) or not next(SMODS.find_card(v.key, true)) then
                table.insert(goobers, v.key)
            end
        end
        if #goobers == 0 then
            goobers = {"j_krp_gbr_cry"}
        end
        G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.4,
                func = function()
                    play_sound("timpani")
                    SMODS.add_card{
                        key = pseudorandom_element(goobers, pseudoseed("sub_goober")),
                        area = G.jokers,
                        set = "Joker"
                    }
                    card:juice_up(0.3, 0.5)
                return true
            end
        }))
        delay(0.6)
    end,
}