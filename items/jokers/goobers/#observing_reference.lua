SMODS.Joker{
    key = "observe",
    atlas = "krp_jokers",
    pos = { x = 1, y = 0 },
    soul_pos = { x = 5, y = 1 },
    rarity = "krp_goober",
    cost = 5,
    unlocked = true,
    discovered = false,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    loc_txt = {
        name = "#Observing {C:krp_purple}Goober{}",
        text = {
            {
                "This ABSOLUTE {C:krp_purple}GOOBER{} will show u",
                "the next 5 cards to be drawn {C:red}:fire:{}"
            },
            {
                "{C:attention,s:0.6}#1#", "{C:attention,s:0.6}#2#", "{C:attention,s:0.6}#3#", "{C:attention,s:0.6}#4#", "{C:attention,s:0.6}#5#"
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        if next(SMODS.find_card(self.key, true)) and Krp.recursive(G, {"deck", "cards"}) then
            local cards = {}
            local deck = G.deck.cards
            for i = 0, 4 do
                local v_IS_THAT_A_REFERENCE_WHA_im_delusional_rn_bro_omg_is_that_delulu_office_reference, v = nil, deck[#deck - i]
                v_IS_THAT_A_REFERENCE_WHA_im_delusional_rn_bro_omg_is_that_delulu_office_reference = nil -- NOO MY DELUSIONS
                cards[i + 1] = v and (v.base.value .. " of " .. v.base.suit) or "Bro HOW is ur deck lower than 5 cards"
            end
            return {
                vars = {
                    cards[1],
                    cards[2],
                    cards[3],
                    cards[4],
                    cards[5],
                }
            }
        else
            return {
                vars = {
                    "u don't own me",
                    "u don't own me",
                    "u don't own me",
                    "u don't own me",
                    "u don't own me",
                }
            }
        end
    end,
}