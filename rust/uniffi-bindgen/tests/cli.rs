use std::process::Command;

#[test]
fn help_succeeds() -> std::io::Result<()> {
    let bin = env!("CARGO_BIN_EXE_uniffi-bindgen");
    let status = Command::new(bin).arg("--help").status()?;
    assert!(
        status.success(),
        "uniffi-bindgen --help exited with {status}"
    );
    Ok(())
}
