if CardSleeves then
    CardSleeves.Sleeve{
        key = "nonnewton_sleeve",
        atlas = "krp_sleeves",
        pos = { x = 1, y = 0 },
        config = {
            ante_scaling = 0.5,
        },
        unlocked = false,
        unlock_condition = { deck = "b_krp_non_newton", stake = "stake_white" },
        loc_vars = function(self)
            local key = self.get_current_deck_key() == "b_krp_non_newton" and (self.key .. "_alt") or self.key
            return { key = key, vars = {} }
        end,
        apply = function (self, sleeve)
            if self.get_current_deck_key() == "b_krp_non_newton" then
                sleeve.config.ante_scaling = 1.5
            else
                sleeve.config.ante_scaling = 0.5
                G.P_CENTERS.b_krp_non_newton:apply(sleeve)
            end
            CardSleeves.Sleeve.apply(self)
        end,
        calculate = function(self, sleeve, context)
            if self.get_current_deck_key() ~= "b_krp_non_newton" then
                return G.P_CENTERS.b_krp_non_newton:calculate(sleeve, context)
            end
        end,
    }
end