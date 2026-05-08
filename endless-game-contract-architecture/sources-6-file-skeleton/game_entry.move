module your_addr::game_entry {
    use std::signer;
    use endless_framework::event;
    use your_addr::game_auth;
    use your_addr::game_core;
    use your_addr::game_types;
    use your_addr::game_vault;

    /// Public entry surface should be minimal.
    /// Internal orchestration must call friend-restricted functions in core/auth/vault.
    ///
    /// Admin creates a game and receives a game object address.
    public entry fun create_game(
        creator: &signer,
        start_at: u64,
        end_at: u64,
        max_players: u64,
        prize_pool_total: u128,
        winners_total: u64
    ) {
        let _game = game_core::create_game(
            creator,
            start_at,
            end_at,
            max_players,
            prize_pool_total,
            winners_total,
        );
        // TODO: if vault funding is separate, add deposit call here.
    }

    /// Gasless join entry for better user experience.
    entry sponsored fun join(player: &signer, game: address) acquires game_types::GameConfig, game_types::GameLedger {
        game_core::join(game, signer::address_of(player));
    }

    /// Admin draws one winner.
    public entry fun draw(admin: &signer, game: address) acquires game_types::GameConfig, game_types::GameState, game_types::GameLedger {
        let _winner = game_core::draw_one_winner(admin, game);
    }

    /// Gasless claim entry for winner.
    /// NOTE: This skeleton uses admin signer as payout authority.
    /// Production contracts should use vault/resource-account signer to avoid centralized hot key risk.
    entry sponsored fun claim(
        winner: &signer,
        game: address,
        admin_for_payout: &signer
    ) acquires game_types::GameConfig, game_types::GameLedger, game_types::GameState {
        game_auth::assert_not_ended(game);
        let winner_addr = signer::address_of(winner);
        let amount = game_core::claim_amount_for(game, winner_addr);
        game_vault::payout_prize(admin_for_payout, winner_addr, amount);
        event::emit(game_types::Claimed { game, winner: winner_addr, amount });
    }
}

