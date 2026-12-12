if CardSleeves then
    CardSleeves.Sleeve{
        key = "prime_sleeve",
        atlas = "krp_sleeves",
        pos = { x = 2, y = 0 },
        config = {
            extra = {
                shop_streak = 0,
            },
        },
        unlocked = false,
        unlock_condition = { deck = "b_krp_prime", stake = "stake_white" },
        loc_vars = function(self, info_queue)
            local key = self.get_current_deck_key() == "b_krp_prime" and (self.key .. "_alt") or self.key
            return { key = key, vars = {} }
        end,
        apply = function(self, sleeve)
            if self.get_current_deck_key() == "b_krp_prime" then
                self.config.voucher = "v_clearance_sale"
                CardSleeves.Sleeve.apply(self) -- thx card sleeves!!!
            else
                self.config.voucher = nil
                self.config.extra.shop_streak = 0
            end
        end,
        calculate = function(self, sleeve, context)
            if self.get_current_deck_key() ~= "b_krp_prime" then
                return G.P_CENTERS.b_krp_prime:calculate(sleeve, context)
            end
        end,
    }
end