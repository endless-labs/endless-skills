module your_addr::nft_royalty_payee_template {
    use endless_token::nft;
    use endless_token::royalty;
    use endless_framework::object::Object;
    use std::string::String;
    use std::signer;

    public entry fun create_collection_with_custom_payee(
        creator: &signer,
        name: String,
        description: String,
        uri: String,
        payee: address
    ) {
        let _collection = nft::create_collection_object_with_payee(
            creator,
            description,
            10000, // max supply example
            name,
            uri,
            true,  // mutable_description
            true,  // mutable_royalty
            true,  // mutable_uri
            true,  // mutable_token_description
            true,  // mutable_token_name
            true,  // mutable_token_properties
            true,  // mutable_token_uri
            true,  // tokens_burnable_by_creator
            true,  // tokens_freezable_by_creator
            1,     // royalty numerator
            100,   // royalty denominator
            payee
        );
    }

    public entry fun rotate_payee<T: key>(
        current_payee: &signer,
        collection: Object<T>,
        new_payee: address
    ) {
        nft::transfer_collection_royalty_payee(current_payee, collection, new_payee);
    }

    public fun update_royalty_by_creator<T: key>(
        creator: &signer,
        collection: Object<T>,
        numerator: u64,
        denominator: u64,
        payee: address
    ) {
        let r = royalty::create(numerator, denominator, payee);
        nft::set_collection_royalties(creator, collection, r);
    }
}

