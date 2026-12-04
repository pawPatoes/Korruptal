if CardSleeves then
    CardSleeves.Sleeve{
        key = "goober_sleeve",
        atlas = "krp_sleeves",
        pos = { x = 0, y = 0 },
        unlocked = false,
        unlock_condition = { deck = "b_krp_goober", stake = "stake_white" },
        loc_vars = function(self)
            local key = self.get_current_deck_key() == "b_krp_goober" and (self.key .. "_alt") or self.key
            return { key = key, vars = {} }
        end,
    apply = function (self, sleeve)
        if self.get_current_deck_key() ~= "b_krp_goober" then
            return G.P_CENTERS.b_krp_goober:apply(sleeve)
        end
    end,
    calculate = function (self, back, context)
        if self.get_current_deck_key() == "b_krp_goober" then
            if context.ante_change and context.ante_end then
                if Krp.check_room("joker", G.deck.sleeve_sprite, 1) then
                    G.E_MANAGER:add_event(Event({
                    func = function()
                        G.deck.sleeve_sprite:juice_up()
                        SMODS.add_card{
                            set = "Joker",
                            rarity = "krp_goober"
                        }
                    return true
                    end
                    }))
                end
            end
        end
    end,
    }
end