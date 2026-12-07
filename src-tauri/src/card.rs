use pulldown_cmark::{html, Options, Parser, Event};
use serde::Serialize;

#[derive(Default, Clone, Debug, Serialize)]
pub struct Card {
    // The title of the h1 element
    pub title: String,
    // The body of the first h2 element
    pub front: String,
    // The body of the second h2 element
    pub back: String,
    // Category
    pub category: String,
}
impl Card {
    pub fn clear(&mut self) {
        self.title.clear();
        self.front.clear();
        self.back.clear();
    }
    pub fn is_empty(&self) -> bool {
        self.title.is_empty() || (self.front.is_empty() && self.back.is_empty())
    }

    pub fn convert(&mut self) {
        self.front = md_to_html(&self.front);
        self.back = md_to_html(&self.back);
    }
}

fn md_to_html(md: &str) -> String {
    let parser = Parser::new_ext(md, Options::all()).map(|ev| match ev {
        Event::SoftBreak => Event::HardBreak,
        e => e,
    });
    let mut out = String::new();
    html::push_html(&mut out, parser);
    out
}
