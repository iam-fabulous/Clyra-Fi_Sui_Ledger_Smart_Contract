#[allow(unused_function, duplicate_alias, unused_use, unused_const, unused_mut_parameter, unused_variable)]
#[test_only]
module my_ledger_app::my_ledger_app_tests {
    use sui::test_scenario::{Self as test_scenario, Scenario};
    use sui::tx_context::TxContext;
    use sui::object::ID;
    use sui::clock::{Self, Clock};
    use sui::transfer;
    use std::option;
    use std::string::{Self, String};
    use std::vector;

    use my_ledger_app::company_ledger::{Self as company_ledger, CompanyLedger, TransactionRecord};
    use my_ledger_app::ledger_registry::{Self as ledger_registry, LedgerRegistry};
    use my_ledger_app::errors;

    const ADMIN_ADDR: address = @0xA;
    const USER1_ADDR: address = @0xB;
    const USER2_ADDR: address = @0xC;
    const NON_ADMIN_ADDR: address = @0xD;

    // Helper function to get the test clock
    fun get_test_clock(scenario: &mut Scenario): Clock {
        test_scenario::take_shared<Clock>(scenario)
    }

    // Helper function to create and share a test clock (Sui convention)
    fun init_test_clock(scenario: &mut Scenario) {
        test_scenario::next_tx(scenario, ADMIN_ADDR);
        let ctx = test_scenario::ctx(scenario);
        let clock = clock::create_for_testing(ctx);
        clock::share_for_testing(clock); // Sui convention: use share_for_testing
        test_scenario::next_tx(scenario, ADMIN_ADDR);
        test_scenario::next_tx(scenario, ADMIN_ADDR);
    }

    // Helper function to return shared objects
    fun return_shared_objects(_scenario: &mut Scenario, clock: Clock) {
        test_scenario::return_shared(clock);
    }

    // Tests for CompanyLedger module

