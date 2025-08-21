// my_ledger_app/sources/events.move
#[allow(duplicate_alias, unused_use)]
module my_ledger_app::events;

use sui::object::ID;
use sui::tx_context;
use sui::event;
use std::string::{Self, String};

/// Event emitted when a new CompanyLedger is created.
public struct CompanyLedgerCreatedEvent has copy, drop {
    registry_id: ID,
    company_name: String,
    ledger_id: ID,
    creator: address,
}

/// Event emitted when a new transaction record is added to any CompanyLedger.
public struct TransactionRecordAddedEvent has copy, drop {
    ledger_id: ID,
    company_name: String,
    record_id: u64,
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
    sui_tx_digest: vector<u8>,
}

public fun emit_company_ledger_created(
    registry_id: ID,
    company_name: String,
    ledger_id: ID,
    creator: address,
) {
    let event = CompanyLedgerCreatedEvent {
        registry_id,
        company_name,
        ledger_id,
        creator,
    };
    event::emit(event);
}

public fun emit_transaction_record_added(
    ledger_id: ID,
    company_name: String,
    record_id: u64,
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
    sui_tx_digest: vector<u8>,
) {
    let event = TransactionRecordAddedEvent {
        ledger_id,
        company_name,
        record_id,
        company_id,
        transaction_type,
        depositor,
        amount,
        balance,
        bank_or_wallet_from,
        bank_or_wallet_to,
        wallet_currency,
        transaction_time,
        timestamp_ms,
        sui_tx_digest,
    };
    event::emit(event);
}

