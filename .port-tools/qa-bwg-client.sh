#!/bin/bash
# qa-bwg-client.sh — headless client QA: opens the saved QA world in singleplayer and takes screenshots.
# Usage: qa-bwg-client.sh [shots]   (env: WORLD SAVE WAIT1 WAIT2)
set -u
TREE=/root/home/forks/Oh-The-Biomes-Weve-Gone
GH=/root/build-farm/gradle-home
JH=/usr/lib/jvm/java-25-openjdk-amd64
OUT=$TREE/.port-tools/qa-out/bwg-2026-11-04
RUND=$TREE/NeoForge/run
WORLD=${WORLD:-qa-bwg}
SAVE=${SAVE:-qa-bwg-client}
DISP=${DISP:-102}
WAIT1=${WAIT1:-70}
WAIT2=${WAIT2:-45}
mkdir -p "$OUT" "$RUND/saves"
cd "$TREE" || exit 1

case "${1:-launch}" in
launch)
    # isolated copy of our QA world into the client saves dir (user worlds are never touched)
    if [ ! -d "$RUND/saves/$SAVE" ]; then cp -r "$RUND/$WORLD" "$RUND/saves/$SAVE" || exit 1; fi
    rm -f "$OUT/client.log"
    export GRADLE_USER_HOME=$GH JAVA_HOME=$JH
    pgrep -f "Xvfb :$DISP" | sort > "$OUT/.xvfb-before" 2>/dev/null || : > "$OUT/.xvfb-before"
    setsid nohup xvfb-run -n "$DISP" -s "-screen 0 1280x720x24 -ac" bash ./gradlew --no-daemon --console=plain \
        --max-workers=4 -Dorg.gradle.jvmargs=-Xmx3g :NeoForge:runClient \
        --args="--quickPlaySingleplayer $SAVE" > "$OUT/client.log" 2>&1 < /dev/null &
    echo "client launched (save=$SAVE)"
    ;;
shots)
    # wait for the integrated server to finish loading the world
    for i in $(seq 1 120); do
        grep -qaE "Time elapsed: [0-9]+ ms|Stopping the integrated server|BUILD FAILED|Crash report" "$OUT/client.log" && break
        sleep 5
    done
    sleep "$WAIT1"
    DISPLAY=:$DISP import -window root "$OUT/client-shot1.png" 2>>"$OUT/client.log" || true
    sleep "$WAIT2"
    DISPLAY=:$DISP import -window root "$OUT/client-shot2.png" 2>>"$OUT/client.log" || true
    ls -la "$OUT"/client-shot*.png 2>/dev/null | tee -a "$OUT/summary.txt"
    ;;
stop)
    # kill only our own client run: java/gradle processes carrying our tree path, and Xvfb :99 processes
    # that were NOT alive before we launched (snapshot kept in .xvfb-before)
    for p in $(pgrep -f "Oh-The-Biomes-Weve-Gone" | head -40); do
        case "$(tr -d '\0' < /proc/$p/cmdline 2>/dev/null | cut -c1-60)" in
            *gradle*|*java*|*Xvfb*|*xvfb*) echo "kill $p" >> "$OUT/summary.txt"; kill $p 2>/dev/null ;;
        esac
    done
    sleep 3
    for p in $(pgrep -f "Xvfb :$DISP"); do
        grep -qx "$p" "$OUT/.xvfb-before" 2>/dev/null || { echo "kill-xvfb $p" >> "$OUT/summary.txt"; kill $p 2>/dev/null; }
    done
    echo "client stopped" >> "$OUT/summary.txt"
    ;;
*) echo "usage: $0 launch|shots|stop" >&2; exit 2 ;;
esac
