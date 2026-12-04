if CardSleeves then
    CardSleeves.Sleeve{
        key = "nonnewton_sleeve",
        atlas = "krp_sleeves",
        pos = { x = 1, y = 0 },
        config = {
            ante_scaling = 0.5,
            extra = {
                temp_chips = 0,
                temp_mult = 0,
                temp_score = 0
            },
        },
        unlocked = false,
        unlock_condition = { deck = "b_krp_non_newton", stake = "stake_white" },
        loc_vars = function(self)
            local key = self.get_current_deck_key() == "b_krp_non_newton" and (self.key .. "_alt") or self.key
            return { key = key, vars = {} }
        end,
        apply = function (self, sleeve)
            if self.get_current_deck_key() == "b_krp_non_newton" then
                sleeve.config.ante_scaling = 3
            else
                sleeve.config.ante_scaling = 0.5
                G.P_CENTERS.b_krp_non_newton:apply(sleeve)
            end
            CardSleeves.Sleeve.apply(self)
        end,
    calculate = function(self, sleeve, context)
        if self.get_current_deck_key() ~= "b_krp_non_newton" then
            return G.P_CENTERS.b_krp_non_newton:calculate(sleeve, context)
        elseif self.get_current_deck_key() == "b_krp_non_newton" then
            if context.context == "final_scoring_step" then
                sleeve.config.extra.temp_chips = context.chips
                sleeve.config.extra.temp_mult = context.mult
            end
            if context.before then
                sleeve.config.extra.temp_score = G.GAME.chips
            end
            if context.non_newton then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        play_sound('gong', 0.94, 0.3)
                        play_sound('gong', 0.94*1.5, 0.2)
                        play_sound('tarot1', 1.5)
                        attention_text({
                            scale = 1.4,
                            text = localize('k_balanced'),
                            hold = 2,
                            align = 'cm',
                            offset = {x = 0, y = -2.7},
                            major = G.play
                        })
                        local hand_score = math.max(1, G.GAME.chips - sleeve.config.extra.temp_score)
                        local ch_mu = Krp.local_add(sleeve.config.extra.temp_chips, sleeve.config.extra.temp_mult, "+")
                        local balance = ((hand_score + ch_mu)/2)^1.15
                        G.GAME.chips = math.ceil(sleeve.config.extra.temp_score + balance)
                        return true
                    end
                }))
            end
        end
    end,
    }
end