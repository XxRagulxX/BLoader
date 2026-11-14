# BLoader

Burp Suite Pro Loader & Keygen — a Java Swing GUI + Java agent that performs runtime bytecode instrumentation using the [ASM](https://asm.ow2.io/) library.

[![Build](https://github.com/XxRagulxX/BLoader/actions/workflows/build.yml/badge.svg)](https://github.com/XxRagulxX/BLoader/actions/workflows/build.yml)

## Disclaimer

Use this code only in environments you own or are explicitly authorized to test.  
Do not use it to bypass licensing, authentication, or legal restrictions.  
For educational purposes only.

---

## Features

- Swing desktop UI (`KeygenForm`) — license generator, activation request/response handler, and one-click Burp launcher.
- Java agent (`Loader`) with `premain` instrumentation hook for runtime class patching.
- Bytecode transformation via the standalone ASM 9.7 tree API (bundled inside the output JAR).
- Checks the latest Burp Suite version and opens the download link in your default browser.
- Single fat JAR — works as both the GUI app and a `-javaagent`.

---

## Requirements

- **JDK 21 or newer** (Temurin / OpenJDK — JDK 21, 22, 23, 24, or 25 all work)
- `curl` (for auto-downloading ASM on first build)
- No Maven or Gradle needed

Verify your environment:

```bash
java -version    # 21.x or newer
javac -version
```

> The JAR is compiled with `--release 21`, so a single build runs on any JDK from 21 onwards.

---

## Build

```bash
bash build.sh
```

The script will:
1. Download `asm-9.7.jar` and `asm-tree-9.7.jar` into `lib/` if not already present.
2. Compile all sources against JDK 25.
3. Bundle everything (including ASM) into a self-contained `BLoader.jar`.

> **JAVA_HOME override** — if you have JDK 25 installed elsewhere, set `JAVA_HOME` before running:
> ```bash
> JAVA_HOME=/path/to/jdk25 bash build.sh
> ```

---

## Run

```bash
java -jar BLoader.jar
```

The GUI will:
- Display the generated license key (editable name in the **License Text** field).
- Show the full Burp loader command in the **Loader Command** field.
- Detect the latest Burp Suite version — click the blue link to open the download page in your browser.
- **Run** button launches Burp Suite with the agent and all required JVM flags applied automatically.

---

## GitHub Actions (CI)

The included workflow at [.github/workflows/build.yml](.github/workflows/build.yml) runs on every push and pull request to `main`, and can also be triggered manually from the **Actions** tab.

| Event | Result | Download format |
|---|---|---|
| Push to `main` / `workflow_dispatch` | Build + update rolling **Latest Build** pre-release | Direct `.jar` |
| Pull request to `main` | Build + upload artifact | `.zip` (GitHub limitation for PRs) |
| Push a `v*` tag | Build + create versioned GitHub Release | Direct `.jar` |

**Download the latest `.jar` directly** from the [Releases](../../releases/tag/latest) page — no unzipping needed.

**Trigger a versioned release:**

```bash
git tag v1.3
git push origin v1.3
```

GitHub Actions compiles the JAR and publishes it as a versioned release with auto-generated release notes.

> **Note:** Pull-request builds still produce a `.zip` artifact — this is a hard GitHub limitation; release assets require write access to the base repository, which forks don't have.

---

## Project Layout

```text
.
├── .github/
│   └── workflows/
│       └── build.yml          # CI/CD workflow
├── com/
│   └── burpsuite/
│       └── burploaderkeygen/
│           ├── Filter.java    # license/bounty response filter
│           ├── Keygen.java    # license + activation generator
│           ├── KeygenForm.java# Swing UI + launcher
│           └── Loader.java    # Java agent / class transformer
├── lib/                       # ASM JARs (auto-downloaded by build.sh)
├── META-INF/
│   └── MANIFEST.MF
├── build.sh                   # build script
├── LICENSE
└── README.md
```

---

## Manifest

```
Main-Class:    com.burpsuite.burploaderkeygen.KeygenForm
Premain-Class: com.burpsuite.burploaderkeygen.Loader
Can-Retransform-Classes: true
```

The JAR is both a runnable GUI app and a valid `-javaagent`.

---

## Troubleshooting

| Symptom | Cause / Fix |
|---|---|
| `javac: command not found` | JDK 21+ not on PATH — set `JAVA_HOME` or use full path |
| `asm-9.7.jar` missing | No internet during build — download manually from [Maven Central](https://repo1.maven.org/maven2/org/ow2/asm/asm/9.7/asm-9.7.jar) and place in `lib/` |
| Browser doesn't open on download click | `xdg-open` missing — install `xdg-utils` (`sudo pacman -S xdg-utils`) |
| Burp won't start / JVM option error | Ensure you are using JDK 13 or newer (the `-noverify` flag was removed) |
| `ClassNotFoundException` at runtime | Rebuild from the repo root with `bash build.sh` |

---

## Development Notes

- Source package: `com.burpsuite.burploaderkeygen`
- ASM version: **9.7** (standalone `org.objectweb.asm`, not JDK-internal)
- Minimum runtime: **JDK 21** — compiled with `--release 21` so the JAR runs on 21 through 25+
- JDK 25 compatibility: internal ASM (`jdk.internal.org.objectweb.asm`) was removed; `-noverify` flag dropped for JDK ≥ 13
- UI version string: `v1.2` (in `KeygenForm.java`)
