fn main() {
    println!("cargo:rerun-if-changed=assets/hpilot.ico");
    println!("cargo:rerun-if-changed=assets/hpilot.manifest");
    let mut r = winresource::WindowsResource::new();
    r.set_icon_with_id("assets/hpilot.ico", "1");
    r.set_manifest_file("assets/hpilot.manifest");
    r.set("ProductName", "HPilot");
    r.set("FileDescription", "HPilot");
    r.set("LegalCopyright", "GPL-3.0-or-later");
    r.compile().expect("cannot embed the resources");
}
