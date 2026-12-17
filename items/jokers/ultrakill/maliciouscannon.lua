SMODS.Joker{
    key = "malice_railcannon",
    atlas = "krp_jokers2",
    pos = { x = 2, y = 0 },
    soul_pos = {
        x = 2, 
        y = 1,
        draw = function(card, scale_mod, rotate_mod)
            if not card.children.floating_sprite then return end
            local r = rotate_mod or 0
            local st = Krp.recursive(G, "KRP_RAIL")
            if st and st.card == card and st.gun_rot then
                r = Krp.local_add(r, st.gun_rot, "+")
            end
            card.children.floating_sprite:draw_shader('dissolve', 0, nil, nil, card.children.center, scale_mod, r, nil, 0.1 + 0.03 * math.sin(1.8 * G.TIMERS.REAL), nil, 0.6)
            card.children.floating_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center, scale_mod, r)
        end,
    },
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
            "Reduce {C:attention}Blind Size{} by {X:dark_edition,C:white}#2#%{C:attention,E:1} Permanently",
            "when {C:attention}#1#{} Jokers are {C:attention}Sold{}",
            "{C:inactive}(Resets at each reduction)",
            "{C:inactive}(Currently #3#)",
            },
            {
                "{C:inactive}(Values hardcoded)",
                "{C:inactive}(Takes effect in blind)"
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
                if card.ability.immutable.amount <= 0 then
                card.ability.immutable.ready = true
                    return {
                        message = localize("k_ready_ex"),
                        colour = G.C.FILTER
                    }
                end
                return {
                    message = card.ability.immutable.amount .. " Left!",
                    colour = G.C.FILTER
                }
            end
        end
        if context.setting_blind and card.ability.immutable.ready == true then
            card._malice_firing = true
            G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.5,
                blocking = true,
                blockable = true,
                func = function()
                    if not (G.GAME and G.GAME.blind and G.GAME.blind.in_blind) then
                        card._malice_firing = nil
                        return true
                    end
                    Krp.OBLITERATE_CARD(card, G.GAME.blind, true, 1, {
                        colour = G.C.MULT,
                        shot_sound = "krp_malicious_shot.ogg",
                        on_hit = function(targets)
                            card.ability.immutable.amount = 5
                            local blind = targets[1]
                            if blind then
                                blind.chips = (to_big(blind.chips) * (1 - card.ability.immutable.reduction / 100)):floor() -- :floor() my goat
                                Krp.add(G.GAME.starting_params, "ante_scaling", 1 - card.ability.immutable.reduction / 100, "*") -- 5/100 = 0.05, 1 - 0.05 = 0.95 i think
                                blind.chip_text = number_format(blind.chips)
                                blind:juice_up(0.5, 0.5)
                            end
                            card.ability.immutable.amount = 5
                            card.ability.immutable.ready = false
                            card._malice_firing = nil
                        end,
                    })
                    return true
                end
            }))
        end
        card.ability.immutable.amount = math.max(0, card.ability.immutable.amount)
    end,
    update = function(self, card, dt)
        if card.area == G.jokers and card.ability and card.ability.immutable and card.ability.immutable.ready == true then
            if G.STAGE == G.STAGES.RUN and G.STATE == G.STATES.SELECTING_HAND and G.GAME and G.GAME.blind and G.GAME.blind.in_blind and not G.KRP_RAIL and not card._malice_firing then
                card._malice_firing = true
                Krp.OBLITERATE_CARD(card, G.GAME.blind, true, 1, {
                    colour = G.C.MULT,
                    shot_sound = "krp_malicious_shot.ogg",
                    on_hit = function(targets)
                        local blind = targets[1]
                        if blind then
                            blind.chips = (to_big(blind.chips) * (1 - card.ability.immutable.reduction / 100)):floor()
                            Krp.add(G.GAME.starting_params, "ante_scaling", 1 - card.ability.immutable.reduction / 100, "*")
                            blind.chip_text = number_format(blind.chips)
                            blind:juice_up(0.5, 0.5)
                        end
                        card.ability.immutable.amount = 5
                        card.ability.immutable.ready = false
                        card._malice_firing = nil
                    end,
                })
            end
        end
    end,
}