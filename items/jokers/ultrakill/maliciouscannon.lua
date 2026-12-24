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
        immutable = { -- biggest just in case bro :sob:
            reduction = 20,
            ready = true,
            old_hand_dolla_dolla = 1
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
            "Reduce Current {C:attention}Blind Size{} by {X:dark_edition,C:white}#1#%{}",
            "when {C:attention}1{} hand remains",
            "{C:attention}Extra Hands no longer give extra {C:money}${}",
            },
            {
                "{C:inactive}(Values hardcoded)",
                "{C:inactive}(Not permanent)"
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
                card.ability.immutable.reduction,
            }
        }
    end,
    update = function(self, card, dt)
        ---@diagnostic disable-next-line: param-type-mismatch
        if card.area == G.jokers and not card.debuff and Krp.recursive(G, "GAME", "modifiers") then
            local old_Uplus0024 = G.GAME.modifiers.money_per_hand
            if old_Uplus0024 ~= 0 then
                card.ability.immutable.old_hand_dolla_dolla = old_Uplus0024 or 1
                G.GAME.modifiers.money_per_hand = 0
            end
        end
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
        if context.setting_blind then
            card.ability.immutable.ready = true
            return
        end
        if G.GAME.current_round.hands_left == 1
            and G.GAME.blind and G.GAME.blind.in_blind
            and (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.HAND_PLAYED)
            and not context.end_of_round
            and card.ability.immutable.ready
        then
            card.ability.immutable.ready = false
            Krp.OBLITERATE_CARD(card, G.GAME.blind, true, 1, {
                colour = G.C.MULT,
                shot_sound = "krp_malicious_shot.ogg",
                on_hit = function(targets)
                    local blind = targets[1]
                    if blind then
                        blind.chips = (to_big(blind.chips) * (1 - card.ability.immutable.reduction / 100)):floor() -- :floor() my goat
                        blind.chip_text = number_format(blind.chips)
                        blind:juice_up(0.5, 0.5)
                    end
                end
            })
        end
    end
}