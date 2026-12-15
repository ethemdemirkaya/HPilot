//! User interface.

pub mod app;
mod core;
mod gfx;
pub mod pages;
mod select;
mod tray;

use std::sync::atomic::{AtomicBool, Ordering};

static TURKISH: AtomicBool = AtomicBool::new(false);

fn set_turkish(on: bool) {
    TURKISH.store(on, Ordering::Relaxed);
}
fn turkish() -> bool {
    TURKISH.load(Ordering::Relaxed)
}
/// Picks the text for the current language.
fn t(tr: &'static str, en: &'static str) -> &'static str {
    if turkish() { tr } else { en }
}
