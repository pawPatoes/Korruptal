return {
    descriptions = {
        Joker = {
            j_krp_elec_railcannon = {
                name = "{X:blue,C:white}Electric#3#Railcannon{}", -- peak loc_vars usage - cryptid
                text = {
                    {
                    "{C:attention}Use{} this {C:attention}Joker{} to pay",
                    "{C:money}$#1#{} to destroy a card and gain {X:mult,C:white} X#5# {} Mult",
                    "Cost increases by {C:money}$#2#{} every shot",
                    "Bypasses {C:purple}Eternal{}",
                    "{C:inactive}(Currently {X:mult,C:white} X#4# {C:inactive} Mult)",
                    },
                    {
                        "Attempts to refund card's sell value"
                    },
                },
                unlock = {
                    "{C:red}Destroy{} {C:attention}10{} cards",
                    "in {C:attention}One Run{}"
                }
            },
            j_krp_elec_railcannon_alt = { -- why u looking here bro go get the random chance legit >:(
                name = "{X:blue,C:white}Railgun#3#With#3#An#3#Illness{}",-- why u looking here bro go get the random chance legit >:(
                text = {-- why u looking here bro go get the random chance legit >:(
                    {-- why u looking here bro go get the random chance legit >:(
                        "{C:attention}Use{} this {C:inactive,s:0.8}(Literally) {C:green,E:2}SICK {C:attention}Railgun{} I made to pay",-- why u looking here bro go get the random chance legit >:(
                        "{C:money}$#1#{} to {C:red,E:1}SHOOT THE LIVING DAYLIGHTS{} out of a card",-- why u looking here bro go get the random chance legit >:(
                        "and give me {X:mult,C:white} X#5# {} Mult",-- why u looking here bro go get the random chance legit >:(
                        "Cost increases by {C:money}$#2#{} every shot >:(",-- why u looking here bro go get the random chance legit >:(
                        "Bypasses {C:purple}Eternal{}",-- why u looking here bro go get the random chance legit >:(
                        "{C:inactive}(Since I'm generous, I'll give {X:mult,C:white} X#4# {C:inactive} Mult for your services :3){C:inactive,s:0.0001}WHY THE FRICK ARE YOU READING THIS BRO U CODE DWELLER!!!!{}",-- why u looking here bro go get the random chance legit >:(
                    },-- why u looking here bro go get the random chance legit >:(
                    {-- why u looking here bro go get the random chance legit >:(
                        "It took me a lot of time to make this gun",-- why u looking here bro go get the random chance legit >:(
                        "{X:red,C:white,E:1}SO#3#GO#3#USE#3#IT#3#>:){}"-- why u looking here bro go get the random chance legit >:(
                    },-- why u looking here bro go get the random chance legit >:(
                    {-- why u looking here bro go get the random chance legit >:(
                        "Attempts to refund card's sell value"-- why u looking here bro go get the random chance legit >:(
                    },-- why u looking here bro go get the random chance legit >:(
                },-- why u looking here bro go get the random chance legit >:(
                unlock = {
                    "{C:red}Destroy{} {C:attention}10{} cards",
                    "in {C:attention}One Run{}"
                }
            },
        },
        Sleeve = {
            sleeve_krp_goober_sleeve = {
                name = "{C:krp_purple}Goober{} Sleeve",
                text = {
                    "Start run with {C:attention}1{},",
                    "{C:green,E:1}Random{} {C:krp_purple}Goober{}.",
                }
            },
            sleeve_krp_goober_sleeve_alt = {
                name = "{C:krp_purple}Goober{} Sleeve",
                text = {
                    "Gain another {C:krp_purple}Goober{} when",
                    "{C:attention}Boss Blind{} is defeated.",
                    "{C:inactive,s:0.8}(Pog Goober excluded)"
                }
            },
            sleeve_krp_nonnewton_sleeve = {
                name = "Non-Newtonian Sleeve",
                text = {
                    "Score operator is locked to {C:attention}+{},",
                    "All {C:chips}Chips{} and {C:mult}Mult{} effects",
                    "apply {C:attention}Directly{} to {C:attention}Score{}",
                    "and are {C:attention}Tripled.",
                    "{C:attention}Blind size starts at half but scales every ante", 
                    "{C:attention,s:0.8}Multiplicative{s:0.8,C:inactive} and {C:emult,s:0.8}Exponential{s:0.8,C:inactive} effects are not tripled."
                }
            },
            sleeve_krp_nonnewton_sleeve_alt = {
                name = "Non-Newtonian Sleeve",
                text = {
                    "{C:purple}Balance{} hand score with",
                    "{C:chips}Chips{} and {C:mult}Mult{}.",
                    "{C:attention}Blind Size{} scales 3X as fast.",
                    "{C:inactive,s:0.8}Operation: Hand Score = ((hand score + chips+mult)/2)^1.5"
                }
            },
            sleeve_krp_prime_sleeve = {
                name = "Prime Sleeve",
                text = {
                    "Every {C:attention}Fifth{} shop item",
                    "is {C:money}$1{}"
                }
            },
            sleeve_krp_prime_sleeve_alt = {
                name = "Prime Sleeve",
                text = {
                    "Start run with",
                    "{C:attention,T:v_clearance_sale}Clearance Sale{} voucher."
                }
            }
        }
    },
    misc = {
        dictionary = {
            k_booster_group_goober = "Goober Pack",
            k_sucked_ex = "Sucked!",
            k_bullshit_ex = "RANDOM BULLSHIT GO!",
            k_screwed_ex = "Screwed!"
        }
    }
}