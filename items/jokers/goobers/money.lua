SMODS.Joker{
    key = "gbr_rich",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=0,y=1},
    rarity = "krp_goober",
    cost = 10,
    discovered = false,
    unlocked = false,
    get_weight = function ()
        return 0.05
    end,
    blueprint_compat = false,
    loc_txt = {
        name = "Rich {C:krp_purple}Goober",
    text = {
            {
                "This {C:krp_purple}GOOBER{} will raise",
                "The {C:money}Interest{} cap by {C:money}$#2#{}."
            },
            {
                "{C:inactive,s:0.8}Pov: Me after being gifted a sub"
            },
        },
        unlock = {
            "Own {C:attention}2 Or More{}", 
            "To the Moon Jokers."
        }
    },
    check_for_unlock = function (self, args)
        if G.STAGE ~= G.STAGES.RUN then return false end
        if Krp.recursive(G, {"jokers"}) then
            local count = { count = 0}
            for _, _ in ipairs(SMODS.find_card("j_to_the_moon", true)) do
                Krp.add(count, "count", 1, "+")
            end
            if count.count >= 2 then
                return true
            else
                return false
            end
        end
    end,
    config = {
        extra = {
            raise = 25,
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                card.ability.extra.raise,
                card.ability.extra.raise / 5
            }
        }
    end,
    add_to_deck = function (self, card, from_debuff)
        Krp.add(G.GAME, "interest_cap", card.ability.extra.raise, "+")
    end,
    remove_from_deck = function (self, card, from_debuff)
        Krp.add(G.GAME, "interest_cap", (card.ability.extra.raise * -1), "+")
    end,
}
local apply_or_smth_idk_what_to_name_this_sob = Card.apply_to_run
Card.apply_to_run = function(self, card)
    local center = card or (self and self.config and self.config.center)
    apply_or_smth_idk_what_to_name_this_sob(self, card)
    if center.key == "v_money_tree" or center.key == "v_seed_money" then
        for _, v in ipairs(SMODS.find_card("j_krp_gbr_rich", false)) do
            if v.area == G.jokers then -- incase a mod does some BULLSHIT and moves it/removes it
                G.E_MANAGER:add_event(Event({
                    func = function()
                        Krp.add(G.GAME, "interest_cap", v.ability.extra.raise or 25, "+")
                    return true
                    end
                }))
                
            end
        end
    end
end
local old_add_round_eval_row = add_round_eval_row
---@diagnostic disable-next-line: lowercase-global
add_round_eval_row = function(config)
    local goobers = SMODS.find_card("j_krp_gbr_rich", false)
    local total_raise = { raise = 0 }
    for _, v in ipairs(goobers) do 
        Krp.add(total_raise, "raise", v.ability.extra.raise, "+")
    end
    local ok, val = Krp.recursive(config, {"name"})
    if ok and val == "interest" and G.GAME.dollars >= (G.GAME.interest_cap - total_raise.raise) + 5 then
        if #goobers > 0 then
            config.card = {
                juice_up = function(_, a, b)
                    for _, v in ipairs(goobers) do
                        if v.area == G.jokers then
                            SMODS.calculate_effect({
                                message = "Money!",
                                colour = G.C.MONEY,
                                instant = true,
                                func = function()
                                    v:juice_up(a, b)
                                    play_sound("coin1")
                                end,
                            }, v)
                        end
                    end
                end
            }
        end
    end
    return old_add_round_eval_row(config)
end