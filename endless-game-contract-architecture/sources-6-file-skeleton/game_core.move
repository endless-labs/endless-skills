module your_addr::game_core {
    friend your_addr::game_entry;

    use std::signer;
    use std::vector;
    use endless_framework::event;
    use endless_framework::object;
    use your_addr::game_auth;
    use your_addr::game_random;
    use your_addr::game_types;

    /// Create a game object and initialize all game resources under it.
    public(friend) fun create_game(
        creator: &signer,
        start_at: u64,
        end_at: u64,
        max_players: u64,
        prize_pool_total: u128,
        winners_total: u64
    ): address {
        let admin = signer::address_of(creator);
        let constructor_ref = object::create_sticky_object(admin);
        let game_signer = object::generate_signer(&constructor_ref);
        let game = signer::address_of(&game_signer);

        move_to(&game_signer, game_types::GameConfig {
            admin,
            start_at,
            end_at,
            ended: false,
            max_players,
        });
        move_to(&game_signer, game_types::GameState {
            prize_pool_total,
            prize_pool_remaining: prize_pool_total,
            winners_total,
            winners_remaining: winners_total,
            draw_count: 0,
        });
        move_to(&game_signer, game_types::GameLedger {
            participants: vector[],
            winners: vector[],
            claimed: vector[],
        });

        event::emit(game_types::GameCreated { game, admin });
        game
    }

    public(friend) fun join(game: address, player: address) acquires game_types::GameConfig, game_types::GameLedger {
        game_auth::assert_not_ended(game);
        game_auth::assert_in_time_window(game);

        let cfg = borrow_global<game_types::GameConfig>(game);
        let ledger = borrow_global_mut<game_types::GameLedger>(game);
        assert!(!vector::contains(&ledger.participants, &player), game_types::E_ALREADY_JOINED);
        assert!(vector::length(&ledger.participants) < cfg.max_players, game_types::E_BAD_STATE);

        vector::push_back(&mut ledger.participants, player);
        event::emit(game_types::Joined { game, player });
    }

    public(friend) fun draw_one_winner(admin: &signer, game: address): address acquires game_types::GameConfig, game_types::GameState, game_types::GameLedger {
        game_auth::assert_admin(admin, game);
        game_auth::assert_not_ended(game);
        game_auth::assert_in_time_window(game);

        let state = borrow_global_mut<game_types::GameState>(game);
        assert!(state.winners_remaining > 0, game_types::E_BAD_STATE);

        let ledger = borrow_global_mut<game_types::GameLedger>(game);
        let len = vector::length(&ledger.participants);
        assert!(len > 0, game_types::E_NO_PARTICIPANTS);

        // Minimal skeleton strategy:
        // Randomly pick from participants and rely on winner list check.
        // Production code should consider bounded re-roll or pre-shuffle for gas predictability.
        let idx = game_random::draw_index(len);
        let winner = *vector::borrow(&ledger.participants, idx);
        assert!(!vector::contains(&ledger.winners, &winner), game_types::E_ALREADY_WINNER);
        vector::push_back(&mut ledger.winners, winner);

        state.draw_count = state.draw_count + 1;
        event::emit(game_types::Drawn {
            game,
            winner,
            draw_count: state.draw_count,
        });
        winner
    }

    public(friend) fun claim_amount_for(game: address, winner: address): u128 acquires game_types::GameLedger, game_types::GameState {
        let ledger = borrow_global_mut<game_types::GameLedger>(game);
        assert!(vector::contains(&ledger.winners, &winner), game_types::E_BAD_STATE);
        assert!(!vector::contains(&ledger.claimed, &winner), game_types::E_ALREADY_CLAIMED);

        let amount = game_random::calc_prize_amount(game);
        vector::push_back(&mut ledger.claimed, winner);
        amount
    }
}

