#!/bin/bash
set -e

JDK="${JAVA_HOME:-$HOME/jdk25/jdk-25.0.5+8}"
JAVAC="$JDK/bin/javac"
JAR_CMD="$JDK/bin/jar"
BUILD_DIR="build"
LIB_DIR="lib"

echo "Using: $("$JAVAC" -version 2>&1)"

# Auto-download ASM if not present (needed in CI)
mkdir -p "$LIB_DIR"
[ -f "$LIB_DIR/asm-9.7.jar" ] || \
  curl -sL "https://repo1.maven.org/maven2/org/ow2/asm/asm/9.7/asm-9.7.jar" -o "$LIB_DIR/asm-9.7.jar"
[ -f "$LIB_DIR/asm-tree-9.7.jar" ] || \
  curl -sL "https://repo1.maven.org/maven2/org/ow2/asm/asm-tree/9.7/asm-tree-9.7.jar" -o "$LIB_DIR/asm-tree-9.7.jar"

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

CP="$LIB_DIR/asm-9.7.jar:$LIB_DIR/asm-tree-9.7.jar"

"$JAVAC" --release 21 -cp "$CP" -d "$BUILD_DIR" com/burpsuite/burploaderkeygen/*.java

echo "Compilation OK. Building fat JAR..."

# Unpack ASM into build dir so the agent JAR is self-contained
cd "$BUILD_DIR"
"$JAR_CMD" xf "../$LIB_DIR/asm-9.7.jar"
"$JAR_CMD" xf "../$LIB_DIR/asm-tree-9.7.jar"
rm -rf META-INF  # drop ASM's manifest; ours comes from the project
cd ..

"$JAR_CMD" cfm BLoader.jar META-INF/MANIFEST.MF -C "$BUILD_DIR" .

echo ""
echo "Done: BLoader.jar"
echo ""
echo "Run the keygen UI:"
echo "  $JDK/bin/java -jar BLoader.jar"
