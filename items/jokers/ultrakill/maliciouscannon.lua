SMODS.Joker{
    key = "malice_railcannon",
    atlas = "krp_jokers2",
    pos = { x = 2, y = 0 },
    soul_pos = { x = 2, y = 1 },
    rarity = 3,
    cost = 12,
    unlocked = false,
    discovered = false,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = false,
    config = {
        immutable = {
            amount = 5, -- biggest just in case bro :sob:
            reduction = 5,
            ready = false
        }
    },
    pools = {
        ["railcannon"] = true
    },
    immutable = true,
    loc_txt = {
        name = "Malicious Railcannon",
        text = {
            {
            "Reduce {C:attention}Blind Size{} by {X:dark_edition,C:white}#2#%{} Permanently",
            "when {C:attention}#1#{} Jokers are {C:attention}Sold{}",
            "{C:inactive}(Resets at each reduction)",
            "{C:inactive}(Currently #3#)",
            },
            {
                "{C:inactive}(Values hardcoded)",
                "{C:inactive}(Takes effect on blind start)"
            },
        },
        unlock = {
            "Score {C:attention}10X{} the {C:attention}Blind Size{}",
            "in {C:attention}One Hand{}"
        }
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.immutable.amount,
                card.ability.immutable.reduction,
                card.ability.immutable.ready == false and "not ready" or "ready!"
            }
        }
    end,
    check_for_unlock = function(self, args)
        if args.type == "chip_score" then
            local ok, val = pcall(function()
                local blind = Krp.recursive(G.GAME, "blind", "chips")
                if blind and to_big(args.chips) >= to_big(blind) * 10 then
                    return true
                end
            end)
            return (ok and val) or false -- juuuuuuuuuuuuuuuuust in case :D
        end
    end,
    calculate = function(self, card, context)
        if context.selling_card then
            if Krp.recursive(context, "card", "ability", "set") == "Joker" then
                Krp.add(card.ability.immutable, "amount", -1, "+")
            end
            if card.ability.immutable.amount <= 0 then
                card.ability.immutable.amount = 5
                card.ability.immutable.ready = true
            end
        end
        if context.setting_blind and card.ability.immutable.ready == true then
            G.E_MANAGER:add_event(Event({
                blocking = true,
                blockable = true,
                func = function()
                    Krp.OBLITERATE_CARD(card, G.GAME.blind, true, 1, {
                        colour = G.C.eblindsize,
                        on_hit = function(targets)
                            local blind = targets[1]
                            blind.chips = (to_big(blind.chips) * (1 - card.ability.immutable.reduction / 100)):floor() -- :floor() my goat
                            Krp.add(G.GAME.starting_params, "ante_scaling", 1 - card.ability.immutable.reduction / 100, "*") -- 5/100 = 0.05, 1 - 0.05 = 0.95 i think
                            blind.chip_text = number_format(blind.chips)
                            blind:juice_up(0.5, 0.5)
                        end,
                    })
                    card.ability.immutable.ready = false
                    return true
                end
            }))
        end
    end,
}