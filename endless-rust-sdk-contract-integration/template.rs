// Endless Rust SDK integration scaffold
//
// Capabilities:
// 1) Contract entry/view calls (BCS args + type args)
// 2) Event polling by version range
// 3) Incremental transaction scan with durable cursor
//
// Before use:
// - Replace RPC URL
// - Replace module/function/type/event names
// - Replace account/private key source

use anyhow::{Context, Result};
use endless_rest_client::{error::RestError, QueryRange};
use endless_sdk::{
    helper_client::{HelperClient, Overrides},
    rest_client::Client,
    types::{account_address::AccountAddress, LocalAccount},
};
use serde::{Deserialize, Serialize};
use std::{
    fs,
    path::Path,
    str::FromStr,
    time::{SystemTime, UNIX_EPOCH},
};
use url::Url;

const RPC_URL: &str = "https://rpc-test.endless.link/v1";
const CURSOR_FILE: &str = "./scan_cursor.json";
const TX_PAGE_SIZE: u16 = 50;

#[derive(Debug, Clone, Serialize, Deserialize)]
struct ScanCursor {
    last_tx_version: u64,
    last_event_version: u64,
}

impl Default for ScanCursor {
    fn default() -> Self {
        Self {
            last_tx_version: 0,
            last_event_version: 0,
        }
    }
}

#[tokio::main]
async fn main() -> Result<()> {
    let client = Client::new(Url::from_str(RPC_URL)?);
    let helper = HelperClient::new(&client);

    // TODO: replace with secure key management
    let sender = helper
        .recover_account_from_private_key(
            "0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
        )
        .context("recover account failed")?;

    let mut cursor = load_cursor(CURSOR_FILE).unwrap_or_default();

    contract_call_demo(&client, &helper, &sender).await?;
    event_poll_demo(&client, &mut cursor).await?;
    tx_incremental_scan_demo(&client, &mut cursor).await?;

    save_cursor(CURSOR_FILE, &cursor)?;
    Ok(())
}

async fn contract_call_demo(
    client: &Client,
    helper: &HelperClient<'_>,
    sender: &LocalAccount,
) -> Result<()> {
    let module_addr = AccountAddress::from_str("0x1")?;
    let module_name = "endless_account";
    let function_name = "transfer";

    // TODO: replace with target contract args
    let to = AccountAddress::from_str("0x2")?;
    let amount = 1u128;
    let args = vec![bcs::to_bytes(&to)?, bcs::to_bytes(&amount)?];
    let type_args: Vec<&str> = vec![];

    // 1) simulate first
    let sim = helper
        .simulate_function(
            module_addr,
            module_name,
            function_name,
            sender,
            args.clone(),
            type_args.clone(),
            Some(Overrides {
                max_gas_amount: 5_000,
                gas_unit_price: 100,
                timeout_secs: 30,
            }),
        )
        .await;
    match sim {
        Ok(resp) => {
            println!("simulate ok, tx count={}", resp.into_inner().len());
        },
        Err(err) => {
            print_rest_error("simulate_function", &err);
            return Err(err.into());
        },
    }

    // 2) submit
    let pending = helper
        .entry_function(
            module_addr,
            module_name,
            function_name,
            sender,
            args,
            type_args,
            None,
        )
        .await
        .context("submit entry failed")?;

    // 3) wait
    let committed = client
        .wait_for_transaction_bcs(&pending)
        .await
        .context("wait for tx failed")?
        .into_inner();
    println!(
        "entry committed, version={:?}, vm_status={:?}",
        committed.version(),
        committed.vm_status()
    );

    // 4) view call demo
    let balance: Vec<u128> = helper
        .view_function(
            AccountAddress::ONE,
            "endless_coin",
            "balance",
            vec![bcs::to_bytes(&to)?],
            vec![],
        )
        .await
        .context("view call failed")?
        .into_inner();
    println!("view balance={}", balance[0]);

    Ok(())
}

async fn event_poll_demo(client: &Client, cursor: &mut ScanCursor) -> Result<()> {
    // TODO: replace with your event type, e.g. "0x1::block::NewBlockEvent"
    let event_type = "0x1::block::NewBlockEvent";

    let latest = client
        .get_ledger_information()
        .await
        .context("get ledger info failed")?
        .into_inner()
        .version;
    let start = cursor.last_event_version.saturating_add(1);
    if start > latest {
        println!("event poll: no new versions");
        return Ok(());
    }

    let events = client
        .get_events_by_type(event_type, QueryRange::by_version(start..=latest))
        .await
        .context("get events by type failed")?
        .into_inner();

    for evt in &events {
        println!(
            "event type={}, version={}, data={}",
            evt.typ,
            evt.version.0,
            evt.data
        );
        // TODO: parse evt.data into business struct and apply idempotent upsert
    }

    cursor.last_event_version = latest;
    println!(
        "event poll done: total={}, cursor={}",
        events.len(),
        cursor.last_event_version
    );
    Ok(())
}

async fn tx_incremental_scan_demo(client: &Client, cursor: &mut ScanCursor) -> Result<()> {
    let latest = client
        .get_ledger_information()
        .await
        .context("get ledger info failed")?
        .into_inner()
        .version;

    let mut next = cursor.last_tx_version.saturating_add(1);
    if next > latest {
        println!("tx scan: no new versions");
        return Ok(());
    }

    while next <= latest {
        let batch = client
            .get_transactions_bcs(Some(next), Some(TX_PAGE_SIZE))
            .await
            .context("get transactions batch failed")?
            .into_inner();
        if batch.is_empty() {
            break;
        }

        for tx in &batch {
            let v = tx.version().unwrap_or_default();
            println!("tx version={v}");
            // TODO: decode payload/event changes and apply idempotent upsert
            cursor.last_tx_version = v;
        }

        next = cursor.last_tx_version.saturating_add(1);
    }

    println!("tx scan done: cursor={}", cursor.last_tx_version);
    Ok(())
}

fn load_cursor(path: &str) -> Result<ScanCursor> {
    let p = Path::new(path);
    if !p.exists() {
        return Ok(ScanCursor::default());
    }
    let body = fs::read_to_string(p).context("read cursor file failed")?;
    let cursor: ScanCursor = serde_json::from_str(&body).context("parse cursor file failed")?;
    Ok(cursor)
}

fn save_cursor(path: &str, cursor: &ScanCursor) -> Result<()> {
    let body = serde_json::to_string_pretty(cursor).context("serialize cursor failed")?;
    fs::write(path, body).context("write cursor file failed")?;
    Ok(())
}

#[allow(dead_code)]
fn now_secs() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_secs()
}

fn print_rest_error(stage: &str, err: &RestError) {
    match err {
        RestError::Api(inner) => eprintln!("[{stage}] api error: {}", inner.error.message),
        RestError::Unknown(inner) => eprintln!("[{stage}] unknown: {inner}"),
        other => eprintln!("[{stage}] error: {other:?}"),
    }
}
