//! HPilot: fan, thermal and lighting control for HP OMEN and Victus laptops.
//!
//! Hardware knowledge comes from OmenMon by Piotr Szczepański (GPL-3.0) and
//! from the Linux kernel's `hp-wmi` driver.

pub mod bios;
pub mod config;
pub mod curve;
pub mod ec;
pub mod engine;
pub mod hal;
pub mod import;
pub mod log;
pub mod os;
pub mod ui;
