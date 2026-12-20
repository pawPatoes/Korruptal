SMODS.Joker{
    key = "gbr_o7",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=4,y=0},
    rarity = "krp_goober",
    cost = 6,
    loc_txt = {
        name = "o7 {C:krp_purple}Goober",
        text = {
            {
                "{C:krp_purple}Goober{} Gains {X:chips,C:white}X#1#{} chips per",
                "discarded {C:attention}Playing Card{},",
                "Resets at end of round.",
                "{C:inactive}(Currently {X:chips,C:white}X#2#{C:inactive} chips)"
            },
            {
                "{C:inactive,s:0.8,E:1}o7s.."
            },
        },
    },
    perishable_compat = false,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extra.gain,
                card.ability.immutable.i_xchips
            }
        }
    end,
    get_weight = function (self, weight, args)
        return 0.05
    end,
    config = {
        immutable = {
            i_xchips = 1,
        },
        extra = {
            gain = 0.1,
        },
    },
    score = function (self, card, context)
        if card.ability.immutable.i_xchips ~= 1 then
            return {
                xchips = card.ability.immutable.i_xchips,
                colour = G.C.CHIPS
            }
        end
    end,
    calculate = function(self, card, context)
        if (context.discard and not context.blueprint) or (Krp.recursive(G, "GAME", "Krp", "goober", "factory") and context.goober_scale == true and context.goober ~= card and not context.blueprint) then
            Krp.round(card.ability.immutable, "i_xchips", 1)
            SMODS.scale_card(card, {
                ref_table = card.ability.immutable,
                ref_value = "i_xchips",
                scalar_table = card.ability.extra,
                scalar_value = "gain",
                no_message = (context.goober_scale == true and not context.discard) or nil, -- factory-forced scales stay silent
                scaling_message = {
                    delay = 0.2,
                    colour = G.C.CHIPS,
                },
                goober_scale = not context.goober_scale,
                goober = card
            })
            Krp.round(card.ability.immutable, "i_xchips", 1)
        end
        if context.end_of_round and context.main_eval and not context.blueprint then
            SMODS.reset_card(card, {
                ref_table = card.ability.immutable,
                ref_value = "i_xchips",
                reset_value = 1,
                reset_message = {
                    colour = G.C.CHIPS,
                }
            })
        end
    end,
}