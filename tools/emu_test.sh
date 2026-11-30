#!/usr/bin/env bash
PKG=com.battlequiz.battle_quiz
mkdir -p t
adb logcat -c
adb install -r t/app.apk
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 25
adb exec-out screencap -p > t/s1_start.png
(adb shell pidof $PKG || echo "NOT RUNNING after launch") > t/pid1.txt
adb shell input tap 540 1000; sleep 6
adb exec-out screencap -p > t/s2_tap_category.png
timeout 150 adb shell monkey -p $PKG --throttle 600 --ignore-timeouts --ignore-crashes -s 11 120 > t/monkey1.txt 2>&1
sleep 2
adb exec-out screencap -p > t/s4_after_monkey.png
(adb shell pidof $PKG || echo "NOT RUNNING after monkey") > t/pid3.txt
adb logcat -d > t/logcat_full.txt
exit 0
