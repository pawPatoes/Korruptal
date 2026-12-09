SMODS.Consumable{
    set = "Tarot",
    key = "sub_pay",
    atlas = "krp_consumeables",
    pos = {x=1,y=0},
    loc_txt = {
        name = "{C:krp_alt_purple}Paid Subscription",
        text = {
            {
                "Pay {C:money}$#1#{} upfront and an extra",
                "{C:money}$#1#{} {C:attention}Per Ante{} to keep a {C:mult}Rare {C:krp_purple}Goober{}.",
                "{C:inactive}(Must have room)"
            },
            {
                "{C:inactive}Cuz thats how they get you!",
                "{C:inactive,s:0.8}(Hardcoded value)"
            },
        },
    },
    loc_vars = function (self, info_queue, card)
        return {
            vars = {
                tostring((G.GAME and G.GAME.Krp and G.GAME.Krp.rental_rate or 5.99))
            }
        }
    end,
    can_use = function(self, card)
        if G.GAME.dollars + G.GAME.dollar_buffer >= (G.GAME and G.GAME.Krp and G.GAME.Krp.rental_rate or 5.99) and Krp.check_room("joker") then
            return true
        else
            return false
        end
    end,
    use = function (self, card, area, copier)
        local goobers = {}
        for _, v in ipairs(G.P_JOKER_RARITY_POOLS["krp_goober"]) do
            if SMODS.showman(v.key) or not next(SMODS.find_card(v.key, true)) then
                if v.get_weight and v:get_weight(1, {}) <= 0.05 then
                    table.insert(goobers, v.key)
                end
            end
        end
        if #goobers == 0 then
            goobers = {"j_krp_gbr_cry"}
        end
        ease_dollars(-(G.GAME and G.GAME.Krp and G.GAME.Krp.rental_rate or 5.99))
        card_eval_status_text(card, 'dollars', -(G.GAME and G.GAME.Krp and G.GAME.Krp.rental_rate or 5.99))
        G.E_MANAGER:add_event(Event({
                trigger = "after",
                delay = 0.4,
                func = function()
                    play_sound("timpani")
                    local chosen_goober = SMODS.add_card{
                        key = pseudorandom_element(goobers, pseudoseed("sub_goober")),
                        area = G.jokers,
                        set = "Joker",
                        stickers = {
                            "rental"
                        },
                        force_stickers = true,
                    }
                    chosen_goober.ability.KRP_from_sub = true
                    card:juice_up(0.3, 0.5)
                return true
            end
        }))
        delay(0.6)
    end,
}

Card.calculate_rental = function(self)
    local amount = G.GAME.rental_rate
    ---@diagnostic disable-next-line: param-type-mismatch
    if Krp.recursive(self, {"ability", "KRP_from_sub"}) == true then
        amount = (G.GAME and G.GAME.Krp and G.GAME.Krp.rental_rate or 5.99)
    end
    if self.ability.rental then
        ease_dollars(-amount)
        card_eval_status_text(self, 'dollars', -amount)
    end
end
SMODS.Sticker:take_ownership("rental", {
    calculate = function (self, card, context)
        if Krp.recursive(card, {"ability", "KRP_from_sub"}) == true then
            if context.ante_change and context.ante_end and not context.repetition and not context.individual then
                card:calculate_rental()
            end
        elseif context.end_of_round and not context.repetition and not context.individual then
            card:calculate_rental()
        end
    end,
    loc_vars = function (self, info_queue, card)
        local is_sub = (Krp.recursive(card, {"ability", "KRP_from_sub"}) == true)
        return {
            vars = {
                is_sub and tostring(G.GAME and G.GAME.Krp and G.GAME.Krp.rental_rate or 5.99) or (G.GAME.rental_rate or 1),
                is_sub and "ante" or "round"
            }
        }
    end,
    loc_txt = {
        name = "Rental",
        text={
        "Lose {C:money}$#1#{} at",
        "end of #2#",
        },
    }
}, true)