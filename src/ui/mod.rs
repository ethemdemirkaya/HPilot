//! User interface.

pub mod app;
mod core;
mod gfx;
pub mod pages;
mod select;
mod tray;

use std::collections::HashMap;
use std::sync::OnceLock;
use std::sync::atomic::{AtomicUsize, Ordering};

pub struct Language {
    pub code: &'static str,
    /// The language's name in itself.
    pub name: &'static str,
    /// Windows primary language identifier.
    lang_id: u16,
    /// "English<TAB>translation" lines; empty for English and Turkish, which
    /// live in the source.
    table: &'static str,
}

macro_rules! lang {
    ($code:literal, $name:literal, $id:literal) => {
        Language {
            code: $code,
            name: $name,
            lang_id: $id,
            table: include_str!(concat!("../../lang/", $code, ".tsv")),
        }
    };
}

pub static LANGUAGES: &[Language] = &[
    Language {
        code: "en",
        name: "English",
        lang_id: 0x09,
        table: "",
    },
    Language {
        code: "tr",
        name: "Türkçe",
        lang_id: 0x1F,
        table: "",
    },
    lang!("de", "Deutsch", 0x07),
    lang!("fr", "Français", 0x0C),
    lang!("es", "Español", 0x0A),
    lang!("it", "Italiano", 0x10),
    lang!("pt", "Português", 0x16),
    lang!("pl", "Polski", 0x15),
    lang!("ru", "Русский", 0x19),
    lang!("uk", "Українська", 0x22),
    lang!("zh", "中文", 0x04),
    lang!("ja", "日本語", 0x11),
];

static CURRENT: AtomicUsize = AtomicUsize::new(0);
static TABLES: OnceLock<Vec<HashMap<&'static str, &'static str>>> = OnceLock::new();

/// Takes a code such as "de", or "auto" for the language of Windows.
fn set_language(code: &str) {
    let code = if code == "auto" {
        crate::os::ui_language()
    } else {
        code.to_owned()
    };
    let i = LANGUAGES.iter().position(|l| l.code == code);
    CURRENT.store(i.unwrap_or(0), Ordering::Relaxed);
}
/// Code of the language Windows itself uses, if HPilot has it.
pub fn language_for(lang_id: u16) -> &'static str {
    LANGUAGES
        .iter()
        .find(|l| l.lang_id == lang_id)
        .map_or("en", |l| l.code)
}
fn current() -> &'static Language {
    &LANGUAGES[CURRENT.load(Ordering::Relaxed)]
}
fn turkish() -> bool {
    current().code == "tr"
}

/// Picks the text for the current language. Turkish and English are given
/// here; other languages look the English text up in their table.
fn t(tr: &'static str, en: &'static str) -> &'static str {
    match current().code {
        "en" => en,
        "tr" => tr,
        _ => {
            let tables = TABLES.get_or_init(|| {
                LANGUAGES
                    .iter()
                    .map(|l| {
                        l.table
                            .lines()
                            .filter_map(|line| line.split_once('\t'))
                            .filter(|(_, v)| !v.trim().is_empty())
                            .collect()
                    })
                    .collect()
            });
            let table = &tables[CURRENT.load(Ordering::Relaxed)];
            table.get(en).copied().unwrap_or(en)
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Every table must translate every string of the interface, once.
    #[test]
    fn tables_are_complete() {
        let all: Vec<&str> = include_str!("../../lang/_strings.txt").lines().collect();
        for l in LANGUAGES.iter().filter(|l| !l.table.is_empty()) {
            let keys: Vec<&str> = l
                .table
                .lines()
                .filter_map(|x| Some(x.split_once('\t')?.0))
                .collect();
            let missing: Vec<_> = all.iter().filter(|s| !keys.contains(s)).collect();
            assert!(missing.is_empty(), "{} lacks {missing:?}", l.code);
            for line in l.table.lines() {
                let (en, tr) = line.split_once('\t').unwrap();
                assert_eq!(
                    en.matches("{}").count(),
                    tr.matches("{}").count(),
                    "{}: {en}",
                    l.code
                );
            }
        }
    }
}
