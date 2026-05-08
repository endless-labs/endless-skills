module your_addr::game_types {
    use std::vector;

    const E_NOT_ADMIN: u64 = 1;
    const E_NOT_STARTED: u64 = 2;
    const E_EXPIRED: u64 = 3;
    const E_ENDED: u64 = 4;
    const E_ALREADY_JOINED: u64 = 5;
    const E_ALREADY_WINNER: u64 = 6;
    const E_ALREADY_CLAIMED: u64 = 7;
    const E_BAD_STATE: u64 = 8;
    const E_NO_PARTICIPANTS: u64 = 9;

    struct GameConfig has key {
        admin: address,
        start_at: u64,
        end_at: u64,
        ended: bool,
        max_players: u64,
    }

    struct GameState has key {
        prize_pool_total: u128,
        prize_pool_remaining: u128,
        winners_total: u64,
        winners_remaining: u64,
        draw_count: u64,
    }

    struct GameLedger has key {
        participants: vector<address>,
        winners: vector<address>,
        claimed: vector<address>,
    }

    #[event]
    struct GameCreated has drop, store {
        game: address,
        admin: address,
    }

    #[event]
    struct Joined has drop, store {
        game: address,
        player: address,
    }

    #[event]
    struct Drawn has drop, store {
        game: address,
        winner: address,
        draw_count: u64,
    }

    #[event]
    struct Claimed has drop, store {
        game: address,
        winner: address,
        amount: u128,
    }
}

