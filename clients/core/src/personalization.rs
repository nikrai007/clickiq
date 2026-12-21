//! Local UI preferences. This command never opens a session.
use serde_json::Value;
use std::{env, fs, path::PathBuf, process::Command};

const CATALOG: &str = include_str!("../../../shared/personalization.json");

fn path() -> Result<PathBuf, String> {
    let dir = |key| env::var_os(key).map(PathBuf::from).filter(|p| p.is_absolute());
    let base = if cfg!(windows) {
        dir("APPDATA").map(|p| p.join("ClickIQ"))
    } else {
        dir("XDG_CONFIG_HOME")
            .or_else(|| dir("HOME").map(|p| p.join(".config")))
            .map(|p| p.join("clickiq"))
    };
    Ok(base
        .ok_or("Missing user configuration directory")?
        .join("personalization.json"))
}

fn validate(c: &Value, p: &Value) -> Result<(), String> {
    for (key, options) in [
        ("theme", "themes"),
        ("font", "fonts"),
        ("finish", "finishes"),
        ("palette", "palettes"),
    ] {
        if !p[key].as_str().is_some_and(|id| c[options].get(id).is_some()) {
            return Err(format!("Invalid {key}. Choose from {}", c[options]));
        }
    }
    if !p["customRGB"]
        .as_str()
        .is_some_and(|v| v.len() == 6 && v.bytes().all(|b| b.is_ascii_hexdigit()))
    {
        return Err("Use six hexadecimal digits for customRGB".into());
    }
    let range = &c["sizeRange"];
    if !p["size"]
        .as_u64()
        .is_some_and(|v| (range[0].as_u64().unwrap()..=range[1].as_u64().unwrap()).contains(&v))
    {
        return Err(format!("Size must be within {range}"));
    }
    Ok(())
}

fn edit(c: &Value, p: &Value) -> Result<Option<Value>, Box<dyn std::error::Error>> {
    #[cfg(windows)]
    let mut command = {
        let mut cmd = Command::new(
            PathBuf::from(env::var_os("SystemRoot").ok_or("Missing SystemRoot")?)
                .join(r"System32\WindowsPowerShell\v1.0\powershell.exe"),
        );
        cmd.args([
            "-NoProfile",
            "-NonInteractive",
            "-STA",
            "-Command",
            include_str!("../../windows/src/personalization.ps1"),
        ]);
        cmd
    };
    #[cfg(not(windows))]
    let mut command = {
        let mut cmd = Command::new("/usr/bin/python3");
        cmd.args(["-I", "-B", "-c", include_str!("../../linux/src/personalization.py")]);
        cmd
    };
    let out = command
        .env("CLICKIQ_UI_CATALOG", c.to_string())
        .env("CLICKIQ_UI_CURRENT", p.to_string())
        .stderr(std::process::Stdio::inherit())
        .output()?;
    if !out.status.success() {
        return Err("Settings window unavailable. Use --personalization --show or --set KEY VALUE".into());
    }
    if out.stdout.is_empty() {
        return Ok(None);
    }
    Ok(Some(serde_json::from_slice(&out.stdout)?))
}

fn settings(args: &[String]) -> Result<(), Box<dyn std::error::Error>> {
    let c: Value = serde_json::from_str(CATALOG)?;
    let file = path()?;
    let mut p = c["defaults"].clone();
    match fs::read(&file) {
        Ok(bytes) => {
            let stored: Value = serde_json::from_slice(&bytes)?;
            p.as_object_mut()
                .unwrap()
                .extend(stored.as_object().ok_or("Invalid settings file")?.clone());
        }
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => (),
        Err(e) => return Err(e.into()),
    }
    match args {
        [] => {
            validate(&c, &p)?;
            let Some(updated) = edit(&c, &p)? else { return Ok(()) };
            p = updated;
        }
        [show] if show == "--show" => {
            validate(&c, &p)?;
            println!("{}", serde_json::to_string_pretty(&p)?);
            return Ok(());
        }
        [set, key, value] if set == "--set" && c["defaults"].get(key).is_some() => {
            p[key] = if key == "size" {
                Value::from(value.parse::<u64>()?)
            } else {
                Value::from(value.clone())
            };
        }
        _ => return Err(crate::runner::USAGE.into()),
    }
    validate(&c, &p)?;
    fs::create_dir_all(file.parent().unwrap())?;
    let temp = file.with_extension(format!("{}.tmp", std::process::id()));
    let mut writer = fs::File::create_new(&temp)?;
    let result = (|| -> std::io::Result<()> {
        serde_json::to_writer_pretty(&mut writer, &p)?;
        writer.sync_all()?;
        drop(writer);
        fs::rename(&temp, &file)
    })();
    if result.is_err() {
        let _ = fs::remove_file(temp);
    }
    Ok(result?)
}

pub fn run(args: &[String]) -> i32 {
    match settings(args) {
        Ok(()) => 0,
        Err(e) => {
            eprintln!("Personalization: {e}");
            2
        }
    }
}

#[test]
fn personalization_contract() {
    let c: Value = serde_json::from_str(CATALOG).unwrap();
    let p = &c["defaults"];
    validate(&c, p).unwrap();
    assert_eq!(p["theme"], "iris");
    assert_eq!(p["font"], "georgia");
    for (k, v) in [
        ("size", Value::from(43)),
        ("customRGB", "zzzzzz".into()),
        ("finish", "frost".into()),
    ] {
        let mut bad = p.clone();
        bad[k] = v;
        assert!(validate(&c, &bad).is_err());
    }
}
