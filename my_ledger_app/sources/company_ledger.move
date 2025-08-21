// my_ledger_app/sources/company_ledger.move
#[allow(duplicate_alias, unused_use, unused_field)]
module my_ledger_app::company_ledger; // Corrected: Using module label syntax

use sui::object::{Self, UID, ID};
use sui::tx_context;
use sui::clock::{Self, Clock};
use sui::event;
use std::option::{Self, Option};
use std::vector;
use sui::transfer;
use std::string::{Self, String};

use my_ledger_app::errors;
use my_ledger_app::events;
use my_ledger_app::ledger_registry;

public struct TransactionRecord has store, drop, copy {
    record_id: u64,
    company_name: String,
    company_id: String,
    transaction_type: String,
    depositor: String,
    amount: String,
    balance: String,
    bank_or_wallet_from: String,
    bank_or_wallet_to: String,
    wallet_currency: String,
    transaction_time: String,
    timestamp_ms: u64,
}

public struct CompanyLedger has key, store {
    id: UID,
    company_name: String,
    records: vector<TransactionRecord>,
    next_record_id: u64,
    owner: address,
}

public fun get_company_name(ledger: &CompanyLedger): &String {
    &ledger.company_name
}

public fun get_owner(ledger: &CompanyLedger): address {
    ledger.owner
}

// public fun get_record_amount(record: &TransactionRecord): &String {
//     &record.amount
// }



public fun new(company_name: String, owner: address, ctx: &mut TxContext): CompanyLedger {
    CompanyLedger {
        id: object::new(ctx),
        company_name: company_name,
        records: vector::empty(),
        next_record_id: 0,
        owner: owner,
    }
}

// public entry fun record_transaction(
//     ledger: &mut CompanyLedger,
//     company_name: String,
//     company_id: String,
//     transaction_type: String,
//     depositor: String,
//     amount: String,
//     balance: String,
//     bank_or_wallet_from: String,
//     bank_or_wallet_to: String,
//     wallet_currency: String,
//     transaction_time: String,
//     ctx: &mut tx_context::TxContext
// ) {
//     // Optional: Implement access control if only certain addresses can record for this ledger
//     // assert!(tx_context::sender() == ledger.owner, errors::ENotLedgerOwner);
//     let clock: &clock;
//     let current_timestamp = clock::timestamp_ms(clock);
//     let current_sui_tx_digest = *tx_context::digest(ctx); // Dereference the returned reference
    
//     let new_record_id = ledger.next_record_id;

//     let record = TransactionRecord {
//         record_id: new_record_id,
//         company_name: String,
//         company_id: String,
//         transaction_type: String,
//         depositor: String,
//         amount: String,
//         balance: String,
//         bank_or_wallet_from: String,
//         bank_or_wallet_to: String,
//         wallet_currency: String,
//         transaction_time: String,
//         timestamp_ms: current_timestamp,
//         sui_tx_digest: current_sui_tx_digest,
//     };

//     ledger.records.push_back(record);
//     ledger.next_record_id = new_record_id + 1;

//     events::emit_transaction_record_added(
//         object::id(ledger),
//         ledger.company_name,
//         new_record_id,
//         company_id,
//         transaction_type,
//         depositor,
//         amount,
//         balance,
//         bank_or_wallet_from,
//         bank_or_wallet_to,
//         wallet_currency,
//         transaction_time,
//         timestamp_ms,
//         current_sui_tx_digest,
//     );
// }

public fun get_total_records(ledger: &CompanyLedger): u64 {
    ledger.records.length()
}

public fun get_record_by_index(ledger: &CompanyLedger, index: u64): Option<TransactionRecord> {
        assert!(index < vector::length(&ledger.records), errors::record_index_out_of_bounds());
        option::some(*vector::borrow(&ledger.records, index))
    }