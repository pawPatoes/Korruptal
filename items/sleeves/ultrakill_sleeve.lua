if CardSleeves then
    CardSleeves.Sleeve{
        key = "ultrakill_sleeve",
        atlas = "krp_sleeves",
        pos = { x = 3, y = 0 },
        unlocked = false,
        unlock_condition = { deck = "b_krp_ultrakill", stake = "stake_white" },
        loc_vars = function(self)
            local key = self.get_current_deck_key() == "b_krp_ultrakill" and (self.key .. "_alt") or self.key
            return { key = key, vars = {} }
        end,
        apply = function(self, sleeve)
            local deck_key = self.get_current_deck_key() or Krp.recursive(G, "GAME", "selected_back", "effect", "center", "key")
            if deck_key ~= "b_krp_ultrakill" then
                return G.P_CENTERS.b_krp_ultrakill:apply()
            else
                local pool = {}
                for _, v in ipairs(G.P_CENTER_POOLS.Joker) do
                    if Krp.recursive(v, "pools", "railcannon") then
                        if v.key ~= "j_krp_elec_railcannon" then
                            pool[#pool + 1] = v.key
                        end
                    end
                end
                if #pool == 0 then
                    pool = { "j_krp_screw_railcannon", "j_krp_malice_railcannon" }
                end
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMODS.add_card{
                            set = "Joker",
                            key = pseudorandom_element(pool, pseudoseed("krp_railcannon_deck")),
                            area = G.jokers,
                        }
                        return true
                    end
                }))
            end
        end,
    }
end