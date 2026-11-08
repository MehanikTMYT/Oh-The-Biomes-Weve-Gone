#!/bin/bash
# qa-bwg.sh — BWG dev-server QA on the farm (run1 = fresh world w/ fixed seed, run2 = reload of that world).
# Usage: qa-bwg.sh run1|run2|summary   (env: SEED PORT RPORT PW)
set -u
TREE=/root/home/forks/Oh-The-Biomes-Weve-Gone
GH=/root/build-farm/gradle-home
JH=/usr/lib/jvm/java-25-openjdk-amd64
OUT=$TREE/.port-tools/qa-out/bwg-2026-11-04
SEED=${SEED:-424242}
PORT=${PORT:-25777}
RPORT=${RPORT:-26777}
PW=${PW:-bwgqa1}
PHASE=${1:-run1}
mkdir -p "$OUT"
cd "$TREE" || exit 1

# Loom server working dir for this project is NeoForge/run (verified empirically 2026-11-04).
RUND=NeoForge/run
LEVEL=${LEVEL:-qa-bwg}
mkdir -p "$RUND"
echo "eula=true" > "$RUND/eula.txt"
printf "level-name=%s\nseed=%s\nonline-mode=false\nserver-port=%s\nenable-rcon=true\nrcon.port=%s\nrcon.password=%s\nview-distance=6\nsimulation-distance=6\nspawn-protection=0\ngenerate-structures=true\npause-when-empty-seconds=0\nmotd=BWG QA\n" \
    "$LEVEL" "$SEED" "$PORT" "$RPORT" "$PW" > "$RUND/server.properties"

