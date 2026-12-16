SMODS.Back{
    key = "ultrakill",
    atlas = "krp_backs",
    pos = { x = 3, y = 0 },
    unlocked = false,
    loc_txt = {
        name = "ULTRAKILL",
        text = {
            "Start run with",
            "{C:red,E:1}Electric{C:attention} Railcannon"
        },
        unlock = {
            "Discover all",
            "{C:attention}Railcannons{}"
        }
    },
    check_for_unlock = function(self, args)
        if args.type == "discover_amount" then
            local amount = 0
            local discovered = 0
            if Krp.recursive(G, "P_CENTER_POOLS", "Joker") then
                for _, v in ipairs(G.P_CENTER_POOLS.Joker) do
                    if Krp.recursive(v, "pools", "railcannon") then
                        amount = Krp.local_add(amount, 1, "+")
                        if v.discovered then
                            discovered = Krp.local_add(discovered, 1, "+")
                        end
                    end
                end
                return discovered == amount
            end
        end
    end,
    apply = function(self, back)
        G.E_MANAGER:add_event(Event({
            func = function()
                SMODS.add_card{
                    set = "Joker",
                    key = "j_krp_elec_railcannon",
                    area = G.jokers
                }
                return true
            end
        }))
    end,
}