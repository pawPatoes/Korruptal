SMODS.Joker{
    key = "gbr_distraught",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=1,y=1},
    rarity = "krp_goober",
    cost = 5,
    perishable_compat = false,
    get_weight = function (self, weight, args)
        return 0.05
    end,
    loc_txt = {
        name = "Distraught {C:krp_purple}Goober",
        text = {
            {
                "{C:krp_purple}Goober{} gains {X:purple,C:white}X#1#{} {C:purple}Score{} per", 
                "{C:attention}Consecutive{} hand played whilst", 
                "playing your least-leveled {C:attention}Poker Hand.",
                "{C:inactive}(Currently {X:purple,C:white}X#2#{C:inactive} Score)"
            },
            {
                "{C:inactive,s:0.8}The idea given by korruptal was",
                "{C:inactive,s:0.8}too weak, so here I buffed it :D"
            },
        },
        unlock = {
            "Get {C:attention}Obelisk{} to {X:mult,C:white}X2{} Mult",
            "{C:inactive}(Impossible)"
        }
    },
    unlocked = false,
    discovered = false,
    check_for_unlock = function (self, args)
        if G.STAGE ~= G.STAGES.RUN or not G.jokers then return false end
        for _, v in ipairs(SMODS.find_card("j_obelisk", true)) do
            if v.area == G.jokers then
                if v.ability.x_mult >= 2 then
                    return true
                end
            end
        end
        return false
    end,
    config = {
        immutable = {
            i_xscore = 1,
        },
        extra = {
            gain = 0.2
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extra.gain,
                card.ability.immutable.i_xscore
            }
        }
    end,
    calculate = function (self, card, context)
        if context.before and not context.blueprint then
            local count = { count = 0 }
            local target = { target = 0}
            for k, v in pairs(G.GAME.hands) do
                if k ~= context.scoring_name then
                    Krp.add(target, "target", 1, "+")
                    if G.GAME.hands[context.scoring_name].level <= v.level then
                        Krp.add(count, "count", 1, "+")
                    end
                end
            end
            if count.count == target.target then
                SMODS.scale_card(card, {
                    ref_table = card.ability.immutable,
                    ref_value = "i_xscore",
                    scalar_table = card.ability.extra,
                    scalar_value = "gain",
                    message_delay = Krp.recursive(G, "GAME", "Krp", "goober", "factory") and 0.2 or nil,
                    goober_scale = true,
                    goober = card
                })
                Krp.round(card.ability.immutable, "i_xscore", 1)
            else
                if not context.blueprint then
                    SMODS.reset_card(card, {
                        ref_table = card.ability.immutable,
                        ref_value = "i_xscore",
                        reset_value = 1,
                    })
                end
            end
        end
        if Krp.recursive(G, "GAME", "Krp", "goober", "factory") and context.goober_scale == true and context.goober ~= card and not context.blueprint then
            SMODS.scale_card(card, {
                ref_table = card.ability.immutable,
                ref_value = "i_xscore",
                scalar_table = card.ability.extra,
                scalar_value = "gain",
                message_delay = 0.2,
                goober_scale = false,
                goober = card
            })
            Krp.round(card.ability.immutable, "i_xscore", 1)
        end
        if context.after and card.ability.immutable.i_xscore ~= 1 then
            G.E_MANAGER:add_event(Event({
                trigger = 'after',
                delay = 0.3,
                func = function()
                    SMODS.calculate_effect({
                        xscore = card.ability.immutable.i_xscore
                    }, card)
                    return true
                end
            }))
        end
    end,
}