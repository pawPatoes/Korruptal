local fake_levelup = function(card, context)
    local hand = context.scoring_name -- didnt steal this from level_up_hand what r u saying?
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
        play_sound('tarot1')
        card:juice_up(0.8, 0.5)
        G.TAROT_INTERRUPT_PULSE = true
        return true
    end}))
    update_hand_text({delay = 0}, {mult = '+0', StatusText = true})
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.9, func = function()
        play_sound('tarot1')
        card:juice_up(0.8, 0.5)
        return true
    end}))
    update_hand_text({delay = 0}, {chips = '+0', StatusText = true})
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.9, func = function()
        play_sound('tarot1')
        card:juice_up(0.8, 0.5)
        G.TAROT_INTERRUPT_PULSE = nil
        return true
    end}))
    update_hand_text({sound = 'button', volume = 0.7, pitch = 0.9, delay = 0}, {level = '+0'})
    delay(1.3)
    local chips = context.before and G.GAME.hands[hand].chips or 0
    local mult = context.before and G.GAME.hands[hand].mult or 0
    local level = context.before and G.GAME.hands[hand].level or nil
    update_hand_text({delay = 0}, {
        chips = chips,
        mult = mult,
        level = level
    })
end
SMODS.Joker{
    key = "dreamachine",
    atlas = "krp_jokers",
    pos = {x=0,y=0},
    config = {
        card_limit = 1
    },
    loc_txt = {
        name = "Dream-Machine",
        text = {
            {
                "Makes you {C:dark_edition,E:2}Hallucinate{}.",
                "{C:attention}+1 #1#{} Slot."
            },
            {
                "Please take me I'm {E:1,s:1.5,X:edition,C:dark_edition}FUNNY{}!"
            },
        },
    },
    rarity = 1,
    cost = -5,
    discovered = false,
    unlocked = true,
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                (card.area and (card.area == G.consumeables or card.area == G.deck or card.area == G.hand or card.area == G.play or card.area == G.discard))
                and "Bro how am I not in ur joker slots"
                or "Joker"
            }
        }
    end,
    calculate = function(self, card, context)
        if context.individual and (context.cardarea == G.play or (context.cardarea == G.hand and not context.end_of_round)) then
            local denum = context.cardarea == G.play and 3 or 4
            local triggers = math.random(1, 2) == 1 and 2 or 1
            for i = 1, triggers do
                if i > 1 then
                    SMODS.calculate_effect({
                        message = localize("k_again_ex"),
                        colour = G.C.FILTER,
                    }, (context.other_card or card))
                end
                local value = math.random(1, 2) == 1 and "Mult" or "Chips"
                local sound = value:lower() == "mult" and "multhit1" or value:lower() == "chips" and "chips1"
                local xvalue = math.random(1, 2) == 1 and "xmult" or "xchips"
                local xsound = xvalue:lower() == "xmult" and "multhit2" or xvalue:lower() == "xchips" and "xchips"
                local evalue = math.random(1, 2) == 1 and "emult" or "echips"
                local esound = evalue:lower() == "emult" and "emult" or "echip"
                if math.random(1, denum) == 1 then
                    SMODS.calculate_effect({
                        message = "+0 " .. value,
                        sound = sound,
                        colour = G.C[value:upper()],
                        func = function()
                            G.E_MANAGER:add_event(Event({ func = function() card:juice_up(); return true end }))
                        end,
                    }, context.other_card)
                end
                if math.random(1, (denum + 1)) == 1 then
                    SMODS.calculate_effect({
                        message = "+0 " .. value,
                        sound = sound,
                        colour = G.C[value:upper()],
                        func = function()
                            G.E_MANAGER:add_event(Event({ func = function() card:juice_up(); return true end }))
                        end,
                        extra = {
                            message = "X1 " .. xvalue:sub(2):gsub("^%l", string.upper),
                            sound = xsound,
                            colour = xvalue == "xmult" and G.C.MULT or G.C.CHIPS,
                            func = function()
                                G.E_MANAGER:add_event(Event({ func = function() card:juice_up(); return true end }))
                            end,
                        }
                    }, context.other_card)
                end
                if math.random(1, (denum + 2)) == 1 then
                    local e_amt = math.random(1, 3)
                    SMODS.calculate_effect({
                        message = string.rep("^", e_amt) .. "1 " .. evalue:sub(2):gsub("^%l", string.upper),
                        sound = "talisman_" .. string.rep("e", e_amt) .. esound:sub(2),
                        colour = G.C.DARK_EDITION,
                        func = function()
                            G.E_MANAGER:add_event(Event({ func = function() card:juice_up(); return true end }))
                        end,
                    }, context.other_card)
                end
            end
        end
        if context.before then
            if math.random(1, 2) == 1 then
                SMODS.calculate_effect({
                    message = "Level up!",
                    colour = G.C.SECONDARY_SET.Planet,
                    func = function()
                        fake_levelup(card, context)
                    end,
                }, card)
            end
        end
        if context.after then
            if math.random(1, 2) == 1 then
                SMODS.calculate_effect({
                    message = "Level up!",
                    colour = G.C.SECONDARY_SET.Planet,
                    func = function()
                        fake_levelup(card, context)
                    end,
                }, card)
            end
        end
        if math.random(1, 4) == 1 then
            if context.individual and context.cardarea == G.hand then
                SMODS.calculate_effect({
                    message = "$0",
                    colour = G.C.MONEY,
                    sound = "coin" .. math.random(1, 7),
                    func = function()
                        G.E_MANAGER:add_event(Event({ func = function() card:juice_up(); return true end }))
                    end,
                }, context.other_card)
            end
        end
        if context.other_joker then
            if math.random(1, 2) == 1 then
                SMODS.calculate_effect({
                    message = localize("k_again_ex"),
                    colour = G.C.FILTER,
                    func = function()
                        G.E_MANAGER:add_event(Event({ func = function() card:juice_up(); return true end }))
                    end,
                }, context.other_joker)
            end
        end
        if math.random(1, 1000) == 67 then
            SMODS.calculate_effect({
                message = localize("k_upgrade_ex"),
                colour = G.C.FILTER,
            }, card)
        end
    end,
}