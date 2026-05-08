module your_addr::game_auth {
    friend your_addr::game_core;
    friend your_addr::game_entry;

    use std::signer;
    use endless_framework::timestamp;
    use your_addr::game_types;

    public(friend) fun assert_admin(admin: &signer, game: address) acquires game_types::GameConfig {
        let cfg = borrow_global<game_types::GameConfig>(game);
        assert!(signer::address_of(admin) == cfg.admin, game_types::E_NOT_ADMIN);
    }

    public(friend) fun assert_not_ended(game: address) acquires game_types::GameConfig {
        let cfg = borrow_global<game_types::GameConfig>(game);
        assert!(!cfg.ended, game_types::E_ENDED);
    }

    public(friend) fun assert_in_time_window(game: address) acquires game_types::GameConfig {
        let now = timestamp::now_seconds();
        let cfg = borrow_global<game_types::GameConfig>(game);
        assert!(now >= cfg.start_at, game_types::E_NOT_STARTED);
        assert!(now <= cfg.end_at, game_types::E_EXPIRED);
    }
}