case "$PHASE" in
run*|spawn)
    if [ "$PHASE" = run1 ] || [ "$PHASE" = run3 ]; then rm -rf "NeoForge/run/$LEVEL" "NeoForge/run/${LEVEL}_nether" "NeoForge/run/${LEVEL}_the_end"; fi
    LOG=$OUT/$PHASE.log
    rm -f "$LOG"
    export GRADLE_USER_HOME=$GH JAVA_HOME=$JH
    timeout ${TMO:-1500} nice -n 15 ionice -c3 bash ./gradlew --no-daemon --console=plain --max-workers=4 \
        -Dorg.gradle.jvmargs=-Xmx3g :NeoForge:runServer > "$LOG" 2>&1 < /dev/null &
    GPID=$!
    # wait for Done / failure markers
    for i in $(seq 1 240); do
        grep -qaE "Done \([0-9.]+s\)|BUILD FAILED|Failed to start|Crash report|Missing mandatory dependencies|ERROR.*eula" "$LOG" && break
        kill -0 $GPID 2>/dev/null || break
        sleep 5
    done
    sleep 3
    STARTED=no; grep -qaE "Done \([0-9.]+s\)" "$LOG" && STARTED=yes
    # identify the active run dir (whichever has logs/latest.log)
    RDIR=""
    [ -f "$RUND/logs/latest.log" ] && RDIR=$RUND
    for d in NeoForge/runs/server NeoForge/run/server; do [ -f "$d/logs/latest.log" ] && RDIR=$d; done
    echo "phase=$PHASE started=$STARTED rundir=${RDIR:-unknown}" | tee -a "$OUT/summary.txt"
    if [ "$STARTED" = yes ]; then
        for i in $(seq 1 30); do grep -qa "RCON running" "$LOG" && break; sleep 2; done
        if [ "$PHASE" = run1 ] || [ "$PHASE" = run3 ]; then
            python3 $TREE/.port-tools/rcon.py $RPORT $PW \
                "locate biome biomeswevegone:shattered_glacier" \
                "locate biome biomeswevegone:tropical_rainforest" \
                "locate biome biomeswevegone:atacama_outback" \
                "locate biome biomeswevegone:cypress_swamplands" \
                "locate biome biomeswevegone:sakura_grove" \
                "locate biome biomeswevegone:red_rock_valley" \
                "locate biome biomeswevegone:baobab_savanna" \
                "locate biome biomeswevegone:howling_peaks" \
                "locate biome minecraft:plains" \
                "locate structure biomeswevegone:sharpened_rock" \
                "locate structure biomeswevegone:lush_arch" \
                "locate structure biomeswevegone:skyris" \
                "locate structure biomeswevegone:salem" \
                > "$OUT/$PHASE-locate.txt" 2>&1
            # force chunk generation at the first four BWG biome hits
            grep -oE "\[-?[0-9]+, -?[0-9]+, -?[0-9]+\]" "$OUT/$PHASE-locate.txt" | head -4 \
                | sed -E 's/^\[//; s/\]$//' > "$OUT/$PHASE-coords.txt"
            echo "coords=$(tr '\n' ';' < "$OUT/$PHASE-coords.txt" | sed 's/;$//')" | tee -a "$OUT/summary.txt"
            if [ -s "$OUT/$PHASE-coords.txt" ]; then
                : > "$OUT/$PHASE-forceload.txt"
                # /forceload add takes one position pair per call (block coords -> chunk)
                while IFS=', ' read -r x y z; do
                    [ -n "${x:-}" ] || continue
                    python3 $TREE/.port-tools/rcon.py $RPORT $PW "forceload add $x $z" >> "$OUT/$PHASE-forceload.txt" 2>&1
                done < "$OUT/$PHASE-coords.txt"
            fi
            sleep 45
            python3 $TREE/.port-tools/rcon.py $RPORT $PW "save-all flush" "stop" > "$OUT/$PHASE-stop.txt" 2>&1
        else
            EXTRA=()
            if [ -n "${CMDS_EXTRA:-}" ]; then
                while IFS= read -r c; do [ -n "$c" ] && EXTRA+=("$c"); done <<< "$CMDS_EXTRA"
            fi
            python3 $TREE/.port-tools/rcon.py $RPORT $PW \
                "locate biome biomeswevegone:sakura_grove" \
                "locate biome biomeswevegone:crag_gardens" \
                "locate structure biomeswevegone:village/salem" \
                "locate structure biomeswevegone:village/skyris" \
                "locate structure biomeswevegone:village/forgotten" \
                "locate structure biomeswevegone:village/swamp" \
                ${EXTRA[@]+"${EXTRA[@]}"} \
                "list" \
                > "$OUT/$PHASE-locate.txt" 2>&1
            python3 $TREE/.port-tools/rcon.py $RPORT $PW "save-all flush" "stop" > "$OUT/$PHASE-stop.txt" 2>&1
        fi
        for i in $(seq 1 90); do kill -0 $GPID 2>/dev/null || break; sleep 2; done
        if kill -0 $GPID 2>/dev/null; then KIDS=$(pgrep -P $GPID); kill $GPID $KIDS 2>/dev/null; echo "killed leftover run" >> "$OUT/summary.txt"; fi
    fi
    SAVED=no
    sed -n '/Stopping the server/,$p' "$LOG" | grep -qa "All dimensions are saved" && SAVED=yes
    echo "$PHASE: started=$STARTED saved=$SAVED" | tee -a "$OUT/summary.txt"
    ;;
summary)
    for f in $OUT/run1.log $OUT/run2.log $OUT/run3.log $OUT/run4.log $OUT/run5.log; do
        [ -f "$f" ] || continue
        echo "### $f"
        sed 's/\x1b\[[0-9;]*m//g' "$f" | grep -aE "/(ERROR|FATAL)\]|Exception|Caused by|Failed to start|Unknown|missing" \
            | grep -vE "OnlyIn|OpenAL|PluginCaller|Ambiguity|kqueue|OSX/BSD|Sound engine|Audio" \
            | sed -E 's/^\[[0-9:]+\] //' | cut -c1-220 | sort | uniq -c | sort -rn | head -30
        echo
    done
    ;;
*) echo "usage: $0 run1|run2|run3|run4|run5|spawn|summary" >&2; exit 2 ;;
esac