    #[test]
    fun test_create_company_ledger_struct() {
        let mut scenario = test_scenario::begin(ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let company_name = string::utf8(b"Test Company");
        let ledger = company_ledger::new(company_name, ADMIN_ADDR, ctx);

        assert!(*company_ledger::get_company_name(&ledger) == string::utf8(b"Test Company"), 0);
        assert!(company_ledger::get_owner(&ledger) == ADMIN_ADDR, 0);
        assert!(company_ledger::get_total_records(&ledger) == 0, 0);

        // Transfer the ledger as it has key,store but not drop
        transfer::public_transfer(ledger, ADMIN_ADDR);
        test_scenario::end(scenario);
    }

//     #[test]
// fun test_record_transaction_and_get_record() {
//     let mut scenario = test_scenario::begin(ADMIN_ADDR);
//     // Create and share clock in a separate transaction
//     let ctx = test_scenario::ctx(&mut scenario);
//     let clock = clock::create_for_testing(ctx);
//     clock::share_for_testing(clock); // Sui convention: use share_for_testing

//     test_scenario::next_tx(&mut scenario, ADMIN_ADDR);
//     let clock = get_test_clock(&mut scenario);
//     let ctx = test_scenario::ctx(&mut scenario);

//     let company_name = string::utf8(b"Test Company");
//     let mut ledger = company_ledger::new(company_name, ADMIN_ADDR, ctx);

    // Record a transaction
// company_ledger::record_transaction(
//     &mut ledger,
//     USER1_ADDR,
//     string::utf8(b"100"),         
//     string::utf8(b"Payment"),                     
//     string::utf8(b"SUI"),                         
//     string::utf8(b"ref-123"),                     
//     string::utf8(b"2024-07-01T12:00:00Z"),        
//     b"Test transaction",                          
//     &clock,
//     ctx
// );

//     assert!(company_ledger::get_total_records(&ledger) == 1, 0);

//     let record_option = company_ledger::get_record_by_index(&ledger, 0);
//     assert!(option::is_some(&record_option), 0);

//     let record = option::destroy_some(record_option);
//     assert!(company_ledger::get_record_amount(&record) == string::utf8(b"100"), 0);
//     assert!(company_ledger::get_record_receiver(&record) == USER1_ADDR, 0);
//     assert!(company_ledger::get_record_description(&record) == b"Test transaction", 0);

//     // Clean up
//     transfer::public_transfer(ledger, ADMIN_ADDR);
//     return_shared_objects(&mut scenario, clock);
//     test_scenario::end(scenario);
// }

    // #[test]
    // #[expected_failure(abort_code = my_ledger_app::errors::ERecordIndexOutOfBounds, location = my_ledger_app::company_ledger)]
    // fun test_get_record_by_index_out_of_bounds() {
    //     let mut scenario = test_scenario::begin(ADMIN_ADDR);
    //     let ctx = test_scenario::ctx(&mut scenario);

    //     let company_name = string::utf8(b"Test Company");
    //     let ledger = company_ledger::new(company_name, ADMIN_ADDR, ctx);

    //     // Attempt to get record at invalid index
    //     let _ = company_ledger::get_record_by_index(&ledger, 10);

    //     // Clean up
    //     transfer::public_transfer(ledger, ADMIN_ADDR);
    //     test_scenario::end(scenario);
    // }

    // Tests for LedgerRegistry module

    #[test]
    fun test_create_ledger_registry() {
        let mut scenario = test_scenario::begin(ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let registry = ledger_registry::new(ADMIN_ADDR, ctx);

        assert!(ledger_registry::get_admin(&registry) == ADMIN_ADDR, 0);
        assert!(ledger_registry::get_company_ledger_id_by_name(&registry, string::utf8(b"NonExistent")).is_none(), 0);

        // Clean up
        transfer::public_transfer(registry, ADMIN_ADDR);
        test_scenario::end(scenario);
    }

    #[test]
    fun test_create_company_ledger_success() {
        let mut scenario = test_scenario::begin(ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let mut registry = ledger_registry::new(ADMIN_ADDR, ctx);

        ledger_registry::create_company_ledger(&mut registry, string::utf8(b"Acme"), ctx);

        let ledger_id_option = ledger_registry::get_company_ledger_id_by_name(&registry, string::utf8(b"Acme"));
        assert!(option::is_some(&ledger_id_option), 0);

        // Clean up
        transfer::public_transfer(registry, ADMIN_ADDR);
        test_scenario::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = my_ledger_app::errors::ENotAdmin, location = my_ledger_app::ledger_registry)]
    fun test_create_company_ledger_not_admin() {
        let mut scenario = test_scenario::begin(NON_ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let mut registry = ledger_registry::new(ADMIN_ADDR, ctx);

        ledger_registry::create_company_ledger(&mut registry, string::utf8(b"Acme"), ctx);

        // Clean up
        transfer::public_transfer(registry, ADMIN_ADDR);
        test_scenario::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = my_ledger_app::errors::ECompanyAlreadyExists, location = my_ledger_app::ledger_registry)]
    fun test_create_company_ledger_duplicate() {
        let mut scenario = test_scenario::begin(ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let mut registry = ledger_registry::new(ADMIN_ADDR, ctx);

        ledger_registry::create_company_ledger(&mut registry, string::utf8(b"Acme"), ctx);
        ledger_registry::create_company_ledger(&mut registry, string::utf8(b"Acme"), ctx);

        // Clean up
        transfer::public_transfer(registry, ADMIN_ADDR);
        test_scenario::end(scenario);
    }

    #[test]
    fun test_set_admin_success() {
        let mut scenario = test_scenario::begin(ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let mut registry = ledger_registry::new(ADMIN_ADDR, ctx);

        ledger_registry::set_admin(&mut registry, USER1_ADDR, ctx);

        assert!(ledger_registry::get_admin(&registry) == USER1_ADDR, 0);

        // Clean up
        transfer::public_transfer(registry, ADMIN_ADDR);
        test_scenario::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = my_ledger_app::errors::ENotAdmin, location = my_ledger_app::ledger_registry)]
    fun test_set_admin_not_admin() {
        let mut scenario = test_scenario::begin(NON_ADMIN_ADDR);
        let ctx = test_scenario::ctx(&mut scenario);

        let mut registry = ledger_registry::new(ADMIN_ADDR, ctx);

        ledger_registry::set_admin(&mut registry, USER1_ADDR, ctx);

        // Clean up
        transfer::public_transfer(registry, ADMIN_ADDR);
        test_scenario::end(scenario);
    }
}
